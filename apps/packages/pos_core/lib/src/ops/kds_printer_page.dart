import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'ops_session.dart';
import 'ops_helpers.dart';
import 'print_jobs_panel.dart';

/// Dedicated printer and station-settings page for Kitchen / Bar KDS.
class KdsPrinterPage extends StatefulWidget {
  const KdsPrinterPage({
    super.key,
    required this.session,
    required this.monitor,
    required this.station,
  });

  final OpsSession session;
  final ApiConnectionMonitor monitor;
  final String station;

  @override
  State<KdsPrinterPage> createState() => _KdsPrinterPageState();
}

class _KdsPrinterPageState extends State<KdsPrinterPage> {
  bool _loading = true;
  bool _savingSettings = false;
  String? _error;
  List<Map<String, dynamic>> _printers = [];
  int _jobsVersion = 0;

  bool _autoAccept = false;
  bool _autoReceive = true;
  bool _autoPrint = true;
  String _notificationSound = 'alert';
  final _warningCtrl = TextEditingController(text: '10');
  final _criticalCtrl = TextEditingController(text: '20');

  String? get _restaurantId => widget.session.selectedRestaurantId;
  PosApi get _api => widget.session.api;
  String get _stationLabel => widget.station == 'bar' ? 'Bar' : 'Cozinha';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _warningCtrl.dispose();
    _criticalCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.getJson('/api/v1/restaurants/$rest/station-settings'),
        _api.getJson('/api/v1/restaurants/$rest/printers'),
      ]);
      if (!mounted) return;
      final settingsList = jsonMapList(results[0]);
      final current = settingsList.firstWhere(
        (s) => jsonString(s, 'station') == widget.station,
        orElse: () => <String, dynamic>{},
      );
      final printers = jsonMapList(results[1])
          .where((p) => jsonString(p, 'station') == widget.station)
          .toList();
      setState(() {
        if (current.isNotEmpty) {
          _autoAccept = jsonBool(current, 'auto_accept', false);
          _autoReceive = jsonBool(current, 'auto_receive', true);
          _autoPrint = jsonBool(current, 'auto_print', true);
          final sound = jsonString(current, 'notification_sound', 'alert');
          _notificationSound =
              ['alert', 'chime', 'none'].contains(sound) ? sound : 'alert';
          _warningCtrl.text = '${jsonInt(current, 'warning_minutes', 10)}';
          _criticalCtrl.text = '${jsonInt(current, 'critical_minutes', 20)}';
        }
        _printers = printers;
        _loading = false;
      });
    } on PosApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e);
          _loading = false;
        });
      }
    }
  }

  Future<void> _saveSettings() async {
    final rest = _restaurantId;
    if (rest == null || _savingSettings) return;
    final warn = int.tryParse(_warningCtrl.text.trim());
    final crit = int.tryParse(_criticalCtrl.text.trim());
    if (warn == null || warn < 1 || warn > 240) {
      showSnack(context, 'Aviso deve ser entre 1 e 240 minutos.', error: true);
      return;
    }
    if (crit == null || crit < 5 || crit > 480 || crit < warn) {
      showSnack(
        context,
        'Crítico deve ser entre 5 e 480 minutos e >= Aviso.',
        error: true,
      );
      return;
    }
    setState(() => _savingSettings = true);
    try {
      await _api.putJson(
        '/api/v1/restaurants/$rest/station-settings/${widget.station}',
        body: {
          'auto_receive': _autoReceive,
          'auto_accept': _autoAccept,
          'auto_print': _autoPrint,
          'notification_sound': _notificationSound,
          'warning_minutes': warn,
          'critical_minutes': crit,
        },
      );
      if (!mounted) return;
      showSnack(context, 'Definições da estação $_stationLabel guardadas.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _savingSettings = false);
    }
  }

  Future<void> _editPrinter(Map<String, dynamic>? existing) async {
    final rest = _restaurantId;
    if (rest == null) return;
    final name = TextEditingController(
      text: jsonString(existing ?? {}, 'name', 'Impressora $_stationLabel'),
    );
    final ip = TextEditingController(
      text: jsonString(existing ?? {}, 'ip_address'),
    );
    final port = TextEditingController(
      text: '${jsonInt(existing ?? {}, 'port', 9100)}',
    );
    var paper = jsonInt(existing ?? {}, 'paper_width_mm', 80);
    if (paper != 58 && paper != 80) paper = 80;
    var enabled = existing == null ? true : jsonBool(existing, 'enabled');
    String? formError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            existing == null
                ? 'Nova impressora ($_stationLabel)'
                : 'Editar impressora',
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (formError != null) ...[
                    PosErrorMessage(message: formError!),
                    const SizedBox(height: 8),
                  ],
                  labeledField(label: 'Nome', controller: name),
                  labeledField(
                    label: 'Endereço IP ou host',
                    controller: ip,
                    hint: '192.168.1.50',
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Porta',
                          controller: port,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DropdownButtonFormField<int>(
                            initialValue: paper,
                            decoration: const InputDecoration(
                              labelText: 'Largura do papel',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 80,
                                child: Text('80 mm'),
                              ),
                              DropdownMenuItem(
                                value: 58,
                                child: Text('58 mm'),
                              ),
                            ],
                            onChanged: (v) => setLocal(() => paper = v ?? 80),
                          ),
                        ),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Impressora ativa'),
                    value: enabled,
                    onChanged: (v) => setLocal(() => enabled = v ?? true),
                  ),
                  const Text(
                    'Compatibilidade: Epson TM-m30II (ESC/POS, TCP porta 9100).',
                    style: TextStyle(
                      fontSize: 12,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final body = {
                  'name': name.text.trim(),
                  'ip_address': ip.text.trim(),
                  'port': int.tryParse(port.text.trim()) ?? 9100,
                  'station': widget.station,
                  'paper_width_mm': paper,
                  'enabled': enabled,
                };
                try {
                  if (existing == null) {
                    await _api.postJson(
                      '/api/v1/restaurants/$rest/printers',
                      body: body,
                    );
                  } else {
                    await _api.putJson(
                      '/api/v1/printers/${existing['id']}',
                      body: body,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => formError = e.message);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    ip.dispose();
    port.dispose();
    if (saved == true && mounted) {
      showSnack(context, 'Impressora guardada.');
      setState(() => _jobsVersion++);
      await _load();
    }
  }

  Future<void> _testPrinter(Map<String, dynamic> printer) async {
    final rest = _restaurantId;
    if (rest == null) return;
    try {
      await _api.postJson(
        '/api/v1/printers/${printer['id']}/test',
        body: {'idempotency_key': 'test-${generateUuid()}'},
      );
      if (!mounted) return;
      if (jsonBool(printer, 'enabled')) {
        final worker = PrintWorker(
          api: _api,
          database: widget.session.database,
          restaurantId: rest,
          printerId: jsonString(printer, 'id'),
          station: widget.station,
        );
        final results = await worker.drain(maxJobs: 5);
        if (!mounted) return;
        final printed = results
            .where((r) => r.outcome == PrintCycleOutcome.printed)
            .length;
        if (printed > 0) {
          showSnack(
            context,
            'Página de teste impressa em ${jsonString(printer, 'name')}.',
          );
        } else {
          final msg = results
              .map((r) => r.message)
              .whereType<String>()
              .firstOrNull;
          showSnack(
            context,
            msg ?? 'Página de teste na fila de impressão.',
            error: msg != null,
          );
        }
      } else {
        showSnack(
          context,
          'Página de teste colocada na fila (impressora inativa).',
        );
      }
      setState(() => _jobsVersion++);
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _togglePrinter(Map<String, dynamic> printer) async {
    try {
      await _api.putJson(
        '/api/v1/printers/${printer['id']}/enabled',
        body: {'enabled': !jsonBool(printer, 'enabled')},
      );
      if (mounted) {
        setState(() => _jobsVersion++);
        await _load();
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deletePrinter(Map<String, dynamic> printer) async {
    final ok = await confirmDialog(
      context,
      title: 'Remover impressora',
      message: 'Remover "${jsonString(printer, 'name')}"?',
      destructive: true,
      confirmLabel: 'Remover',
    );
    if (!ok) return;
    try {
      await _api.deleteJson('/api/v1/printers/${printer['id']}');
      if (mounted) {
        showSnack(context, 'Impressora removida.');
        setState(() => _jobsVersion++);
        await _load();
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final restName = jsonString(
      widget.session.selectedRestaurant ?? {},
      'name',
    );
    return Scaffold(
      backgroundColor: PosColors.background,
      appBar: AppBar(
        backgroundColor: PosColors.darkNavy,
        foregroundColor: PosColors.white,
        iconTheme: const IconThemeData(color: PosColors.white, size: 22),
        actionsIconTheme: const IconThemeData(color: PosColors.white, size: 22),
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back, color: PosColors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Impressora e Definições · $_stationLabel',
              style: const TextStyle(
                color: PosColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (restName.isNotEmpty)
              Text(
                restName,
                style: const TextStyle(
                  fontSize: 12,
                  color: PosColors.textOnNavyMuted,
                ),
              ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ListenableBuilder(
              listenable: widget.monitor,
              builder: (context, _) => PosConnectionIndicator(
                status: widget.monitor.status,
                compact: true,
                onDark: true,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Atualizar',
            onPressed: () {
              setState(() => _jobsVersion++);
              _load();
            },
            icon: const Icon(Icons.refresh, color: PosColors.white),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: PosLoadingIndicator())
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PosErrorMessage(message: _error!, onRetry: _load),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _settingsCard(),
                        const SizedBox(height: 16),
                        _printersCard(),
                        const SizedBox(height: 16),
                        PosCard(
                          child: PrintJobsPanel(
                            key: ValueKey(
                              'kds-jobs-${widget.station}-$_jobsVersion',
                            ),
                            session: widget.session,
                            station: widget.station,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _settingsCard() {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, color: PosColors.darkNavy),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Definições da estação ($_stationLabel)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Aceitar pedidos automaticamente',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Aceita automaticamente novos talões da sala/takeaway e pedidos online pendentes desta estação.',
            ),
            value: _autoAccept,
            onChanged: (v) => setState(() => _autoAccept = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Receção automática',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Quando desligado, novos talões chegam em espera até serem libertados manualmente.',
            ),
            value: _autoReceive,
            onChanged: (v) => setState(() => _autoReceive = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Impressão automática',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Envia e imprime novos talões nas impressoras ativas desta estação.',
            ),
            value: _autoPrint,
            onChanged: (v) => setState(() => _autoPrint = v),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 520;
              final soundField = DropdownButtonFormField<String>(
                initialValue: _notificationSound,
                decoration: const InputDecoration(
                  labelText: 'Som de notificação',
                ),
                items: const [
                  DropdownMenuItem(value: 'alert', child: Text('Alerta')),
                  DropdownMenuItem(value: 'chime', child: Text('Toque suave')),
                  DropdownMenuItem(value: 'none', child: Text('Sem som')),
                ],
                onChanged: (v) =>
                    setState(() => _notificationSound = v ?? 'alert'),
              );
              final warnField = TextFormField(
                controller: _warningCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Aviso (min)'),
              );
              final critField = TextFormField(
                controller: _criticalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Crítico (min)'),
              );
              if (narrow) {
                return Column(
                  children: [
                    soundField,
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: warnField),
                        const SizedBox(width: 10),
                        Expanded(child: critField),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 2, child: soundField),
                  const SizedBox(width: 12),
                  Expanded(child: warnField),
                  const SizedBox(width: 12),
                  Expanded(child: critField),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: PosButton(
              label: 'Guardar definições',
              icon: Icons.save_rounded,
              isLoading: _savingSettings,
              onPressed: _saveSettings,
            ),
          ),
        ],
      ),
    );
  }

  Widget _printersCard() {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.print_rounded, color: PosColors.darkNavy),
                  const SizedBox(width: 8),
                  Text(
                    'Impressoras ($_stationLabel)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              PosButton(
                label: 'Adicionar impressora',
                icon: Icons.add_rounded,
                onPressed: () => _editPrinter(null),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_printers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Sem impressoras configuradas para esta estação. Adicione uma impressora de rede compatível (Epson TM-m30II, porta 9100).',
                style: TextStyle(color: PosColors.textSecondary, fontSize: 13),
              ),
            )
          else
            for (final p in _printers)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PosColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: PosColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.print_rounded,
                            color: jsonBool(p, 'enabled')
                                ? PosColors.blue
                                : PosColors.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  jsonString(p, 'name'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${jsonString(p, 'ip_address')}:${jsonInt(p, 'port', 9100)} · ${jsonInt(p, 'paper_width_mm', 80)} mm',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: PosColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PosStatusBadge(
                            label: jsonBool(p, 'enabled') ? 'Ativa' : 'Inativa',
                            tone: jsonBool(p, 'enabled')
                                ? PosBadgeTone.success
                                : PosBadgeTone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _testPrinter(p),
                            icon: const Icon(Icons.receipt_outlined, size: 16),
                            label: const Text('Testar'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _editPrinter(p),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Editar'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _togglePrinter(p),
                            icon: Icon(
                              jsonBool(p, 'enabled')
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              size: 16,
                            ),
                            label: Text(
                              jsonBool(p, 'enabled') ? 'Desativar' : 'Ativar',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _deletePrinter(p),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: PosColors.error,
                            ),
                            label: const Text(
                              'Remover',
                              style: TextStyle(color: PosColors.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
