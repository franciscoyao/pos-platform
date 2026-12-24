import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

class ShiftsPage extends StatefulWidget {
  const ShiftsPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<ShiftsPage> createState() => _ShiftsPageState();
}

class _ShiftsPageState extends State<ShiftsPage> with AutoRefreshMixin<ShiftsPage> {
  List<Map<String, dynamic>> _shifts = [];
  bool _loading = true;
  String? _error;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Future<void> autoRefresh() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await widget.session.api.getJson('/api/v1/restaurants/$rest/shifts');
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _shifts = jsonMapList(data);
        _error = null;
      });
    } on PosApiException catch (e) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) {
      return const Padding(padding: EdgeInsets.all(24), child: PosEmptyState(icon: Icons.payments_outlined, title: 'Sem restaurante', message: 'Crie um restaurante primeiro.'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PosPageHeader(
            title: 'Turnos de caixa',
            subtitle: 'Resumo de abertura, vendas em dinheiro, movimentos e fecho.',
          ),
          const SizedBox(height: 16),
          if (_loading) const PosLoadingIndicator(),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (!_loading && _error == null && _shifts.isEmpty)
            const PosEmptyState(icon: Icons.payments_outlined, title: 'Sem turnos registados', message: 'Os turnos são abertos e fechados no ecrã de caixa.'),
          for (final shift in _shifts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('Turno ${shortId(jsonString(shift, 'id'))} · ${jsonString(shift, 'opened_by_name')}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        PosStatusBadge(
                          label: jsonString(shift, 'status') == 'open' ? 'Aberto' : 'Fechado',
                          tone: jsonString(shift, 'status') == 'open' ? PosBadgeTone.success : PosBadgeTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Aberto: ${jsonString(shift, 'opened_at')}${jsonString(shift, 'closed_at').isEmpty ? '' : ' · Fechado: ${jsonString(shift, 'closed_at')}'}',
                        style: const TextStyle(color: PosColors.textSecondary, fontSize: 12.5)),
                    const Divider(height: 20),
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      children: [
                        _value('Fundo inicial', formatCents(jsonInt(jsonMap(shift['summary']), 'opening_float_cents'))),
                        _value('Vendas em dinheiro', formatCents(jsonInt(jsonMap(shift['summary']), 'cash_sales_cents'))),
                        _value('Reembolsos em dinheiro', formatCents(jsonInt(jsonMap(shift['summary']), 'cash_refunds_cents'))),
                        _value('Entradas', formatCents(jsonInt(jsonMap(shift['summary']), 'pay_in_cents'))),
                        _value('Saídas', formatCents(jsonInt(jsonMap(shift['summary']), 'pay_out_cents'))),
                        _value('Esperado', formatCents(jsonInt(jsonMap(shift['summary']), 'expected_closing_cents'))),
                        if (shift['counted_closing_cents'] != null)
                          _value('Contado', formatCents(jsonInt(jsonMap(shift['summary']), 'counted_closing_cents'))),
                        if (shift['difference_cents'] != null)
                          _value('Diferença', formatCents(jsonInt(jsonMap(shift['summary']), 'difference_cents'))),
                      ],
                    ),
                    if (jsonString(shift, 'notes').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Notas: ${jsonString(shift, 'notes')}', style: const TextStyle(fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _value(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: PosColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
