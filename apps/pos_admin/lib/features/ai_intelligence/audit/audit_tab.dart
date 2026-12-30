import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../local_ai_client.dart';

class AuditTab extends StatefulWidget {
  const AuditTab({super.key, required this.client});

  final LocalAiClient client;

  @override
  State<AuditTab> createState() => _AuditTabState();
}

class _AuditTabState extends State<AuditTab> {
  List<Map<String, dynamic>> _events = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.client.listAudit();
      if (mounted) setState(() => _events = list);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (_error != null) ...[
          PosErrorMessage(title: 'Erro', message: _error!),
          const SizedBox(height: 12),
        ],
        if (_events.isEmpty)
          const PosEmptyState(
            icon: Icons.verified_user_outlined,
            title: 'Sem eventos de auditoria',
            message: 'Cada leitura, validação SQL, execução de ferramenta e aprovação fica registada aqui.',
          )
        else
          for (final e in _events) ...[
            PosCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${jsonString(e, 'action')} → ${jsonString(e, 'resource')}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${jsonString(e, 'actor')} · ${jsonString(e, 'created_at')}', style: const TextStyle(color: PosColors.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  PosStatusBadge(label: jsonString(e, 'permission_level'), tone: PosBadgeTone.neutral),
                  const SizedBox(width: 8),
                  PosStatusBadge(
                    label: jsonString(e, 'outcome'),
                    tone: jsonString(e, 'outcome') == 'blocked' || jsonString(e, 'outcome') == 'failed'
                        ? PosBadgeTone.error
                        : PosBadgeTone.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
      ],
    );
  }
}
