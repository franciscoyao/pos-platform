import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../reports/report_exports.dart';
import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

typedef ReportFileSaver = Future<String> Function(String filename, List<int> bytes);

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.session, this.saveFile});

  final AdminSession session;
  final ReportFileSaver? saveFile;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> with AutoRefreshMixin<ReportsPage> {
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _timezoneCtrl = TextEditingController();

  String _restaurantId = '';
  Map<String, dynamic>? _report;
  Map<String, dynamic>? _analytics;
  bool _loading = true;
  bool _exporting = false;
  String? _error;
  int _loadSeq = 0;
  Map<String, String> _appliedQuery = const {};

  AdminSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _timezoneCtrl.dispose();
    super.dispose();
  }

  @override
  Future<void> autoRefresh() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    if (!mounted) return;
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final Map<String, String> query;
      if (silent) {
        query = _appliedQuery;
      } else {
        final next = <String, String>{};
        if (_restaurantId.isNotEmpty) next['restaurantId'] = _restaurantId;
        final from = _fromCtrl.text.trim();
        final to = _toCtrl.text.trim();
        final timezone = _timezoneCtrl.text.trim();
        if (from.isNotEmpty) next['from'] = from;
        if (to.isNotEmpty) next['to'] = to;
        if (timezone.isNotEmpty) next['timezone'] = timezone;
        query = next;
        _appliedQuery = next;
      }
      final data = await _session.api.getJson(
        '/api/v1/reports/sales',
        query: query.isEmpty ? null : query,
      );
      final analyticsData = await _session.api.getJson(
        '/api/v1/reports/analytics',
        query: query.isEmpty ? null : query,
      );
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _report = jsonMap(data);
        _analytics = jsonMap(analyticsData);
        _error = null;
      });
    } on PosApiException catch (error) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = error.message);
      }
    } catch (error) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = errorText(error));
      }
    } finally {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _export(String extension) async {
    final report = _report;
    if (report == null) return;
    setState(() => _exporting = true);
    try {
      final bytes = extension == 'csv'
          ? buildSalesReportCsvBytes(report)
          : buildSalesReportXlsxBytes(report);
      final filename = salesReportFilename(report, extension);
      final saver = widget.saveFile ?? saveBytes;
      final path = await saver(filename, bytes);
      if (mounted) {
        showSnack(context, '${extension.toUpperCase()} guardado em $path');
      }
    } catch (error) {
      if (mounted) showSnack(context, 'Falha ao exportar: ${errorText(error)}', error: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final activeRestaurants = _session.restaurants
        .where((r) => !jsonBool(r, 'archived'))
        .toList();
    final scopeValue = _restaurantId.isEmpty ||
            activeRestaurants.any((r) => jsonString(r, 'id') == _restaurantId)
        ? _restaurantId
        : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Relatórios',
            subtitle: report == null
                ? 'Vendas liquidadas, IVA, pagamentos e turnos'
                : '${reportScopeLabel(report)} · ${jsonString(report, 'from')} a ${jsonString(report, 'to')} · ${jsonString(report, 'timezone')} · ${jsonString(report, 'currency')}',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PosButton(
                  label: 'Exportar CSV',
                  icon: Icons.table_view_rounded,
                  variant: PosButtonVariant.secondary,
                  isLoading: _exporting,
                  onPressed: report == null ? null : () => _export('csv'),
                ),
                PosButton(
                  label: 'Exportar XLSX',
                  icon: Icons.grid_on_rounded,
                  isLoading: _exporting,
                  onPressed: report == null ? null : () => _export('xlsx'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _filterCard(activeRestaurants, scopeValue),
          const SizedBox(height: 16),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          if (_loading && report == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: PosLoadingIndicator(label: 'A carregar relatório…'),
            ),
          if (report != null) _reportContent(context, report),
          if (report != null &&
              _analytics != null &&
              _analyticsHasActivity(_analytics!)) ...[
            const SizedBox(height: 24),
            _analyticsContent(context, _analytics!),
          ],
        ],
      ),
    );
  }

  Widget _filterCard(
    List<Map<String, dynamic>> activeRestaurants,
    String scopeValue,
  ) {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filtros', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 250,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Restaurante'),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: scopeValue,
                      isDense: true,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Todos os restaurantes'),
                        ),
                        for (final r in activeRestaurants)
                          DropdownMenuItem(
                            value: jsonString(r, 'id'),
                            child: Text(
                              jsonString(r, 'name'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _loading
                          ? null
                          : (value) {
                              setState(() => _restaurantId = value ?? '');
                              _load();
                            },
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _fromCtrl,
                  decoration: const InputDecoration(
                    labelText: 'De (AAAA-MM-DD)',
                    hintText: 'Predefinido',
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _toCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Até (AAAA-MM-DD)',
                    hintText: 'Predefinido',
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _timezoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fuso horário (opcional)',
                    hintText: 'Europe/Lisbon',
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              PosButton(
                label: 'Aplicar filtros',
                icon: Icons.filter_alt_outlined,
                onPressed: _loading ? null : _load,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Sem datas, o período predefinido são os últimos 7 dias. Sem fuso horário, cada restaurante usa o seu próprio fuso.',
            style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _reportContent(BuildContext context, Map<String, dynamic> report) {
    final summary = jsonMap(report['summary']);
    final daily = jsonMapList(report['daily']);
    final restaurants = jsonMapList(report['by_restaurant']);
    final methods = jsonMapList(report['by_payment_method']);
    final vat = jsonMapList(report['vat_breakdown']);
    final shifts = jsonMapList(report['shifts']);
    final hasActivity = jsonInt(summary, 'gross_sales_cents') != 0 ||
        jsonInt(summary, 'discount_cents') != 0 ||
        jsonInt(summary, 'net_sales_cents') != 0 ||
        jsonInt(summary, 'payments_cents') != 0 ||
        jsonInt(summary, 'refunds_cents') != 0 ||
        jsonInt(summary, 'paid_bills') != 0 ||
        shifts.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 1200
                ? 5
                : (constraints.maxWidth > 760 ? 3 : (constraints.maxWidth > 480 ? 2 : 1));
            final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
            final cards = <Widget>[
              _metric('Vendas brutas', formatCents(jsonInt(summary, 'gross_sales_cents')), Icons.receipt_long_rounded),
              _metric('Descontos', formatCents(jsonInt(summary, 'discount_cents')), Icons.local_offer_outlined),
              _metric('Vendas líquidas', formatCents(jsonInt(summary, 'net_sales_cents')), Icons.euro_rounded),
              _metric('IVA', formatCents(jsonInt(summary, 'vat_cents')), Icons.percent_rounded),
              _metric('Pagamentos', formatCents(jsonInt(summary, 'payments_cents')), Icons.payments_rounded),
              _metric('Reembolsos', formatCents(jsonInt(summary, 'refunds_cents')), Icons.undo_rounded),
              _metric('Recebido líquido', formatCents(jsonInt(summary, 'net_received_cents')), Icons.account_balance_wallet_rounded),
              _metric('Contas pagas', '${jsonInt(summary, 'paid_bills')}', Icons.receipt_rounded),
              _metric('Ticket médio', formatCents(jsonInt(summary, 'average_ticket_cents')), Icons.analytics_rounded),
            ];
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [for (final c in cards) SizedBox(width: width, child: c)],
            );
          },
        ),
        const SizedBox(height: 16),
        if (!hasActivity)
          const PosCard(
            child: PosEmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'Sem vendas no período',
              message: 'Não existem vendas liquidadas nem turnos neste período. Ajuste os filtros ou registe pagamentos no POS. Não existem dados de demonstração.',
            ),
          )
        else ...[
          _chartCard(context, daily, jsonString(report, 'currency')),
          const SizedBox(height: 16),
          _dailyTableCard(context, daily),
          const SizedBox(height: 16),
          _restaurantTableCard(context, restaurants),
          const SizedBox(height: 16),
          _paymentCard(context, methods),
          const SizedBox(height: 16),
          _vatTableCard(context, vat),
          const SizedBox(height: 16),
          _shiftTableCard(context, shifts),
        ],
      ],
    );
  }

  Widget _metric(String label, String value, IconData icon) {
    return PosCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: PosColors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: PosColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: PosColors.textSecondary, fontSize: 12.5)),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartCard(
    BuildContext context,
    List<Map<String, dynamic>> daily,
    String currency,
  ) {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vendas líquidas por dia', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Valores em $currency · apenas contas pagas ou fechadas',
            style: const TextStyle(fontSize: 12, color: PosColors.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: daily.isEmpty
                ? const Center(child: Text('Sem dados diários', style: TextStyle(color: PosColors.textSecondary)))
                : _DailySalesChart(days: daily),
          ),
        ],
      ),
    );
  }

  Widget _dailyTableCard(BuildContext context, List<Map<String, dynamic>> daily) {
    return _tableCard(
      context,
      title: 'Detalhe diário',
      subtitle: 'Vendas brutas, descontos, IVA, pagamentos e reembolsos por dia local.',
      child: daily.isEmpty
          ? const Text('Sem linhas diárias.', style: TextStyle(color: PosColors.textSecondary))
          : _scrollableTable(
              DataTable(
                columnSpacing: 22,
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(label: Text('Data')),
                  DataColumn(label: Text('Bruto'), numeric: true),
                  DataColumn(label: Text('Desconto'), numeric: true),
                  DataColumn(label: Text('Líquido'), numeric: true),
                  DataColumn(label: Text('IVA'), numeric: true),
                  DataColumn(label: Text('Pagamentos'), numeric: true),
                  DataColumn(label: Text('Reembolsos'), numeric: true),
                  DataColumn(label: Text('Recebido'), numeric: true),
                  DataColumn(label: Text('Contas'), numeric: true),
                ],
                rows: [
                  for (final row in daily)
                    DataRow(cells: [
                      DataCell(Text(jsonString(row, 'date'))),
                      _moneyCell(row, 'gross_sales_cents'),
                      _moneyCell(row, 'discount_cents'),
                      _moneyCell(row, 'net_sales_cents'),
                      _moneyCell(row, 'vat_cents'),
                      _moneyCell(row, 'payments_cents'),
                      _moneyCell(row, 'refunds_cents'),
                      _moneyCell(row, 'net_received_cents'),
                      DataCell(Text('${jsonInt(row, 'paid_bills')}')),
                    ]),
                ],
              ),
            ),
    );
  }

  Widget _restaurantTableCard(BuildContext context, List<Map<String, dynamic>> rows) {
    return _tableCard(
      context,
      title: 'Por restaurante',
      subtitle: 'Cada restaurante usa o seu próprio fuso horário quando não é indicado um fuso.',
      child: rows.isEmpty
          ? const Text('Sem restaurantes no âmbito selecionado.', style: TextStyle(color: PosColors.textSecondary))
          : _scrollableTable(
              DataTable(
                columnSpacing: 22,
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(label: Text('Restaurante')),
                  DataColumn(label: Text('Fuso')),
                  DataColumn(label: Text('Bruto'), numeric: true),
                  DataColumn(label: Text('Desconto'), numeric: true),
                  DataColumn(label: Text('Líquido'), numeric: true),
                  DataColumn(label: Text('IVA'), numeric: true),
                  DataColumn(label: Text('Pagamentos'), numeric: true),
                  DataColumn(label: Text('Reembolsos'), numeric: true),
                  DataColumn(label: Text('Recebido'), numeric: true),
                  DataColumn(label: Text('Contas'), numeric: true),
                  DataColumn(label: Text('Ticket médio'), numeric: true),
                ],
                rows: [
                  for (final row in rows)
                    DataRow(cells: [
                      DataCell(Text(jsonString(row, 'restaurant_name'))),
                      DataCell(Text(jsonString(row, 'timezone'))),
                      _moneyCell(row, 'gross_sales_cents'),
                      _moneyCell(row, 'discount_cents'),
                      _moneyCell(row, 'net_sales_cents'),
                      _moneyCell(row, 'vat_cents'),
                      _moneyCell(row, 'payments_cents'),
                      _moneyCell(row, 'refunds_cents'),
                      _moneyCell(row, 'net_received_cents'),
                      DataCell(Text('${jsonInt(row, 'paid_bills')}')),
                      _moneyCell(row, 'average_ticket_cents'),
                    ]),
                ],
              ),
            ),
    );
  }

  Widget _paymentCard(BuildContext context, List<Map<String, dynamic>> methods) {
    return _tableCard(
      context,
      title: 'Métodos de pagamento',
      subtitle: 'Pagamentos recebidos menos reembolsos, por método.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (methods.isNotEmpty) _PaymentMethodBars(rows: methods),
          const SizedBox(height: 12),
          _scrollableTable(
            DataTable(
              columnSpacing: 22,
              headingRowHeight: 40,
              dataRowMinHeight: 40,
              dataRowMaxHeight: 46,
              columns: const [
                DataColumn(label: Text('Método')),
                DataColumn(label: Text('Pagamentos'), numeric: true),
                DataColumn(label: Text('Reembolsos'), numeric: true),
                DataColumn(label: Text('Líquido'), numeric: true),
              ],
              rows: [
                for (final row in methods)
                  DataRow(cells: [
                    DataCell(Text(reportPaymentMethodLabel(jsonString(row, 'method')))),
                    _moneyCell(row, 'payments_cents'),
                    _moneyCell(row, 'refunds_cents'),
                    _moneyCell(row, 'net_cents'),
                  ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vatTableCard(BuildContext context, List<Map<String, dynamic>> rows) {
    return _tableCard(
      context,
      title: 'IVA por taxa',
      subtitle: 'Repartição proporcional do total liquidado por taxa de IVA dos artigos.',
      child: rows.isEmpty
          ? const Text('Sem IVA em contas liquidadas.', style: TextStyle(color: PosColors.textSecondary))
          : _scrollableTable(
              DataTable(
                columnSpacing: 22,
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(label: Text('Taxa')),
                  DataColumn(label: Text('Base bruta'), numeric: true),
                  DataColumn(label: Text('IVA'), numeric: true),
                  DataColumn(label: Text('Líquido'), numeric: true),
                ],
                rows: [
                  for (final row in rows)
                    DataRow(cells: [
                      DataCell(Text('${(jsonInt(row, 'rate_bps') / 100).toStringAsFixed(2)}%')),
                      _moneyCell(row, 'gross_cents'),
                      _moneyCell(row, 'vat_cents'),
                      _moneyCell(row, 'net_cents'),
                    ]),
                ],
              ),
            ),
    );
  }

  Widget _shiftTableCard(BuildContext context, List<Map<String, dynamic>> shifts) {
    return _tableCard(
      context,
      title: 'Turnos',
      subtitle: 'Fecho esperado calculado a partir de vendas em dinheiro liquidadas, reembolsos em dinheiro e movimentos.',
      child: shifts.isEmpty
          ? const Text('Sem turnos neste período.', style: TextStyle(color: PosColors.textSecondary))
          : _scrollableTable(
              DataTable(
                columnSpacing: 20,
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(label: Text('Turno')),
                  DataColumn(label: Text('Restaurante')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Aberto')),
                  DataColumn(label: Text('Fechado')),
                  DataColumn(label: Text('Fundo'), numeric: true),
                  DataColumn(label: Text('Dinheiro'), numeric: true),
                  DataColumn(label: Text('Reemb. dinheiro'), numeric: true),
                  DataColumn(label: Text('Entradas'), numeric: true),
                  DataColumn(label: Text('Saídas'), numeric: true),
                  DataColumn(label: Text('Esperado'), numeric: true),
                  DataColumn(label: Text('Contado'), numeric: true),
                  DataColumn(label: Text('Diferença'), numeric: true),
                ],
                rows: [
                  for (final row in shifts)
                    DataRow(cells: [
                      DataCell(Text(shortId(jsonString(row, 'id')))),
                      DataCell(Text(jsonString(row, 'restaurant_name'))),
                      DataCell(Text(_shiftStatusLabel(jsonString(row, 'status')))),
                      DataCell(Text(_shortTimestamp(jsonString(row, 'opened_at')))),
                      DataCell(Text(_shortTimestamp(jsonString(row, 'closed_at')))),
                      _moneyCell(row, 'opening_float_cents'),
                      _moneyCell(row, 'cash_sales_cents'),
                      _moneyCell(row, 'cash_refunds_cents'),
                      _moneyCell(row, 'pay_in_cents'),
                      _moneyCell(row, 'pay_out_cents'),
                      _moneyCell(row, 'expected_closing_cents'),
                      _optionalMoneyCell(row, 'counted_closing_cents'),
                      _optionalMoneyCell(row, 'difference_cents'),
                    ]),
                ],
              ),
            ),
    );
  }

  Widget _tableCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: PosColors.textSecondary)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _scrollableTable(DataTable table) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: table,
      );

  DataCell _moneyCell(Map<String, dynamic> row, String key) =>
      DataCell(Text(formatCents(jsonInt(row, key))));

  DataCell _optionalMoneyCell(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return const DataCell(Text('—'));
    if (value is num) return DataCell(Text(formatCents(value)));
    return DataCell(Text('$value'));
  }

  Widget _analyticsContent(BuildContext context, Map<String, dynamic> analytics) {
    final topProducts = jsonMapList(analytics['top_products']);
    final hourly = jsonMapList(analytics['hourly']);
    final weekday = jsonMapList(analytics['weekday']);
    final channels = jsonMapList(analytics['channels']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Análise', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        const Text(
          'Padrões de venda das contas liquidadas no período selecionado.',
          style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
        ),
        const SizedBox(height: 16),
        _topProductsCard(context, topProducts),
        const SizedBox(height: 16),
        _hourlyCard(context, hourly),
        const SizedBox(height: 16),
        _weekdayCard(context, weekday),
        const SizedBox(height: 16),
        _channelCard(context, channels),
      ],
    );
  }

  Widget _topProductsCard(BuildContext context, List<Map<String, dynamic>> products) {
    return _tableCard(
      context,
      title: 'Produtos mais vendidos',
      subtitle: 'Quantidade e receita líquida dos artigos em contas liquidadas no período.',
      child: products.isEmpty
          ? const Text('Sem artigos vendidos no período.', style: TextStyle(color: PosColors.textSecondary))
          : _scrollableTable(
              DataTable(
                columnSpacing: 22,
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 46,
                columns: const [
                  DataColumn(label: Text('Artigo')),
                  DataColumn(label: Text('Quantidade'), numeric: true),
                  DataColumn(label: Text('Receita líquida'), numeric: true),
                ],
                rows: [
                  for (final row in products)
                    DataRow(cells: [
                      DataCell(Text(analyticsProductLabel(row))),
                      DataCell(Text('${jsonInt(row, 'quantity')}')),
                      _moneyCell(row, 'net_cents'),
                    ]),
                ],
              ),
            ),
    );
  }

  Widget _hourlyCard(BuildContext context, List<Map<String, dynamic>> hourly) {
    final values = [for (final row in hourly) jsonInt(row, 'net_cents')];
    final labels = [for (final row in hourly) '${jsonInt(row, 'hour')}'];
    final total = values.fold<int>(0, (sum, value) => sum + value);
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vendas por hora', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Receita líquida por hora local do dia · apenas contas pagas ou fechadas.',
            style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: total == 0
                ? const Center(child: Text('Sem vendas horárias', style: TextStyle(color: PosColors.textSecondary)))
                : _MiniBarChart(labels: labels, values: values, labelEvery: 3),
          ),
        ],
      ),
    );
  }

  Widget _weekdayCard(BuildContext context, List<Map<String, dynamic>> weekday) {
    final values = [for (final row in weekday) jsonInt(row, 'net_cents')];
    final labels = [for (final row in weekday) weekdayShortLabel(jsonInt(row, 'weekday'))];
    final total = values.fold<int>(0, (sum, value) => sum + value);
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vendas por dia da semana', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Receita líquida por dia da semana local · apenas contas pagas ou fechadas.',
            style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: total == 0
                ? const Center(child: Text('Sem vendas no período', style: TextStyle(color: PosColors.textSecondary)))
                : _MiniBarChart(labels: labels, values: values),
          ),
        ],
      ),
    );
  }

  Widget _channelCard(BuildContext context, List<Map<String, dynamic>> channels) {
    return _tableCard(
      context,
      title: 'Canal de venda',
      subtitle: 'Contas liquidadas por tipo de serviço, com ticket médio.',
      child: _scrollableTable(
        DataTable(
          columnSpacing: 22,
          headingRowHeight: 40,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 46,
          columns: const [
            DataColumn(label: Text('Canal')),
            DataColumn(label: Text('Contas'), numeric: true),
            DataColumn(label: Text('Receita líquida'), numeric: true),
            DataColumn(label: Text('Ticket médio'), numeric: true),
          ],
          rows: [
            for (final row in channels)
              DataRow(cells: [
                DataCell(Text(billTypeLabel(jsonString(row, 'type')))),
                DataCell(Text('${jsonInt(row, 'bills')}')),
                _moneyCell(row, 'net_cents'),
                _moneyCell(row, 'average_ticket_cents'),
              ]),
          ],
        ),
      ),
    );
  }
}

