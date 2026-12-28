import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../printing/device_printer.dart';
import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';
import 'printer_connection_editor.dart';

Future<DevicePrinterConfig?> showDevicePrinterSettingsDialog(
  BuildContext context, {
  required DevicePrinterConfig? initial,
  required DevicePrinterService service,
  required String restaurantName,
  String title = 'Impressora',
  String scopeLabel = 'Sala',
  bool showAutoPrint = false,
  String language = 'pt',
  Future<void> Function()? onRemove,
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
      language: language,
      onRemove: onRemove,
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
    this.language = 'pt',
    this.onRemove,
  });

  final DevicePrinterConfig? initial;
  final DevicePrinterService service;
  final String restaurantName;
  final String title;
  final String scopeLabel;
  final bool showAutoPrint;
  final String language;
  final Future<void> Function()? onRemove;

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
  String? _status;
  bool _statusOk = false;
  bool _testing = false;

  bool get _en => widget.language == 'en';
  String _t(String pt, String en) => _en ? en : pt;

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
    if (_kind.isNetwork) {
      if (_hostCtrl.text.trim().isEmpty) {
        return _t(
          'Indique o endereço IP ou anfitrião da impressora.',
          'Enter the printer IP address or hostname.',
        );
      }
      final port = int.tryParse(_portCtrl.text.trim());
      if (port == null || port < 1 || port > 65535) {
        return _t(
          'A porta deve estar entre 1 e 65535.',
          'Port must be between 1 and 65535.',
        );
      }
    }
    if (_kind == DevicePrinterKind.bluetooth && _deviceAddress.trim().isEmpty) {
      return _t(
        'Escolha uma impressora Bluetooth ou introduza o endereço manualmente.',
        'Select a Bluetooth printer or enter the address manually.',
      );
    }
    if (_kind == DevicePrinterKind.usb && _deviceName.trim().isEmpty) {
      return _t(
        'Escolha uma impressora USB ou introduza a fila/dispositivo manualmente.',
        'Select a USB printer or enter the device/queue manually.',
      );
    }
    return null;
  }

  void _setStatus(String message, {required bool ok}) {
    setState(() {
      _status = message;
      _statusOk = ok;
    });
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
        language: widget.language,
        scopeLabel: widget.scopeLabel,
      );
      final sending = widget.service.send(config, bytes);
      if (devicePrinterWaitsForPermission(config)) {
        await sending;
      } else {
        await sending.timeout(devicePrinterTimeout);
      }
      if (!mounted) return;
      _setStatus(
        _t('Talão de teste enviado.', 'Test ticket sent.'),
        ok: true,
      );
    } catch (e) {
      if (!mounted) return;
      _setStatus(
        _t(
          'Falha no teste: ${devicePrinterErrorText(e, language: widget.language)}',
          'Test failed: ${devicePrinterErrorText(e, language: widget.language)}',
        ),
        ok: false,
      );
    } finally {
      if (mounted) setState(() => _testing = false);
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

  @override
  Widget build(BuildContext context) {
    final canRemove = widget.onRemove != null && widget.initial != null;
    return Dialog(
      backgroundColor: PosColors.white,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 740),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 6, 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: PosColors.blue.withValues(alpha: 0.1),
                      borderRadius: PosRadii.smBorder,
                    ),
                    child: const Icon(
                      Icons.print_rounded,
                      color: PosColors.blue,
                      size: 19,
                    ),
                  ),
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
                    tooltip: _t('Fechar', 'Close'),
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
                    PrinterConnectionEditor(
                      kind: _kind,
                      hostController: _hostCtrl,
                      portController: _portCtrl,
                      deviceAddress: _deviceAddress,
                      deviceName: _deviceName,
                      service: widget.service,
                      language: widget.language,
                      onKindChanged: (next) => setState(() {
                        _kind = next;
                        _status = null;
                      }),
                      onDeviceChanged: (addr, name) => setState(() {
                        _deviceAddress = addr;
                        _deviceName = name;
                      }),
                      onFieldEdited: () => setState(() => _status = null),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _t('Largura do papel', 'Paper width'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: PosColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final mm in const [58, 80]) ...[
                          Expanded(
                            child: ChoiceChip(
                              label: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  '$mm mm (${mm == 58 ? '32' : '48'} ${_t('col.', 'cols')})',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              selected: _paperWidth == mm,
                              onSelected: (_) =>
                                  setState(() => _paperWidth = mm),
                            ),
                          ),
                          if (mm == 58) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    if (widget.showAutoPrint) ...[
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _t(
                            'Imprimir talão automaticamente',
                            'Auto-print customer ticket',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: PosColors.darkNavy,
                          ),
                        ),
                        subtitle: Text(
                          _t(
                            'Imprime o talão depois de cada encomenda.',
                            'Prints the ticket right after each order.',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: PosColors.textSecondary,
                          ),
                        ),
                        value: _autoPrint,
                        onChanged: (v) => setState(() => _autoPrint = v),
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
                          borderRadius: PosRadii.mdBorder,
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
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (canRemove)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: PosColors.error,
                      ),
                      onPressed: _testing
                          ? null
                          : () async {
                              await widget.onRemove!();
                              if (context.mounted) Navigator.of(context).pop();
                            },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(_t('Remover', 'Remove')),
                    ),
                  TextButton.icon(
                    onPressed: _testing ? null : _testPrint,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.receipt_long_rounded, size: 18),
                    label: Text(_t('Testar', 'Test')),
                  ),
                  FilledButton.icon(
                    onPressed: _testing ? null : _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(_t('Guardar', 'Save')),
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
