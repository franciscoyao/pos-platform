import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException, PlatformException;
import 'package:pos_core/pos_core.dart';

const kioskPrinterPrefKey = 'kiosk_printer';
const kioskPrinterChannel = MethodChannel('pos_staff/printer');

enum KioskPrinterKind { lan, bluetooth, usb }

class KioskPrinterConfig {
  const KioskPrinterConfig({
    required this.kind,
    this.host = '',
    this.port = 9100,
    this.deviceAddress = '',
    this.deviceName = '',
    this.paperWidthMm = 80,
    this.autoPrint = true,
  });

  final KioskPrinterKind kind;
  final String host;
  final int port;
  final String deviceAddress;
  final String deviceName;
  final int paperWidthMm;
  final bool autoPrint;

  bool get isConfigured {
    switch (kind) {
      case KioskPrinterKind.lan:
        return host.trim().isNotEmpty && port > 0 && port <= 65535;
      case KioskPrinterKind.bluetooth:
        return deviceAddress.trim().isNotEmpty;
      case KioskPrinterKind.usb:
        return deviceName.trim().isNotEmpty;
    }
  }

  String get label {
    switch (kind) {
      case KioskPrinterKind.lan:
        return 'LAN ${host.trim()}:$port';
      case KioskPrinterKind.bluetooth:
        return 'Bluetooth $deviceAddress';
      case KioskPrinterKind.usb:
        return 'USB $deviceName';
    }
  }

  KioskPrinterConfig copyWith({
    KioskPrinterKind? kind,
    String? host,
    int? port,
    String? deviceAddress,
    String? deviceName,
    int? paperWidthMm,
    bool? autoPrint,
  }) {
    return KioskPrinterConfig(
      kind: kind ?? this.kind,
      host: host ?? this.host,
      port: port ?? this.port,
      deviceAddress: deviceAddress ?? this.deviceAddress,
      deviceName: deviceName ?? this.deviceName,
      paperWidthMm: paperWidthMm ?? this.paperWidthMm,
      autoPrint: autoPrint ?? this.autoPrint,
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'host': host,
    'port': port,
    'device_address': deviceAddress,
    'device_name': deviceName,
    'paper_width_mm': paperWidthMm,
    'auto_print': autoPrint,
  };

  factory KioskPrinterConfig.fromJson(Map<String, dynamic> json) {
    final kindName = jsonString(json, 'kind');
    var kind = KioskPrinterKind.lan;
    for (final candidate in KioskPrinterKind.values) {
      if (candidate.name == kindName) kind = candidate;
    }
    final port = jsonInt(json, 'port', 9100);
    return KioskPrinterConfig(
      kind: kind,
      host: jsonString(json, 'host'),
      port: (port < 1 || port > 65535) ? 9100 : port,
      deviceAddress: jsonString(json, 'device_address'),
      deviceName: jsonString(json, 'device_name'),
      paperWidthMm: jsonInt(json, 'paper_width_mm', 80) == 58 ? 58 : 80,
      autoPrint: jsonBool(json, 'auto_print', true),
    );
  }
}

Future<KioskPrinterConfig?> loadKioskPrinterConfig(AppDatabase database) async {
  try {
    final raw = await database.getPrefPayload(kioskPrinterPrefKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      return KioskPrinterConfig.fromJson(Map<String, dynamic>.from(decoded));
    }
  } catch (_) {
    // Corrupt or missing config: behave as not configured.
  }
  return null;
}

Future<void> saveKioskPrinterConfig(
  AppDatabase database,
  KioskPrinterConfig config,
) {
  return database.setPrefPayload(kioskPrinterPrefKey, jsonEncode(config.toJson()));
}

class KioskPrinterDevice {
  const KioskPrinterDevice({
    required this.name,
    required this.id,
    this.detail = '',
  });

  final String name;
  final String id;
  final String detail;
}

class KioskPrinterException implements Exception {
  const KioskPrinterException(this.code, [this.message = '']);
  final String code;
  final String message;

  @override
  String toString() => message.isEmpty ? code : '$code: $message';
}

typedef TcpPrintSender =
    Future<void> Function(String host, int port, Uint8List bytes, int timeoutMs);

Future<void> sendLanPrinterBytes(
  String host,
  int port,
  Uint8List bytes,
  int timeoutMs,
) async {
  final socket = await Socket.connect(
    host,
    port,
    timeout: Duration(milliseconds: timeoutMs),
  );
  try {
    socket.add(bytes);
    await socket.flush();
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await socket.close();
  } finally {
    socket.destroy();
  }
}

class KioskPrinterService {
  KioskPrinterService({
    MethodChannel? channel,
    TcpPrintSender? tcpSender,
  }) : _channel = channel ?? kioskPrinterChannel,
       _tcpSender = tcpSender ?? sendLanPrinterBytes;

