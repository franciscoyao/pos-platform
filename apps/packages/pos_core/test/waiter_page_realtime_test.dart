import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

class _FakeSocket extends PosSocket {
  _FakeSocket(Uri uri) : super(uri: uri);

  final StreamController<PosSocketStatus> _statuses =
      StreamController<PosSocketStatus>.broadcast();
  final StreamController<dynamic> _messages =
      StreamController<dynamic>.broadcast();
  bool disposed = false;
  int connectCalls = 0;

  @override
  Stream<PosSocketStatus> get statuses => _statuses.stream;

  @override
  Stream<dynamic> get messages => _messages.stream;

  @override
  Future<void> connect() async {
    connectCalls++;
  }

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    await _statuses.close();
    await _messages.close();
  }

  void emitStatus(PosSocketStatus status) {
    if (!_statuses.isClosed) _statuses.add(status);
  }

  void emitMessage(dynamic message) {
    if (!_messages.isClosed) _messages.add(message);
  }
}

class _FakeSession extends ChangeNotifier implements OpsSession {
  _FakeSession({
    required this.api,
    required this.database,
    required this.restaurantId,
  });

  @override
  final PosApi api;
  @override
  final AppDatabase database;
  String restaurantId;

  @override
  String? get selectedRestaurantId => restaurantId;

  @override
  Map<String, dynamic>? get selectedRestaurant => {
    'id': restaurantId,
    'name': 'Test Bistro',
  };

  @override
  Map<String, dynamic>? get user => {
    'id': 'user-1',
    'name': 'Test Waiter',
    'is_owner': false,
  };

  @override
  List<Map<String, dynamic>> get restaurants => [
    {'id': 'rest-1', 'name': 'Test Bistro'},
    {'id': 'rest-2', 'name': 'Second Bistro'},
  ];

  @override
  String roleFor(String restaurantId) => 'waiter';

  @override
  Future<void> selectRestaurant(String id) async {
    restaurantId = id;
    notifyListeners();
  }

  void switchRestaurant(String id) {
    restaurantId = id;
    notifyListeners();
  }
}

Map<String, dynamic> _event(
  int id,
  String type, {
  Map<String, dynamic>? payload,
}) => {
  'type': 'event',
  'id': id,
  'event': type,
  'payload': payload ?? const <String, dynamic>{},
  'created_at': '2026-12-27T10:00:00Z',
};

String _jsonBody(Object value) => jsonEncode(value);

