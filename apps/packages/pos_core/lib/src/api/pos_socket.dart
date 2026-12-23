import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'api_config.dart';

/// Lifecycle state of a [PosSocket].
enum PosSocketStatus { disconnected, connecting, connected, reconnecting }

/// Creates the underlying channel. Injectable so tests can supply fakes.
typedef PosSocketConnector = WebSocketChannel Function(Uri uri);

/// Reconnecting WebSocket client for realtime API features.
///
/// The Phase 2 backend has no WebSocket endpoint yet; this is the shared
/// transport that later phases use for live orders, kitchen displays and
/// similar updates. Incoming text frames are decoded as JSON when possible.
class PosSocket {
  PosSocket({
    required this.uri,
    PosSocketConnector? connector,
    this.reconnectDelay = const Duration(seconds: 3),
    this.maxReconnectAttempts = 5,
  }) : _connector = connector ?? WebSocketChannel.connect;

  /// Derives the WebSocket URL from the API base URL (`http` -> `ws`).
  factory PosSocket.fromApiConfig(
    PosApiConfig config, {
    String path = '/api/v1/ws',
    PosSocketConnector? connector,
    Duration reconnectDelay = const Duration(seconds: 3),
    int maxReconnectAttempts = 5,
  }) {
    return PosSocket(
      uri: config.webSocketUri(path),
      connector: connector,
      reconnectDelay: reconnectDelay,
      maxReconnectAttempts: maxReconnectAttempts,
    );
  }

  final Uri uri;
  final Duration reconnectDelay;
  final int maxReconnectAttempts;
  final PosSocketConnector _connector;

  final StreamController<PosSocketStatus> _statusController =
      StreamController<PosSocketStatus>.broadcast();
  final StreamController<dynamic> _messageController =
      StreamController<dynamic>.broadcast();

  PosSocketStatus _status = PosSocketStatus.disconnected;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _manualClose = false;
  bool _disposed = false;

  PosSocketStatus get status => _status;
  bool get isConnected => _status == PosSocketStatus.connected;

  /// Status transitions, useful for status indicators.
  Stream<PosSocketStatus> get statuses => _statusController.stream;

  /// Decoded messages received from the server (JSON values or raw strings).
  Stream<dynamic> get messages => _messageController.stream;

  /// Opens the connection. Reconnects automatically until [disconnect] is
  /// called or [maxReconnectAttempts] is exhausted.
  Future<void> connect() async {
    if (_disposed) {
      throw StateError('PosSocket has been disposed.');
    }
    if (_status == PosSocketStatus.connected ||
        _status == PosSocketStatus.connecting) {
      return;
    }
    _manualClose = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    await _open(PosSocketStatus.connecting);
  }

  Future<void> _open(PosSocketStatus openingStatus) async {
    _setStatus(openingStatus);

    final WebSocketChannel channel;
    try {
      channel = _connector(uri);
    } catch (_) {
      _scheduleReconnect();
      return;
    }
    _channel = channel;

    try {
      await channel.ready;
    } catch (_) {
      if (identical(_channel, channel)) {
        _channel = null;
        // The failed channel's sink close future may never complete because
        // nobody is listening to its stream yet, so do not await it.
        unawaited(_closeChannel(channel));
        _scheduleReconnect();
      }
      return;
    }

    if (_manualClose || _disposed || !identical(_channel, channel)) {
      unawaited(_closeChannel(channel));
      return;
    }

    _reconnectAttempts = 0;
    _setStatus(PosSocketStatus.connected);
    _subscription = channel.stream.listen(
      _handleMessage,
      onError: (Object _) => _handleChannelClosed(channel),
      onDone: () => _handleChannelClosed(channel),
      cancelOnError: false,
    );
  }

  void _handleMessage(dynamic raw) {
    dynamic message = raw;
    if (raw is String) {
      try {
        message = jsonDecode(raw);
      } on FormatException {
        message = raw;
      }
    }
    if (!_messageController.isClosed) {
      _messageController.add(message);
    }
  }

  void _handleChannelClosed(WebSocketChannel channel) {
    if (!identical(_channel, channel)) return;
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    _closeChannel(channel);

    if (_manualClose || _disposed) {
      _setStatus(PosSocketStatus.disconnected);
    } else {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || _manualClose) return;
    _reconnectTimer?.cancel();
    if (_reconnectAttempts >= maxReconnectAttempts) {
      _setStatus(PosSocketStatus.disconnected);
      return;
    }
    _reconnectAttempts++;
    _setStatus(PosSocketStatus.reconnecting);
    _reconnectTimer = Timer(reconnectDelay, () {
      _reconnectTimer = null;
      if (_disposed || _manualClose) return;
      _open(PosSocketStatus.reconnecting);
    });
  }

  /// Sends a JSON-encoded message. Returns false when not connected.
  bool sendJson(Map<String, dynamic> message) {
    final channel = _channel;
    if (_status != PosSocketStatus.connected || channel == null) {
      return false;
    }
    try {
      channel.sink.add(jsonEncode(message));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Closes the connection and stops any pending reconnect.
  Future<void> disconnect() async {
    _manualClose = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final channel = _channel;
    final subscription = _subscription;
    _channel = null;
    _subscription = null;
    await subscription?.cancel();
    if (channel != null) {
      unawaited(_closeChannel(channel));
    }
    _setStatus(PosSocketStatus.disconnected);
  }

  Future<void> _closeChannel(WebSocketChannel channel) async {
    try {
      await channel.sink.close();
    } catch (_) {
      // The channel is already closed.
    }
  }

  void _setStatus(PosSocketStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
    await _statusController.close();
    await _messageController.close();
  }
}
