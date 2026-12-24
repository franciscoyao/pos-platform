import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';
import 'package:pos_staff/src/pages/kiosk_page.dart';
import 'package:pos_staff/src/printing/kiosk_printer.dart';
import 'package:pos_staff/src/state/staff_session.dart';

const _adminPin = '2468';

class _Harness {
  _Harness(this.session, this.monitor, this.requests);

  final StaffSession session;
  final ApiConnectionMonitor monitor;
  final List<http.Request> requests;
}

class _FakePrinterService extends KioskPrinterService {
  _FakePrinterService()
    : super(channel: const MethodChannel('pos_staff/printer_test'));

  final List<Uint8List> sent = [];
  final List<KioskPrinterConfig> configs = [];
  Object? error;
  List<KioskPrinterDevice> bluetoothDevices = const [];
  List<KioskPrinterDevice> usbDevices = const [];

  @override
  Future<void> send(KioskPrinterConfig config, Uint8List bytes) async {
    final err = error;
    if (err != null) throw err;
    configs.add(config);
    sent.add(bytes);
  }

  @override
  Future<List<KioskPrinterDevice>> listBluetoothDevices() async =>
      bluetoothDevices;

  @override
  Future<List<KioskPrinterDevice>> listUsbDevices() async => usbDevices;
}

