import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../printing/device_printer.dart';
import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// Shared modern editor for configuring a thermal printer over LAN, Wi-Fi,
/// Bluetooth or USB, complete with real TCP port-9100 network discovery,
/// native Bluetooth/USB listing, platform hints and manual address fallback.
class PrinterConnectionEditor extends StatefulWidget {
  const PrinterConnectionEditor({
    super.key,
    required this.kind,
    required this.hostController,
    required this.portController,
    required this.deviceAddress,
    required this.deviceName,
    required this.service,
    required this.onKindChanged,
    required this.onDeviceChanged,
    required this.onFieldEdited,
    this.language = 'pt',
  });

  final DevicePrinterKind kind;
  final TextEditingController hostController;
  final TextEditingController portController;
  final String deviceAddress;
  final String deviceName;
  final DevicePrinterService service;
  final ValueChanged<DevicePrinterKind> onKindChanged;
  final void Function(String address, String name) onDeviceChanged;
  final VoidCallback onFieldEdited;
  final String language;

  @override
  State<PrinterConnectionEditor> createState() =>
      _PrinterConnectionEditorState();
}

class _PrinterConnectionEditorState extends State<PrinterConnectionEditor> {
  final TextEditingController _subnetCtrl = TextEditingController();
  final TextEditingController _manualAddrCtrl = TextEditingController();
  final TextEditingController _manualNameCtrl = TextEditingController();

  List<DiscoveredNetworkPrinter> _networkPrinters = [];
  bool _scanningNetwork = false;
  bool _cancelScan = false;
  String? _networkScanMessage;
  bool _showSubnetInput = false;

  List<DevicePrinterDevice> _bluetoothDevices = [];
  List<DevicePrinterDevice> _usbDevices = [];
  bool _loadingDevices = false;
  int _deviceLoadSeq = 0;
  String? _devicesMessage;
  bool _showManualDevice = false;

  bool get _en => widget.language == 'en';
  String _t(String pt, String en) => _en ? en : pt;