String _shiftStatusLabel(String status) {
  switch (status) {
    case 'open':
      return 'Aberto';
    case 'closed':
      return 'Fechado';
    default:
      return status;
  }
}

String _shortTimestamp(String raw) {
  if (raw.isEmpty) return '—';
  final normalized = raw.replaceFirst('T', ' ');
  final dot = normalized.indexOf('.');
  final noFraction = dot > 0 ? normalized.substring(0, dot) : normalized;
  return noFraction.endsWith('Z') ? noFraction.substring(0, noFraction.length - 1) : noFraction;
}

bool _analyticsHasActivity(Map<String, dynamic> analytics) {
  if (jsonMapList(analytics['top_products']).isNotEmpty) return true;
  for (final row in jsonMapList(analytics['hourly'])) {
    if (jsonInt(row, 'bills') != 0) return true;
  }
  for (final row in jsonMapList(analytics['channels'])) {
    if (jsonInt(row, 'bills') != 0) return true;
  }
  return false;
}

String analyticsProductLabel(Map<String, dynamic> row) {
  final pt = jsonString(row, 'name');
  if (pt.isNotEmpty) return pt;
  final en = jsonString(row, 'name_en');
  return en.isNotEmpty ? en : '—';
}

String weekdayShortLabel(int weekday) {
  switch (weekday) {
    case 0:
      return 'Dom';
    case 1:
      return 'Seg';
    case 2:
      return 'Ter';
    case 3:
      return 'Qua';
    case 4:
      return 'Qui';
    case 5:
      return 'Sex';
    case 6:
      return 'Sáb';
    default:
      return '$weekday';
  }
}