  final MethodChannel _channel;
  final TcpPrintSender _tcpSender;

  static const lanTimeoutMs = 8000;

  Future<void> send(KioskPrinterConfig config, Uint8List bytes) async {
    switch (config.kind) {
      case KioskPrinterKind.lan:
        try {
          await _tcpSender(
            config.host.trim(),
            config.port,
            bytes,
            lanTimeoutMs,
          );
        } on SocketException catch (e) {
          throw KioskPrinterException('LAN', e.message);
        } on TimeoutException catch (e) {
          throw KioskPrinterException('TIMEOUT', e.message ?? '');
        }
      case KioskPrinterKind.bluetooth:
        await _invoke('printBluetooth', {
          'address': config.deviceAddress,
          'data': bytes,
        });
      case KioskPrinterKind.usb:
        await _invoke('printUsb', {
          'device_name': config.deviceName,
          'data': bytes,
        });
    }
  }

  Future<List<KioskPrinterDevice>> listBluetoothDevices() async {
    final raw = await _invokeList('listBluetoothDevices');
    return [
      for (final d in raw)
        KioskPrinterDevice(
          name: jsonString(d, 'name').isEmpty
              ? jsonString(d, 'address')
              : jsonString(d, 'name'),
          id: jsonString(d, 'address'),
          detail: jsonString(d, 'address'),
        ),
    ];
  }

  Future<List<KioskPrinterDevice>> listUsbDevices() async {
    final raw = await _invokeList('listUsbDevices');
    return [
      for (final d in raw)
        KioskPrinterDevice(
          name: jsonString(d, 'name').isEmpty
              ? jsonString(d, 'device_name')
              : jsonString(d, 'name'),
          id: jsonString(d, 'device_name'),
          detail:
              'VID ${jsonString(d, 'vendor_id')} · PID ${jsonString(d, 'product_id')}',
        ),
    ];
  }

  Future<void> _invoke(String method, Map<String, dynamic> args) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      throw const KioskPrinterException('UNSUPPORTED');
    } on PlatformException catch (e) {
      throw KioskPrinterException(e.code, e.message ?? '');
    }
  }

  Future<List<Map<String, dynamic>>> _invokeList(String method) async {
    try {
      final raw = await _channel.invokeMethod<dynamic>(method);
      if (raw is List) {
        return [
          for (final item in raw)
            if (item is Map) Map<String, dynamic>.from(item),
        ];
      }
      return const [];
    } on MissingPluginException {
      throw const KioskPrinterException('UNSUPPORTED');
    } on PlatformException catch (e) {
      throw KioskPrinterException(e.code, e.message ?? '');
    }
  }
}

// --- ESC/POS customer ticket ------------------------------------------------

const _escInit = [0x1B, 0x40];
const _escCodePage = [0x1B, 0x74, 19];
const _escAlignL = [0x1B, 0x61, 0];
const _escAlignC = [0x1B, 0x61, 1];
const _escBoldOn = [0x1B, 0x45, 1];
const _escBoldOff = [0x1B, 0x45, 0];
const _escSize1x = [0x1D, 0x21, 0x00];
const _escSize2x = [0x1D, 0x21, 0x11];
const _escFeed3 = [0x1B, 0x64, 3];
const _escCut = [0x1D, 0x56, 0x42, 0x00];

const _cp858 = <int, int>{
  0x20AC: 0xD5, // €
  0x00C7: 0x80, // Ç
  0x00E7: 0x87, // ç
  0x00E1: 0xA0, // á
  0x00C1: 0xB5, // Á
  0x00E0: 0x85, // à
  0x00C0: 0xB7, // À
  0x00E2: 0x83, // â
  0x00C2: 0xB6, // Â
  0x00E3: 0xC6, // ã
  0x00C3: 0xC7, // Ã
  0x00E9: 0x82, // é
  0x00C9: 0x90, // É
  0x00EA: 0x88, // ê
  0x00CA: 0xD2, // Ê
  0x00ED: 0xA1, // í
  0x00CD: 0xD6, // Í
  0x00F3: 0xA2, // ó
  0x00D3: 0xE0, // Ó
  0x00F4: 0x93, // ô
  0x00D4: 0xE2, // Ô
  0x00F5: 0xE4, // õ
  0x00D5: 0xE5, // Õ
  0x00FA: 0xA3, // ú
  0x00DA: 0xE9, // Ú
  0x00FB: 0x96, // û
  0x00DB: 0xEA, // Û
  0x00F1: 0xA4, // ñ
  0x00D1: 0xA5, // Ñ
  0x00A3: 0x9C, // £
  0x00AA: 0xA6, // ª
  0x00BA: 0xA7, // º
  0x00FC: 0x81, // ü
  0x00DC: 0x9A, // Ü
  0x00F6: 0x94, // ö
  0x00D6: 0x99, // Ö
  0x00E4: 0x84, // ä
  0x00C4: 0x8E, // Ä
};

