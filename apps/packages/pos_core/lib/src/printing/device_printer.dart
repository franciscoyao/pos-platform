import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException, PlatformException;

import '../local/app_database.dart';
import '../util/json_utils.dart';

const devicePrinterChannel = MethodChannel('pos_staff/printer');

String waiterPrinterPrefKey(String restaurantId) =>
    'waiter_printer_$restaurantId';

enum DevicePrinterKind { lan, bluetooth, usb }

class DevicePrinterConfig {
  const DevicePrinterConfig({
    required this.kind,
    this.host = '',
    this.port = 9100,
    this.deviceAddress = '',
    this.deviceName = '',
    this.paperWidthMm = 80,
    this.autoPrint = true,
  });

  final DevicePrinterKind kind;
  final String host;
  final int port;
  final String deviceAddress;
  final String deviceName;
  final int paperWidthMm;
  final bool autoPrint;

  bool get isConfigured {
    switch (kind) {
      case DevicePrinterKind.lan:
        return host.trim().isNotEmpty && port > 0 && port <= 65535;
      case DevicePrinterKind.bluetooth:
        return deviceAddress.trim().isNotEmpty;
      case DevicePrinterKind.usb:
        return deviceName.trim().isNotEmpty;
    }
  }

  String get label {
    switch (kind) {
      case DevicePrinterKind.lan:
        return 'LAN ${host.trim()}:$port';
      case DevicePrinterKind.bluetooth:
        return 'Bluetooth $deviceAddress';
      case DevicePrinterKind.usb:
        return 'USB $deviceName';
    }
  }

  DevicePrinterConfig copyWith({
    DevicePrinterKind? kind,
    String? host,
    int? port,
    String? deviceAddress,
    String? deviceName,
    int? paperWidthMm,
    bool? autoPrint,
  }) {
    return DevicePrinterConfig(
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

  factory DevicePrinterConfig.fromJson(Map<String, dynamic> json) {
    final kindName = jsonString(json, 'kind');
    var kind = DevicePrinterKind.lan;
    for (final candidate in DevicePrinterKind.values) {
      if (candidate.name == kindName) kind = candidate;
    }
    final port = jsonInt(json, 'port', 9100);
    return DevicePrinterConfig(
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

Future<DevicePrinterConfig?> loadDevicePrinterConfig(
  AppDatabase database,
  String prefKey,
) async {
  try {
    final raw = await database.getPrefPayload(prefKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      return DevicePrinterConfig.fromJson(Map<String, dynamic>.from(decoded));
    }
  } catch (_) {
    // Corrupt or missing config: behave as not configured.
  }
  return null;
}

Future<void> saveDevicePrinterConfig(
  AppDatabase database,
  String prefKey,
  DevicePrinterConfig config,
) {
  return database.setPrefPayload(prefKey, jsonEncode(config.toJson()));
}

class DevicePrinterDevice {
  const DevicePrinterDevice({
    required this.name,
    required this.id,
    this.detail = '',
  });

  final String name;
  final String id;
  final String detail;
}

class DevicePrinterException implements Exception {
  const DevicePrinterException(this.code, [this.message = '']);
  final String code;
  final String message;

  @override
  String toString() => message.isEmpty ? code : '$code: $message';
}

typedef TcpPrintSender = Future<void> Function(
  String host,
  int port,
  Uint8List bytes,
  int timeoutMs,
);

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

const devicePrinterTimeout = Duration(seconds: 30);

bool devicePrinterWaitsForPermission(DevicePrinterConfig config) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return config.kind == DevicePrinterKind.usb ||
        config.kind == DevicePrinterKind.bluetooth;
  }
  return defaultTargetPlatform == TargetPlatform.iOS &&
      config.kind == DevicePrinterKind.bluetooth;
}

class DevicePrinterService {
  DevicePrinterService({MethodChannel? channel, TcpPrintSender? tcpSender})
    : _channel = channel ?? devicePrinterChannel,
      _tcpSender = tcpSender ?? sendLanPrinterBytes;

  final MethodChannel _channel;
  final TcpPrintSender _tcpSender;

  static const lanTimeoutMs = 8000;

  Future<void> send(DevicePrinterConfig config, Uint8List bytes) async {
    switch (config.kind) {
      case DevicePrinterKind.lan:
        try {
          await _tcpSender(
            config.host.trim(),
            config.port,
            bytes,
            lanTimeoutMs,
          );
        } on SocketException catch (e) {
          throw DevicePrinterException('LAN', e.message);
        } on TimeoutException catch (e) {
          throw DevicePrinterException('TIMEOUT', e.message ?? '');
        }
      case DevicePrinterKind.bluetooth:
        await _invoke('printBluetooth', {
          'address': config.deviceAddress,
          'data': bytes,
        });
      case DevicePrinterKind.usb:
        await _invoke('printUsb', {
          'device_name': config.deviceName,
          'data': bytes,
        });
    }
  }

  Future<List<DevicePrinterDevice>> listBluetoothDevices() async {
    final raw = await _invokeList('listBluetoothDevices');
    return [
      for (final d in raw)
        DevicePrinterDevice(
          name: jsonString(d, 'name').isEmpty
              ? jsonString(d, 'address')
              : jsonString(d, 'name'),
          id: jsonString(d, 'address'),
          detail: _bluetoothDetail(d),
        ),
    ];
  }

  String _bluetoothDetail(Map<String, dynamic> d) {
    final detail = jsonString(d, 'detail');
    return detail.isNotEmpty ? detail : jsonString(d, 'address');
  }

  Future<List<DevicePrinterDevice>> listUsbDevices() async {
    final raw = await _invokeList('listUsbDevices');
    return [
      for (final d in raw)
        DevicePrinterDevice(
          name: jsonString(d, 'name').isEmpty
              ? jsonString(d, 'device_name')
              : jsonString(d, 'name'),
          id: jsonString(d, 'device_name'),
          detail: _usbDetail(d),
        ),
    ];
  }

  String _usbDetail(Map<String, dynamic> d) {
    final detail = jsonString(d, 'detail');
    if (detail.isNotEmpty) return detail;
    final vid = jsonString(d, 'vendor_id');
    final pid = jsonString(d, 'product_id');
    if (vid.isEmpty && pid.isEmpty) return '';
    return 'VID $vid · PID $pid';
  }

  Future<void> _invoke(String method, Map<String, dynamic> args) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      throw const DevicePrinterException('UNSUPPORTED');
    } on PlatformException catch (e) {
      throw DevicePrinterException(e.code, e.message ?? '');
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
      throw const DevicePrinterException('UNSUPPORTED');
    } on PlatformException catch (e) {
      throw DevicePrinterException(e.code, e.message ?? '');
    }
  }
}

String devicePrinterErrorText(Object error, {String language = 'pt'}) {
  final en = language == 'en';
  if (error is DevicePrinterException) {
    switch (error.code) {
      case 'UNSUPPORTED':
        return en
            ? 'Bluetooth/USB connection is not supported on this platform.'
            : 'Ligação Bluetooth/USB não suportada nesta plataforma.';
      case 'UNSUPPORTED_USB':
        return en
            ? 'Direct USB printing is not supported on iOS. Use LAN or a Bluetooth BLE printer.'
            : 'USB direto não é suportado no iOS. Use LAN ou uma impressora Bluetooth BLE.';
      case 'UNSUPPORTED_BLUETOOTH':
        return en
            ? 'Bluetooth printing is not available on this device.'
            : 'Impressão Bluetooth não disponível neste dispositivo.';
      case 'DISABLED':
        return en
            ? 'Turn on Bluetooth on this device.'
            : 'Ligue o Bluetooth do dispositivo.';
      case 'PERMISSION':
        return en
            ? 'Bluetooth/USB permission denied.'
            : 'Permissão Bluetooth/USB negada.';
      case 'NOT_FOUND':
        return en ? 'Device not found.' : 'Dispositivo não encontrado.';
      case 'TIMEOUT':
        return en ? 'Timed out.' : 'Tempo esgotado.';
      default:
        return error.message.isEmpty
            ? (en ? 'Unknown error' : 'Erro desconhecido')
            : error.message;
    }
  }
  if (error is TimeoutException) {
    return en ? 'Timed out.' : 'Tempo esgotado.';
  }
  return en ? 'Unknown error' : 'Erro desconhecido';
}

// --- ESC/POS helpers --------------------------------------------------------

const escPosInit = [0x1B, 0x40];
const escPosCodePage = [0x1B, 0x74, 19];
const escPosAlignL = [0x1B, 0x61, 0];
const escPosAlignC = [0x1B, 0x61, 1];
const escPosBoldOn = [0x1B, 0x45, 1];
const escPosBoldOff = [0x1B, 0x45, 0];
const escPosSize1x = [0x1D, 0x21, 0x00];
const escPosSize2x = [0x1D, 0x21, 0x11];
const escPosFeed3 = [0x1B, 0x64, 3];
const escPosCut = [0x1D, 0x56, 0x42, 0x00];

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

class EscPosBuilder {
  EscPosBuilder(int paperWidthMm) : width = paperWidthMm == 58 ? 32 : 48;