  @override
  void initState() {
    super.initState();
    _syncManualControllers();
    if (!widget.kind.isNetwork) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDevices());
    }
  }

  @override
  void didUpdateWidget(covariant PrinterConnectionEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) {
      _cancelScan = true;
      _networkScanMessage = null;
      _devicesMessage = null;
      _showManualDevice = false;
      _syncManualControllers();
      if (!widget.kind.isNetwork) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _loadDevices());
      }
    } else if (oldWidget.deviceAddress != widget.deviceAddress ||
        oldWidget.deviceName != widget.deviceName) {
      _syncManualControllers();
    }
  }

  void _syncManualControllers() {
    if (_manualAddrCtrl.text != widget.deviceAddress) {
      _manualAddrCtrl.text = widget.deviceAddress;
    }
    if (_manualNameCtrl.text != widget.deviceName) {
      _manualNameCtrl.text = widget.deviceName;
    }
  }

  @override
  void dispose() {
    _cancelScan = true;
    _subnetCtrl.dispose();
    _manualAddrCtrl.dispose();
    _manualNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanNetwork() async {
    if (_scanningNetwork) {
      setState(() => _cancelScan = true);
      return;
    }
    final port = int.tryParse(widget.portController.text.trim()) ?? 9100;
    if (port < 1 || port > 65535) {
      setState(
        () => _networkScanMessage = _t(
          'Indique uma porta válida (1–65535) antes de procurar.',
          'Enter a valid port (1–65535) before scanning.',
        ),
      );
      return;
    }
    final customSubnet = _subnetCtrl.text.trim();
    if (customSubnet.isNotEmpty && ipv4SubnetPrefix(customSubnet) == null) {
      setState(
        () => _networkScanMessage = _t(
          'Sub-rede inválida. Ex.: 192.168.1',
          'Invalid subnet. Example: 192.168.1',
        ),
      );
      return;
    }
    setState(() {
      _scanningNetwork = true;
      _cancelScan = false;
      _networkPrinters = [];
      _networkScanMessage = null;
    });
    final found = await widget.service.discoverNetworkPrinters(
      port: port,
      customSubnet: customSubnet.isEmpty ? null : customSubnet,
      isCancelled: () => _cancelScan || !mounted,
    );
    if (!mounted) return;
    setState(() {
      _scanningNetwork = false;
      _networkPrinters = found;
      if (_cancelScan) {
        _networkScanMessage = _t('Pesquisa cancelada.', 'Scan cancelled.');
      } else if (found.isEmpty) {
        _networkScanMessage = _t(
          'Nenhuma impressora respondeu na porta $port. Confirme que está na mesma rede ou introduza o IP manualmente.',
          'No printer responded on port $port. Make sure it is on the same network or enter the IP manually.',
        );
      }
    });
  }

  Future<void> _loadDevices() async {
    final seq = ++_deviceLoadSeq;
    final kind = widget.kind;
    if (kind.isNetwork) return;
    setState(() {
      _loadingDevices = true;
      _devicesMessage = null;
      if (kind == DevicePrinterKind.bluetooth) {
        _bluetoothDevices = [];
      } else {
        _usbDevices = [];
      }
    });
    try {
      final devices = kind == DevicePrinterKind.bluetooth
          ? await widget.service.listBluetoothDevices()
          : await widget.service.listUsbDevices();
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        if (kind == DevicePrinterKind.bluetooth) {
          _bluetoothDevices = devices;
        } else {
          _usbDevices = devices;
        }
        _loadingDevices = false;
        if (devices.isEmpty) {
          _devicesMessage = _emptyDevicesMessage(
            bluetooth: kind == DevicePrinterKind.bluetooth,
          );
        }
      });
    } on DevicePrinterException catch (e) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = devicePrinterErrorText(e, language: widget.language);
      });
    } catch (_) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = _t(
          'Falha ao listar dispositivos.',
          'Failed to list devices.',
        );
      });
    }
  }

  String _emptyDevicesMessage({required bool bluetooth}) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return bluetooth
            ? _t(
                'Nenhuma impressora Bluetooth BLE encontrada. No iOS, apenas BLE é suportado.',
                'No Bluetooth BLE printer found. On iOS, only BLE is supported.',
              )
            : _t(
                'O iOS não suporta impressão USB direta. Use LAN, Wi-Fi ou Bluetooth BLE.',
                'Direct USB printing is not supported on iOS. Use LAN, Wi-Fi or Bluetooth BLE.',
              );
      case TargetPlatform.macOS:
        return bluetooth
            ? _t(
                'Nenhuma impressora Bluetooth no CUPS. Adicione em Definições do Sistema → Impressoras e Scanners.',
                'No Bluetooth printer in CUPS. Add it in System Settings → Printers & Scanners.',
              )
            : _t(
                'Nenhuma impressora USB no CUPS. Adicione em Definições do Sistema → Impressoras e Scanners.',
                'No USB printer in CUPS. Add it in System Settings → Printers & Scanners.',
              );
      case TargetPlatform.windows:
        return bluetooth
            ? _t(
                'Nenhuma porta COM Bluetooth encontrada. Emparelhe a impressora nas Definições do Windows.',
                'No Bluetooth COM port found. Pair the printer in Windows Settings.',
              )
            : _t(
                'Nenhuma impressora instalada no Windows.',
                'No printers installed on Windows.',
              );
      case TargetPlatform.linux:
        return bluetooth
            ? _t(
                'Nenhum dispositivo Bluetooth emparelhado no BlueZ.',
                'No Bluetooth devices paired in BlueZ.',
              )
            : _t(
                'Nenhuma impressora USB (/dev/usb/lp*) ou fila CUPS USB encontrada.',
                'No USB printer (/dev/usb/lp*) or CUPS USB queue found.',
              );
      default:
        return bluetooth
            ? _t(
                'Nenhum dispositivo Bluetooth emparelhado.',
                'No paired Bluetooth devices.',
              )
            : _t(
                'Nenhuma impressora USB ligada.',
                'No USB printer connected.',
              );
    }
  }

  String _hintForKind(DevicePrinterKind kind) {
    switch (kind) {
      case DevicePrinterKind.lan:
        return _t(
          'Epson TM-m30II / ESC/POS por cabo Ethernet (TCP porta 9100). Recomenda-se IP fixo ou reserva DHCP no router.',
          'Epson TM-m30II / ESC/POS over Ethernet cable (TCP port 9100). A static IP or DHCP reservation is recommended.',
        );
      case DevicePrinterKind.wifi:
        return _t(
          'Impressora sem fios (Wi-Fi, ex.: TM-m30II com módulo Wi-Fi). Ligue o dispositivo e a impressora à mesma rede Wi-Fi com isolamento de clientes desligado.',
          'Wireless Wi-Fi printer (e.g. TM-m30II with Wi-Fi adapter). Connect this device and the printer to the same Wi-Fi network with client isolation off.',
        );
      case DevicePrinterKind.bluetooth:
        switch (defaultTargetPlatform) {
          case TargetPlatform.iOS:
            return _t(
              'No iOS apenas impressoras Bluetooth BLE são suportadas; Bluetooth Classic/SPP não aparece.',
              'On iOS only Bluetooth BLE printers are supported; Classic/SPP printers will not appear.',
            );
          case TargetPlatform.macOS:
            return _t(
              'No macOS, adicione primeiro a impressora Bluetooth em Definições do Sistema → Impressoras e Scanners.',
              'On macOS, add the Bluetooth printer in System Settings → Printers & Scanners first.',
            );
          case TargetPlatform.windows:
            return _t(
              'Emparelhe a impressora no Windows e selecione a porta COM Bluetooth criada.',
              'Pair the printer in Windows and select the Bluetooth COM port.',
            );
          case TargetPlatform.linux:
            return _t(
              'Emparelhe a impressora no BlueZ e selecione o dispositivo.',
              'Pair the printer in BlueZ and select the device.',
            );
          default:
            return _t(
              'Emparelhe a impressora nas Definições Bluetooth do Android antes de selecionar.',
              'Pair the printer in Android Bluetooth settings before selecting it.',
            );
        }
      case DevicePrinterKind.usb:
        switch (defaultTargetPlatform) {
          case TargetPlatform.iOS:
            return _t(
              'USB direto não é suportado no iOS. Use LAN, Wi-Fi ou Bluetooth BLE.',
              'Direct USB is not supported on iOS. Use LAN, Wi-Fi or Bluetooth BLE.',
            );
          case TargetPlatform.macOS:
            return _t(
              'Impressoras USB no macOS usam filas CUPS. Adicione a impressora em Definições do Sistema → Impressoras e Scanners.',
              'USB printers on macOS use CUPS queues. Add the printer in System Settings → Printers & Scanners.',
            );
          case TargetPlatform.windows:
            return _t(
              'Escolha uma fila de impressão instalada no Windows.',
              'Choose an installed Windows print queue.',
            );
          case TargetPlatform.linux:
            return _t(
              'Escolha uma impressora /dev/usb/lp* ou uma fila CUPS USB.',
              'Choose a /dev/usb/lp* device or a CUPS USB queue.',
            );
          default:
            return _t(
              'Ligue a impressora por cabo USB OTG e aceite a permissão USB quando aparecer.',
              'Connect the printer via USB OTG and accept the USB permission prompt.',
            );
        }
    }
  }

  Widget _infoBanner(String text, {IconData icon = Icons.info_outline_rounded}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: PosColors.blue.withValues(alpha: 0.07),
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.blue.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: PosColors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: PosColors.textSecondary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectionSelector() {
    final items = <(DevicePrinterKind, String, String, IconData)>[
      (DevicePrinterKind.lan, 'LAN', _t('Cabo Ethernet', 'Ethernet'), Icons.lan_rounded),
      (DevicePrinterKind.wifi, 'Wi-Fi', _t('Sem fios', 'Wireless'), Icons.wifi_rounded),
      (DevicePrinterKind.bluetooth, 'Bluetooth', _t('Sem fios curto', 'BLE / SPP'), Icons.bluetooth_rounded),
      (DevicePrinterKind.usb, 'USB', _t('Cabo / fila', 'Cable / queue'), Icons.usb_rounded),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 380 ? 4 : 2;
        const spacing = 8.0;
        final w = (c.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final it in items)
              SizedBox(
                width: w,
                child: Material(
                  color: widget.kind == it.$1
                      ? PosColors.blue.withValues(alpha: 0.09)
                      : PosColors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: PosRadii.mdBorder,
                    side: BorderSide(
                      color: widget.kind == it.$1
                          ? PosColors.blue
                          : PosColors.border,
                      width: widget.kind == it.$1 ? 1.6 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () {
                      if (it.$1 == widget.kind) return;
                      widget.onKindChanged(it.$1);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            it.$4,
                            size: 21,
                            color: widget.kind == it.$1
                                ? PosColors.blue
                                : PosColors.textSecondary,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            it.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: widget.kind == it.$1
                                  ? PosColors.blue
                                  : PosColors.darkNavy,
                            ),
                          ),
                          Text(
                            it.$3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: PosColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _networkFields() {
    final isWifi = widget.kind == DevicePrinterKind.wifi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoBanner(
          _hintForKind(widget.kind),
          icon: isWifi ? Icons.wifi_rounded : Icons.lan_rounded,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: _scanningNetwork
                      ? PosColors.warning.withValues(alpha: 0.14)
                      : PosColors.blue.withValues(alpha: 0.1),
                  foregroundColor:
                      _scanningNetwork ? PosColors.warning : PosColors.blue,
                  shape: const RoundedRectangleBorder(
                    borderRadius: PosRadii.mdBorder,
                  ),
                ),
                onPressed: _scanNetwork,
                icon: _scanningNetwork
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.radar_rounded, size: 19),
                label: Text(
                  _scanningNetwork
                      ? _t('Parar pesquisa', 'Stop scan')
                      : _t('Procurar na rede', 'Scan network'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: _t('Sub-rede personalizada', 'Custom subnet'),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () =>
                    setState(() => _showSubnetInput = !_showSubnetInput),
                child: const Icon(Icons.tune_rounded, size: 19),
              ),
            ),
          ],
        ),
        if (_showSubnetInput) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _subnetCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: _t('Sub-rede (opcional)', 'Subnet (optional)'),
              hintText: '192.168.1',
              prefixIcon: const Icon(Icons.router_outlined, size: 18),
              isDense: true,
            ),
          ),
        ],
        if (_networkScanMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _networkScanMessage!,
            style: const TextStyle(
              fontSize: 12,
              color: PosColors.textSecondary,
            ),
          ),
        ],
        if (_networkPrinters.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            _t(
              'Encontradas (${_networkPrinters.length}) — toque para selecionar:',
              'Found (${_networkPrinters.length}) — tap to select:',
            ),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: PosColors.success,
            ),
          ),
          const SizedBox(height: 6),
          for (final p in _networkPrinters)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: widget.hostController.text.trim() == p.host
                    ? PosColors.blue.withValues(alpha: 0.08)
                    : PosColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: PosRadii.mdBorder,
                  side: BorderSide(
                    color: widget.hostController.text.trim() == p.host
                        ? PosColors.blue
                        : PosColors.border,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    widget.hostController.text = p.host;
                    widget.portController.text = '${p.port}';
                    widget.onFieldEdited();
                    setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isWifi ? Icons.wifi_rounded : Icons.lan_rounded,
                          size: 18,
                          color: PosColors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.host}:${p.port}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: PosColors.darkNavy,
                                ),
                              ),
                              Text(
                                [
                                  'ESC/POS TCP',
                                  if (p.interfaceName.isNotEmpty)
                                    p.interfaceName,
                                  '${p.latencyMs} ms',
                                ].join(' · '),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: PosColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: PosColors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: widget.hostController,
          keyboardType: TextInputType.url,
          onChanged: (_) => widget.onFieldEdited(),
          decoration: InputDecoration(
            labelText: _t('Endereço IP ou anfitrião', 'IP address or hostname'),
            hintText: isWifi ? '192.168.1.60' : '192.168.1.50',
            prefixIcon: Icon(
              isWifi ? Icons.wifi_rounded : Icons.lan_rounded,
              size: 19,
            ),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: widget.portController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                onChanged: (_) => widget.onFieldEdited(),
                decoration: InputDecoration(
                  labelText: _t('Porta TCP', 'TCP port'),
                  hintText: '9100',
                  prefixIcon: const Icon(
                    Icons.settings_ethernet_rounded,
                    size: 19,
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final preset in const [9100, 9101])
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ChoiceChip(
                      label: Text('$preset'),
                      selected: widget.portController.text.trim() == '$preset',
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) {
                        widget.portController.text = '$preset';
                        widget.onFieldEdited();
                        setState(() {});
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _deviceFields() {
    final isBluetooth = widget.kind == DevicePrinterKind.bluetooth;
    final devices = isBluetooth ? _bluetoothDevices : _usbDevices;
    final selectedId = isBluetooth ? widget.deviceAddress : widget.deviceName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoBanner(
          _hintForKind(widget.kind),
          icon: isBluetooth ? Icons.bluetooth_rounded : Icons.usb_rounded,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                _devicesMessage ??
                    (isBluetooth
                        ? _t(
                            'Dispositivos Bluetooth encontrados:',
                            'Bluetooth devices found:',
                          )
                        : _t(
                            'Impressoras / filas USB encontradas:',
                            'USB printers / queues found:',
                          )),
                style: const TextStyle(
                  fontSize: 12,
                  color: PosColors.textSecondary,
                ),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: _loadingDevices ? null : _loadDevices,
              icon: _loadingDevices
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 17),
              label: Text(_t('Procurar', 'Refresh')),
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
                borderRadius: PosRadii.mdBorder,
                side: BorderSide(
                  color: selectedId == d.id ? PosColors.blue : PosColors.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  if (isBluetooth) {
                    widget.onDeviceChanged(d.id, d.name);
                  } else {
                    widget.onDeviceChanged(widget.deviceAddress, d.id);
                  }
                  widget.onFieldEdited();
                  setState(() {});
                },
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
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              _t('Selecionado: $selectedId', 'Selected: $selectedId'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: PosColors.blue,
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () =>
                setState(() => _showManualDevice = !_showManualDevice),
            icon: Icon(
              _showManualDevice
                  ? Icons.expand_less_rounded
                  : Icons.edit_outlined,
              size: 16,
            ),
            label: Text(
              _t('Introduzir manualmente', 'Enter manually'),
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ),
        if (_showManualDevice) ...[
          const SizedBox(height: 6),
          if (isBluetooth) ...[
            TextField(
              controller: _manualAddrCtrl,
              onChanged: (v) {
                widget.onDeviceChanged(v.trim(), _manualNameCtrl.text.trim());
                widget.onFieldEdited();
              },
              decoration: InputDecoration(
                labelText: _t(
                  'Endereço MAC / UUID / porta COM / fila CUPS',
                  'MAC / UUID / COM port / CUPS queue',
                ),
                hintText: 'AA:BB:CC:DD:EE:FF',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _manualNameCtrl,
              onChanged: (v) {
                widget.onDeviceChanged(_manualAddrCtrl.text.trim(), v.trim());
                widget.onFieldEdited();
              },
              decoration: InputDecoration(
                labelText: _t(
                  'Nome amigável (opcional)',
                  'Friendly name (optional)',
                ),
                hintText: 'Epson TM-P20',
                isDense: true,
              ),
            ),
          ] else
            TextField(
              controller: _manualNameCtrl,
              onChanged: (v) {
                widget.onDeviceChanged(widget.deviceAddress, v.trim());
                widget.onFieldEdited();
              },
              decoration: InputDecoration(
                labelText: _t(
                  'Dispositivo ou fila USB',
                  'USB device or queue name',
                ),
                hintText: '/dev/usb/lp0',
                isDense: true,
              ),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t('Tipo de ligação', 'Connection type'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: PosColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        _connectionSelector(),
        const SizedBox(height: 12),
        if (widget.kind.isNetwork) _networkFields() else _deviceFields(),
      ],
    );
  }
}
