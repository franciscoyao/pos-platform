import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

class PrintersPage extends StatefulWidget {
  const PrintersPage({super.key, required this.session, required this.monitor});
  final AdminSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<PrintersPage> createState() => _PrintersPageState();
}

class _PrintersPageState extends State<PrintersPage> with AutoRefreshMixin<PrintersPage> {
  List<Map<String, dynamic>> _printers = [];
  List<Map<String, dynamic>> _jobs = [];
  List<Map<String, dynamic>> _stations = [];
  bool _loading = true;
  bool _printing = false;
  String? _error;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Future<void> autoRefresh() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final results = await Future.wait([
        widget.session.api.getJson('/api/v1/restaurants/$rest/printers'),
        widget.session.api.getJson('/api/v1/restaurants/$rest/print-jobs'),
        widget.session.api.getJson('/api/v1/restaurants/$rest/station-settings'),
      ]);
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _printers = jsonMapList(results[0]);
        _jobs = jsonMapList(results[1]);
        _stations = jsonMapList(results[2]);
        _error = null;
      });
    } on PosApiException catch (e) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _edit(Map<String, dynamic>? existing) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final restName = jsonString(
      widget.session.selectedRestaurant ?? const <String, dynamic>{},
      'name',
    );
    final saved = await showStationPrinterDialog(
      context,
      api: widget.session.api,
      restaurantId: rest,
      restaurantName: restName,
      existing: existing,
    );
    if (saved && mounted) {
      showSnack(context, 'Impressora guardada.');
      await _load();
    }
  }

  IconData _connectionIcon(Map<String, dynamic> printer) {
    final kind = parseDevicePrinterKind(
      jsonString(printer, 'connection_type', 'lan'),
    );
    switch (kind) {
      case DevicePrinterKind.lan:
        return Icons.lan_rounded;
      case DevicePrinterKind.wifi:
        return Icons.wifi_rounded;
      case DevicePrinterKind.bluetooth:
        return Icons.bluetooth_rounded;
      case DevicePrinterKind.usb:
        return Icons.usb_rounded;
    }
  }

  String _stationLabel(String key) => switch (key) {
        'kitchen' => 'Cozinha',
        'bar' => 'Bar',
        'cashier' => 'Caixa',
        _ => key,
      };

  Future<void> _editStation(Map<String, dynamic> station) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final key = jsonString(station, 'station', 'kitchen');
    var autoReceive = jsonBool(station, 'auto_receive');
    var autoAccept = jsonBool(station, 'auto_accept');
    var autoPrint = jsonBool(station, 'auto_print');
    var sound = jsonString(station, 'notification_sound', 'alert');
    final warning = TextEditingController(text: '${jsonInt(station, 'warning_minutes', 10)}');
    final critical = TextEditingController(text: '${jsonInt(station, 'critical_minutes', 20)}');
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Estação ${_stationLabel(key)}'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Receção automática'),
                    subtitle: const Text('Desligado guarda os pedidos em espera até serem libertados.'),
                    value: autoReceive,
                    onChanged: (v) => setLocal(() => autoReceive = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aceitação automática'),
                    subtitle: const Text('Aceita automaticamente os pedidos ao chegar à estação.'),
                    value: autoAccept,
                    onChanged: (v) => setLocal(() => autoAccept = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Impressão automática'),
                    subtitle: const Text('Envia talões para as impressoras ativas desta estação.'),
                    value: autoPrint,
                    onChanged: (v) => setLocal(() => autoPrint = v),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: ['alert', 'chime', 'none'].contains(sound) ? sound : 'alert',
                    decoration: const InputDecoration(labelText: 'Som de notificação'),
                    items: const [
                      DropdownMenuItem(value: 'alert', child: Text('Alerta')),
                      DropdownMenuItem(value: 'chime', child: Text('Toque suave')),
                      DropdownMenuItem(value: 'none', child: Text('Sem som')),
                    ],
                    onChanged: (v) => setLocal(() => sound = v ?? 'alert'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: labeledField(label: 'Aviso (min)', controller: warning)),
                      const SizedBox(width: 12),
                      Expanded(child: labeledField(label: 'Crítico (min)', controller: critical)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final warn = int.tryParse(warning.text.trim());
                final crit = int.tryParse(critical.text.trim());
                if (warn == null || crit == null) {
                  setLocal(() => error = 'Indique minutos válidos.');
                  return;
                }
                try {
                  await widget.session.api.putJson(
                    '/api/v1/restaurants/$rest/station-settings/$key',
                    body: {
                      'auto_receive': autoReceive,
                      'auto_accept': autoAccept,
                      'auto_print': autoPrint,
                      'notification_sound': sound,
                      'warning_minutes': warn,
                      'critical_minutes': crit,
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      showSnack(context, 'Estação atualizada.');
      await _load();
    }
  }

  Future<void> _testPage(Map<String, dynamic> printer) async {
    try {
      await widget.session.api.postJson('/api/v1/printers/${printer['id']}/test', body: {
        'idempotency_key': 'test-${DateTime.now().microsecondsSinceEpoch}',
      });
      if (!mounted) return;
      showSnack(context, 'Página de teste enfileirada para ${jsonString(printer, 'name')}.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _toggle(Map<String, dynamic> printer, bool enabled) async {
    try {
      await widget.session.api.putJson('/api/v1/printers/${printer['id']}/enabled', body: {'enabled': enabled});
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> printer) async {
    final ok = await confirmDialog(context, title: 'Remover impressora', message: 'Remover "${jsonString(printer, 'name')}"?', destructive: true, confirmLabel: 'Remover');
    if (!ok) return;
    try {
      await widget.session.api.deleteJson('/api/v1/printers/${printer['id']}');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _printPending() async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final printers = _printers.where((p) => jsonBool(p, 'enabled')).toList();
    if (printers.isEmpty) {
      showSnack(context, 'Não existem impressoras ativas.', error: true);
      return;
    }
    setState(() => _printing = true);
    final database = widget.session.database;
    final messages = <String>[];
    try {
      for (final printer in printers) {
        final worker = PrintWorker(
          api: widget.session.api,
          database: database,
          restaurantId: rest,
          printerId: jsonString(printer, 'id'),
          station: '',
        );
        final results = await worker.drain(maxJobs: 20);
        for (final r in results) {
          switch (r.outcome) {
            case PrintCycleOutcome.printed:
              messages.add('Impresso ${shortId(r.jobId ?? '')}');
            case PrintCycleOutcome.failed:
            case PrintCycleOutcome.needsReview:
              messages.add(r.message ?? 'Falha de impressão');
            default:
              break;
          }
        }
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
    await _load();
    if (mounted) showSnack(context, messages.isEmpty ? 'Sem trabalhos pendentes.' : messages.join(' · '));
  }

  Future<void> _resolve(Map<String, dynamic> job, String status) async {
    try {
      await widget.session.api.postJson(
        '/api/v1/print-jobs/${job['id']}/resolve',
        body: {'status': status, 'note': ''},
      );
      await _load();
      if (mounted) {
        showSnack(context, status == 'printed' ? 'Confirmado como impresso.' : 'Marcado como não impresso.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _retry(Map<String, dynamic> job) async {
    try {
      await widget.session.api.postJson('/api/v1/print-jobs/${job['id']}/retry');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Color _jobColor(String status) => switch (status) {
        'printed' => PosColors.success,
        'pending' || 'processing' => PosColors.warning,
        'failed' || 'needs_review' => PosColors.error,
        _ => PosColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) {
      return const Padding(padding: EdgeInsets.all(24), child: PosEmptyState(icon: Icons.storefront_outlined, title: 'Sem restaurante selecionado', message: 'Crie um restaurante primeiro.'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Impressoras',
            subtitle: 'Configure impressoras térmicas ESC/POS via LAN, Wi-Fi, Bluetooth ou USB.',
            trailing: Wrap(
              spacing: 8,
              children: [
                PosButton(label: 'Novo', icon: Icons.add_rounded, onPressed: () => _edit(null)),
                PosButton(label: 'Imprimir pendentes', icon: Icons.print_rounded, variant: PosButtonVariant.secondary, isLoading: _printing, onPressed: _printPending),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_loading) const PosLoadingIndicator(),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (!_loading && _error == null && _stations.isNotEmpty) ...[
            Text('Estações de receção e impressão', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final st in _stations)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PosCard(
                  child: Row(
                    children: [
                      Icon(Icons.kitchen_outlined, color: PosColors.darkNavy),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_stationLabel(jsonString(st, 'station')), style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              '${jsonBool(st, 'auto_receive') ? 'Receção automática' : 'Receção manual (em espera)'} · '
                              '${jsonBool(st, 'auto_accept') ? 'Aceitação automática' : 'Aceitação manual'} · '
                              '${jsonBool(st, 'auto_print') ? 'Impressão automática' : 'Impressão manual'} · '
                              'som ${jsonString(st, 'notification_sound')} · aviso ${jsonInt(st, 'warning_minutes')} min / crítico ${jsonInt(st, 'critical_minutes')} min',
                              style: const TextStyle(fontSize: 12.5, color: PosColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(tooltip: 'Configurar estação', icon: const Icon(Icons.tune_rounded), onPressed: () => _editStation(st)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
          if (!_loading && _error == null && _printers.isEmpty)
            const PosEmptyState(icon: Icons.print_outlined, title: 'Sem impressoras configuradas', message: 'Configure a impressora para cozinha, bar ou caixa.'),
          for (final p in _printers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PosCard(
                child: Row(
                  children: [
                    Icon(_connectionIcon(p), color: jsonBool(p, 'enabled') ? PosColors.blue : PosColors.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(jsonString(p, 'name'), style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${stationPrinterTargetLabel(p)} · ${_stationLabel(jsonString(p, 'station'))} · ${jsonInt(p, 'paper_width_mm')} mm',
                              style: const TextStyle(color: PosColors.textSecondary, fontSize: 12.5)),
                        ],
                      ),
                    ),
                    PosStatusBadge(label: jsonBool(p, 'enabled') ? 'Ativa' : 'Inativa', tone: jsonBool(p, 'enabled') ? PosBadgeTone.success : PosBadgeTone.neutral),
                    const SizedBox(width: 6),
                    IconButton(tooltip: 'Página de teste', icon: const Icon(Icons.receipt_outlined), onPressed: () => _testPage(p)),
                    IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(p)),
                    IconButton(
                      tooltip: jsonBool(p, 'enabled') ? 'Desativar' : 'Ativar',
                      icon: Icon(jsonBool(p, 'enabled') ? Icons.pause_circle_outline : Icons.play_circle_outline),
                      onPressed: () => _toggle(p, !jsonBool(p, 'enabled')),
                    ),
                    IconButton(tooltip: 'Remover', icon: const Icon(Icons.delete_outline), onPressed: () => _delete(p)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Trabalhos de impressão recentes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_jobs.isEmpty)
            const Text('Sem trabalhos de impressão.', style: TextStyle(color: PosColors.textSecondary))
          else
            for (final job in _jobs)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PosCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${jsonString(job, 'job_type')} · ${jsonString(job, 'reference_label')}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('${jsonString(job, 'station')} · ${jsonString(job, 'created_at')}${jsonString(job, 'last_error').isEmpty ? '' : ' · ${jsonString(job, 'last_error')}'}',
                                style: const TextStyle(fontSize: 12, color: PosColors.textSecondary)),
                          ],
                        ),
                      ),
                      Text(jsonString(job, 'status'), style: TextStyle(color: _jobColor(jsonString(job, 'status')), fontWeight: FontWeight.w700)),
                      if (jsonString(job, 'status') == 'needs_review') ...[
                        TextButton(onPressed: () => _resolve(job, 'printed'), child: const Text('Saiu')),
                        TextButton(onPressed: () => _resolve(job, 'failed'), child: const Text('Não saiu')),
                      ],
                      if (jsonString(job, 'status') == 'failed' || jsonString(job, 'status') == 'needs_review')
                        TextButton(onPressed: () => _retry(job), child: const Text('Reenviar')),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
