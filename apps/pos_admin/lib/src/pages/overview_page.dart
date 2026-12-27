import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

/// Dashboard with live database counts and sales summary.
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key, required this.session, required this.monitor});

  final AdminSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> with AutoRefreshMixin<OverviewPage> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  String? _restaurantFilter;
  bool _filterInitialized = false;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _initFilter();
    widget.session.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    widget.session.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!_filterInitialized) _initFilter();
    if (mounted) _load();
  }

  void _initFilter() {
    _filterInitialized = true;
    _restaurantFilter = widget.session.selectedRestaurantId ?? '__all__';
  }

  @override
  Future<void> autoRefresh() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    if (!widget.session.isAuthenticated) return;
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final rest = _restaurantFilter == '__all__' ? null : _restaurantFilter;
      final data = await widget.session.api.getJson(
        '/api/v1/dashboard',
        query: rest == null ? null : {'restaurantId': rest},
      );
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _data = jsonMap(data);
        _error = null;
      });
    } on PosApiException catch (error) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final restaurants = widget.session.restaurants;
    String? selectedName;
    for (final r in restaurants) {
      if (jsonString(r, 'id') == _restaurantFilter) {
        selectedName = jsonString(r, 'name');
      }
    }
    final data = _data;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Dashboard',
            subtitle: _restaurantFilter == '__all__'
                ? 'Dados reais de todas as localizações'
                : (selectedName == null
                    ? 'Dados reais da localização selecionada'
                    : 'Dados reais de $selectedName'),
          ),
          const SizedBox(height: 12),
          if (restaurants.length > 1)
            DropdownButtonFormField<String>(
              initialValue: _restaurantFilter,
              decoration: const InputDecoration(
                labelText: 'Vista',
                isDense: true,
              ),
              items: [
                const DropdownMenuItem(
                  value: '__all__',
                  child: Text('Todas as localizações'),
                ),
                for (final r in restaurants)
                  DropdownMenuItem(
                    value: jsonString(r, 'id'),
                    child: Text(jsonString(r, 'name')),
                  ),
              ],
              onChanged: (v) {
                setState(() => _restaurantFilter = v ?? '__all__');
                _load();
              },
            ),
          const SizedBox(height: 16),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (_loading && data == null) const PosLoadingIndicator(label: 'A carregar dashboard…'),
          if (data != null) _dashboardContent(context, data),
        ],
      ),
    );
  }

  Widget _dashboardContent(BuildContext context, Map<String, dynamic> data) {
    final sales = jsonMap(data['sales']);
    final totalCents = jsonInt(sales, 'total_cents');
    final hasData = totalCents > 0 || jsonInt(data, 'active_orders') > 0 || jsonInt(sales, 'paid_bills') > 0 || jsonInt(data, 'total_tables') > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 1100 ? 4 : (constraints.maxWidth > 640 ? 2 : 1);
            final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
            final cards = <Widget>[
              _metric(context, 'Restaurantes', '${jsonInt(data, 'restaurant_count')}', Icons.storefront_rounded),
              _metric(context, 'Equipa ativa', '${jsonInt(data, 'active_staff_count')}', Icons.badge_rounded),
              _metric(context, 'Vendas', formatCents(totalCents), Icons.euro_rounded),
              _metric(context, 'Pedidos ativos', '${jsonInt(data, 'active_orders')}', Icons.receipt_long_rounded),
              _metric(context, 'Reservas futuras', '${jsonInt(data, 'upcoming_reservations')}', Icons.event_seat_rounded),
              _metric(context, 'Mesas ocupadas', '${jsonInt(data, 'occupied_tables')} / ${jsonInt(data, 'total_tables')}', Icons.table_restaurant_rounded),
              _metric(context, 'Cozinha ativa', '${jsonInt(data, 'kitchen_active_tickets')}', Icons.soup_kitchen_rounded),
              _metric(context, 'Cozinha atrasada', '${jsonInt(data, 'kitchen_delayed_tickets')} · ${jsonInt(data, 'kitchen_oldest_minutes')} min', Icons.timer_outlined),
              _metric(context, 'Turnos de caixa abertos', '${jsonInt(data, 'open_cash_shifts')} · ${formatCents(jsonInt(data, 'open_shift_cash_sales_cents'))}', Icons.point_of_sale_rounded),
              _metric(context, 'Fundo em caixa', formatCents(jsonInt(data, 'open_shift_float_cents')), Icons.account_balance_wallet_outlined),
              _metric(context, 'Pedidos por aceitar', '${jsonInt(data, 'pending_customer_orders')}', Icons.pending_actions_rounded),
              _metric(context, 'Takeaway prontos', '${jsonInt(data, 'ready_takeaway_orders')}', Icons.shopping_bag_outlined),
              _metric(context, 'IVA incluído', formatCents(jsonInt(sales, 'vat_cents')), Icons.percent_rounded),
              _metric(context, 'Pagamentos', formatCents(jsonInt(sales, 'payments_cents')), Icons.payments_rounded),
              _metric(context, 'Reembolsos', formatCents(jsonInt(sales, 'refunds_cents')), Icons.undo_rounded),
            ];
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [for (final c in cards) SizedBox(width: width, child: c)],
            );
          },
        ),
        const SizedBox(height: 20),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resumo de vendas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (!hasData)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Icon(Icons.insights_outlined, size: 40, color: PosColors.textMuted),
                      SizedBox(height: 8),
                      Text('Ainda sem vendas registadas', style: TextStyle(fontWeight: FontWeight.w600, color: PosColors.darkNavy)),
                      SizedBox(height: 4),
                      Text('Os valores aparecem aqui assim que existirem contas pagas. Não existem dados de demonstração.',
                          textAlign: TextAlign.center, style: TextStyle(color: PosColors.textSecondary)),
                    ],
                  ),
                )
              else
                Text('Contas pagas: ${jsonInt(sales, 'paid_bills')} · Total: ${formatCents(totalCents)} · IVA: ${formatCents(jsonInt(sales, 'vat_cents'))}')
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(BuildContext context, String label, String value, IconData icon) {
    return PosCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: PosColors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: PosColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: PosColors.textSecondary, fontSize: 12.5)),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