String billTypeLabel(String type) {
  switch (type) {
    case 'dine_in':
      return 'Sala';
    case 'takeaway':
      return 'Takeaway';
    default:
      return type;
  }
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart({required this.labels, required this.values, this.labelEvery = 1});

  final List<String> labels;
  final List<int> values;
  final int labelEvery;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => CustomPaint(
        size: Size(constraints.maxWidth, constraints.maxHeight),
        painter: _MiniBarPainter(labels: labels, values: values, labelEvery: labelEvery),
      ),
    );
  }
}

class _MiniBarPainter extends CustomPainter {
  _MiniBarPainter({required this.labels, required this.values, required this.labelEvery});

  final List<String> labels;
  final List<int> values;
  final int labelEvery;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0;
    const right = 8.0;
    const top = 14.0;
    const bottom = 26.0;
    final chartWidth = math.max(1.0, size.width - left - right);
    final chartHeight = math.max(1.0, size.height - top - bottom);
    final baseline = top + chartHeight;
    final gridPaint = Paint()
      ..color = PosColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = top + chartHeight * i / 2;
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
    }

    var maxValue = 0;
    for (final value in values) {
      if (value > maxValue) maxValue = value;
    }
    if (maxValue <= 0) maxValue = 1;

    final count = values.length;
    final slot = chartWidth / math.max(count, 1);
    final barWidth = math.min(34.0, math.max(3.0, slot * 0.62));
    final barPaint = Paint()..color = PosColors.blue;
    final zeroPaint = Paint()..color = PosColors.border;
    final every = labelEvery < 1 ? 1 : labelEvery;

    for (var i = 0; i < count; i++) {
      final value = values[i];
      final height = value <= 0 ? 0.0 : chartHeight * (value / maxValue);
      final centerX = left + slot * (i + 0.5);
      if (height <= 0) {
        canvas.drawRect(
          Rect.fromLTWH(centerX - barWidth / 2, baseline - 2, barWidth, 2),
          zeroPaint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              centerX - barWidth / 2,
              baseline - height,
              barWidth,
              height < 1 ? 1.0 : height,
            ),
            const Radius.circular(4),
          ),
          barPaint,
        );
      }

      if (i % every == 0 || i == count - 1) {
        final label = i < labels.length ? labels[i] : '';
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: const TextStyle(fontSize: 10, color: PosColors.textSecondary),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(maxWidth: math.max(slot, 30));
        var dx = centerX - painter.width / 2;
        if (dx < 0) dx = 0;
        if (dx + painter.width > size.width) dx = size.width - painter.width;
        painter.paint(canvas, Offset(dx, baseline + 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBarPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.labels != labels;
}

class _DailySalesChart extends StatelessWidget {
  const _DailySalesChart({required this.days});

  final List<Map<String, dynamic>> days;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => CustomPaint(
        size: Size(constraints.maxWidth, 210),
        painter: _DailySalesPainter(days),
      ),
    );
  }
}

