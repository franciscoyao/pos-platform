import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../src/state/admin_session.dart';
import '../../src/ui/ui_helpers.dart';
import 'ai_analysis/ai_analysis_tab.dart';
import 'audit/audit_tab.dart';
import 'automation_centre/automation_centre_tab.dart';
import 'data_explorer/data_explorer_tab.dart';
import 'excel_studio/excel_studio_tab.dart';
import 'formula_studio/formula_studio_tab.dart';
import 'local_ai_client.dart';
import 'model_studio/model_studio_tab.dart';
import 'overview/ai_overview_tab.dart';
import 'price_intelligence/price_intelligence_tab.dart';
import 'provider_settings/provider_settings_tab.dart';
import 'python_analytics/python_analytics_tab.dart';

/// Top-level "AI & Data Intelligence" Admin workspace hosting all 11 blueprint modules.
class AiIntelligencePage extends StatefulWidget {
  const AiIntelligencePage({
    super.key,
    required this.session,
    required this.client,
    this.onProcessCommands,
  });

  final AdminSession session;
  final LocalAiClient client;
  final Future<int> Function()? onProcessCommands;

  @override
  State<AiIntelligencePage> createState() => _AiIntelligencePageState();
}

class _AiIntelligencePageState extends State<AiIntelligencePage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  Map<String, dynamic>? _health;
  String? _offlineNote;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 11, vsync: this);
    _checkHealth();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _checkHealth() async {
    setState(() {
      _checking = true;
      _offlineNote = null;
    });
    try {
      final h = await widget.client.health();
      if (mounted) setState(() => _health = h);
    } on PosApiException catch (err) {
      if (mounted) {
        setState(() {
          _health = null;
          _offlineNote = '${err.message} Inicie o serviço local com: ./ai-local/scripts/run_local.sh';
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _health = null;
          _offlineNote = '$err Inicie o serviço local com: ./ai-local/scripts/run_local.sh';
        });
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _runPendingCommands() async {
    final cb = widget.onProcessCommands;
    if (cb == null) return;
    try {
      final count = await cb();
      if (mounted) showSnack(context, '$count comando(s) nativo(s) executado(s).');
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'AI & Data Intelligence',
            subtitle: 'Plataforma local Python, modelos, fórmulas, Excel, preços e automação auditada.',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PosStatusBadge(
                  label: _checking ? 'A verificar…' : (_health != null ? 'Local AI Online' : 'Local AI Offline'),
                  tone: _health != null ? PosBadgeTone.success : PosBadgeTone.warning,
                ),
                OutlinedButton.icon(onPressed: _checkHealth, icon: const Icon(Icons.refresh), label: const Text('Verificar')),
                if (widget.onProcessCommands != null)
                  FilledButton.icon(
                    onPressed: _health != null ? _runPendingCommands : null,
                    icon: const Icon(Icons.bolt),
                    label: const Text('Executar comandos'),
                  ),
              ],
            ),
          ),
          if (_offlineNote != null) ...[
            const SizedBox(height: 12),
            PosCard(
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: PosColors.warning),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_offlineNote!, style: const TextStyle(fontSize: 13))),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          TabBar(
            controller: _tabs,
            isScrollable: true,
            labelColor: PosColors.darkNavy,
            indicatorColor: PosColors.blue,
            tabs: const [
              Tab(text: 'Visão Geral'),
              Tab(text: 'Data Explorer'),
              Tab(text: 'Python Analytics'),
              Tab(text: 'AI Analysis'),
              Tab(text: 'Formula Studio'),
              Tab(text: 'Excel Studio'),
              Tab(text: 'Price Intelligence'),
              Tab(text: 'Model Studio'),
              Tab(text: 'Automation Centre'),
              Tab(text: 'Model Providers'),
              Tab(text: 'Audit & Security'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                AiOverviewTab(
                  client: widget.client,
                  session: widget.session,
                  health: _health,
                  onNavigateTab: (i) => _tabs.animateTo(i),
                  onRefresh: _checkHealth,
                ),
                DataExplorerTab(client: widget.client, session: widget.session),
                PythonAnalyticsTab(client: widget.client, session: widget.session),
                AiAnalysisTab(client: widget.client),
                FormulaStudioTab(client: widget.client),
                ExcelStudioTab(client: widget.client),
                PriceIntelligenceTab(client: widget.client, session: widget.session),
                ModelStudioTab(client: widget.client),
                AutomationCentreTab(client: widget.client),
                ProviderSettingsTab(client: widget.client),
                AuditTab(client: widget.client),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
