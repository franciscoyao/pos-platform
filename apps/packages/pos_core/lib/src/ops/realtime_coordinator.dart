import 'dart:async';
import 'dart:convert';

import '../api/api_config.dart';
import '../api/pos_socket.dart';
import '../util/json_utils.dart';

enum RealtimeRefreshReason { event, connected, resync, poll }

typedef RealtimeSocketFactory = PosSocket Function(Uri uri);

/// Event-driven refresh coordinator shared by operational screens.
///
/// Uses the existing staff WebSocket when connected, falls back to the
/// historical short poll while disconnected, and reconciles periodically while
/// connected. Callers map backend events to the datasets that changed.
class RealtimeCoordinator<S> {
  RealtimeCoordinator({
    required this.config,
    required this.socketFactory,
    required this.fullRefresh,
    required this.isEmpty,
    required this.merge,
    required this.mapEvent,
    required this.onRefresh,
    this.eventDebounce = const Duration(milliseconds: 120),
    this.fallbackPollInterval = const Duration(seconds: 5),
    this.connectedPollInterval = const Duration(seconds: 60),
  });

  final PosApiConfig config;
  final RealtimeSocketFactory socketFactory;
  final S Function() fullRefresh;
  final bool Function(S value) isEmpty;
  final S Function(S first, S second) merge;
  final S Function(Map<String, dynamic> message, Map<String, dynamic> payload)
  mapEvent;
  final void Function(S refresh, RealtimeRefreshReason reason) onRefresh;
  final Duration eventDebounce;
  final Duration fallbackPollInterval;
  final Duration connectedPollInterval;

  PosSocket? _socket;
  StreamSubscription<PosSocketStatus>? _statusSub;
  StreamSubscription<dynamic>? _msgSub;
  Timer? _pollTimer;
  Timer? _debounceTimer;
  S? _pending;
  String? _restaurantId;
  int _latestEventId = 0;
  bool _connected = false;
  bool _started = false;

  bool get isConnected => _connected;
  int get latestEventId => _latestEventId;

  Future<void> start({
    required String restaurantId,
    required String? token,
  }) async {
    _stopSocket();
    _started = true;
    _restaurantId = restaurantId;
    _latestEventId = 0;
    _pending = null;
    _connected = false;
    _configurePolling();
    if (token == null || token.isEmpty) return;
    final uri = config.webSocketUri(
      '/api/v1/ws?token=${Uri.encodeQueryComponent(token)}&restaurant_id=${Uri.encodeQueryComponent(restaurantId)}',
    );
    final socket = socketFactory(uri);
    _socket = socket;
    _statusSub = socket.statuses.listen((status) {
      if (identical(_socket, socket)) _onStatus(status);
    });
    _msgSub = socket.messages.listen((message) {
      if (identical(_socket, socket)) _onMessage(message);
    });
    unawaited(_connectSafely(socket));
  }

  Future<void> restart({
    required String restaurantId,
    required String? token,
  }) => start(restaurantId: restaurantId, token: token);

  Future<void> _connectSafely(PosSocket socket) async {
    try {
      await socket.connect();
    } catch (_) {
      // Fallback polling keeps running; PosSocket handles reconnect attempts.
    }
  }

  void _stopSocket() {
    _started = false;
    _connected = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _pending = null;
    final statusSub = _statusSub;
    final msgSub = _msgSub;
    _statusSub = null;
    _msgSub = null;
    unawaited(_cancelQuietly(statusSub));
    unawaited(_cancelQuietly(msgSub));
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      unawaited(_disposeSocket(socket));
    }
  }

  Future<void> _cancelQuietly(StreamSubscription<dynamic>? subscription) async {
    try {
      await subscription?.cancel();
    } catch (_) {
      // Best effort teardown during navigation or switching.
    }
  }

  Future<void> _disposeSocket(PosSocket socket) async {
    try {
      await socket.dispose();
    } catch (_) {
      // Socket teardown is best effort during navigation or switching.
    }
  }

  Future<void> stop() async {
    _stopSocket();
  }

  Future<void> dispose() async {
    _stopSocket();
    _restaurantId = null;
    _latestEventId = 0;
  }

  void _configurePolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (!_started || _restaurantId == null) return;
    final interval = _connected ? connectedPollInterval : fallbackPollInterval;
    if (interval <= Duration.zero) return;
    _pollTimer = Timer.periodic(interval, (_) {
      if (!_started) return;
      emitFull(RealtimeRefreshReason.poll);
    });
  }

  void _onStatus(PosSocketStatus status) {
    if (!_started) return;
    final connected = status == PosSocketStatus.connected;
    if (connected) {
      if (_connected) return;
      _connected = true;
      _configurePolling();
      // Authoritative catch-up on every connect/reconnect; the server does
      // not replay history without an explicit cursor.
      emitFull(RealtimeRefreshReason.connected);
      return;
    }
    if (_connected) {
      _connected = false;
      _configurePolling();
    } else if (_pollTimer == null) {
      _configurePolling();
    }
  }

  /// Emits a full refresh immediately, replacing any pending debounced batch.
  void emitFull(RealtimeRefreshReason reason) {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    final full = fullRefresh();
    final pending = _pending;
    _pending = null;
    final merged = pending == null ? full : merge(pending, full);
    if (!isEmpty(merged)) onRefresh(merged, reason);
  }

  void _onMessage(dynamic raw) {
    if (!_started) return;
    Map<String, dynamic> message;
    if (raw is Map) {
      message = jsonMap(raw);
    } else if (raw is String) {
      try {
        message = jsonMap(jsonDecode(raw));
      } catch (_) {
        return;
      }
    } else {
      return;
    }
    final type = jsonString(message, 'type');
    if (type == 'connected') {
      final latest = jsonInt(message, 'latest_event_id', -1);
      if (latest > _latestEventId) _latestEventId = latest;
      return;
    }
    if (type == 'resync') {
      emitFull(RealtimeRefreshReason.resync);
      return;
    }
    if (type != 'event') return;
    final id = jsonInt(message, 'id');
    if (id > 0) {
      if (id <= _latestEventId) return;
      _latestEventId = id;
    }
    final payload = jsonMap(message['payload']);
    final refresh = mapEvent(message, payload);
    if (isEmpty(refresh)) return;
    final pending = _pending;
    _pending = pending == null ? refresh : merge(pending, refresh);
    _debounceTimer ??= Timer(eventDebounce, () {
      _debounceTimer = null;
      final out = _pending;
      _pending = null;
      if (_started && out != null && !isEmpty(out)) {
        onRefresh(out, RealtimeRefreshReason.event);
      }
    });
  }
}