void main() {
  testWidgets(
    'waiter page refreshes selectively, coalesces, falls back and switches restaurant',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final requests = <Uri>[];
      final api = PosApi(
        config: PosApiConfig(baseUrl: 'http://test.local'),
        httpClient: MockClient((request) async {
          requests.add(request.url);
          final path = request.url.path;
          if (path == '/api/v1/health') {
            return http.Response(
              _jsonBody({
                'status': 'ok',
                'database': 'ok',
                'version': 'test',
                'time': '2026-12-27T10:00:00Z',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (path.endsWith('/floor')) {
            return http.Response(
              _jsonBody({
                'restaurant_id': request.url.pathSegments[3],
                'generated_at': '2026-12-27T10:00:00Z',
                'zones': <Object>[],
              }),
              200,
            );
          }
          if (path.endsWith('/menus') ||
              path.endsWith('/modifier-groups') ||
              path.endsWith('/customer-orders') ||
              path.endsWith('/reservations')) {
            return http.Response(_jsonBody(<Object>[]), 200);
          }
          return http.Response(_jsonBody(<String, dynamic>{}), 200);
        }),
      );
      api.authToken = 'unit-test-token';

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final session = _FakeSession(
        api: api,
        database: db,
        restaurantId: 'rest-1',
      );
      final monitor = ApiConnectionMonitor(api: api);
      addTearDown(monitor.dispose);
      await monitor.refresh();
      expect(monitor.status, ApiConnectionStatus.online);

      final sockets = <_FakeSocket>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: PosTheme.light(),
          home: Scaffold(
            body: WaiterPage(
              session: session,
              monitor: monitor,
              socketFactory: (uri) {
                final socket = _FakeSocket(uri);
                sockets.add(socket);
                return socket;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      int countPath(String suffix) =>
          requests.where((u) => u.path.endsWith(suffix)).length;
      int countRequest(String method, String suffix) =>
          requests.where((u) => u.path.endsWith(suffix)).length;

      // Initial load: floor, menus + modifier groups, pending QR, reservations.
      expect(countPath('/floor'), 1);
      expect(countPath('/menus'), 1);
      expect(countPath('/modifier-groups'), 1);
      expect(countPath('/customer-orders'), 1);
      expect(countPath('/reservations'), 1);
      expect(sockets, hasLength(1));
      final socket1 = sockets.single;
      expect(socket1.connectCalls, 1);
      expect(socket1.uri.queryParameters['restaurant_id'], 'rest-1');

      socket1.emitStatus(PosSocketStatus.connected);
      await tester.pump(const Duration(milliseconds: 20));
      // Every connect reconciles authoritative state to close the gap between
      // the initial HTTP load and the WebSocket subscription.
      expect(countPath('/floor'), 2);
      expect(countPath('/reservations'), 2);
      expect(countPath('/customer-orders'), 2);
      expect(countPath('/menus'), 1);

      socket1.emitMessage({'type': 'connected', 'latest_event_id': 10});
      socket1.emitMessage(_event(11, 'floor.updated'));
      // Events are debounced (~120ms) so rapid bursts collapse.
      await tester.pump(const Duration(milliseconds: 100));
      expect(countPath('/floor'), 2);
      await tester.pump(const Duration(milliseconds: 60));
      expect(countPath('/floor'), 3);
      expect(countPath('/customer-orders'), 2);
      expect(countPath('/reservations'), 2);

      // Rapid burst with overlapping window coalesces into one refresh per resource.
      socket1.emitMessage(_event(12, 'floor.updated'));
      socket1.emitMessage(_event(13, 'reservation.created'));
      socket1.emitMessage(
        _event(14, 'order.received', payload: {'channel': 'qr'}),
      );
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/floor'), 4);
      expect(countPath('/reservations'), 3);
      expect(countPath('/customer-orders'), 3);
      expect(countPath('/menus'), 1);

      // Duplicate event id does not trigger another refresh.
      socket1.emitMessage(_event(13, 'reservation.created'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/reservations'), 3);

      // Disconnected: the historical 5s fallback poll still runs.
      socket1.emitStatus(PosSocketStatus.reconnecting);
      await tester.pump(const Duration(milliseconds: 5100));
      expect(countPath('/floor'), 5);
      expect(countPath('/customer-orders'), 4);
      expect(countPath('/reservations'), 4);
      expect(countPath('/menus'), 1);

      // Reconnect refreshes authoritative state immediately.
      socket1.emitStatus(PosSocketStatus.connected);
      await tester.pump(const Duration(milliseconds: 20));
      expect(countPath('/floor'), 6);
      expect(countPath('/customer-orders'), 5);
      expect(countPath('/reservations'), 5);

      // While connected, full reconciliation runs once per minute rather than
      // every 5 seconds.
      await tester.pump(const Duration(seconds: 60));
      await tester.pump(const Duration(milliseconds: 50));
      expect(countPath('/floor'), 7);
      expect(countPath('/customer-orders'), 6);
      expect(countPath('/reservations'), 6);
      expect(countPath('/menus'), 1);

      // Restaurant switch: old socket disposed, new socket/room, fresh requests.
      session.switchRestaurant('rest-2');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(socket1.disposed, isTrue);
      expect(sockets, hasLength(2));
      final socket2 = sockets.last;
      expect(socket2.uri.queryParameters['restaurant_id'], 'rest-2');
      expect(
        requests
            .where((u) => u.path.startsWith('/api/v1/restaurants/rest-2/'))
            .isNotEmpty,
        isTrue,
      );
      expect(countRequest('GET', '/floor'), greaterThan(7));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(socket2.disposed, isTrue);
      // Let the page's database subscription finish cancelling before teardown.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
    },
  );
}
