import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/state/admin_session.dart';
import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class AiOverviewTab extends StatelessWidget {
  const AiOverviewTab({
    super.key,
    required this.client,
    required this.session,
    required this.health,
    required this.onNavigateTab,
    required this.onRefresh,
  });

  final LocalAiClient client;
  final AdminSession session;
  final Map<String, dynamic>? health;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onRefresh;

  Future<void> _syncPull(BuildContext context) async {
    final restId = session.selectedRestaurantId;
    if (restId == null) {
      showSnack(context, 'Selecione um restaurante primeiro.', error: true);
      return;
    }
    try {
      final res = await client.syncPull(
        restaurantId: restId,
        posApiBaseUrl: session.api.config.baseUrl,
        posApiToken: session.api.authToken,
      );
      if (context.mounted) {
        showSnack(context, 'Snapshot sincronizado: ${res['cursor']}');
      }
      onRefresh();
    } catch (err) {
      if (context.mounted) showSnack(context, errorText(err), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = health;
    final online = h != null;
    final views = h?['approved_views'] is List ? (h!['approved_views'] as List).length : 0;
    final backends = h?['forecast_backends'] is List ? (h!['forecast_backends'] as List).join(', ') : '—';
    final pendingOutbox = h == null ? 0 : jsonInt(h, 'sync');

    return ListView(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _metricCard('Serviço Local Python', online ? 'Online' : 'Offline', online ? PosBadgeTone.success : PosBadgeTone.warning, client.baseUrl),
            _metricCard('Views Analíticas', '$views', PosBadgeTone.info, 'Schema analytics.* (só leitura)'),
            _metricCard('Outbox Pendente', '$pendingOutbox', pendingOutbox > 0 ? PosBadgeTone.warning : PosBadgeTone.success, 'Sincronização idempotente'),
            _metricCard('Backends Previsão', backends, PosBadgeTone.neutral, 'Backtest cronológico'),
          ],
        ),
        const SizedBox(height: 16),
        PosCard(
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sincronização com o servidor Go', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('Descarrega um snapshot Parquet/DuckDB autorizado sem sobrecarregar o servidor central.', style: TextStyle(color: PosColors.textSecondary)),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: online ? () => _syncPull(context) : null,
                icon: const Icon(Icons.sync),
                label: const Text('Sincronizar snapshot'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Módulos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: PosColors.textPrimary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _navTile('Data Explorer', Icons.storage_outlined, () => onNavigateTab(1)),
            _navTile('Python Analytics', Icons.calculate_outlined, () => onNavigateTab(2)),
            _navTile('AI Analysis', Icons.psychology_outlined, () => onNavigateTab(3)),
            _navTile('Formula Studio', Icons.functions_outlined, () => onNavigateTab(4)),
            _navTile('Excel Studio', Icons.table_chart_outlined, () => onNavigateTab(5)),
            _navTile('Price Intelligence', Icons.compare_arrows_outlined, () => onNavigateTab(6)),
            _navTile('Model Studio', Icons.model_training_outlined, () => onNavigateTab(7)),
            _navTile('Automation Centre', Icons.smart_toy_outlined, () => onNavigateTab(8)),
            _navTile('Model Providers', Icons.hub_outlined, () => onNavigateTab(9)),
            _navTile('Audit & Security', Icons.verified_user_outlined, () => onNavigateTab(10)),
          ],
        ),
      ],
    );
  }

  Widget _metricCard(String title, String value, PosBadgeTone tone, String hint) {
    return SizedBox(
      width: 250,
      child: PosCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: PosColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: PosColors.textPrimary)),
            const SizedBox(height: 6),
            PosStatusBadge(label: hint, tone: tone),
          ],
        ),
      ),
    );
  }

  Widget _navTile(String label, IconData icon, VoidCallback onTap) {
    return SizedBox(
      width: 195,
      child: PosCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: PosColors.blue),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
