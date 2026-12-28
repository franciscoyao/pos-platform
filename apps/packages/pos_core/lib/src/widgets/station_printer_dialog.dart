import 'package:material_ui/material_ui.dart';

import '../api/pos_api.dart';
import '../printing/device_printer.dart';
import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';
import '../util/json_utils.dart';
import 'pos_error_message.dart';
import 'printer_connection_editor.dart';

/// Unified modern dialog for creating or editing a restaurant station printer
/// (Admin `PrintersPage` and Kitchen/Bar `KdsPrinterPage`) across LAN, Wi-Fi,
/// Bluetooth and USB, with live network scanning, device listing and direct
/// test print before saving.
Future<bool> showStationPrinterDialog(
  BuildContext context, {
  required PosApi api,
  required String restaurantId,
  required String restaurantName,
  Map<String, dynamic>? existing,
  String? fixedStation,
  DevicePrinterService? service,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _StationPrinterDialog(
      api: api,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      existing: existing,
      fixedStation: fixedStation,
      service: service ?? DevicePrinterService(),
    ),
  );
  return saved == true;
}

class _StationPrinterDialog extends StatefulWidget {
  const _StationPrinterDialog({
    required this.api,
    required this.restaurantId,
    required this.restaurantName,
    required this.existing,
    required this.fixedStation,
    required this.service,
  });

  final PosApi api;
  final String restaurantId;
  final String restaurantName;
  final Map<String, dynamic>? existing;
  final String? fixedStation;
  final DevicePrinterService service;

  @override
  State<_StationPrinterDialog> createState() => _StationPrinterDialogState();
}

