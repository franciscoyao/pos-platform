import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

class _FakePrinterService extends DevicePrinterService {
  _FakePrinterService({
    this.btDevices = const [],
    this.usbDevices = const [],
    this.foundNetwork = const [],
  });

  final List<DevicePrinterDevice> btDevices;
  final List<DevicePrinterDevice> usbDevices;
  final List<DiscoveredNetworkPrinter> foundNetwork;
  final List<(DevicePrinterConfig, Uint8List)> sent = [];

  @override
  Future<void> send(DevicePrinterConfig config, Uint8List bytes) async {
    sent.add((config, bytes));
  }

  @override
  Future<List<DevicePrinterDevice>> listBluetoothDevices() async => btDevices;

  @override
  Future<List<DevicePrinterDevice>> listUsbDevices() async => usbDevices;

  @override
  Future<List<DiscoveredNetworkPrinter>> discoverNetworkPrinters({
    int port = 9100,
    String? customSubnet,
    int probeTimeoutMs = 300,
    int concurrency = 32,
    bool Function()? isCancelled,
  }) async => foundNetwork;
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('DevicePrinterConfig supports lan, wifi, bluetooth and usb', () {
    const wifi = DevicePrinterConfig(
      kind: DevicePrinterKind.wifi,
      host: '192.168.1.60',
      port: 9100,
      paperWidthMm: 58,
    );
    expect(wifi.isConfigured, isTrue);
    expect(wifi.kind.isNetwork, isTrue);
    expect(wifi.label, 'Wi-Fi 192.168.1.60:9100');
    final roundTrip = DevicePrinterConfig.fromJson(wifi.toJson());
    expect(roundTrip.kind, DevicePrinterKind.wifi);
    expect(roundTrip.host, '192.168.1.60');
    expect(roundTrip.paperWidthMm, 58);

    const bt = DevicePrinterConfig(
      kind: DevicePrinterKind.bluetooth,
      deviceAddress: 'AA:BB:CC:DD:EE:FF',
      deviceName: 'TM-P20',
    );
    expect(bt.isConfigured, isTrue);
    expect(bt.kind.isNetwork, isFalse);
    expect(bt.label, 'Bluetooth TM-P20');

    const usb = DevicePrinterConfig(
      kind: DevicePrinterKind.usb,
      deviceName: '/dev/usb/lp0',
    );
    expect(usb.isConfigured, isTrue);
    expect(usb.label, 'USB /dev/usb/lp0');

    expect(
      stationPrinterTargetLabel({
        'connection_type': 'wifi',
        'ip_address': '192.168.0.44',
        'port': 9100,
      }),
      'Wi-Fi 192.168.0.44:9100',
    );
    expect(
      stationPrinterTargetLabel({
        'connection_type': 'bluetooth',
        'device_address': 'AA:BB',
        'device_name': 'BarBT',
      }),
      'Bluetooth BarBT (AA:BB)',
    );
    expect(
      stationPrinterTargetLabel({
        'connection_type': 'usb',
        'device_name': 'Epson_USB',
      }),
      'USB Epson_USB',
    );
  });

  test('discoverNetworkPrinters probes custom subnet and sorts results', () async {
    final service = DevicePrinterService(
      tcpProbe: (host, port, timeoutMs) async {
        if (host == '192.168.5.40' || host == '192.168.5.12') {
          return 18;
        }
        return null;
      },
    );
    final found = await service.discoverNetworkPrinters(
      port: 9100,
      customSubnet: '192.168.5',
      probeTimeoutMs: 50,
      concurrency: 16,
    );
    expect(found.map((e) => e.host).toList(), ['192.168.5.12', '192.168.5.40']);
    expect(found.every((e) => e.port == 9100), isTrue);
  });

