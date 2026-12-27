import 'dart:typed_data';

import 'package:pos_core/pos_core.dart';

export 'package:pos_core/pos_core.dart' show sendLanPrinterBytes, encodeCp858;

const kioskPrinterPrefKey = 'kiosk_printer';
const kioskPrinterChannel = devicePrinterChannel;

typedef KioskPrinterKind = DevicePrinterKind;
typedef KioskPrinterConfig = DevicePrinterConfig;
typedef KioskPrinterDevice = DevicePrinterDevice;
typedef KioskPrinterException = DevicePrinterException;
typedef KioskPrinterService = DevicePrinterService;

Future<KioskPrinterConfig?> loadKioskPrinterConfig(AppDatabase database) =>
    loadDevicePrinterConfig(database, kioskPrinterPrefKey);

Future<void> saveKioskPrinterConfig(
  AppDatabase database,
  KioskPrinterConfig config,
) => saveDevicePrinterConfig(database, kioskPrinterPrefKey, config);

class KioskTicketItem {
  const KioskTicketItem({
    required this.name,
    required this.quantity,
    required this.unitPriceCents,
  });

  final String name;
  final int quantity;
  final int unitPriceCents;

  int get lineTotalCents => quantity * unitPriceCents;
}

class KioskTicketData {
  const KioskTicketData({
    required this.restaurantName,
    required this.reference,
    required this.pickupAt,
    required this.totalCents,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail = '',
    this.customerNif = '',
    this.items = const [],
    required this.createdAt,
    this.language = 'pt',
  });

  final String restaurantName;
  final String reference;
  final DateTime pickupAt;
  final int totalCents;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String customerNif;
  final List<KioskTicketItem> items;
  final DateTime createdAt;
  final String language;
}

String _two(int v) => v.toString().padLeft(2, '0');

String _formatClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String _formatDateTime(DateTime t) =>
    '${_two(t.day)}/${_two(t.month)}/${t.year} ${_formatClock(t)}';

Uint8List buildKioskCustomerTicket(
  KioskTicketData data, {
  int paperWidthMm = 80,
}) {
  final b = EscPosBuilder(paperWidthMm);
  final en = data.language == 'en';
  b.start();
  b.center();
  b.bold(true);
  if (data.restaurantName.trim().isNotEmpty) {
    b.line(data.restaurantName.trim().toUpperCase());
  }
  b.bold(false);
  b.line(en ? 'Takeaway order' : 'Encomenda para levar');
  b.left();
  b.divider();
  b.leftRight(en ? 'Order' : 'Pedido', data.reference);
  b.leftRight(en ? 'Pickup' : 'Recolha', _formatClock(data.pickupAt.toLocal()));
  b.leftRight(en ? 'Customer' : 'Cliente', data.customerName);
  if (data.customerPhone.trim().isNotEmpty) {
    b.leftRight(en ? 'Phone' : 'Telemóvel', data.customerPhone.trim());
  }
  if (data.customerEmail.trim().isNotEmpty) {
    b.leftRight('Email', data.customerEmail.trim());
  }
  if (data.customerNif.trim().isNotEmpty) {
    b.leftRight('NIF', data.customerNif.trim());
  }
  b.divider();
  for (final item in data.items) {
    b.leftRight(
      '${item.quantity}x ${item.name}',
      formatCents(item.lineTotalCents),
    );
  }
  b.divider();
  b.bold(true);
  b.leftRight('TOTAL', formatCents(data.totalCents));
  b.bold(false);
  b.line();
  b.wrap(
    en
        ? 'Pay at the counter when collecting. Non-fiscal ticket.'
        : 'Pague no balcão ao levantar o pedido. Talão não fiscal.',
  );
  b.leftRight(
    en ? 'Issued' : 'Emitido',
    _formatDateTime(data.createdAt.toLocal()),
  );
  b.feedAndCut();
  return b.toBytes();
}

Uint8List buildKioskTestPage({
  required String restaurantName,
  int paperWidthMm = 80,
  String language = 'pt',
}) {
  return buildPrinterTestPage(
    restaurantName: restaurantName,
    paperWidthMm: paperWidthMm,
    language: language,
    scopeLabel: 'Kiosk',
  );
}
