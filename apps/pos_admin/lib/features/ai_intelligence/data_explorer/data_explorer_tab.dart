import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/state/admin_session.dart';
import '../local_ai_client.dart';

class DataExplorerTab extends StatefulWidget {
  const DataExplorerTab({super.key, required this.client, required this.session});

  final LocalAiClient client;
  final AdminSession session;

  @override
  State<DataExplorerTab> createState() => _DataExplorerTabState();
}

class _DataExplorerTabState extends State<DataExplorerTab> {
  final _sqlCtrl = TextEditingController(text: 'SELECT local_date, net_sales_cents FROM analytics.sales_daily LIMIT 100');
  List<Map<String, dynamic>> _views = const [];
  String _selectedView = 'sales_daily';
  Map<String, dynamic>? _queryResult;
  Map<String, dynamic>? _sqlValidation;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadViews();
  }

  @override
  void dispose() {
    _sqlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadViews() async {
    try {
      final list = jsonMapList(await widget.session.api.getJson('/api/v1/analytics/views'));
      if (mounted) {
        setState(() {
          _views = list;
          if (list.isNotEmpty) _selectedView = jsonString(list.first, 'name', 'sales_daily');
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _queryView() async {
    setState(() => _error = null);
    try {
      final restId = widget.session.selectedRestaurantId;
      final res = jsonMap(await widget.session.api.getJson(
        '/api/v1/analytics/views/$_selectedView',
        query: {'restaurantId': ?restId, 'limit': '50'},
      ));
      if (mounted) setState(() => _queryResult = res);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _validateSql() async {
    setState(() => _error = null);
    try {
      final res = await widget.client.validateSql(
        sql: _sqlCtrl.text,
        restaurantId: widget.session.selectedRestaurantId ?? 'all',
      );
      if (mounted) setState(() => _sqlValidation = res);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = jsonMapList(_queryResult?['rows']);
    return ListView(
      children: [
        if (_error != null) ...[
          PosErrorMessage(title: 'Erro', message: _error!),
          const SizedBox(height: 12),
        ],
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Views SQL aprovadas (Go API — só leitura)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _views.any((v) => jsonString(v, 'name') == _selectedView) ? _selectedView : null,
                      decoration: const InputDecoration(labelText: 'View'),
                      items: [
                        for (final v in _views)
                          DropdownMenuItem(value: jsonString(v, 'name'), child: Text('analytics.${jsonString(v, 'name')}')),
                      ],
                      onChanged: (v) => setState(() => _selectedView = v ?? _selectedView),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(onPressed: _queryView, icon: const Icon(Icons.play_arrow), label: const Text('Consultar')),
                ],
              ),
              if (_queryResult != null) ...[
                const SizedBox(height: 12),
                Text('Registos: ${jsonInt(_queryResult!, 'row_count')} · Executado: ${jsonString(_queryResult!, 'executed_at')}', style: const TextStyle(color: PosColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                if (rows.isEmpty)
                  const Text('Sem registos nesta view.')
                else
                  for (final r in rows.take(10))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(r.toString(), style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                    ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SQL Guard (validador local de segurança)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(controller: _sqlCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Consulta SQL')),
              const SizedBox(height: 8),
              FilledButton.icon(onPressed: _validateSql, icon: const Icon(Icons.shield_outlined), label: const Text('Validar consulta')),
              if (_sqlValidation != null) ...[
                const SizedBox(height: 8),
                PosStatusBadge(label: 'Aprovada: ${_sqlValidation!['views']}', tone: PosBadgeTone.success),
                const SizedBox(height: 4),
                Text(jsonString(_sqlValidation!, 'validated_sql'), style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
