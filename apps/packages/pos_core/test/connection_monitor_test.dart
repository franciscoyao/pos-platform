import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_core/pos_core.dart';

PosApi apiWith(Future<http.Response> Function(http.Request) handler) {
  return PosApi(
    config: PosApiConfig(baseUrl: 'http://test.local'),
    httpClient: MockClient(handler),
  );
}

http.Response healthyResponse() => http.Response(
  jsonEncode({
    'status': 'ok',
    'database': 'ok',
    'version': 'test',
    'time': '2026-12-27T10:00:00Z',
  }),
  200,
);

void main() {
  test('starts unknown and becomes online after a healthy check', () async {
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async => healthyResponse()),
    );
    addTearDown(monitor.dispose);
    expect(monitor.status, ApiConnectionStatus.unknown);
    expect(monitor.snapshot, isNull);
    expect(monitor.isPolling, isFalse);

    await monitor.refresh();
    expect(monitor.status, ApiConnectionStatus.online);
    expect(monitor.snapshot!.health!.version, 'test');
    expect(monitor.snapshot!.message, isNull);
  });

  test('reports degraded when the database is unhealthy', () async {
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async {
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'database': 'error',
            'version': 'test',
            'time': '2026-12-27T10:00:00Z',
          }),
          200,
        );
      }),
    );
    addTearDown(monitor.dispose);
    await monitor.refresh();
    expect(monitor.status, ApiConnectionStatus.degraded);
    expect(monitor.snapshot!.message, contains('database'));
  });

  test('reports degraded when the API answers with an error status', () async {
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async {
        return http.Response(
          jsonEncode({'title': 'unavailable', 'detail': 'database down'}),
          503,
        );
      }),
    );
    addTearDown(monitor.dispose);
    await monitor.refresh();
    expect(monitor.status, ApiConnectionStatus.degraded);
    expect(monitor.snapshot!.message, 'database down');
  });

  test('reports offline on network failure', () async {
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async {
        throw http.ClientException('offline', request.url);
      }),
    );
    addTearDown(monitor.dispose);
    await monitor.refresh();
    expect(monitor.status, ApiConnectionStatus.offline);
    expect(monitor.snapshot!.message, contains('Could not reach the API'));
  });

  test('reports checking while the first check is in flight', () async {
    final completer = Completer<http.Response>();
    var calls = 0;
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) {
        calls++;
        return completer.future;
      }),
    );
    addTearDown(monitor.dispose);
    final pending = monitor.refresh();
    expect(monitor.isRefreshing, isTrue);
    expect(monitor.status, ApiConnectionStatus.checking);
    await pumpEventQueue();
    expect(calls, 1);

    // Concurrent refresh calls are ignored while one is running.
    await monitor.refresh();
    expect(calls, 1);

    completer.complete(healthyResponse());
    await pending;
    expect(monitor.isRefreshing, isFalse);
    expect(monitor.status, ApiConnectionStatus.online);
    expect(calls, 1);
  });

  test('start polls immediately and stop cancels timers', () async {
    var calls = 0;
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async {
        calls++;
        return healthyResponse();
      }),
      pollInterval: const Duration(milliseconds: 20),
    );
    addTearDown(monitor.dispose);
    monitor.start();
    expect(monitor.isPolling, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 90));
    monitor.stop();
    expect(monitor.isPolling, isFalse);
    final callsAtStop = calls;
    expect(callsAtStop, greaterThanOrEqualTo(2));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(calls, callsAtStop);
  });

  test('dispose stops polling and ignores later refreshes', () async {
    var calls = 0;
    final monitor = ApiConnectionMonitor(
      api: apiWith((request) async {
        calls++;
        return healthyResponse();
      }),
      pollInterval: const Duration(milliseconds: 20),
    );
    monitor.start();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    monitor.dispose();
    expect(monitor.isPolling, isFalse);
    final afterDispose = calls;
    expect(afterDispose, greaterThanOrEqualTo(1));
    await monitor.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(calls, afterDispose);
  });
}
