import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart'
    show
        FilteringTextInputFormatter,
        LengthLimitingTextInputFormatter,
        TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../printing/device_printer.dart';
import '../theme/pos_colors.dart';

Future<DevicePrinterConfig?> showDevicePrinterSettingsDialog(
  BuildContext context, {
  required DevicePrinterConfig? initial,
  required DevicePrinterService service,
  required String restaurantName,
  String title = 'Impressora',
  String scopeLabel = 'Sala',
  bool showAutoPrint = false,
}) {
  return showDialog<DevicePrinterConfig>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DevicePrinterSettingsDialog(
      initial: initial,
      service: service,
      restaurantName: restaurantName,
      title: title,
      scopeLabel: scopeLabel,
      showAutoPrint: showAutoPrint,
    ),
  );
}

class DevicePrinterSettingsDialog extends StatefulWidget {
  const DevicePrinterSettingsDialog({
    super.key,
    required this.initial,
    required this.service,
    required this.restaurantName,
    this.title = 'Impressora',
    this.scopeLabel = 'Sala',
    this.showAutoPrint = false,
  });

  final DevicePrinterConfig? initial;
  final DevicePrinterService service;
  final String restaurantName;
  final String title;
  final String scopeLabel;
  final bool showAutoPrint;

  @override
  State<DevicePrinterSettingsDialog> createState() =>
      _DevicePrinterSettingsDialogState();
}

