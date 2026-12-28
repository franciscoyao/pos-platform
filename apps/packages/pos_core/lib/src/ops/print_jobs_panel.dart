import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'ops_session.dart';
import 'ops_helpers.dart';

/// Local-network printing panel: printers and print jobs for a station.
/// The cloud API only stores jobs; the local device claims and prints them.
class PrintJobsPanel extends StatefulWidget {
  const PrintJobsPanel({super.key, required this.session, this.station = ''});
  final OpsSession session;
  final String station;

  @override
  State<PrintJobsPanel> createState() => _PrintJobsPanelState();
}

class _PrintJobsPanelState extends State<PrintJobsPanel> {
  List<Map<String, dynamic>> _printers = [];
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;
  bool _printing = false;
  String? _error;
  String? _lastMessage;

  String? get _restaurantId => widget.session.selectedRestaurantId;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _load();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    super.dispose();
  }

  void _onSession() {
    if (mounted) _load();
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
        widget.session.api.getJson('/api/v1/restaurants/$rest/printers'),
        widget.session.api.getJson('/api/v1/restaurants/$rest/print-jobs'),
      ]);
      if (!mounted) return;
      setState(() {
        final printers = jsonMapList(results[0]);
        _printers = widget.station.isEmpty ? printers : printers.where((p) => jsonString(p, 'station') == widget.station).toList();
        final jobs = jsonMapList(results[1]);
        _jobs = widget.station.isEmpty ? jobs : jobs.where((j) => jsonString(j, 'station') == widget.station).toList();
      });
    } on PosApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _process() async {
    final rest = _restaurantId;
    if (rest == null || _printing) return;
    final enabled = _printers.where((p) => jsonBool(p, 'enabled')).toList();
    if (enabled.isEmpty) {
      setState(() => _lastMessage = 'Não há impressoras ativas para esta estação. Configure na app Admin.');
      return;
    }
    setState(() {
      _printing = true;
      _lastMessage = null;
    });
    var printed = 0;
    var review = 0;
    var failed = 0;
    var offline = 0;
    String? detail;
    try {
      for (final p in enabled) {
        final worker = PrintWorker(
          api: widget.session.api,
          database: widget.session.database,
          restaurantId: rest,
          printerId: jsonString(p, 'id'),
          station: jsonString(p, 'station'),
        );
        final results = await worker.drain(maxJobs: 20);
        for (final r in results) {
          switch (r.outcome) {
            case PrintCycleOutcome.printed:
              printed++;
            case PrintCycleOutcome.needsReview:
              review++;
              detail ??= r.message;
            case PrintCycleOutcome.failed:
              failed++;
              detail ??= r.message;
            case PrintCycleOutcome.offline:
              offline++;
              detail ??= r.message;
            case PrintCycleOutcome.idle:
              break;
          }
        }
      }
      if (mounted) {
        setState(() {
          _lastMessage = 'Impressos: $printed · Rever: $review · Falhados: $failed${offline > 0 ? ' · Sem ligação: $offline' : ''}${detail != null ? '\n$detail' : ''}';
        });
      }
      await _load();
    } catch (e) {
      if (mounted) setState(() => _lastMessage = errorText(e));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _resolve(Map<String, dynamic> job, String status) async {
    try {
      await widget.session.api.postJson(
        '/api/v1/print-jobs/${job['id']}/resolve',
        body: {'status': status, 'note': ''},
      );
      await _load();
      if (mounted) {
        showSnack(
          context,
          status == 'printed'
              ? 'Trabalho confirmado como impresso.'
              : 'Trabalho marcado como não impresso; pode reenviar.',
        );
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _retry(Map<String, dynamic> job) async {
    try {
      await widget.session.api.postJson('/api/v1/print-jobs/${job['id']}/retry', body: {});
      await _load();
      if (mounted) showSnack(context, 'Trabalho reenviado para a fila de impressão.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final needsReview = _jobs.where((j) => jsonString(j, 'status') == 'needs_review').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Impressão local (${_stationLabel()})', style: Theme.of(context).textTheme.titleMedium),
                IconButton(tooltip: 'Atualizar', onPressed: _load, icon: const Icon(Icons.refresh)),
              ],
            ),
            PosButton(
              label: 'Processar pendentes',
              icon: Icons.print_rounded,
              isLoading: _printing,
              onPressed: _process,
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'O servidor guarda os trabalhos; esta estação obtém e imprime os trabalhos atribuídos às impressoras locais. A impressão nunca cria pedidos nem pagamentos. Impressões com resultado incerto ficam "Rever" para confirmação antes de reimprimir.',
          style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
        ),
        const SizedBox(height: 8),
        if (_loading) const PosLoadingIndicator(),
        if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
        if (!_loading && _printers.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Sem impressoras configuradas para esta estação. Configure na app Admin (marca compatível: Epson TM-m30II).', style: TextStyle(color: PosColors.textSecondary)),
          ),
        if (_printers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final p in _printers)
                  Chip(
                    avatar: Icon(
                      jsonBool(p, 'enabled')
                          ? switch (parseDevicePrinterKind(
                              jsonString(p, 'connection_type', 'lan'),
                            )) {
                              DevicePrinterKind.lan => Icons.lan_rounded,
                              DevicePrinterKind.wifi => Icons.wifi_rounded,
                              DevicePrinterKind.bluetooth =>
                                Icons.bluetooth_rounded,
                              DevicePrinterKind.usb => Icons.usb_rounded,
                            }
                          : Icons.print_disabled,
                      size: 16,
                    ),
                    label: Text(
                      '${jsonString(p, 'name')} · ${stationPrinterTargetLabel(p)} · ${jsonInt(p, 'paper_width_mm', 80)}mm${jsonBool(p, 'enabled') ? '' : ' (inativa)'}',
                    ),
                  ),
              ],
            ),
          ),
        if (_lastMessage != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: PosColors.blue.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(8)),
            child: Text(_lastMessage!, style: const TextStyle(fontSize: 12.5)),
          ),
        if (needsReview.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: PosColors.warning.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: PosColors.warning.withValues(alpha: 0.5))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [Icon(Icons.warning_amber_rounded, color: PosColors.warning, size: 18), SizedBox(width: 6), Text('Trabalhos a rever antes de reimprimir', style: TextStyle(fontWeight: FontWeight.w700))]),
                const SizedBox(height: 4),
                Text('${needsReview.length} trabalho(s) com resultado de impressão incerto. Verifique se o papel saiu antes de reenviar.', style: const TextStyle(fontSize: 12.5)),
              ],
            ),
          ),
        if (_jobs.isEmpty && !_loading)
          const Text('Sem trabalhos de impressão recentes.', style: TextStyle(color: PosColors.textSecondary))
        else
          for (final job in _jobs.take(30))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: PosCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${jsonString(job, 'job_type')} · ${jsonString(job, 'reference_label').isEmpty ? shortId(jsonString(job, 'reference_id', '-')) : jsonString(job, 'reference_label')}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text('${formatDateTime(job['created_at'])}${jsonString(job, 'last_error').isEmpty ? '' : ' · ${jsonString(job, 'last_error')}'}',
                                  style: const TextStyle(fontSize: 11.5, color: PosColors.textSecondary)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        PosStatusBadge(label: statusLabel(jsonString(job, 'status')), tone: toneForStatus(jsonString(job, 'status'))),
                      ],
                    ),
                    if (jsonString(job, 'status') == 'failed' || jsonString(job, 'status') == 'needs_review') ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (jsonString(job, 'status') == 'needs_review') ...[
                            OutlinedButton(onPressed: () => _resolve(job, 'printed'), child: const Text('Saiu')),
                            OutlinedButton(onPressed: () => _resolve(job, 'failed'), child: const Text('Não saiu')),
                          ],
                          TextButton(onPressed: () => _retry(job), child: const Text('Reenviar')),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }

  String _stationLabel() {
    switch (widget.station) {
      case 'kitchen':
        return 'Cozinha';
      case 'bar':
        return 'Bar';
      case 'cashier':
        return 'Caixa';
      default:
        return 'Todas';
    }
  }
}
