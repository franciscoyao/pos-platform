import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../local_ai_client.dart';

class AiAnalysisTab extends StatefulWidget {
  const AiAnalysisTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<AiAnalysisTab> createState() => _AiAnalysisTabState();
}

class _AiAnalysisTabState extends State<AiAnalysisTab> {
  final _promptCtrl = TextEditingController();
  Map<String, dynamic>? _response;
  bool _running = false;
  String? _error;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_promptCtrl.text.trim().isEmpty) return;
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final res = await widget.client.aiQuery(prompt: _promptCtrl.text.trim());
      if (mounted) setState(() => _response = res);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = _response;
    final provider = jsonMap(res?['provider']);
    final actions = jsonStringList(res?['suggested_actions']);
    return ListView(
      children: [
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Análise de negócio com IA (ligada a cálculos reais Python)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(
                controller: _promptCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Pergunta de negócio',
                  hintText: 'Ex: Analise porque os custos de fornecedores aumentaram no último trimestre.',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _running ? null : _submit,
                icon: const Icon(Icons.auto_awesome),
                label: Text(_running ? 'A analisar…' : 'Analisar'),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        if (res != null) ...[
          const SizedBox(height: 16),
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Explicação', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    PosStatusBadge(
                      label: '${jsonString(provider, 'model')} (${jsonString(provider, 'mode')})',
                      tone: PosBadgeTone.info,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(jsonString(res, 'explanation')),
                const SizedBox(height: 12),
                Text('Versões de fórmulas: ${jsonMap(res['formula_versions'])}', style: const TextStyle(color: PosColors.textSecondary, fontSize: 12)),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Próximas ações sugeridas', style: TextStyle(fontWeight: FontWeight.w600)),
                  for (final a in actions) Text('• $a'),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