class _DevicePrinterSettingsDialogState
    extends State<DevicePrinterSettingsDialog> {
  late DevicePrinterKind _kind;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late int _paperWidth;
  late bool _autoPrint;
  String _deviceAddress = '';
  String _deviceName = '';
  List<DevicePrinterDevice> _bluetoothDevices = [];
  List<DevicePrinterDevice> _usbDevices = [];
  bool _loadingDevices = false;
  int _deviceLoadSeq = 0;
  String? _devicesMessage;
  String? _status;
  bool _statusOk = false;
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    final c =
        widget.initial ??
        const DevicePrinterConfig(kind: DevicePrinterKind.lan);
    _kind = c.kind;
    _hostCtrl = TextEditingController(text: c.host);
    _portCtrl = TextEditingController(text: '${c.port}');
    _paperWidth = c.paperWidthMm;
    _autoPrint = c.autoPrint;
    _deviceAddress = c.deviceAddress;
    _deviceName = c.deviceName;
    if (_kind != DevicePrinterKind.lan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDevices());
    }
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  DevicePrinterConfig _currentConfig() {
    final parsedPort = int.tryParse(_portCtrl.text.trim());
    return DevicePrinterConfig(
      kind: _kind,
      host: _hostCtrl.text.trim(),
      port: (parsedPort != null && parsedPort >= 1 && parsedPort <= 65535)
          ? parsedPort
          : 0,
      deviceAddress: _deviceAddress.trim(),
      deviceName: _deviceName.trim(),
      paperWidthMm: _paperWidth,
      autoPrint: _autoPrint,
    );
  }

  String? _validationMessage() {
    if (_kind == DevicePrinterKind.lan) {
      if (_hostCtrl.text.trim().isEmpty) {
        return 'Indique o endereço IP ou anfitrião da impressora.';
      }
      final port = int.tryParse(_portCtrl.text.trim());
      if (port == null || port < 1 || port > 65535) {
        return 'A porta deve estar entre 1 e 65535.';
      }
    }
    if (_kind == DevicePrinterKind.bluetooth && _deviceAddress.trim().isEmpty) {
      return 'Escolha uma impressora Bluetooth.';
    }
    if (_kind == DevicePrinterKind.usb && _deviceName.trim().isEmpty) {
      return 'Escolha uma impressora USB.';
    }
    return null;
  }

  void _setStatus(String message, {required bool ok}) {
    setState(() {
      _status = message;
      _statusOk = ok;
    });
  }

  Future<void> _loadDevices() async {
    final seq = ++_deviceLoadSeq;
    final kind = _kind;
    setState(() {
      _loadingDevices = kind != DevicePrinterKind.lan;
      _devicesMessage = null;
      if (kind == DevicePrinterKind.bluetooth) {
        _bluetoothDevices = [];
      } else if (kind == DevicePrinterKind.usb) {
        _usbDevices = [];
      }
    });
    if (kind == DevicePrinterKind.lan) return;
    try {
      if (kind == DevicePrinterKind.bluetooth) {
        final devices = await widget.service.listBluetoothDevices();
        if (!mounted || seq != _deviceLoadSeq) return;
        setState(() {
          _bluetoothDevices = devices;
          _loadingDevices = false;
          if (devices.isEmpty) {
            _devicesMessage = _emptyDevicesMessage(bluetooth: true);
          }
        });
      } else {
        final devices = await widget.service.listUsbDevices();
        if (!mounted || seq != _deviceLoadSeq) return;
        setState(() {
          _usbDevices = devices;
          _loadingDevices = false;
          if (devices.isEmpty) {
            _devicesMessage = _emptyDevicesMessage(bluetooth: false);
          }
        });
      }
    } on DevicePrinterException catch (e) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = devicePrinterErrorText(e);
      });
    } catch (_) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = 'Falha ao listar dispositivos.';
      });
    }
  }

  String _emptyDevicesMessage({required bool bluetooth}) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return bluetooth
            ? 'Nenhuma impressora Bluetooth BLE encontrada. No iOS, apenas BLE é suportado.'
            : 'O iOS não suporta impressão USB direta. Use LAN ou Bluetooth BLE.';
      case TargetPlatform.macOS:
        return bluetooth
            ? 'Nenhuma impressora Bluetooth no CUPS. Adicione-a em Ajustes do Sistema → Impressoras e Scanners.'
            : 'Nenhuma impressora USB no CUPS. Adicione-a em Ajustes do Sistema → Impressoras e Scanners.';
      case TargetPlatform.windows:
        return bluetooth
            ? 'Nenhuma porta COM Bluetooth encontrada. Emparelhe a impressora nas Definições do Windows.'
            : 'Nenhuma impressora instalada no Windows.';
      case TargetPlatform.linux:
        return bluetooth
            ? 'Nenhum dispositivo Bluetooth emparelhado no BlueZ.'
            : 'Nenhuma impressora USB (/dev/usb/lp*) ou fila CUPS USB encontrada.';
      default:
        return bluetooth
            ? 'Nenhum dispositivo Bluetooth emparelhado.'
            : 'Nenhuma impressora USB ligada.';
    }
  }

  String? _platformHint() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        if (_kind == DevicePrinterKind.bluetooth) {
          return 'No iOS apenas impressoras Bluetooth BLE são suportadas; Bluetooth Classic/SPP não aparece.';
        }
        if (_kind == DevicePrinterKind.usb) {
          return 'USB direto não é suportado no iOS. Use LAN ou Bluetooth BLE.';
        }
        return null;
      case TargetPlatform.macOS:
        return 'Impressoras USB/Bluetooth são enviadas pelo CUPS. Adicione a impressora em Ajustes do Sistema → Impressoras e Scanners.';
      case TargetPlatform.windows:
        return _kind == DevicePrinterKind.bluetooth
            ? 'Emparelhe a impressora no Windows e escolha a porta COM Bluetooth criada.'
            : 'Escolha uma impressora instalada no Windows (fila de impressão).';
      case TargetPlatform.linux:
        return _kind == DevicePrinterKind.bluetooth
            ? 'Emparelhe a impressora no BlueZ e escolha o dispositivo.'
            : 'Escolha uma impressora direta /dev/usb/lp* ou uma fila CUPS USB.';
      default:
        return null;
    }
  }

  Future<void> _testPrint() async {
    final validation = _validationMessage();
    if (validation != null) {
      _setStatus(validation, ok: false);
      return;
    }
    final config = _currentConfig();
    setState(() {
      _testing = true;
      _status = null;
    });
    try {
      final bytes = buildPrinterTestPage(
        restaurantName: widget.restaurantName,
        paperWidthMm: config.paperWidthMm,
        scopeLabel: widget.scopeLabel,
      );
      final sending = widget.service.send(config, bytes);
      // System permission prompts must not be cut off by the client timeout.
      if (devicePrinterWaitsForPermission(config)) {
        await sending;
      } else {
        await sending.timeout(devicePrinterTimeout);
      }
      if (!mounted) return;
      setState(() {
        _testing = false;
        _status = 'Talão de teste enviado.';
        _statusOk = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _status = 'Falha no teste: ${devicePrinterErrorText(e)}';
        _statusOk = false;
      });
    }
  }

  void _save() {
    final validation = _validationMessage();
    if (validation != null) {
      _setStatus(validation, ok: false);
      return;
    }
    Navigator.of(context).pop(_currentConfig());
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: PosColors.textSecondary,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      isDense: true,
      border: const OutlineInputBorder(),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (_) => setState(() => _status = null),
      decoration: _inputDecoration(label: label, hint: hint, icon: icon),
    );
  }

  List<Widget> _lanFields() {
    return [
      _field(
        controller: _hostCtrl,
        label: 'Endereço IP ou anfitrião',
        hint: '192.168.1.50',
        icon: Icons.lan_rounded,
        keyboardType: TextInputType.url,
      ),
      const SizedBox(height: 10),
      _field(
        controller: _portCtrl,
        label: 'Porta',
        hint: '9100',
        icon: Icons.settings_ethernet_rounded,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
      ),
    ];
  }

  List<Widget> _deviceFields() {
    final isBluetooth = _kind == DevicePrinterKind.bluetooth;
    final devices = isBluetooth ? _bluetoothDevices : _usbDevices;
    final selectedId = isBluetooth ? _deviceAddress : _deviceName;
    if (_loadingDevices) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Expanded(child: Text('A procurar dispositivos…')),
            ],
          ),
        ),
      ];
    }
    final hint = _platformHint();
    return [
      if (hint != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: PosColors.blue.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: PosColors.blue,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: PosColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              _devicesMessage ??
                  (isBluetooth
                      ? 'Escolha uma impressora emparelhada:'
                      : 'Escolha uma impressora USB:'),
              style: const TextStyle(
                fontSize: 12.5,
                color: PosColors.textSecondary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: _loadDevices,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Atualizar'),
          ),
        ],
      ),
      const SizedBox(height: 4),
      for (final d in devices)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: selectedId == d.id
                ? PosColors.blue.withValues(alpha: 0.08)
                : PosColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selectedId == d.id ? PosColors.blue : PosColors.border,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() {
                if (isBluetooth) {
                  _deviceAddress = d.id;
                } else {
                  _deviceName = d.id;
                }
                _status = null;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedId == d.id
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: selectedId == d.id
                          ? PosColors.blue
                          : PosColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: PosColors.darkNavy,
                            ),
                          ),
                          if (d.detail.isNotEmpty)
                            Text(
                              d.detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PosColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (selectedId.isNotEmpty && !devices.any((d) => d.id == selectedId))
        Text(
          'Selecionado: $selectedId',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PosColors.textSecondary,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    final segmentStyle = SegmentedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
    );
    return Dialog(
      backgroundColor: PosColors.white,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
              child: Row(
                children: [
                  const Icon(Icons.print_rounded, color: PosColors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PosColors.darkNavy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: PosColors.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionLabel('Ligação'),
                    const SizedBox(height: 8),
                    SegmentedButton<DevicePrinterKind>(
                      showSelectedIcon: false,
                      style: segmentStyle,
                      segments: const [
                        ButtonSegment(
                          value: DevicePrinterKind.lan,
                          label: Text('LAN'),
                        ),
                        ButtonSegment(
                          value: DevicePrinterKind.bluetooth,
                          label: Text('Bluetooth'),
                        ),
                        ButtonSegment(
                          value: DevicePrinterKind.usb,
                          label: Text('USB'),
                        ),
                      ],
                      selected: {kind},
                      onSelectionChanged: (selection) {
                        final next = selection.first;
                        if (next == kind) return;
                        setState(() {
                          _kind = next;
                          _devicesMessage = null;
                          _status = null;
                        });
                        _loadDevices();
                      },
                    ),
                    const SizedBox(height: 14),
                    if (kind == DevicePrinterKind.lan)
                      ..._lanFields()
                    else
                      ..._deviceFields(),
                    const SizedBox(height: 14),
                    _sectionLabel('Papel'),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      style: segmentStyle,
                      segments: const [
                        ButtonSegment(value: 58, label: Text('58 mm')),
                        ButtonSegment(value: 80, label: Text('80 mm')),
                      ],
                      selected: {_paperWidth},
                      onSelectionChanged: (selection) =>
                          setState(() => _paperWidth = selection.first),
                    ),
                    if (widget.showAutoPrint) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Imprimir talão automaticamente',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: PosColors.darkNavy,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Imprime o talão depois de cada encomenda.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: PosColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _autoPrint,
                            onChanged: (v) => setState(() => _autoPrint = v),
                          ),
                        ],
                      ),
                    ],
                    if (_status != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (_statusOk ? PosColors.success : PosColors.error)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _statusOk
                                  ? Icons.check_circle_rounded
                                  : Icons.error_outline_rounded,
                              size: 18,
                              color: _statusOk
                                  ? PosColors.success
                                  : PosColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _status!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: PosColors.darkNavy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: PosColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _testing ? null : _testPrint,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('Testar'),
                  ),
                  FilledButton.icon(
                    onPressed: _testing ? null : _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
