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
    'name': 'Test Cashier',
    'is_owner': false,
  };

  @override
  List<Map<String, dynamic>> get restaurants => [
    {'id': 'rest-1', 'name': 'Test Bistro'},
    {'id': 'rest-2', 'name': 'Second Bistro'},
  ];

  @override
  String roleFor(String restaurantId) => 'cashier';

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
  String? sessionId,
  Map<String, dynamic>? payload,
}) => {
  'type': 'event',
  'id': id,
  'event': type,
  'session_id': sessionId,
  'payload': payload ?? const <String, dynamic>{},
  'created_at': '2026-12-28T10:00:00Z',
};

String _jsonBody(Object value) => jsonEncode(value);

void main() {
  testWidgets(
    'cashier page refreshes selectively, coalesces, falls back and switches restaurant',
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
                'time': '2026-12-28T10:00:00Z',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (path == '/api/v1/bills/bill-1') {
            return http.Response(
              _jsonBody({
                'id': 'bill-1',
                'session_id': 'sess-1',
                'type': 'dine_in',
                'status': 'open',
                'table_label': '1',
                'subtotal_cents': 1000,
                'discount_cents': 0,
                'vat_cents': 130,
                'total_cents': 1000,
                'paid_cents': 0,
                'remaining_cents': 1000,
                'guest_count': 2,
                'created_at': '2026-12-28T09:00:00Z',
                'items': <Object>[],
                'discounts': <Object>[],
                'payments': <Object>[],
                'refunds': <Object>[],
              }),
              200,
            );
          }
          if (path.endsWith('/bills')) {
            return http.Response(
              _jsonBody([
                {
                  'id': 'bill-1',
                  'type': 'dine_in',
                  'status': 'open',
                  'table_label': '1',
                  'total_cents': 1000,
                  'paid_cents': 0,
                  'remaining_cents': 1000,
                  'created_at': '2026-12-28T09:00:00Z',
                },
              ]),
              200,
            );
          }
          if (path.endsWith('/shifts/current')) {
            return http.Response(_jsonBody({'shift': null}), 200);
          }
          if (path.endsWith('/payments') ||
              path.endsWith('/refunds') ||
              path.endsWith('/shifts') ||
              path.endsWith('/customer-orders')) {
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
            body: CashierPage(
              session: session,
              monitor: monitor,
              selectedBillId: 'bill-1',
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
      int countRest(String restaurantId, String suffix) => requests
          .where(
            (u) =>
                u.path.startsWith('/api/v1/restaurants/$restaurantId/') &&
                u.path.endsWith(suffix),
          )
          .length;

      // Initial load: bill list + detail, shift, online orders.
      expect(countPath('/bills'), 1);
      expect(countPath('/bill-1'), 1);
      expect(countPath('/shifts/current'), 1);
      expect(countPath('/shifts'), 1); // current + list
      expect(countPath('/customer-orders'), 1);
      expect(countPath('/payments'), 0);
      expect(sockets, hasLength(1));
      final socket1 = sockets.single;
      expect(socket1.connectCalls, 1);
      expect(socket1.uri.queryParameters['restaurant_id'], 'rest-1');

      socket1.emitStatus(PosSocketStatus.connected);
      await tester.pump(const Duration(milliseconds: 20));
      // Connect reconciles the active tab only.
      expect(countPath('/bills'), 2);
      expect(countPath('/bill-1'), 2);
      expect(countPath('/customer-orders'), 1);

      socket1.emitMessage({'type': 'connected', 'latest_event_id': 10});

      // Event for another bill refreshes the list, not the selected detail.
      socket1.emitMessage(
        _event(11, 'bill.updated', payload: {'bill_id': 'other-bill'}),
      );
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/bills'), 3);
      expect(countPath('/bill-1'), 2);

      // Coalesced burst for the selected bill refreshes list once and detail once.
      socket1.emitMessage(
        _event(
          12,
          'payment.recorded',
          sessionId: 'sess-1',
          payload: {'bill_id': 'bill-1', 'session_id': 'sess-1'},
        ),
      );
      socket1.emitMessage(
        _event(13, 'bill.closed', payload: {'bill_id': 'bill-1'}),
      );
      socket1.emitMessage(_event(14, 'shift.updated'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/bills'), 4);
      expect(countPath('/bill-1'), 3);
      // Hidden tabs are not fetched while the bills tab is active.
      expect(countPath('/customer-orders'), 1);
      expect(countPath('/shifts/current'), 1);

      // Duplicate event id is ignored.
      socket1.emitMessage(
        _event(13, 'bill.closed', payload: {'bill_id': 'bill-1'}),
      );
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/bills'), 4);

      // History tab: payment events refresh payments + refunds only.
      await tester.tap(find.text('Histórico'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(countPath('/payments'), 1);
      expect(countPath('/refunds'), 1);
      socket1.emitMessage(
        _event(15, 'refund.recorded', payload: {'bill_id': 'bill-1'}),
      );
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/payments'), 2);
      expect(countPath('/refunds'), 2);
      expect(countPath('/bills'), 4);

      // Shift tab: shift events and payments refresh shift data.
      await tester.tap(find.text('Turno'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(countPath('/shifts/current'), 2);
      socket1.emitMessage(_event(16, 'shift.updated'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/shifts/current'), 3);

      // Online orders tab.
      await tester.tap(find.text('Takeaway online'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(countPath('/customer-orders'), 2);
      socket1.emitMessage(_event(17, 'order.created', sessionId: 'sess-1'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(countPath('/customer-orders'), 3);

      // Disconnected: fallback polling still runs every 5 seconds.
      socket1.emitStatus(PosSocketStatus.reconnecting);
      await tester.pump(const Duration(milliseconds: 5100));
      expect(countPath('/customer-orders'), 4);

      // Reconnect reconciles immediately, then once per minute while connected.
      socket1.emitStatus(PosSocketStatus.connected);
      await tester.pump(const Duration(milliseconds: 20));
      expect(countPath('/customer-orders'), 5);
      await tester.pump(const Duration(seconds: 60));
      await tester.pump(const Duration(milliseconds: 50));
      expect(countPath('/customer-orders'), 6);

      // Restaurant switch: old socket disposed, new socket/room, fresh requests.
      session.switchRestaurant('rest-2');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(socket1.disposed, isTrue);
      expect(sockets, hasLength(2));
      final socket2 = sockets.last;
      expect(socket2.uri.queryParameters['restaurant_id'], 'rest-2');
      expect(countRest('rest-2', '/customer-orders'), greaterThanOrEqualTo(1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(socket2.disposed, isTrue);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
    },
  );
}
