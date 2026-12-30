import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../../../src/state/admin_session.dart';
import '../../../src/ui/ui_helpers.dart';
import '../local_ai_client.dart';

class PriceIntelligenceTab extends StatefulWidget {
  const PriceIntelligenceTab({super.key, required this.client, required this.session});

  final LocalAiClient client;
  final AdminSession session;

  @override
  State<PriceIntelligenceTab> createState() => _PriceIntelligenceTabState();
}

class _PriceIntelligenceTabState extends State<PriceIntelligenceTab> {
  final _storageStateCtrl = TextEditingController(text: 'fresh');
  final _targetUnitCtrl = TextEditingController(text: 'kg');
  List<Map<String, dynamic>> _priceHistory = const [];
  Map<String, dynamic>? _comparison;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _storageStateCtrl.dispose();
    _targetUnitCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final restId = widget.session.selectedRestaurantId;
    if (restId == null) return;
    try {
      final rows = jsonMapList(await widget.session.api.getJson('/api/v1/restaurants/$restId/price-history'));
      if (mounted) setState(() => _priceHistory = rows);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _compareObserved() async {
    if (_priceHistory.isEmpty) {
      showSnack(context, 'Sem observações de preço registadas no servidor Go.', error: true);
      return;
    }
    try {
      final quotes = [
        for (final row in _priceHistory)
          {
            'supplier': jsonString(row, 'supplier_name', jsonString(row, 'supplier_id')),
            'product': jsonString(row, 'ingredient_name', jsonString(row, 'ingredient_id')),
            'price_cents': jsonInt(row, 'price_cents'),
            'pack_size': jsonString(row, 'pack_size', '1'),
            'pack_unit': jsonString(row, 'pack_unit', 'kg'),
            'vat_rate_bps': jsonInt(row, 'vat_rate_bps'),
            'discount_bps': jsonInt(row, 'discount_bps'),
            'delivery_fee_cents': jsonInt(row, 'delivery_fee_cents'),
            'storage_state': _storageStateCtrl.text.trim().isEmpty ? 'other' : _storageStateCtrl.text.trim(),
          },
      ];
      final res = await widget.client.comparePrices({
        'quotes': quotes,
        'target_unit': _targetUnitCtrl.text.trim().isEmpty ? 'kg' : _targetUnitCtrl.text.trim(),
      });
      if (mounted) setState(() => _comparison = res);
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eligible = jsonMapList(_comparison?['eligible']);
    return ListView(
      children: [
        PosCard(
          child: Row(
            children: [
              Expanded(child: TextField(controller: _targetUnitCtrl, decoration: const InputDecoration(labelText: 'Unidade comum (kg/g/l/ml/unit)'))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: _storageStateCtrl, decoration: const InputDecoration(labelText: 'Conservação (fresh/frozen/dry)'))),
              const SizedBox(width: 12),
              FilledButton.icon(onPressed: _compareObserved, icon: const Icon(Icons.compare_arrows), label: const Text('Comparar preços')),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          PosErrorMessage(title: 'Erro', message: _error!),
        ],
        const SizedBox(height: 16),
        if (eligible.isNotEmpty)
          for (final row in eligible) ...[
            PosCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${jsonString(row, 'supplier')} · ${jsonString(row, 'product')} (${jsonString(row, 'pack_size')} ${jsonString(row, 'pack_unit')})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text('${formatCents(jsonInt(row, 'effective_cost_per_unit_cents'))}/${jsonString(row, 'target_unit')}'),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ]
        else if (_priceHistory.isEmpty)
          const PosEmptyState(
            icon: Icons.price_change_outlined,
            title: 'Sem histórico de preços',
            message: 'Registe compras ou observações de fornecedores em Inventário para normalizar preços.',
          )
        else
          for (final row in _priceHistory.take(15)) ...[
            PosCard(
              child: Text(
                '${jsonString(row, 'supplier_name')} · ${jsonString(row, 'ingredient_name')} · ${formatCents(jsonInt(row, 'price_cents'))} / ${jsonString(row, 'pack_size')} ${jsonString(row, 'pack_unit')}',
              ),
            ),
            const SizedBox(height: 6),
          ],
      ],
    );
  }
}