_Harness _harness() {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (request.method == 'GET' &&
        path == '/api/v1/public/restaurants/r1') {
      return http.Response(
        jsonEncode({
          'id': 'r1',
          'name': 'Brasa de Miraflores',
          'name_en': 'Brasa de Miraflores',
          'takeaway_open': true,
          'has_logo_image': false,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.method == 'GET' &&
        path == '/api/v1/public/restaurants/r1/menu') {
      return http.Response(
        jsonEncode({
          'categories': [
            {'id': 'c1', 'name_pt': 'Frango', 'name_en': 'Chicken'},
          ],
          'products': [
            {
              'id': 'p1',
              'name_pt': 'Frango',
              'name_en': 'Chicken',
              'description_pt': 'Frango grelhado',
              'description_en': 'Grilled chicken',
              'price_cents': 900,
              'available': true,
              'has_photo': false,
              'station': 'kitchen',
              'category_id': 'c1',
            },
            {
              'id': 'p2',
              'name_pt': 'Batata',
              'name_en': 'Fries',
              'description_pt': 'Batata frita',
              'description_en': 'French fries',
              'price_cents': 450,
              'available': true,
              'has_photo': false,
              'category_id': 'c1',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.method == 'GET' &&
        path == '/api/v1/public/restaurants/r1/pickup-slots') {
      return http.Response(
        jsonEncode({
          'slots': [
            {
              'pickup_at': '2026-12-24T13:00:00Z',
              'label': '13:00',
              'available': true,
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.method == 'POST' &&
        path == '/api/v1/public/restaurants/r1/takeaway-orders') {
      return http.Response(
        jsonEncode({
          'id': 'o1',
          'reference': 'A12',
          'pickup_at': '2026-12-24T13:00:00Z',
          'total_cents': 1800,
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.method == 'POST' &&
        path == '/api/v1/restaurants/r1/verify-admin-pin') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['pin'] == _adminPin) {
        return http.Response(
          jsonEncode({'valid': true}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({
          'title': 'Forbidden',
          'detail': 'Invalid administrator PIN.',
          'status': 403,
        }),
        403,
        headers: {'content-type': 'application/problem+json'},
      );
    }
    if (request.method == 'POST' && path == '/api/v1/auth/logout') {
      return http.Response(
        '{}',
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response('{"detail":"not found"}', 404);
  });
  final api = PosApi(
    config: PosApiConfig(baseUrl: 'http://kiosk.test'),
    httpClient: client,
  );
  final session = StaffSession(
    api: api,
    database: AppDatabase(NativeDatabase.memory()),
  )
    ..user = {
      'id': 'u1',
      'name': 'Kiosk1',
      'is_owner': false,
      'memberships': [
        {'restaurant_id': 'r1', 'role': 'kiosk', 'archived': false},
      ],
    }
    ..restaurants = [
      {'id': 'r1', 'name': 'Brasa de Miraflores'},
    ]
    ..selectedRestaurantId = 'r1'
    ..mode = 'kiosk';
  final monitor = ApiConnectionMonitor(
    api: api,
    pollInterval: const Duration(minutes: 5),
  );
  return _Harness(session, monitor, requests);
}

Widget _app(_Harness h, {KioskPrinterService? printerService}) {
  return MaterialApp(
    home: Scaffold(
      body: KioskPage(
        session: h.session,
        monitor: h.monitor,
        printerService: printerService,
      ),
    ),
  );
}

Future<void> _pumpAt(
  WidgetTester tester,
  _Harness h,
  Size size, {
  KioskPrinterService? printerService,
  bool enterMenu = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(h, printerService: printerService));
  await tester.pumpAndSettle();
  if (enterMenu) {
    await tester.tap(find.text('Começar pedido'));
    await tester.pumpAndSettle();
  }
}

Future<void> _addFirstProduct(WidgetTester tester, int taps) async {
  for (var i = 0; i < taps; i++) {
    final add = find.byIcon(Icons.add_rounded).first;
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pump();
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('narrow phones render without overflow', (tester) async {
    for (final size in const [Size(320, 640), Size(360, 740)]) {
      final h = _harness();
      await _pumpAt(tester, h, size, enterMenu: false);
      expect(tester.takeException(), isNull, reason: 'start at $size');
      expect(find.text('Começar pedido'), findsOneWidget);
      await tester.tap(find.text('Começar pedido'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'menu at $size');
      await _addFirstProduct(tester, 2);
      expect(tester.takeException(), isNull, reason: 'stepper at $size');
      await tester.tap(find.text('Ver pedido'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'cart at $size');
      await tester.tap(find.byTooltip('Voltar ao menu'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('start screen chooses a language before ordering', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860), enterMenu: false);

    expect(tester.takeException(), isNull);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Português'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Começar pedido'), findsOneWidget);
    expect(find.text('Carrinho vazio'), findsNothing);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('Start order'), findsOneWidget);
    expect(find.text('Bem-vindo!'), findsNothing);

    await tester.tap(find.text('Start order'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Takeaway ordering · pay at the counter'), findsOneWidget);
    expect(find.text('View order'), findsOneWidget);
    expect(
      await h.session.database.getPrefPayload('kiosk_language'),
      'en',
    );
  });

  testWidgets('one minute without ordering returns to the start screen', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));
    await _addFirstProduct(tester, 1);
    expect(find.text('1 artigo'), findsOneWidget);

    // Activity resets the idle timer.
    await tester.pump(const Duration(seconds: 40));
    await tester.tap(find.text('Frango').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 40));
    expect(find.text('Frango'), findsWidgets, reason: 'tap resets the timer');
    expect(find.text('Bem-vindo!'), findsNothing);

    await tester.pump(const Duration(seconds: 25));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Começar pedido'), findsOneWidget);
    expect(
      find.textContaining('PIN'),
      findsNothing,
      reason: 'returning to the start screen never asks for an admin PIN',
    );
    expect(
      h.requests.where((r) => r.url.path.endsWith('/auth/logout')),
      isEmpty,
      reason: 'returning to the start screen keeps the kiosk signed in',
    );

    await tester.tap(find.text('Começar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('Carrinho vazio'),
      findsOneWidget,
      reason: 'cart is cleared when the session returns to the start',
    );
  });

  testWidgets('phone: menu -> cart -> validation -> confirmation', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));

    expect(tester.takeException(), isNull);
    expect(find.text('Brasa de Miraflores'), findsOneWidget);
    expect(find.text('Carrinho vazio'), findsOneWidget);
    expect(find.text('Encomenda para levar · pagamento no balcão'), findsOneWidget);

    await _addFirstProduct(tester, 2);
    expect(tester.takeException(), isNull);
    expect(find.text('€18.00'), findsOneWidget);
    expect(find.text('2 artigos'), findsOneWidget);

    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('O seu pedido'), findsOneWidget);
    expect(find.text('HORA DE RECOLHA'), findsOneWidget);
    expect(find.text('OS SEUS DADOS'), findsOneWidget);
    expect(find.text('Frango'), findsWidgets);
    expect(find.text('13:00'), findsOneWidget);

    // Missing customer data is validated locally, no POST is attempted.
    await tester.tap(find.text('Enviar pedido'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Preencha o nome e um telemóvel válido.'), findsOneWidget);
    expect(
      h.requests.where((r) => r.method == 'POST' && r.url.path.endsWith('takeaway-orders')),
      isEmpty,
    );

    final fields = find.byType(TextField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Ana');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '912345678');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Pedido recebido!'), findsOneWidget);
    expect(find.text('A12'), findsOneWidget);
    expect(find.text('Novo pedido'), findsOneWidget);

    final posts = h.requests
        .where((r) => r.method == 'POST' && r.url.path.endsWith('takeaway-orders'))
        .toList();
    expect(posts, hasLength(1));
    final body = jsonDecode(posts.single.body) as Map<String, dynamic>;
    expect(body['customer_name'], 'Ana');
    expect(body['customer_phone'], '912345678');
    expect(body['pickup_at'], '2026-12-24T13:00:00Z');
    expect(body['items'], [
      {
        'product_id': 'p1',
        'quantity': 2,
        'course': 'main',
        'notes': '',
        'modifier_option_ids': <String>[],
      },
    ]);
    expect((body['submission_id'] as String).isNotEmpty, isTrue);

    await tester.tap(find.text('Novo pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Carrinho vazio'), findsOneWidget);
  });

  testWidgets('confirmation auto-returns to the start screen after one minute', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));
    await _addFirstProduct(tester, 2);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Ana');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '912345678');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido recebido!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 55));
    expect(find.text('Pedido recebido!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pedido recebido!'), findsNothing);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Começar pedido'), findsOneWidget);
    expect(
      find.textContaining('PIN'),
      findsNothing,
      reason: 'auto-return never asks for an admin PIN',
    );
    expect(
      h.requests.where((r) => r.url.path.endsWith('/auth/logout')),
      isEmpty,
      reason: 'auto-return keeps the kiosk signed in',
    );

    await tester.tap(find.text('Começar pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Carrinho vazio'), findsOneWidget);
  });

  testWidgets('phone: back from cart keeps cart', (tester) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));
    await _addFirstProduct(tester, 1);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Voltar ao menu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1 artigo'), findsOneWidget);
  });

  testWidgets('tablet: side-by-side menu and cart', (tester) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(1280, 800));
    expect(tester.takeException(), isNull);

    expect(find.text('O seu pedido'), findsOneWidget);
    expect(find.text('O seu pedido está vazio'), findsOneWidget);
    expect(find.text('Ver pedido'), findsNothing);

    await _addFirstProduct(tester, 2);
    expect(tester.takeException(), isNull);
    expect(find.text('O seu pedido'), findsOneWidget);
    expect(find.text('HORA DE RECOLHA'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Bruno');
    await tester.enterText(fields.at(1), '933333333');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pedido recebido!'), findsOneWidget);
    expect(find.text('A12'), findsOneWidget);
  });

  testWidgets('phone: optional email and NIF are validated and sent', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));
    await _addFirstProduct(tester, 1);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Ana');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '912345678');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), 'not-an-email');
    await tester.pump();

    await tester.tap(find.text('Enviar pedido'));
    await tester.pump();
    expect(find.text('Introduza um email válido.'), findsOneWidget);
    expect(
      h.requests.where(
        (r) => r.method == 'POST' && r.url.path.endsWith('takeaway-orders'),
      ),
      isEmpty,
    );

    await tester.enterText(fields.at(2), 'ana@example.com');
    await tester.ensureVisible(fields.at(3));
    await tester.enterText(fields.at(3), '123');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pump();
    expect(find.text('O NIF deve ter 9 dígitos.'), findsOneWidget);
    expect(
      h.requests.where(
        (r) => r.method == 'POST' && r.url.path.endsWith('takeaway-orders'),
      ),
      isEmpty,
    );

    await tester.enterText(fields.at(3), '123456789');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pedido recebido!'), findsOneWidget);

    final posts = h.requests
        .where(
          (r) => r.method == 'POST' && r.url.path.endsWith('takeaway-orders'),
        )
        .toList();
    expect(posts, hasLength(1));
    final body = jsonDecode(posts.single.body) as Map<String, dynamic>;
    expect(body['customer_email'], 'ana@example.com');
    expect(body['customer_nif'], '123456789');
  });

  testWidgets('logout requires a valid admin PIN', (tester) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));

    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Sair do quiosque'), findsOneWidget);

    // Empty PIN is rejected locally, no request is sent.
    await tester.tap(find.text('Confirmar'));
    await tester.pump();
    expect(find.text('Introduza o PIN.'), findsOneWidget);
    expect(
      h.requests.where((r) => r.url.path.endsWith('verify-admin-pin')),
      isEmpty,
    );

    // Wrong PIN keeps the kiosk signed in.
    await tester.enterText(find.byType(TextField).last, '9999');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('PIN de administrador inválido.'), findsOneWidget);
    expect(
      h.requests.where((r) => r.url.path.endsWith('/auth/logout')),
      isEmpty,
    );

    // Correct PIN verifies on the server and then logs out.
    await tester.enterText(find.byType(TextField).last, _adminPin);
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final verify = h.requests
        .where((r) => r.url.path.endsWith('verify-admin-pin'))
        .toList();
    expect(verify, hasLength(2));
    expect(
      (jsonDecode(verify.last.body) as Map<String, dynamic>)['pin'],
      _adminPin,
    );
    expect(
      h.requests.where(
        (r) => r.method == 'POST' && r.url.path.endsWith('/auth/logout'),
      ),
      hasLength(1),
    );
  });

  testWidgets('admin PIN dialog returns to the start screen after one minute', (
    tester,
  ) async {
    final h = _harness();
    await _pumpAt(tester, h, const Size(411, 860));
    await _addFirstProduct(tester, 1);
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Sair do quiosque'), findsOneWidget);

    // Typing the PIN keeps the dialog open without logging out.
    await tester.pump(const Duration(seconds: 40));
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.pump();
    await tester.pump(const Duration(seconds: 40));
    expect(find.text('Sair do quiosque'), findsOneWidget);

    await tester.pump(const Duration(seconds: 25));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sair do quiosque'), findsNothing);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Começar pedido'), findsOneWidget);
    expect(
      h.requests.where((r) => r.url.path.endsWith('/auth/logout')),
      isEmpty,
      reason: 'timing out the PIN dialog never signs the kiosk out',
    );
    expect(
      h.requests.where((r) => r.url.path.endsWith('verify-admin-pin')),
      isEmpty,
    );

    await tester.tap(find.text('Começar pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Carrinho vazio'), findsOneWidget);
  });

  testWidgets('phone: auto-prints the customer ticket after submission', (
    tester,
  ) async {
    final h = _harness();
    await saveKioskPrinterConfig(
      h.session.database,
      const KioskPrinterConfig(
        kind: KioskPrinterKind.lan,
        host: '192.168.1.50',
        port: 9100,
        paperWidthMm: 80,
      ),
    );
    final printer = _FakePrinterService();
    await _pumpAt(tester, h, const Size(411, 860), printerService: printer);
    await _addFirstProduct(tester, 2);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Ana');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '912345678');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), 'ana@example.com');
    await tester.ensureVisible(fields.at(3));
    await tester.enterText(fields.at(3), '123456789');
    await tester.pump();

    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pedido recebido!'), findsOneWidget);
    expect(find.text('Talão impresso'), findsOneWidget);

    expect(printer.sent, hasLength(1));
    expect(printer.configs.single.host, '192.168.1.50');
    expect(printer.configs.single.port, 9100);
    expect(printer.configs.single.paperWidthMm, 80);
    final bytes = printer.sent.single;
    final ticket = latin1.decode(bytes, allowInvalid: true);
    expect(ticket, contains('A12'));
    expect(ticket, contains('2x Frango'));
    expect(ticket, contains('ana@example.com'));
    expect(ticket, contains('123456789'));
    expect(bytes.contains(0xD5), isTrue, reason: 'euro sign in CP858');
  });

  testWidgets('phone: failed auto-print shows a retry action', (tester) async {
    final h = _harness();
    await saveKioskPrinterConfig(
      h.session.database,
      const KioskPrinterConfig(
        kind: KioskPrinterKind.lan,
        host: '192.168.1.50',
        port: 9100,
      ),
    );
    final printer = _FakePrinterService()
      ..error = const KioskPrinterException('LAN', 'Connection refused');
    await _pumpAt(tester, h, const Size(411, 860), printerService: printer);
    await _addFirstProduct(tester, 1);
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Ana');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '912345678');
    await tester.pump();
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pedido recebido!'), findsOneWidget);
    expect(find.textContaining('Não foi possível imprimir o talão'), findsOneWidget);
    expect(printer.sent, isEmpty);

    printer.error = null;
    final retry = find.text('Tentar novamente');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Talão impresso'), findsOneWidget);
    expect(printer.sent, hasLength(1));
  });

  testWidgets('printer settings require admin PIN and persist LAN config', (
    tester,
  ) async {
    final h = _harness();
    final printer = _FakePrinterService();
    await _pumpAt(tester, h, const Size(411, 860), printerService: printer);

    await tester.tap(find.byTooltip('Impressora'));
    await tester.pumpAndSettle();
    expect(find.text('Definições de impressão'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, _adminPin);
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Impressora do quiosque'), findsOneWidget);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '10.0.0.5');
    await tester.enterText(fields.at(1), '9101');
    await tester.pump();

    await tester.tap(find.text('Testar'));
    await tester.pumpAndSettle();
    expect(find.text('Talão de teste enviado.'), findsOneWidget);
    expect(printer.sent, hasLength(1));
    expect(
      latin1.decode(printer.sent.single, allowInvalid: true),
      contains('TESTE DE IMPRESS'),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Impressora do quiosque'), findsNothing);
    expect(find.text('Impressora guardada.'), findsOneWidget);

    final saved = await loadKioskPrinterConfig(h.session.database);
    expect(saved, isNotNull);
    expect(saved!.kind, KioskPrinterKind.lan);
    expect(saved.host, '10.0.0.5');
    expect(saved.port, 9101);
    expect(saved.autoPrint, isTrue);
    expect(saved.isConfigured, isTrue);
  });

  testWidgets('printer settings list and save a Bluetooth printer', (
    tester,
  ) async {
    final h = _harness();
    final printer = _FakePrinterService()
      ..bluetoothDevices = const [
        KioskPrinterDevice(
          name: 'EPSON TM-m30',
          id: '00:11:22:33:44:55',
          detail: '00:11:22:33:44:55',
        ),
      ];
    await _pumpAt(tester, h, const Size(411, 860), printerService: printer);
    await tester.tap(find.byTooltip('Impressora'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, _adminPin);
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bluetooth'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('EPSON TM-m30'), findsOneWidget);

    await tester.tap(find.text('EPSON TM-m30'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    final saved = await loadKioskPrinterConfig(h.session.database);
    expect(saved, isNotNull);
    expect(saved!.kind, KioskPrinterKind.bluetooth);
    expect(saved.deviceAddress, '00:11:22:33:44:55');
    expect(saved.isConfigured, isTrue);
  });

  testWidgets('printer settings list and save a USB printer', (
    tester,
  ) async {
    final h = _harness();
    final printer = _FakePrinterService()
      ..usbDevices = const [
        KioskPrinterDevice(
          name: 'Epson TM-T20',
          id: 'usb://04b8/0e15',
          detail: 'VID 1208 · PID 3605',
        ),
      ];
    await _pumpAt(tester, h, const Size(411, 860), printerService: printer);
    await tester.tap(find.byTooltip('Impressora'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, _adminPin);
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('USB'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Epson TM-T20'), findsOneWidget);

    await tester.tap(find.text('Epson TM-T20'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    final saved = await loadKioskPrinterConfig(h.session.database);
    expect(saved, isNotNull);
    expect(saved!.kind, KioskPrinterKind.usb);
    expect(saved.deviceName, 'usb://04b8/0e15');
    expect(saved.isConfigured, isTrue);
  });
}
