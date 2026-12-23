import 'dart:async';

import 'package:flutter/foundation.dart';

import '../generated/api.dart';
import 'pos_api.dart';

/// Reachability of the backend as reported by the health endpoint.
enum ApiConnectionStatus {
  /// No health check has completed yet.
  unknown,

  /// The first health check is still running.
  checking,

  /// The API answered and reports its database as healthy.
  online,

  /// The API answered but reports an unhealthy state (e.g. HTTP 503).
  degraded,

  /// The API could not be reached at all.
  offline,
}

/// Result of the most recent health check.
@immutable
class HealthSnapshot {
  const HealthSnapshot({
    required this.status,
    required this.checkedAt,
    this.health,
    this.message,
  });

  final ApiConnectionStatus status;

  /// When the check completed (UTC).
  final DateTime checkedAt;

  /// Server-reported health, present when the API answered.
  final HealthBody? health;

  /// Human-readable detail for degraded/offline states.
  final String? message;
}

/// Polls `GET /api/v1/health` and exposes the latest [HealthSnapshot].
class ApiConnectionMonitor extends ChangeNotifier {
  ApiConnectionMonitor({required PosApi api, Duration? pollInterval})
      : _api = api,
        _pollInterval = pollInterval ?? api.config.healthPollInterval;

  final PosApi _api;
  final Duration _pollInterval;

  HealthSnapshot? _snapshot;
  Timer? _timer;
  bool _refreshing = false;
  bool _disposed = false;

  /// Latest completed check, or null before the first check finishes.
  HealthSnapshot? get snapshot => _snapshot;

  ApiConnectionStatus get status =>
      _snapshot?.status ??
      (_refreshing ? ApiConnectionStatus.checking : ApiConnectionStatus.unknown);

  bool get isRefreshing => _refreshing;

  /// True while periodic polling is active.
  bool get isPolling => _timer != null;

  /// Starts polling: one check immediately, then one every `pollInterval`.
  void start() {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer.periodic(_pollInterval, (_) => refresh());
    refresh();
  }

  /// Stops periodic polling. An in-flight check still completes.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Runs a health check now. Concurrent calls are ignored while one runs.
  Future<void> refresh() async {
    if (_refreshing || _disposed) return;
    _refreshing = true;
    if (_snapshot == null) _notify();

    try {
      final health = await _api.checkHealth();
      if (_disposed) return;
      final healthy = health.status == 'ok' && health.database == 'ok';
      _snapshot = HealthSnapshot(
        status: healthy ? ApiConnectionStatus.online : ApiConnectionStatus.degraded,
        checkedAt: DateTime.now().toUtc(),
        health: health,
        message: healthy
            ? null
            : 'The API reported status "${health.status}" and database "${health.database}".',
      );
    } on PosApiException catch (error) {
      if (_disposed) return;
      _snapshot = HealthSnapshot(
        status: error.statusCode != null
            ? ApiConnectionStatus.degraded
            : ApiConnectionStatus.offline,
        checkedAt: DateTime.now().toUtc(),
        message: error.message,
      );
    } catch (error) {
      if (_disposed) return;
      _snapshot = HealthSnapshot(
        status: ApiConnectionStatus.offline,
        checkedAt: DateTime.now().toUtc(),
        message: error.toString(),
      );
    } finally {
      _refreshing = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}