class _StationPrinterDialogState extends State<_StationPrinterDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late DevicePrinterKind _kind;
  late String _deviceAddress;
  late String _deviceName;
  late String _station;
  late int _paperWidth;
  late bool _enabled;
  String? _error;
  String? _testStatus;
  bool _testOk = false;
  bool _testing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing ?? const <String, dynamic>{};
    _station = widget.fixedStation ?? jsonString(e, 'station', 'kitchen');
    final defaultName = switch (_station) {
      'bar' => 'Impressora Bar',
      'cashier' => 'Impressora Caixa',
      _ => 'Impressora Cozinha',
    };
    _nameCtrl = TextEditingController(
      text: widget.existing == null ? defaultName : jsonString(e, 'name'),
    );
    _kind = parseDevicePrinterKind(jsonString(e, 'connection_type', 'lan'));
    _hostCtrl = TextEditingController(text: jsonString(e, 'ip_address'));
    _portCtrl = TextEditingController(text: '${jsonInt(e, 'port', 9100)}');
    _deviceAddress = jsonString(e, 'device_address');
    _deviceName = jsonString(e, 'device_name');
    final paper = jsonInt(e, 'paper_width_mm', 80);
    _paperWidth = paper == 58 ? 58 : 80;
    _enabled = widget.existing == null ? true : jsonBool(e, 'enabled', true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_nameCtrl.text.trim().isEmpty) return 'Indique o nome da impressora.';
    if (_kind.isNetwork) {
      if (_hostCtrl.text.trim().isEmpty) {
        return 'Indique o endereço IP ou anfitrião da impressora.';
      }
      final port = int.tryParse(_portCtrl.text.trim());
      if (port == null || port < 1 || port > 65535) {
        return 'A porta deve estar entre 1 e 65535.';
      }
    }
    if (_kind == DevicePrinterKind.bluetooth && _deviceAddress.trim().isEmpty) {
      return 'Escolha uma impressora Bluetooth ou introduza o endereço manualmente.';
    }
    if (_kind == DevicePrinterKind.usb && _deviceName.trim().isEmpty) {
      return 'Escolha uma impressora USB ou introduza a fila/dispositivo manualmente.';
    }
    return null;
  }

  Future<void> _testConnection() async {
    final err = _validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _testing = true;
      _error = null;
      _testStatus = null;
    });
    final config = DevicePrinterConfig(
      kind: _kind,
      host: _hostCtrl.text.trim(),
      port: int.tryParse(_portCtrl.text.trim()) ?? 9100,
      deviceAddress: _deviceAddress.trim(),
      deviceName: _deviceName.trim(),
      paperWidthMm: _paperWidth,
    );
    try {
      final bytes = buildPrinterTestPage(
        restaurantName: widget.restaurantName,
        paperWidthMm: _paperWidth,
        scopeLabel: _stationLabel(_station),
      );
      final sending = widget.service.send(config, bytes);
      if (devicePrinterWaitsForPermission(config)) {
        await sending;
      } else {
        await sending.timeout(devicePrinterTimeout);
      }
      if (!mounted) return;
      setState(() {
        _testStatus = 'Talão de teste enviado com sucesso.';
        _testOk = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testStatus = 'Falha no teste: ${devicePrinterErrorText(e)}';
        _testOk = false;
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save() async {
    final err = _validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = {
      'name': _nameCtrl.text.trim(),
      'connection_type': _kind.name,
      'ip_address': _kind.isNetwork ? _hostCtrl.text.trim() : '',
      'port': int.tryParse(_portCtrl.text.trim()) ?? 9100,
      'device_address':
          _kind == DevicePrinterKind.bluetooth ? _deviceAddress.trim() : '',
      'device_name': _kind.isNetwork ? '' : _deviceName.trim(),
      'station': _station,
      'paper_width_mm': _paperWidth,
      'enabled': _enabled,
    };
    try {
      if (widget.existing == null) {
        await widget.api.postJson(
          '/api/v1/restaurants/${widget.restaurantId}/printers',
          body: body,
        );
      } else {
        await widget.api.putJson(
          '/api/v1/printers/${widget.existing!['id']}',
          body: body,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on PosApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _stationLabel(String s) => switch (s) {
    'kitchen' => 'Cozinha',
    'bar' => 'Bar',
    'cashier' => 'Caixa',
    _ => s,
  };

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: PosColors.white,
      insetPadding: const EdgeInsets.all(14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 8, 8),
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
                      widget.existing == null
                          ? 'Nova impressora'
                          : 'Editar impressora',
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
                    onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      PosErrorMessage(message: _error!),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _nameCtrl,
                      onChanged: (_) => setState(() => _error = null),
                      decoration: const InputDecoration(
                        labelText: 'Nome da impressora',
                        hintText: 'Ex.: Epson Cozinha',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrinterConnectionEditor(
                      kind: _kind,
                      hostController: _hostCtrl,
                      portController: _portCtrl,
                      deviceAddress: _deviceAddress,
                      deviceName: _deviceName,
                      service: widget.service,
                      onKindChanged: (next) => setState(() {
                        _kind = next;
                        _error = null;
                        _testStatus = null;
                      }),
                      onDeviceChanged: (addr, name) => setState(() {
                        _deviceAddress = addr;
                        _deviceName = name;
                      }),
                      onFieldEdited: () => setState(() {
                        _error = null;
                        _testStatus = null;
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (widget.fixedStation == null) ...[
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _station,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Estação',
                                isDense: true,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'kitchen',
                                  child: Text('Cozinha'),
                                ),
                                DropdownMenuItem(
                                  value: 'bar',
                                  child: Text('Bar'),
                                ),
                                DropdownMenuItem(
                                  value: 'cashier',
                                  child: Text('Caixa'),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _station = v ?? 'kitchen'),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _paperWidth,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Largura do papel',
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 80,
                                child: Text('80 mm (48 col.)'),
                              ),
                              DropdownMenuItem(
                                value: 58,
                                child: Text('58 mm (32 col.)'),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _paperWidth = v ?? 80),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Impressora ativa',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      value: _enabled,
                      onChanged: (v) => setState(() => _enabled = v),
                    ),
                    if (_testStatus != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: (_testOk ? PosColors.success : PosColors.error)
                              .withValues(alpha: 0.1),
                          borderRadius: PosRadii.mdBorder,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _testOk
                                  ? Icons.check_circle_rounded
                                  : Icons.error_outline_rounded,
                              size: 18,
                              color:
                                  _testOk ? PosColors.success : PosColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _testStatus!,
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
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: (_testing || _saving) ? null : _testConnection,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('Testar ligação'),
                  ),
                  TextButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  FilledButton.icon(
                    onPressed: (_saving || _testing) ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: PosColors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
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
