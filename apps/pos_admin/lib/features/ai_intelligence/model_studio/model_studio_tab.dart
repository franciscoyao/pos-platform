import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class ModelStudioTab extends StatefulWidget {
  const ModelStudioTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<ModelStudioTab> createState() => _ModelStudioTabState();
}

class _ModelStudioTabState extends State<ModelStudioTab> {
  final _nameCtrl = TextEditingController(text: 'consumo_diario');
  final _seriesCtrl = TextEditingController(text: '10,12,11,13,12,14,13,15,14,16,15,17');
  String _backend = 'ewma';
  List<String> _backends = const ['moving_average', 'ewma', 'seasonal_naive_7'];
  List<Map<String, dynamic>> _models = const [];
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
      final res = await widget.client.listModels();
      if (mounted) {
        setState(() {
          _backends = jsonStringList(res['available_backends']);
          _models = jsonMapList(res['models']);
          if (_backends.isNotEmpty && !_backends.contains(_backend)) {
            _backend = _backends.first;
          }
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _train() async {
    final series = _seriesCtrl.text.split(',').map((s) => double.tryParse(s.trim())).whereType<double>().toList();
    if (series.length < 8) {
      showSnack(context, 'Introduza pelo menos 8 observações numéricas.', error: true);
      return;
    }
    try {
      await widget.client.trainModel({
        'model_name': _nameCtrl.text.trim(),
        'backend': _backend,
        'series': series,
        'min_train_window': 5,
      });
      if (mounted) showSnack(context, 'Modelo treinado e avaliado com backtest cronológico.');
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Treino e avaliação cronológica (sem fuga de dados futuros)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nome do modelo'))),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      initialValue: _backends.contains(_backend) ? _backend : null,
                      decoration: const InputDecoration(labelText: 'Backend'),
                      items: [for (final b in _backends) DropdownMenuItem(value: b, child: Text(b))],
                      onChanged: (v) => setState(() => _backend = v ?? _backend),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(onPressed: _train, icon: const Icon(Icons.model_training), label: const Text('Treinar')),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _seriesCtrl, decoration: const InputDecoration(labelText: 'Série temporal (CSV)')),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        if (_models.isEmpty)
          const PosEmptyState(
            icon: Icons.insights_outlined,
            title: 'Sem versões de modelos',
            message: 'Treine um modelo baseline (ou LightGBM/CatBoost com ai-local[ml]) para comparar MAE, RMSE, WAPE, bias, rutura e desperdício.',
          )
        else
          for (final m in _models) ...[
            PosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${jsonString(m, 'model_name')} v${jsonInt(m, 'version_number')}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      PosStatusBadge(label: jsonString(m, 'backend'), tone: PosBadgeTone.info),
                      const Spacer(),
                      PosStatusBadge(label: jsonString(m, 'status'), tone: PosBadgeTone.neutral),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Métricas: ${jsonMap(jsonMap(m['metrics'])['metrics'])}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
