import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class AutomationCentreTab extends StatefulWidget {
  const AutomationCentreTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<AutomationCentreTab> createState() => _AutomationCentreTabState();
}

class _AutomationCentreTabState extends State<AutomationCentreTab> {
  List<Map<String, dynamic>> _agents = const [];
  List<Map<String, dynamic>> _tasks = const [];
  List<Map<String, dynamic>> _approvals = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final t = await widget.client.listTasksAndAgents();
      final a = await widget.client.listApprovals();
      if (mounted) {
        setState(() {
          _agents = jsonMapList(t['agents']);
          _tasks = jsonMapList(t['tasks']);
          _approvals = a;
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _resolve(String id, bool approve) async {
    try {
      await widget.client.resolveApproval(id, approve);
      if (mounted) showSnack(context, approve ? 'Ação aprovada.' : 'Ação rejeitada.');
      await _load();
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingApprovals = _approvals.where((a) => jsonString(a, 'status') == 'pending').toList();
    return ListView(
      children: [
        if (_error != null) ...[
          PosErrorMessage(title: 'Erro', message: _error!),
          const SizedBox(height: 12),
        ],
        const Text('Aprovações pendentes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 8),
        if (pendingApprovals.isEmpty)
          const PosCard(child: Text('Nenhuma ação de alto impacto pendente de aprovação.'))
        else
          for (final a in pendingApprovals) ...[
            PosCard(
              child: Row(
                children: [
                  Expanded(child: Text(jsonString(a, 'summary'), style: const TextStyle(fontWeight: FontWeight.w600))),
                  OutlinedButton(onPressed: () => _resolve(jsonString(a, 'id'), false), child: const Text('Rejeitar')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: () => _resolve(jsonString(a, 'id'), true), child: const Text('Aprovar')),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 16),
        const Text('Agentes especializados (10)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final agent in _agents)
              SizedBox(
                width: 280,
                child: PosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(jsonString(agent, 'name'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(jsonString(agent, 'role'), style: const TextStyle(color: PosColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 8),
                      PosStatusBadge(label: jsonString(agent, 'default_permission'), tone: PosBadgeTone.info),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Tarefas persistentes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 8),
        if (_tasks.isEmpty)
          const PosCard(child: Text('Sem tarefas agendadas.'))
        else
          for (final t in _tasks) ...[
            PosCard(
              child: Row(
                children: [
                  Expanded(child: Text('${jsonString(t, 'name')} (${jsonString(t, 'agent_name')})')),
                  Switch(
                    value: !jsonBool(t, 'paused'),
                    onChanged: (active) async {
                      await widget.client.pauseTask(jsonString(t, 'id'), !active);
                      await _load();
                    },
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
