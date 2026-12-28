import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

class _ConnectedSocket extends PosSocket {
  _ConnectedSocket(Uri uri) : super(uri: uri);

  final StreamController<PosSocketStatus> _statuses =
      StreamController<PosSocketStatus>.broadcast();
  final StreamController<dynamic> _messages =
      StreamController<dynamic>.broadcast();
  bool disposed = false;

  @override
  bool get isConnected => true;

  @override
  Stream<PosSocketStatus> get statuses => _statuses.stream;

  @override
  Stream<dynamic> get messages => _messages.stream;

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    await _statuses.close();
    await _messages.close();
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
    'name': 'Test Cook',
    'is_owner': false,
  };

  @override
  List<Map<String, dynamic>> get restaurants => [
    {'id': restaurantId, 'name': 'Test Bistro'},
  ];

  @override
  String roleFor(String restaurantId) => 'kitchen';

  @override
  Future<void> selectRestaurant(String id) async {
    restaurantId = id;
    notifyListeners();
  }
}

void main() {
  testWidgets('KDS elapsed labels update every second without refetching', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var snapshotRequests = 0;
    var current = DateTime.now();
    final api = PosApi(
      config: PosApiConfig(baseUrl: 'http://test.local'),
      httpClient: MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/v1/health') {
          return http.Response(
            jsonEncode({
              'status': 'ok',
              'database': 'ok',
              'version': 'test',
              'time': '2026-12-28T10:00:00Z',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/kds')) {
          snapshotRequests++;
          final createdAt = current.subtract(const Duration(seconds: 90));
          final startedAt = current.subtract(const Duration(seconds: 30));
          return http.Response(
            jsonEncode({
              'tickets': [
                {
                  'id': 'ticket-1',
                  'status': 'preparing',
                  'order_type': 'dine_in',
                  'table_label': '12',
                  'round_number': 1,
                  'guest_count': 2,
                  'order_created_at': createdAt.toIso8601String(),
                  'created_at': createdAt.toIso8601String(),
                  'items': [
                    {
                      'id': 'item-1',
                      'status': 'preparing',
                      'name_pt': 'Bitoque',
                      'quantity': 1,
                      'prep_minutes': 10,
                      'started_at': startedAt.toIso8601String(),
                    },
                  ],
                },
              ],
              'pending_orders': <Object>[],
              'latest_event_id': 1,
              'auto_receive': true,
              'auto_accept': false,
              'auto_print': false,
              'notification_sound': 'none',
              'warning_minutes': 10,
              'critical_minutes': 20,
            }),
            200,
          );
        }
        return http.Response(jsonEncode(<String, dynamic>{}), 200);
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

    final sockets = <_ConnectedSocket>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: PosTheme.light(),
        home: Scaffold(
          body: KdsPage(
            session: session,
            monitor: monitor,
            station: 'kitchen',
            clock: () => current,
            socketFactory: (uri) {
              final socket = _ConnectedSocket(uri);
              sockets.add(socket);
              return socket;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(snapshotRequests, 1);
    expect(sockets, hasLength(1));
    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('Em preparação há <1 min'), findsOneWidget);

    // The one-second tick refreshes only the elapsed widgets.
    current = current.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 min'), findsOneWidget);
    expect(find.text('Em preparação há 1 min'), findsOneWidget);
    expect(snapshotRequests, 1, reason: 'clock ticks must not refetch tickets');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(sockets.single.disposed, isTrue);
  });
}
