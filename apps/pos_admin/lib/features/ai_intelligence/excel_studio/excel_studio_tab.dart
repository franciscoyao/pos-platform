import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class ExcelStudioTab extends StatefulWidget {
  const ExcelStudioTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<ExcelStudioTab> createState() => _ExcelStudioTabState();
}

class _ExcelStudioTabState extends State<ExcelStudioTab> {
  final _titleCtrl = TextEditingController(text: 'Relatorio_Analitico_POS');
  List<Map<String, dynamic>> _workbooks = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await widget.client.listWorkbooks();
      if (mounted) setState(() => _workbooks = list);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _createReport() async {
    try {
      final wb = await widget.client.createWorkbook({
        'title': _titleCtrl.text.trim().isEmpty ? 'Relatorio_POS' : _titleCtrl.text.trim(),
        'summary_rows': [
          {'metric': 'Gerado por', 'value': 'Python Exact Engine (7 folhas)'},
        ],
      });
      if (mounted) showSnack(context, 'Workbook criado: ${jsonString(wb, 'filename')}');
      await _load();
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PosCard(
          child: Row(
            children: [
              Expanded(child: TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Título do relatório XLSX (7 folhas)'))),
              const SizedBox(width: 12),
              FilledButton.icon(onPressed: _createReport, icon: const Icon(Icons.table_chart_outlined), label: const Text('Gerar Excel')),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        if (_workbooks.isEmpty)
          const PosEmptyState(
            icon: Icons.description_outlined,
            title: 'Sem workbooks gerados',
            message: 'Crie um relatório de 7 folhas com Resumo, Dados Brutos, Normalizados, Cálculos, Fornecedores, Gráficos e Pressupostos.',
          )
        else
          for (final w in _workbooks) ...[
            PosCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(jsonString(w, 'filename'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(jsonString(w, 'local_path'), style: const TextStyle(color: PosColors.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  PosStatusBadge(
                    label: jsonBool(jsonMap(w['validation']), 'valid') ? 'Válido (7 folhas)' : 'Inválido',
                    tone: jsonBool(jsonMap(w['validation']), 'valid') ? PosBadgeTone.success : PosBadgeTone.error,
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