  final int width;
  final BytesBuilder _buf = BytesBuilder();

  void raw(List<int> bytes) => _buf.add(bytes);

  void start() {
    raw(escPosInit);
    raw(escPosCodePage);
    raw(escPosAlignL);
    bold(false);
    size1x();
  }

  void feedAndCut() {
    raw(escPosFeed3);
    raw(escPosCut);
  }

  void line([String text = '']) {
    _buf.add(encodeCp858(text));
    _buf.addByte(0x0A);
  }

  void center() => raw(escPosAlignC);
  void left() => raw(escPosAlignL);
  void bold(bool on) => raw(on ? escPosBoldOn : escPosBoldOff);
  void size2x() => raw(escPosSize2x);
  void size1x() => raw(escPosSize1x);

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

Uint8List buildPrinterTestPage({
  required String restaurantName,
  int paperWidthMm = 80,
  String language = 'pt',
  String scopeLabel = '',
}) {
  final b = EscPosBuilder(paperWidthMm);
  final en = language == 'en';
  b.start();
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
  final scope = scopeLabel.trim().isEmpty ? '' : '${scopeLabel.trim()} · ';
  b.line('$scope${paperWidthMm}mm · ${b.width} ${en ? 'columns' : 'colunas'}');
  b.line(
    en
        ? 'Accents: ç ã õ á é í ó ú â ê ô €'
        : 'Acentos: ç ã õ á é í ó ú â ê ô €',
  );
  b.left();
  b.divider('=');
  b.line('1234567890' * 5);
  b.feedAndCut();
  return b.toBytes();
}
