import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.session, required this.monitor});
  final AdminSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _checking = false;

  Future<void> _testConnection() async {
    setState(() => _checking = true);
    try {
      final health = await widget.session.api.checkHealth();
      if (mounted) {
        showSnack(context, 'API online · versão ${health.version} · base de dados ${health.database}');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final user = session.user ?? {};
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(title: 'Definições', subtitle: 'Ligação, sessão e informações do dispositivo.'),
          const SizedBox(height: 16),
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ligação à API', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SelectableText(session.api.config.baseUrl),
                const SizedBox(height: 8),
                ListenableBuilder(
                  listenable: widget.monitor,
                  builder: (context, _) => PosConnectionIndicator(status: widget.monitor.status),
                ),
                const SizedBox(height: 12),
                PosButton(label: 'Testar ligação', icon: Icons.wifi_tethering_rounded, isLoading: _checking, onPressed: _testConnection),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sessão', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('${jsonString(user, 'name')} · ${jsonString(user, 'email')}'),
                const SizedBox(height: 4),
                Text(
                  jsonBool(user, 'is_owner') ? 'Proprietário' : 'Equipa',
                  style: const TextStyle(color: PosColors.textSecondary),
                ),
                const SizedBox(height: 12),
                PosButton(
                  label: 'Terminar sessão',
                  icon: Icons.logout_rounded,
                  variant: PosButtonVariant.danger,
                  onPressed: () async {
                    final ok = await confirmDialog(context, title: 'Terminar sessão', message: 'Pretende sair da aplicação?', confirmLabel: 'Sair', destructive: true);
                    if (ok) await session.logout();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Documentos fiscais', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                  'Os recibos emitidos são documentos de desenvolvimento (não fiscais). A emissão de fatura certificada está pendente de integração com um fornecedor de software certificado.',
                  style: TextStyle(color: PosColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