List<int> encodeCp858(String text) {
  final out = <int>[];
  for (final rune in text.runes) {
    if (rune == 0x0A || rune == 0x0D) continue;
    if (rune >= 0x20 && rune < 0x7F) {
      out.add(rune);
    } else if (rune == 0x09) {
      out.add(0x20);
    } else {
      out.add(_cp858[rune] ?? 0x3F);
    }
  }
  return out;
}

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

class _EscPosBuilder {
  _EscPosBuilder(int paperWidthMm)
    : width = paperWidthMm == 58 ? 32 : 48;

  final int width;
  final BytesBuilder _buf = BytesBuilder();

  void raw(List<int> bytes) => _buf.add(bytes);

  void line([String text = '']) {
    _buf.add(encodeCp858(text));
    _buf.addByte(0x0A);
  }

  void center() => raw(_escAlignC);
  void left() => raw(_escAlignL);
  void bold(bool on) => raw(on ? _escBoldOn : _escBoldOff);
  void size2x() => raw(_escSize2x);
  void size1x() => raw(_escSize1x);

  void divider([String ch = '-']) => line(ch * width);

  void leftRight(String leftText, String rightText) {
    final spaces = width - leftText.length - rightText.length;
    if (spaces < 1) {
      line(leftText);
      final pad = width - rightText.length;
      line('${pad > 0 ? ' ' * pad : ''}$rightText');
    } else {
      line('$leftText${' ' * spaces}$rightText');
    }
  }

  void wrap(String text) {
    for (final para in text.split('\n')) {
      var current = '';
      for (final word in para.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        if (current.isEmpty) {
          current = word;
        } else if (current.length + 1 + word.length <= width) {
          current = '$current $word';
        } else {
          line(current);
          current = word;
        }
      }
      if (current.isNotEmpty) line(current);
    }
  }

  Uint8List toBytes() => _buf.toBytes();
}

String _two(int v) => v.toString().padLeft(2, '0');

String _formatClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String _formatDateTime(DateTime t) =>
    '${_two(t.day)}/${_two(t.month)}/${t.year} ${_formatClock(t)}';

void _startEscPos(_EscPosBuilder b) {
  b.raw(_escInit);
  b.raw(_escCodePage);
  b.raw(_escAlignL);
  b.bold(false);
  b.size1x();
}

Uint8List buildKioskCustomerTicket(
  KioskTicketData data, {
  int paperWidthMm = 80,
}) {
  final b = _EscPosBuilder(paperWidthMm);
  final en = data.language == 'en';
  _startEscPos(b);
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
  b.leftRight(
    en ? 'Pickup' : 'Recolha',
    _formatClock(data.pickupAt.toLocal()),
  );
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
  b.raw(_escFeed3);
  b.raw(_escCut);
  return b.toBytes();
}

Uint8List buildKioskTestPage({
  required String restaurantName,
  int paperWidthMm = 80,
  String language = 'pt',
}) {
  final b = _EscPosBuilder(paperWidthMm);
  final en = language == 'en';
  _startEscPos(b);
  b.center();
  b.bold(true);
  b.size2x();
  b.line(en ? 'PRINT TEST' : 'TESTE DE IMPRESSÃO');
  b.size1x();
  b.bold(false);
  if (restaurantName.trim().isNotEmpty) {
    b.line(restaurantName.trim().toUpperCase());
  }
  b.left();
  b.divider();
  b.center();
  b.line('Kiosk · ${paperWidthMm}mm · ${b.width} ${en ? 'columns' : 'colunas'}');
  b.line(en ? 'Accents: ç ã õ á é í ó ú â ê ô €' : 'Acentos: ç ã õ á é í ó ú â ê ô €');
  b.left();
  b.divider('=');
  b.line('1234567890' * 5);
  b.raw(_escFeed3);
  b.raw(_escCut);
  return b.toBytes();
}