  test('PrintWorker routes bluetooth and usb jobs via DevicePrinterService', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final fakePrinter = _FakePrinterService();
    final jobs = [
      {
        'id': 'j_bt',
        'payload_base64': base64Encode([1, 2, 3]),
        'printer_connection_type': 'bluetooth',
        'printer_device_address': 'AA:BB:CC:DD:EE:FF',
        'printer_device_name': 'BT-Bar',
      },
      {
        'id': 'j_usb',
        'payload_base64': base64Encode([4, 5, 6]),
        'printer_connection_type': 'usb',
        'printer_device_name': '/dev/usb/lp0',
      },
    ];
    var claimIdx = 0;
    final api = PosApi(
      config: PosApiConfig(baseUrl: 'http://test.local'),
      httpClient: MockClient((req) async {
        if (req.url.path.endsWith('/print-jobs/claim')) {
          if (claimIdx < jobs.length) {
            return http.Response(jsonEncode({'job': jobs[claimIdx++]}), 200);
          }
          return http.Response(jsonEncode({'job': null}), 200);
        }
        if (req.url.path.endsWith('/complete')) {
          return http.Response('{}', 200);
        }
        return http.Response('{}', 404);
      }),
    );
    addTearDown(api.close);

    final worker = PrintWorker(
      api: api,
      database: db,
      restaurantId: 'r1',
      printerId: 'p1',
      devicePrinterService: fakePrinter,
    );
    final res = await worker.drain();
    expect(res.map((r) => r.outcome), [
      PrintCycleOutcome.printed,
      PrintCycleOutcome.printed,
      PrintCycleOutcome.idle,
    ]);
    expect(fakePrinter.sent.length, 2);
    expect(fakePrinter.sent[0].$1.kind, DevicePrinterKind.bluetooth);
    expect(fakePrinter.sent[0].$1.deviceAddress, 'AA:BB:CC:DD:EE:FF');
    expect(fakePrinter.sent[1].$1.kind, DevicePrinterKind.usb);
    expect(fakePrinter.sent[1].$1.deviceName, '/dev/usb/lp0');
  });

  testWidgets('DevicePrinterSettingsDialog scans Wi-Fi, tests, saves and removes', (
    tester,
  ) async {
    final service = _FakePrinterService(
      foundNetwork: const [
        DiscoveredNetworkPrinter(
          host: '192.168.1.77',
          port: 9100,
          interfaceName: 'en0',
          latencyMs: 12,
        ),
      ],
    );
    DevicePrinterConfig? result;
    var removed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: PosTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                result = await showDevicePrinterSettingsDialog(
                  ctx,
                  initial: const DevicePrinterConfig(
                    kind: DevicePrinterKind.lan,
                    host: '192.168.1.50',
                  ),
                  service: service,
                  restaurantName: 'Brasa',
                  onRemove: () async => removed = true,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('LAN'), findsOneWidget);
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('Bluetooth'), findsOneWidget);
    expect(find.text('USB'), findsOneWidget);

    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Procurar na rede'));
    await tester.pumpAndSettle();

    expect(find.text('192.168.1.77:9100'), findsOneWidget);
    await tester.tap(find.text('192.168.1.77:9100'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Testar'));
    await tester.pumpAndSettle();
    expect(service.sent.length, 1);
    expect(service.sent.single.$1.kind, DevicePrinterKind.wifi);
    expect(service.sent.single.$1.host, '192.168.1.77');
    expect(find.text('Talão de teste enviado.'), findsOneWidget);

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(result?.kind, DevicePrinterKind.wifi);
    expect(result?.host, '192.168.1.77');
    expect(removed, isFalse);

    // Re-open and remove.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();
    expect(removed, isTrue);
  });

  testWidgets('StationPrinterDialog saves a Bluetooth printer via API', (
    tester,
  ) async {
    Map<String, dynamic>? postedBody;
    final api = PosApi(
      config: PosApiConfig(baseUrl: 'http://test.local'),
      httpClient: MockClient((req) async {
        if (req.method == 'POST' && req.url.path.endsWith('/printers')) {
          postedBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'id': 'p_new', ...postedBody!}), 201);
        }
        return http.Response('{}', 404);
      }),
    );
    addTearDown(api.close);
    final service = _FakePrinterService(
      btDevices: const [
        DevicePrinterDevice(
          name: 'Epson TM-P20',
          id: 'AA:BB:CC:DD:EE:FF',
          detail: 'AA:BB:CC:DD:EE:FF',
        ),
      ],
      usbDevices: const [
        DevicePrinterDevice(
          name: 'Epson USB',
          id: '/dev/usb/lp0',
          detail: 'USB queue',
        ),
      ],
    );
    bool? saved;

    await tester.pumpWidget(
      MaterialApp(
        theme: PosTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                saved = await showStationPrinterDialog(
                  ctx,
                  api: api,
                  restaurantId: 'r1',
                  restaurantName: 'Brasa',
                  service: service,
                );
              },
              child: const Text('New Printer'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('New Printer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bluetooth'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Epson TM-P20'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(saved, isTrue);
    expect(postedBody?['connection_type'], 'bluetooth');
    expect(postedBody?['device_address'], 'AA:BB:CC:DD:EE:FF');
    expect(postedBody?['device_name'], 'Epson TM-P20');
  });
}
