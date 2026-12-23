import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/staff_session.dart';
import '../ui/staff_helpers.dart';

class KioskPage extends StatefulWidget {
  const KioskPage({super.key, required this.session, required this.monitor});
  final StaffSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<KioskPage> createState() => _KioskPageState();
}

class _KioskPageState extends State<KioskPage> {
  Map<String, dynamic>? _menu;
  Map<String, dynamic>? _restaurant;
  List<Map<String, dynamic>> _slots = [];
  String? _selectedSlot;
  String _lang = 'pt';
  String _category = '__all__';
  bool _loading = true;
  String? _error;
  final Map<String, int> _cart = {};
  final Map<String, Map<String, dynamic>> _products = {};
  Timer? _refreshTimer;

  PosApi get _api => widget.session.api;
  String? get _restaurantId => widget.session.selectedRestaurantId;

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (mounted && _menu != null) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    final id = _restaurantId;
    if (id == null) return;
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final detail = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id'),
      );
      final menu = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id/menu?type=takeaway'),
      );
      final slotsRaw = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id/pickup-slots'),
      );
      if (!mounted) return;
      final products = jsonMapList(menu['products']);
      setState(() {
        _restaurant = detail;
        _menu = menu;
        _products
          ..clear()
          ..addEntries(
            products.map((p) => MapEntry(jsonString(p, 'id'), p)),
          );
        _slots = jsonMapList(slotsRaw['slots'])
            .where((s) => jsonBool(s, 'available', true))
            .toList();
        if (_selectedSlot == null ||
            !_slots.any((s) => s['pickup_at'] == _selectedSlot)) {
          _selectedSlot = _slots.isEmpty ? null : _slots.first['pickup_at'] as String?;
        }
        _cart.removeWhere((pid, _) => !_products.containsKey(pid));
        _error = null;
        _loading = false;
      });
    } on PosApiException catch (e) {
      if (!mounted) return;
      if (silent) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  String _t(String pt, String en) => _lang == 'pt' ? pt : en;
  String _name(Map<String, dynamic> p) =>
      _lang == 'pt' ? jsonString(p, 'name_pt') : jsonString(p, 'name_en');
  String _desc(Map<String, dynamic> p) => _lang == 'pt'
      ? jsonString(p, 'description_pt')
      : jsonString(p, 'description_en');

  int get _cartCount => _cart.values.fold(0, (a, b) => a + b);
  int get _cartCents => _cart.entries.fold(
    0,
    (sum, e) => sum + (jsonInt(_products[e.key] ?? {}, 'price_cents') * e.value),
  );

  void _add(String productId) {
    final p = _products[productId];
    if (p == null || !jsonBool(p, 'available', true)) return;
    setState(() => _cart[productId] = (_cart[productId] ?? 0) + 1);
  }

  void _remove(String productId) {
    setState(() {
      final next = (_cart[productId] ?? 0) - 1;
      if (next <= 0) {
        _cart.remove(productId);
      } else {
        _cart[productId] = next;
      }
    });
  }

  String _photoUrl(String productId) =>
      '${_api.config.baseUrl}/api/v1/products/$productId/photo?size=thumb&source=published';

  Future<void> _checkout() async {
    if (_cart.isEmpty || _selectedSlot == null) return;
    final name = TextEditingController();
    final phone = TextEditingController();
    String? error;
    var submitting = false;
    String? submissionId;
    final done = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(_t('Confirmar pedido', 'Confirm order')),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                if (_selectedSlot != null)
                  Text(
                    '${_t('Recolha', 'Pickup')}: ${formatClock(_selectedSlot!)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: PosColors.darkNavy,
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: _t('Nome', 'Name'),
                  ),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: _t('Telemóvel', 'Phone'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _t(
                    'Total a pagar no restaurante: ${formatCents(_cartCents)}. Sem pagamento online.',
                    'Total to pay at the restaurant: ${formatCents(_cartCents)}. No online payment.',
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: PosColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(ctx),
              child: Text(_t('Cancelar', 'Cancel')),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (name.text.trim().isEmpty || phone.text.trim().length < 5) {
                        setLocal(
                          () => error = _t(
                            'Preencha o nome e um telemóvel válido.',
                            'Enter your name and a valid phone number.',
                          ),
                        );
                        return;
                      }
                      setLocal(() {
                        submitting = true;
                        error = null;
                      });
                      submissionId ??= generateUuid();
                      try {
                        final resp = jsonMap(
                          await _api.postJson(
                            '/api/v1/public/restaurants/$_restaurantId/takeaway-orders',
                            body: {
                              'submission_id': submissionId,
                              'customer_name': name.text.trim(),
                              'customer_phone': phone.text.trim(),
                              'pickup_at': _selectedSlot,
                              'notes': '',
                              'items': [
                                for (final e in _cart.entries)
                                  {
                                    'product_id': e.key,
                                    'quantity': e.value,
                                    'notes': '',
                                  },
                              ],
                            },
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx, resp);
                      } on PosApiException catch (e) {
                        setLocal(() {
                          submitting = false;
                          error = e.message;
                        });
                      }
                    },
              child: Text(_t('Enviar pedido', 'Submit order')),
            ),
          ],
        ),
      ),
    );
    if (done != null && mounted) {
      setState(() => _cart.clear());
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(_t('Pedido recebido', 'Order received')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_t('Referência', 'Reference')}: ${jsonString(done, 'reference')}',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                _t(
                  'Pague no restaurante ao levantar o pedido. Acompanhe o estado no ecrã ou junto ao balcão.',
                  'Pay at the restaurant when collecting your order. Track the status on screen or at the counter.',
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_t('Ok', 'OK')),
            ),
          ],
        ),
      );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final restId = _restaurantId;
    if (restId == null) {
      return const Center(child: Text('Sem restaurante'));
    }
    final rest = _restaurant ?? widget.session.selectedRestaurant ?? {};
    final name = _lang == 'pt'
        ? jsonString(rest, 'name')
        : (jsonString(rest, 'name_en').isEmpty
              ? jsonString(rest, 'name')
              : jsonString(rest, 'name_en'));
    final products = jsonMapList(_menu?['products']);
    final categories = jsonMapList(_menu?['categories']);
    final filtered = _category == '__all__'
        ? products
        : products
              .where((p) => jsonString(p, 'category_id') == _category)
              .toList();
    final takeawayStatus = jsonString(rest, 'takeaway_open_status');
    return Container(
      color: const Color(0xFFF6F7FB),
      child: Column(
        children: [
          Container(
            color: PosColors.darkNavy,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.touch_app_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? _t('Quiosque', 'Kiosk') : name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        _t('Encomenda para levar · pagamento no balcão', 'Takeaway ordering · pay at the counter'),
                        style: const TextStyle(
                          color: PosColors.textOnNavyMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                PosStatusBadge(
                  label: takeawayStatus == 'open'
                      ? _t('Takeaway aberto', 'Takeaway open')
                      : takeawayStatus == 'closed'
                      ? _t('Takeaway fechado', 'Takeaway closed')
                      : _t('Horário por confirmar', 'Hours to be confirmed'),
                  tone: takeawayStatus == 'open'
                      ? PosBadgeTone.success
                      : takeawayStatus == 'closed'
                      ? PosBadgeTone.error
                      : PosBadgeTone.neutral,
                ),
                const SizedBox(width: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'pt', label: Text('PT')),
                    ButtonSegment(value: 'en', label: Text('EN')),
                  ],
                  selected: {_lang},
                  onSelectionChanged: (v) => setState(() => _lang = v.first),
                ),
                const SizedBox(width: 10),
                PosConnectionIndicator(
                  status: widget.monitor.status,
                  compact: true,
                  onDark: true,
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: PosErrorMessage(message: _error!, onRetry: _load),
            ),
          if (categories.isNotEmpty)
            Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                    child: ChoiceChip(
                      label: Text(_t('Todos', 'All')),
                      selected: _category == '__all__',
                      onSelected: (_) => setState(() => _category = '__all__'),
                    ),
                  ),
                  for (final c in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                      child: ChoiceChip(
                        label: Text(
                          _lang == 'pt'
                              ? jsonString(c, 'name_pt')
                              : jsonString(c, 'name_en'),
                        ),
                        selected: _category == jsonString(c, 'id'),
                        onSelected: (_) => setState(
                          () => _category = jsonString(c, 'id'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (_loading && _menu == null)
            const Expanded(child: Center(child: PosLoadingIndicator()))
          else
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        _t('Sem produtos disponíveis.', 'No products available.'),
                        style: const TextStyle(color: PosColors.textSecondary),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 280,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _productCard(filtered[i]),
                    ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: PosColors.white,
              border: Border(top: BorderSide(color: PosColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t('Carrinho', 'Cart') + ': $_cartCount',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: PosColors.darkNavy,
                        ),
                      ),
                      Text(
                        formatCents(_cartCents),
                        style: const TextStyle(color: PosColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (_cart.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(_cart.clear),
                    child: Text(_t('Limpar', 'Clear')),
                  ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSlot,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _t('Hora de recolha', 'Pickup time'),
                      isDense: true,
                    ),
                    items: [
                      for (final s in _slots)
                        DropdownMenuItem(
                          value: s['pickup_at'] as String,
                          child: Text(jsonString(s, 'label')),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedSlot = v),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _cart.isEmpty || _selectedSlot == null
                      ? null
                      : _checkout,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text(_t('Continuar', 'Continue')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> p) {
    final id = jsonString(p, 'id');
    final available = jsonBool(p, 'available', true);
    final daily = jsonBool(p, 'daily_special');
    final qty = _cart[id] ?? 0;
    return PosCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (jsonBool(p, 'has_photo'))
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: Image.network(
                      _photoUrl(id),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: PosColors.background,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.local_dining_outlined,
                          size: 40,
                          color: PosColors.textMuted,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    color: PosColors.background,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.local_dining_outlined,
                      size: 40,
                      color: PosColors.textMuted,
                    ),
                  ),
                if (daily)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: PosStatusBadge(
                      label: _t('Especial do dia', 'Daily special'),
                      tone: PosBadgeTone.success,
                    ),
                  ),
                if (!available)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: Text(
                        _t('Indisponível', 'Unavailable'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name(p),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: PosColors.darkNavy,
                  ),
                ),
                if (_desc(p).isNotEmpty)
                  Text(
                    _desc(p),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                if (jsonStringList(p['allergens']).isNotEmpty)
                  Text(
                    _t('Alérgenos', 'Allergens') +
                        ': ${jsonStringList(p['allergens']).join(', ')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: PosColors.error,
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatCents(jsonInt(p, 'price_cents')),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: PosColors.darkNavy,
                        ),
                      ),
                    ),
                    if (qty > 0) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _remove(id),
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add_circle),
                        onPressed: available ? () => _add(id) : null,
                      ),
                    ] else
                      IconButton.filled(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add),
                        onPressed: available ? () => _add(id) : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
