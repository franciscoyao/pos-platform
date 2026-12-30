import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

/// Operational inventory, versioned recipes, stocktakes, suppliers and purchasing page
/// backed by the Go API (`/api/v1/restaurants/{id}/ingredients`, `recipes`, `inventory`,
/// `stock-movements`, `stocktakes`, `suppliers`, `purchases`).
class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key, required this.session});

  final AdminSession session;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _ingredients = const [];
  List<Map<String, dynamic>> _positions = const [];
  List<Map<String, dynamic>> _recipes = const [];
  List<Map<String, dynamic>> _suppliers = const [];
  List<Map<String, dynamic>> _purchases = const [];

  String? get _restaurantId => widget.session.selectedRestaurantId;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    widget.session.addListener(_onSessionChanged);
    _load();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    _tabs.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    final restId = _restaurantId;
    if (restId == null || restId.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Selecione um restaurante.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = widget.session.api;
      final results = await Future.wait([
        api.getJson('/api/v1/restaurants/$restId/ingredients'),
        api.getJson('/api/v1/restaurants/$restId/inventory'),
        api.getJson('/api/v1/restaurants/$restId/recipes'),
        api.getJson('/api/v1/restaurants/$restId/suppliers'),
        api.getJson('/api/v1/restaurants/$restId/purchases'),
      ]);
      if (!mounted) return;
      setState(() {
        _ingredients = jsonMapList(results[0]);
        _positions = jsonMapList(results[1]);
        _recipes = jsonMapList(results[2]);
        _suppliers = jsonMapList(results[3]);
        _purchases = jsonMapList(results[4]);
      });
    } on PosApiException catch (err) {
      if (mounted) setState(() => _error = err.message);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addIngredient() async {
    final restId = _restaurantId;
    if (restId == null) return;
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController();
    final safetyCtrl = TextEditingController(text: '0');
    var baseUnit = 'kg';
    var storageState = 'fresh';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Novo ingrediente'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                labeledField(label: 'Nome', controller: nameCtrl),
                labeledField(label: 'Categoria', controller: catCtrl),
                DropdownButtonFormField<String>(
                  initialValue: baseUnit,
                  decoration: const InputDecoration(labelText: 'Unidade base'),
                  items: const [
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                    DropdownMenuItem(value: 'g', child: Text('g')),
                    DropdownMenuItem(value: 'l', child: Text('l')),
                    DropdownMenuItem(value: 'ml', child: Text('ml')),
                    DropdownMenuItem(value: 'unit', child: Text('unit')),
                  ],
                  onChanged: (v) => setLocal(() => baseUnit = v ?? 'kg'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: storageState,
                  decoration: const InputDecoration(labelText: 'Estado / conservação'),
                  items: const [
                    DropdownMenuItem(value: 'fresh', child: Text('Fresco')),
                    DropdownMenuItem(value: 'frozen', child: Text('Congelado')),
                    DropdownMenuItem(value: 'chilled', child: Text('Refrigerado')),
                    DropdownMenuItem(value: 'dry', child: Text('Seco')),
                    DropdownMenuItem(value: 'liquid', child: Text('Líquido')),
                    DropdownMenuItem(value: 'other', child: Text('Outro')),
                  ],
                  onChanged: (v) => setLocal(() => storageState = v ?? 'fresh'),
                ),
                const SizedBox(height: 12),
                labeledField(label: 'Stock de segurança', controller: safetyCtrl),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Criar')),
          ],
        ),
      ),
    );
    if (confirmed != true || nameCtrl.text.trim().isEmpty) return;
    try {
      await widget.session.api.postJson('/api/v1/restaurants/$restId/ingredients', body: {
        'name': nameCtrl.text.trim(),
        'category': catCtrl.text.trim(),
        'base_unit': baseUnit,
        'storage_state': storageState,
        'safety_stock_qty': safetyCtrl.text.trim().isEmpty ? '0' : safetyCtrl.text.trim(),
      });
      if (mounted) showSnack(context, 'Ingrediente criado.');
      await _load();
    } catch (err) {
      if (mounted) showSnack(context, errorText(err), error: true);
    }
  }

  Future<void> _addSupplier() async {
    final restId = _restaurantId;
    if (restId == null) return;
    final nameCtrl = TextEditingController();
    final taxCtrl = TextEditingController();
    final leadCtrl = TextEditingController(text: '1');
    final minCtrl = TextEditingController(text: '0');
    final feeCtrl = TextEditingController(text: '0');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Novo fornecedor'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              labeledField(label: 'Nome', controller: nameCtrl),
              labeledField(label: 'NIF', controller: taxCtrl),
              labeledField(label: 'Prazo de entrega (dias)', controller: leadCtrl),
              labeledField(label: 'Pedido mínimo (€)', controller: minCtrl),
              labeledField(label: 'Taxa de entrega (€)', controller: feeCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Criar')),
        ],
      ),
    );
    if (confirmed != true || nameCtrl.text.trim().isEmpty) return;
    try {
      await widget.session.api.postJson('/api/v1/restaurants/$restId/suppliers', body: {
        'name': nameCtrl.text.trim(),
        'tax_id': taxCtrl.text.trim(),
        'lead_time_days': int.tryParse(leadCtrl.text.trim()) ?? 1,
        'min_order_cents': parseCents(minCtrl.text) ?? 0,
        'delivery_fee_cents': parseCents(feeCtrl.text) ?? 0,
      });
      if (mounted) showSnack(context, 'Fornecedor criado.');
      await _load();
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
            title: 'Inventário e Compras',
            subtitle: 'Ingredientes, receitas versionadas, stock, fornecedores e histórico de compras.',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Atualizar')),
                FilledButton.icon(onPressed: _addIngredient, icon: const Icon(Icons.add), label: const Text('Ingrediente')),
                OutlinedButton.icon(onPressed: _addSupplier, icon: const Icon(Icons.local_shipping_outlined), label: const Text('Fornecedor')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabs,
            isScrollable: true,
            labelColor: PosColors.darkNavy,
            indicatorColor: PosColors.blue,
            tabs: const [
              Tab(text: 'Ingredientes & Stock'),
              Tab(text: 'Receitas Versionadas'),
              Tab(text: 'Fornecedores'),
              Tab(text: 'Compras'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const Center(child: PosLoadingIndicator(label: 'A carregar inventário…'))
                : _error != null
                    ? PosErrorMessage(title: 'Erro ao carregar', message: _error!, onRetry: _load)
                    : TabBarView(
                        controller: _tabs,
                        children: [
                          _buildIngredientsTab(),
                          _buildRecipesTab(),
                          _buildSuppliersTab(),
                          _buildPurchasesTab(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsTab() {
    if (_ingredients.isEmpty) {
      return const PosEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Sem ingredientes',
        message: 'Adicione ingredientes para ativar receitas, controlo de stock e previsões.',
      );
    }
    final posByIng = <String, Map<String, dynamic>>{
      for (final p in _positions) jsonString(p, 'ingredient_id'): p,
    };
    return ListView.separated(
      itemCount: _ingredients.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final ing = _ingredients[idx];
        final pos = posByIng[jsonString(ing, 'id')];
        final below = pos != null && jsonBool(pos, 'below_safety_stock');
        return PosCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(jsonString(ing, 'name'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(
                      '${jsonString(ing, 'category', 'Geral')} · ${jsonString(ing, 'base_unit')} · ${jsonString(ing, 'storage_state')} · Rendimento ${(jsonInt(ing, 'yield_bps', 10000) / 100).toStringAsFixed(0)}%',
                      style: const TextStyle(color: PosColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Text(
                'Stock: ${pos == null ? '0' : jsonString(pos, 'on_hand_qty')} ${jsonString(ing, 'base_unit')} (seg. ${jsonString(ing, 'safety_stock_qty')})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              PosStatusBadge(label: below ? 'Abaixo seg.' : 'OK', tone: below ? PosBadgeTone.warning : PosBadgeTone.success),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecipesTab() {
    if (_recipes.isEmpty) {
      return const PosEmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Sem receitas',
        message: 'Associe receitas versionadas a produtos do menu para calcular consumo real.',
      );
    }
    return ListView.separated(
      itemCount: _recipes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final rec = _recipes[idx];
        final versions = jsonMapList(rec['versions']);
        return PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                jsonString(rec, 'name').isEmpty ? jsonString(rec, 'product_name_pt') : jsonString(rec, 'name'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text('${versions.length} versão(ões) com datas efetivas', style: const TextStyle(color: PosColors.textSecondary)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuppliersTab() {
    if (_suppliers.isEmpty) {
      return const PosEmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'Sem fornecedores',
        message: 'Registe fornecedores, prazos de entrega e pedidos mínimos.',
      );
    }
    return ListView.separated(
      itemCount: _suppliers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final s = _suppliers[idx];
        return PosCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(jsonString(s, 'name'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(
                      'Prazo: ${jsonInt(s, 'lead_time_days')}d · Mínimo: ${formatCents(jsonInt(s, 'min_order_cents'))} · Entrega: ${formatCents(jsonInt(s, 'delivery_fee_cents'))}',
                      style: const TextStyle(color: PosColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              PosStatusBadge(label: jsonBool(s, 'active', true) ? 'Ativo' : 'Inativo', tone: jsonBool(s, 'active', true) ? PosBadgeTone.success : PosBadgeTone.neutral),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPurchasesTab() {
    if (_purchases.isEmpty) {
      return const PosEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Sem compras registadas',
        message: 'As compras recebidas atualizam automaticamente stock e histórico de preços.',
      );
    }
    return ListView.separated(
      itemCount: _purchases.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final p = _purchases[idx];
        return PosCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${jsonString(p, 'supplier_name')} · ${jsonString(p, 'invoice_reference', 'Sem fatura')}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Total: ${formatCents(jsonInt(p, 'total_cents'))} · IVA: ${formatCents(jsonInt(p, 'vat_cents'))}', style: const TextStyle(color: PosColors.textSecondary)),
                  ],
                ),
              ),
              PosStatusBadge(label: jsonString(p, 'status'), tone: jsonString(p, 'status') == 'received' ? PosBadgeTone.success : PosBadgeTone.warning),
            ],
          ),
        );
      },
    );
  }
}