class _DailySalesPainter extends CustomPainter {
  _DailySalesPainter(this.days);

  final List<Map<String, dynamic>> days;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 12.0;
    const right = 12.0;
    const top = 18.0;
    const bottom = 30.0;
    final chartWidth = math.max(1.0, size.width - left - right);
    final chartHeight = math.max(1.0, size.height - top - bottom);
    final baseline = top + chartHeight;
    final gridPaint = Paint()
      ..color = PosColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = top + chartHeight * i / 2;
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
    }

    var maxValue = 0;
    for (final day in days) {
      final value = jsonInt(day, 'net_sales_cents');
      if (value > maxValue) maxValue = value;
    }
    if (maxValue <= 0) maxValue = 1;

    final count = days.length;
    final slot = chartWidth / math.max(count, 1);
    final barWidth = math.min(30.0, math.max(3.0, slot * 0.58));
    final barPaint = Paint()..color = PosColors.blue;
    final zeroPaint = Paint()..color = PosColors.border;
    final labelStep = math.max(1, (count / 7).ceil());

    for (var i = 0; i < count; i++) {
      final day = days[i];
      final value = jsonInt(day, 'net_sales_cents');
      final height = value <= 0 ? 0.0 : chartHeight * (value / maxValue);
      final centerX = left + slot * (i + 0.5);
      final rect = Rect.fromLTWH(
        centerX - barWidth / 2,
        baseline - height,
        barWidth,
        height < 1 && value > 0 ? 1.0 : height,
      );
      if (height <= 0) {
        canvas.drawRect(
          Rect.fromLTWH(centerX - barWidth / 2, baseline - 2, barWidth, 2),
          zeroPaint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          barPaint,
        );
      }

      if (i % labelStep == 0 || i == count - 1) {
        final rawDate = jsonString(day, 'date');
        final label = rawDate.length >= 10 ? rawDate.substring(5) : rawDate;
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: const TextStyle(fontSize: 10, color: PosColors.textSecondary),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(maxWidth: math.max(slot, 34));
        var dx = centerX - painter.width / 2;
        if (dx < 0) dx = 0;
        if (dx + painter.width > size.width) dx = size.width - painter.width;
        painter.paint(canvas, Offset(dx, baseline + 8));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DailySalesPainter oldDelegate) => oldDelegate.days != days;
}

class _PaymentMethodBars extends StatelessWidget {
  const _PaymentMethodBars({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    var maxValue = 1;
    for (final row in rows) {
      final value = jsonInt(row, 'net_cents').abs();
      if (value > maxValue) maxValue = value;
    }
    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  reportPaymentMethodLabel(jsonString(row, 'method')),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 12,
                    color: PosColors.background,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: (jsonInt(row, 'net_cents').abs() / maxValue).clamp(0.0, 1.0),
                      child: Container(
                        color: jsonInt(row, 'net_cents') < 0 ? PosColors.error : PosColors.blue,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 92,
                child: Text(
                  formatCents(jsonInt(row, 'net_cents')),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
