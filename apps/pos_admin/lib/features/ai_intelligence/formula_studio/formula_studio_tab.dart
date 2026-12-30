import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class FormulaStudioTab extends StatefulWidget {
  const FormulaStudioTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<FormulaStudioTab> createState() => _FormulaStudioTabState();
}

class _FormulaStudioTabState extends State<FormulaStudioTab> {
  final _nameCtrl = TextEditingController();
  final _seriesCtrl = TextEditingController(text: '10,12,11,13,12,14,13,15,14,16');
  String _template = 'ewma';
  String _risk = 'low';
  List<Map<String, dynamic>> _formulas = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _seriesCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await widget.client.listFormulas();
      if (mounted) setState(() => _formulas = list);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _create() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    try {
      await widget.client.createFormula({
        'name': _nameCtrl.text.trim(),
        'template': _template,
        'risk_level': _risk,
      });
      _nameCtrl.clear();
      if (mounted) showSnack(context, 'Candidato de fórmula criado e validado por AST.');
      await _load();
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  List<double> _parseSeries() => _seriesCtrl.text
      .split(',')
      .map((s) => double.tryParse(s.trim()))
      .whereType<double>()
      .toList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nova fórmula candidata (executada em sandbox isolado)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nome da fórmula'))),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      initialValue: _template,
                      decoration: const InputDecoration(labelText: 'Template'),
                      items: const [
                        DropdownMenuItem(value: 'ewma', child: Text('EWMA')),
                        DropdownMenuItem(value: 'moving_average', child: Text('Média móvel')),
                        DropdownMenuItem(value: 'safety_stock_waste_adjusted', child: Text('Stock seg. c/ quebra')),
                      ],
                      onChanged: (v) => setState(() => _template = v ?? 'ewma'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 150,
                    child: DropdownButtonFormField<String>(
                      initialValue: _risk,
                      decoration: const InputDecoration(labelText: 'Risco'),
                      items: const [
                        DropdownMenuItem(value: 'low', child: Text('Baixo')),
                        DropdownMenuItem(value: 'medium', child: Text('Médio')),
                        DropdownMenuItem(value: 'high', child: Text('Alto')),
                      ],
                      onChanged: (v) => setState(() => _risk = v ?? 'low'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: const Text('Criar')),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _seriesCtrl, decoration: const InputDecoration(labelText: 'Série histórica para backtest cronológico (CSV)')),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        if (_formulas.isEmpty)
          const PosEmptyState(
            icon: Icons.functions_outlined,
            title: 'Sem fórmulas registadas',
            message: 'Crie uma fórmula candidata para testar em sandbox, comparar com o baseline e ativar.',
          )
        else
          for (final f in _formulas) ...[
            PosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(jsonString(f, 'name'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () async {
                          try {
                            await widget.client.rollbackFormula(jsonString(f, 'id'));
                            await _load();
                          } catch (err) {
                            if (context.mounted) showSnack(context, errorText(err), error: true);
                          }
                        },
                        icon: const Icon(Icons.undo),
                        label: const Text('Rollback'),
                      ),
                    ],
                  ),
                  for (final v in jsonMapList(f['versions']))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Text('v${jsonInt(v, 'version_number')} (${jsonString(v, 'commit_hash')})'),
                          const SizedBox(width: 8),
                          PosStatusBadge(
                            label: jsonString(v, 'status'),
                            tone: jsonString(v, 'status') == 'active'
                                ? PosBadgeTone.success
                                : (jsonBool(v, 'validation_passed') ? PosBadgeTone.info : PosBadgeTone.warning),
                          ),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () async {
                              try {
                                await widget.client.testFormula(versionId: jsonString(v, 'id'), series: _parseSeries());
                                await _load();
                              } catch (err) {
                                if (context.mounted) showSnack(context, errorText(err), error: true);
                              }
                            },
                            child: const Text('Testar'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: jsonBool(v, 'validation_passed')
                                ? () async {
                                    try {
                                      await widget.client.activateFormula(
                                        versionId: jsonString(v, 'id'),
                                        approved: jsonString(v, 'risk_level') == 'high',
                                      );
                                      await _load();
                                    } catch (err) {
                                      if (context.mounted) showSnack(context, errorText(err), error: true);
                                    }
                                  }
                                : null,
                            child: const Text('Ativar'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
