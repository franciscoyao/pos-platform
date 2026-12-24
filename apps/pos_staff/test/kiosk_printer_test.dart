import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_staff/src/printing/kiosk_printer.dart';

String _ascii(Uint8List bytes) => latin1.decode(bytes, allowInvalid: true);

void main() {
  test('config JSON round-trips and reports configured state', () {
    const config = KioskPrinterConfig(
      kind: KioskPrinterKind.lan,
      host: '192.168.1.50',
      port: 9101,
      paperWidthMm: 58,
      autoPrint: false,
    );
    final decoded = KioskPrinterConfig.fromJson(
      jsonDecode(jsonEncode(config.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.kind, KioskPrinterKind.lan);
    expect(decoded.host, '192.168.1.50');
    expect(decoded.port, 9101);
    expect(decoded.paperWidthMm, 58);
    expect(decoded.autoPrint, isFalse);
    expect(decoded.isConfigured, isTrue);

    const bt = KioskPrinterConfig(
      kind: KioskPrinterKind.bluetooth,
      deviceAddress: '00:11:22:33:44:55',
    );
    expect(bt.isConfigured, isTrue);
    expect(
      KioskPrinterConfig.fromJson(jsonDecode(jsonEncode(bt.toJson()))).kind,
      KioskPrinterKind.bluetooth,
    );

    const usb = KioskPrinterConfig(kind: KioskPrinterKind.usb);
    expect(usb.isConfigured, isFalse);
  });

  test('customer ticket is ESC/POS with CP858 accents and order data', () {
    final ticket = buildKioskCustomerTicket(
      KioskTicketData(
        restaurantName: 'Brasa de Miraflores',
        reference: 'A12',
        pickupAt: DateTime(2026, 12, 24, 13),
        totalCents: 1800,
        customerName: 'Ana',
        customerPhone: '912345678',
        customerEmail: 'ana@example.com',
        customerNif: '123456789',
        items: const [
          KioskTicketItem(
            name: 'Frango grelhado',
            quantity: 2,
            unitPriceCents: 900,
          ),
        ],
        createdAt: DateTime(2026, 12, 24, 12, 30),
      ),
      paperWidthMm: 80,
    );

    expect(ticket.sublist(0, 2), [0x1B, 0x40]);
    expect(ticket.sublist(2, 5), [0x1B, 0x74, 19]);
    expect(
      ticket.sublist(ticket.length - 4),
      [0x1D, 0x56, 0x42, 0x00],
      reason: 'ends with cut command',
    );
    expect(ticket.contains(0xD5), isTrue, reason: 'euro sign in CP858');

    final text = _ascii(ticket);
    expect(text, contains('BRASA DE MIRAFLORES'));
    expect(text, contains('Encomenda para levar'));
    expect(text, contains('A12'));
    expect(text, contains('13:00'));
    expect(text, contains('Ana'));
    expect(text, contains('912345678'));
    expect(text, contains('ana@example.com'));
    expect(text, contains('123456789'));
    expect(text, contains('2x Frango grelhado'));
    expect(text, contains('TOTAL'));
    expect(text, contains('18.00'));
    expect(text, contains('Tal')); // "Talão" starts with ASCII 'Tal'
  });

  test('58mm paper uses 32 columns and encodes Portuguese accents', () {
    final ticket = buildKioskCustomerTicket(
      KioskTicketData(
        restaurantName: 'Café Central',
        reference: 'B7',
        pickupAt: DateTime(2026, 12, 24, 14, 5),
        totalCents: 450,
        customerName: 'João',
        customerPhone: '912345678',
        createdAt: DateTime(2026, 12, 24, 13, 50),
      ),
      paperWidthMm: 58,
    );
    expect(ticket.contains(0x90), isTrue, reason: 'É in CP858');
    expect(ticket.contains(0xC6), isTrue, reason: 'ã in CP858');
    final text = _ascii(ticket);
    expect(text, contains('-' * 32));
    expect(text, isNot(contains('-' * 33)));

    final page = buildKioskTestPage(
      restaurantName: 'Café Central',
      paperWidthMm: 80,
    );
    final pageText = _ascii(page);
    expect(pageText, contains('48'));
    expect(pageText, contains('-' * 48));
    expect(page, contains(0xD5));
  });

  test('LAN transport streams bytes to a TCP printer', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final received = <int>[];
    final done = Completer<void>();
    server.listen((socket) {
      socket.listen(
        received.addAll,
        onDone: () {
          socket.destroy();
          if (!done.isCompleted) done.complete();
        },
      );
    });

    final payload = Uint8List.fromList([0x1B, 0x40, 0x41, 0x42, 0x0A]);
    try {
      await sendLanPrinterBytes('127.0.0.1', server.port, payload, 3000);
      await done.future.timeout(const Duration(seconds: 3));
    } finally {
      await server.close();
    }
    expect(received, payload);
  });

  test('service forwards LAN config to the TCP transport', () async {
    String? host;
    int? port;
    final service = KioskPrinterService(
      tcpSender: (h, p, bytes, timeoutMs) async {
        host = h;
        port = p;
      },
    );
    await service.send(
      const KioskPrinterConfig(
        kind: KioskPrinterKind.lan,
        host: '192.168.1.77',
        port: 9100,
      ),
      Uint8List.fromList([1, 2, 3]),
    );
    expect(host, '192.168.1.77');
    expect(port, 9100);
  });
}
