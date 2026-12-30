import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/state/admin_session.dart';
import '../local_ai_client.dart';

class PythonAnalyticsTab extends StatefulWidget {
  const PythonAnalyticsTab({super.key, required this.client, required this.session});

  final LocalAiClient client;
  final AdminSession session;

  @override
  State<PythonAnalyticsTab> createState() => _PythonAnalyticsTabState();
}

class _PythonAnalyticsTabState extends State<PythonAnalyticsTab> {
  List<Map<String, dynamic>> _results = const [];
  String? _error;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.client.listAnalysisResults();
      if (mounted) setState(() => _results = list);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _reconcileFromGo() async {
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final restId = widget.session.selectedRestaurantId;
      final bills = jsonMapList(await widget.session.api.getJson(
        '/api/v1/restaurants/$restId/bills',
        query: {'limit': '100'},
      ));
      await widget.client.runAnalysis(
        analysisType: 'reconcile_sales',
        restaurantId: restId ?? '',
        payload: {'bills': bills},
      );
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PosCard(
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cálculos exatos em Python (Decimal + cêntimos inteiros)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('Reconcilia contas liquidadas seguindo exatamente as regras de reports.sql.', style: TextStyle(color: PosColors.textSecondary)),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _running ? null : _reconcileFromGo,
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Reconciliar vendas'),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        if (_results.isEmpty)
          const PosEmptyState(
            icon: Icons.analytics_outlined,
            title: 'Sem execuções registadas',
            message: 'Execute uma reconciliação ou análise para registar resultados com rastreabilidade.',
          )
        else
          for (final r in _results) ...[
            PosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(jsonString(r, 'analysis_type'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      PosStatusBadge(label: jsonString(r, 'formula_version'), tone: PosBadgeTone.info),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(jsonMap(r['result']).toString(), style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('Data: ${jsonString(r, 'created_at')}', style: const TextStyle(color: PosColors.textMuted, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
