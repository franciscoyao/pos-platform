import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class ProviderSettingsTab extends StatefulWidget {
  const ProviderSettingsTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<ProviderSettingsTab> createState() => _ProviderSettingsTabState();
}

class _ProviderSettingsTabState extends State<ProviderSettingsTab> {
  final _nameCtrl = TextEditingController();
  final _urlCtrl = TextEditingController(text: 'http://127.0.0.1:11434');
  final _modelCtrl = TextEditingController(text: 'llama3.2');
  final _secretRefCtrl = TextEditingController();
  String _type = 'ollama';
  String _privacy = 'local_only';
  List<Map<String, dynamic>> _providers = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _urlCtrl.dispose();
    _modelCtrl.dispose();
    _secretRefCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await widget.client.listProviders();
      if (mounted) setState(() => _providers = list);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _modelCtrl.text.trim().isEmpty) return;
    try {
      await widget.client.saveProvider({
        'name': _nameCtrl.text.trim(),
        'provider_type': _type,
        'base_url': _urlCtrl.text.trim(),
        'model_name': _modelCtrl.text.trim(),
        'secret_ref': _secretRefCtrl.text.trim(),
        'privacy_class': _privacy,
        'enabled': true,
      });
      _nameCtrl.clear();
      _secretRefCtrl.clear();
      if (mounted) showSnack(context, 'Fornecedor guardado (nunca guarde chaves raw).');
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
              const Text('Adicionar modelo local (Ollama) ou API externa', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nome'))),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 200,
                    child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Tipo'),
                      items: const [
                        DropdownMenuItem(value: 'ollama', child: Text('Ollama (Local)')),
                        DropdownMenuItem(value: 'openai_compatible', child: Text('OpenAI-compatible API')),
                        DropdownMenuItem(value: 'anthropic_compatible', child: Text('Anthropic-compatible API')),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? 'ollama'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      initialValue: _privacy,
                      decoration: const InputDecoration(labelText: 'Privacidade'),
                      items: const [
                        DropdownMenuItem(value: 'local_only', child: Text('Local apenas')),
                        DropdownMenuItem(value: 'internal_ok', child: Text('Interno')),
                        DropdownMenuItem(value: 'external_allowed', child: Text('Externo permitido')),
                      ],
                      onChanged: (v) => setState(() => _privacy = v ?? 'local_only'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'Base URL'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _modelCtrl, decoration: const InputDecoration(labelText: 'Modelo'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _secretRefCtrl, decoration: const InputDecoration(labelText: 'Referência credencial (env:// ou keyring://)'))),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: _save, child: const Text('Guardar')),
                ],
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        for (final p in _providers) ...[
          PosCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(jsonString(p, 'name'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${jsonString(p, 'provider_type')} · ${jsonString(p, 'model_name')} · ${jsonString(p, 'privacy_class')}', style: const TextStyle(color: PosColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                PosStatusBadge(label: jsonString(p, 'last_status', 'unknown'), tone: PosBadgeTone.info),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
