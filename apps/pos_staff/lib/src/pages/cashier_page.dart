import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/staff_session.dart';
import '../ui/staff_helpers.dart';
import '../widgets/print_jobs_panel.dart';

class CashierPage extends StatefulWidget {
  const CashierPage({super.key, required this.session, required this.monitor});
  final StaffSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  int _tab = 0;
  int _billFilter = 0; // 0 open, 1 all
  final _search = TextEditingController();

  List<Map<String, dynamic>> _bills = [];
  bool _loadingBills = true;
  String? _billsError;
  String? _selectedBillId;
  Map<String, dynamic>? _detail;
  bool _loadingDetail = false;

  String _method = 'cash';
  final _amount = TextEditingController();
  final _tendered = TextEditingController();
  final _reference = TextEditingController();
  String _paymentKey = generateUuid();
  bool _paying = false;
  String? _payMessage;

  List<Map<String, dynamic>> _customerOrders = [];
  bool _loadingCustomerOrders = false;
  String? _customerOrdersError;

  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> _refunds = [];
  bool _loadingHistory = false;
  String? _historyError;

  Map<String, dynamic>? _currentShift;
  List<Map<String, dynamic>> _shifts = [];
  bool _loadingShift = true;
  String? _shiftError;

  bool _showPrint = false;

  String? get _restaurantId => widget.session.selectedRestaurantId;
  PosApi get _api => widget.session.api;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _loadBills();
    _loadShift();
    _loadCustomerOrders();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    _search.dispose();
    _amount.dispose();
    _tendered.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _onSession() {
    _selectedBillId = null;
    _detail = null;
    if (mounted) {
      _loadBills();
      _loadShift();
      _loadCustomerOrders();
    }
  }

  Future<void> _loadCustomerOrders() async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loadingCustomerOrders = true;
      _customerOrdersError = null;
    });
    try {
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/customer-orders?status=all',
      );
      if (!mounted) return;
      setState(() => _customerOrders = jsonMapList(raw));
    } on PosApiException catch (e) {
      if (mounted) setState(() => _customerOrdersError = e.message);
    } finally {
      if (mounted) setState(() => _loadingCustomerOrders = false);
    }
  }

  Future<void> _markCollected(Map<String, dynamic> order) async {
    try {
      await _api.postJson(
        '/api/v1/customer-orders/${order['id']}/collected',
        body: {},
      );
      await _loadCustomerOrders();
      await _loadBills(refreshDetail: false);
      if (mounted) {
        showSnack(
          context,
          'Pedido ${jsonString(order, 'reference')} entregue ao cliente.',
        );
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _loadBills({bool refreshDetail = true}) async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loadingBills = true;
      _billsError = null;
    });
    try {
      final status = _billFilter == 0 ? 'open' : 'all';
      final search = _search.text.trim();
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/bills?status=$status${search.isEmpty ? '' : '&search=${Uri.encodeQueryComponent(search)}'}',
      );
      if (!mounted) return;
      setState(() => _bills = jsonMapList(raw));
      if (refreshDetail && _selectedBillId != null && _detail != null)
        await _loadDetail(_selectedBillId!);
    } on PosApiException catch (e) {
      if (mounted) setState(() => _billsError = e.message);
    } finally {
      if (mounted) setState(() => _loadingBills = false);
    }
  }

  Future<void> _loadDetail(String billId) async {
    setState(() {
      _selectedBillId = billId;
      _loadingDetail = true;
    });
    try {
      final d = jsonMap(await _api.getJson('/api/v1/bills/$billId'));
      if (!mounted) return;
      setState(() {
        _detail = d;
        _payMessage = null;
        _resetPaymentForm();
      });
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  void _resetPaymentForm() {
    final d = _detail;
    _paymentKey = generateUuid();
    _tendered.clear();
    _reference.clear();
    if (d != null) {
      final remaining = jsonInt(d, 'remaining_cents');
      _amount.text = remaining > 0 ? formatCentsPlain(remaining) : '';
    } else {
      _amount.clear();
    }
  }

  Future<void> _loadHistory() async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loadingHistory = true;
      _historyError = null;
    });
    try {
      final results = await Future.wait([
        _api.getJson('/api/v1/restaurants/$rest/payments'),
        _api.getJson('/api/v1/restaurants/$rest/refunds'),
      ]);
      if (!mounted) return;
      setState(() {
        _payments = jsonMapList(results[0]);
        _refunds = jsonMapList(results[1]);
      });
    } on PosApiException catch (e) {
      if (mounted) setState(() => _historyError = e.message);
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _loadShift() async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loadingShift = true;
      _shiftError = null;
    });
    try {
      final results = await Future.wait([
        _api.getJson('/api/v1/restaurants/$rest/shifts/current'),
        _api.getJson('/api/v1/restaurants/$rest/shifts'),
      ]);
      if (!mounted) return;
      final currentRaw = jsonMap(results[0]);
      setState(() {
        _currentShift = currentRaw['shift'] == null
            ? null
            : jsonMap(currentRaw['shift']);
        _shifts = jsonMapList(results[1]);
      });
    } on PosApiException catch (e) {
      if (mounted) setState(() => _shiftError = e.message);
    } finally {
      if (mounted) setState(() => _loadingShift = false);
    }
  }

  // --- Payment actions -------------------------------------------------------

  Future<void> _addDiscount() async {
    final d = _detail;
    if (d == null) return;
    final amount = TextEditingController();
    final reason = TextEditingController();
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Adicionar desconto'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                labeledField(
                  label: 'Valor do desconto (€)',
                  controller: amount,
                  hint: '2.50',
                ),
                labeledField(
                  label: 'Motivo (obrigatório)',
                  controller: reason,
                  hint: 'Cliente habitual, erro de pedido…',
                ),
                const Text(
                  'O desconto é aplicado sobre o subtotal aberto e recalculado pelo servidor.',
                  style: TextStyle(
                    fontSize: 12,
                    color: PosColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final cents = parseCents(amount.text);
                if (cents == null || cents <= 0 || reason.text.trim().isEmpty) {
                  setLocal(() => error = 'Indique um valor válido e o motivo.');
                  return;
                }
                try {
                  final updated = jsonMap(
                    await _api.postJson(
                      '/api/v1/bills/${d['id']}/discounts',
                      body: {
                        'amount_cents': cents,
                        'reason': reason.text.trim(),
                      },
                    ),
                  );
                  if (!mounted) return;
                  setState(() {
                    _detail = updated;
                    _paymentKey = generateUuid();
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                  _loadBills();
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) showSnack(context, 'Desconto aplicado.');
  }

  Future<void> _removeDiscount(Map<String, dynamic> discount) async {
    final d = _detail;
    if (d == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Remover desconto',
      message:
          'Remover desconto de ${formatCents(jsonInt(discount, 'amount_cents'))}?',
      destructive: true,
      confirmLabel: 'Remover',
    );
    if (!ok) return;
    try {
      final updated = jsonMap(
        await _api.deleteJson(
          '/api/v1/bills/${d['id']}/discounts/${discount['id']}',
        ),
      );
      if (mounted) {
        setState(() {
          _detail = updated;
          _resetPaymentForm();
        });
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _splitByItems() async {
    final d = _detail;
    if (d == null) return;
    final items = jsonMapList(d['items']);
    final selected = <String>{};
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final total = items
              .where((it) => selected.contains(it['id']))
              .fold<int>(0, (s, it) => s + jsonInt(it, 'line_total_cents'));
          return AlertDialog(
            title: const Text('Dividir por itens'),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selecione os itens que vão ser pagos agora. O valor é limitado ao restante da conta.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: PosColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final it in items)
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: selected.contains(it['id']),
                        title: Text(
                          '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}',
                        ),
                        subtitle: Text(
                          formatCents(jsonInt(it, 'line_total_cents')),
                        ),
                        onChanged: (v) => setLocal(() {
                          if (v == true) {
                            selected.add(jsonString(it, 'id'));
                          } else {
                            selected.remove(jsonString(it, 'id'));
                          }
                        }),
                      ),
                    const Divider(),
                    Text(
                      'Selecionado: ${formatCents(total)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: total > 0 ? () => Navigator.pop(ctx, total) : null,
                child: const Text('Usar valor'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null && result > 0) {
      final remaining = jsonInt(d, 'remaining_cents');
      final amount = result > remaining ? remaining : result;
      setState(() {
        _amount.text = formatCentsPlain(amount);
        _paymentKey = generateUuid();
      });
    }
  }

  Future<void> _splitEqually() async {
    final d = _detail;
    if (d == null) return;
    final value = await promptText(
      context,
      title: 'Dividir igualmente',
      label: 'Número de pessoas',
      initial: '2',
    );
    if (value == null) return;
    final n = int.tryParse(value.trim());
    final remaining = jsonInt(d, 'remaining_cents');
    if (n == null || n < 2) {
      if (mounted)
        showSnack(context, 'Indique pelo menos 2 pessoas.', error: true);
      return;
    }
    final share = remaining ~/ n;
    if (share <= 0) {
      if (mounted)
        showSnack(
          context,
          'Valor restante insuficiente para dividir.',
          error: true,
        );
      return;
    }
    setState(() {
      _amount.text = formatCentsPlain(share);
      _paymentKey = generateUuid();
    });
  }

  Future<void> _splitByAmount() async {
    final value = await promptText(
      context,
      title: 'Dividir por valor',
      label: 'Valor a pagar agora (€)',
      initial: _amount.text.isEmpty ? '' : _amount.text,
    );
    if (value == null) return;
    final cents = parseCents(value);
    if (cents == null || cents <= 0) return;
    setState(() {
      _amount.text = formatCentsPlain(cents);
      _paymentKey = generateUuid();
    });
  }

  Future<void> _recordPayment() async {
    final d = _detail;
    if (d == null || _paying) return;
    final billId = jsonString(d, 'id');
    final cents = parseCents(_amount.text);
    final remaining = jsonInt(d, 'remaining_cents');
    if (cents == null || cents <= 0) {
      setState(() => _payMessage = 'Indique um valor válido.');
      return;
    }
    if (cents > remaining) {
      setState(
        () => _payMessage =
            'O valor excede o restante da conta (${formatCents(remaining)}).',
      );
      return;
    }
    int? tendered;
    if (_method == 'cash') {
      final tenderedText = _tendered.text.trim();
      final parsedTendered = tenderedText.isEmpty
          ? cents
          : parseCents(tenderedText);
      if (parsedTendered == null || parsedTendered < cents) {
        setState(
          () => _payMessage = 'O valor entregue em dinheiro tem de ser igual ou superior ao valor a pagar.',
        );
        return;
      }
      tendered = parsedTendered;
    }
    setState(() {
      _paying = true;
      _payMessage = null;
    });
    try {
      final updated = jsonMap(
        await _api.postJson(
          '/api/v1/bills/$billId/payments',
          body: {
            'idempotency_key': _paymentKey,
            'method': _method,
            'amount_cents': cents,
            'tendered_cents': tendered,
            'reference': _reference.text.trim(),
            'allocations': [],
          },
        ),
      );
      if (!mounted) return;
      setState(() {
        _detail = updated;
        _paying = false;
        _payMessage = jsonInt(updated, 'remaining_cents') == 0
            ? 'Conta totalmente paga. Pode fechar a conta e emitir o recibo (não fiscal).'
            : 'Pagamento parcial registado. Restante: ${formatCents(jsonInt(updated, 'remaining_cents'))}.';
        _resetPaymentForm();
      });
      await _loadBills(refreshDetail: false);
      _loadHistory();
      _loadShift();
      _loadCustomerOrders();
    } on PosApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _paying = false;
        _payMessage = e.isNetworkError || e.isTimeout
            ? 'Sem confirmação do servidor. Não feche a conta offline. Repita o registo: a mesma chave de idempotência evita pagamento duplicado.'
            : e.message;
      });
    }
  }

  Future<void> _closeBill() async {
    final d = _detail;
    if (d == null) return;
    if (jsonInt(d, 'remaining_cents') > 0) {
      if (mounted)
        showSnack(
          context,
          'A conta só pode ser fechada depois de totalmente paga.',
          error: true,
        );
      return;
    }
    try {
      final updated = jsonMap(
        await _api.postJson('/api/v1/bills/${d['id']}/close', body: {}),
      );
      if (!mounted) return;
      setState(() => _detail = updated);
      showSnack(context, 'Conta fechada.');
      await _loadBills();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _previewReceipt() async {
    final d = _detail;
    if (d == null) return;
    try {
      final rec = jsonMap(
        await _api.getJson('/api/v1/bills/${d['id']}/receipt'),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pré-visualização do recibo'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PosColors.white,
                  border: Border.all(color: PosColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Text(
                        jsonString(rec, 'restaurant_name'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (jsonString(rec, 'address').isNotEmpty)
                      Center(
                        child: Text(
                          jsonString(rec, 'address'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    if (jsonString(rec, 'phone').isNotEmpty)
                      Center(
                        child: Text(
                          'Tel: ${jsonString(rec, 'phone')}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'RECIBO (NÃO FISCAL)',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Documento de desenvolvimento',
                        style: TextStyle(
                          fontSize: 12,
                          color: PosColors.textSecondary,
                        ),
                      ),
                    ),
                    const Divider(),
                    if (jsonString(rec, 'order_type') == 'takeaway')
                      _kv(
                        'Tipo',
                        'Takeaway${rec['pickup_number'] != null ? ' Nº ${rec['pickup_number']}' : ''}',
                      )
                    else
                      _kv('Mesa', jsonString(rec, 'table_label')),
                    _kv('Fatura', shortId(jsonString(rec, 'bill_id'))),
                    _kv('Data', formatDateTime(rec['issued_at'])),
                    const Divider(),
                    for (final it in jsonMapList(rec['items'])) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name')}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            formatCents(jsonInt(it, 'line_total_cents')),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                      if (jsonString(it, 'modifiers').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Text(
                            jsonString(it, 'modifiers'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: PosColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                    const Divider(),
                    _kv(
                      'Subtotal',
                      formatCents(jsonInt(rec, 'subtotal_cents')),
                    ),
                    if (jsonInt(rec, 'discount_cents') > 0)
                      _kv(
                        'Desconto',
                        '-${formatCents(jsonInt(rec, 'discount_cents'))}',
                      ),
                    _kv('IVA incluído', formatCents(jsonInt(rec, 'vat_cents'))),
                    _kv(
                      'TOTAL',
                      formatCents(jsonInt(rec, 'total_cents')),
                      bold: true,
                    ),
                    _kv('Pago', formatCents(jsonInt(rec, 'paid_cents'))),
                    if (jsonMapList(rec['vat_breakdown']).isNotEmpty) ...[
                      const Divider(),
                      const Text(
                        'IVA',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      for (final v in jsonMapList(rec['vat_breakdown']))
                        _kv(
                          'Taxa ${jsonInt(v, 'rate_bps') / 100}% (base ${formatCents(jsonInt(v, 'net_cents'))})',
                          formatCents(jsonInt(v, 'vat_cents')),
                        ),
                    ],
                    if (jsonMapList(rec['payments']).isNotEmpty) ...[
                      const Divider(),
                      const Text(
                        'Pagamentos',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      for (final p in jsonMapList(rec['payments'])) ...[
                        _kv(
                          methodLabel(jsonString(p, 'method')),
                          formatCents(jsonInt(p, 'amount_cents')),
                        ),
                        if (jsonString(p, 'method') == 'cash' &&
                            p['tendered_cents'] != null)
                          _kv(
                            '  Entregue / Troco',
                            '${formatCents(jsonInt(p, 'tendered_cents'))} / ${formatCents(jsonInt(p, 'change_cents'))}',
                          ),
                        if (jsonString(p, 'reference').isNotEmpty)
                          Text(
                            '  Ref: ${jsonString(p, 'reference')}',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                      ],
                    ],
                    const Divider(),
                    const Center(
                      child: Text(
                        'Obrigado pela sua visita!',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Recibo não válido para efeitos fiscais.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: PosColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Estado fiscal: ${jsonString(rec, 'fiscal_status')} — emissão de fatura certificada pendente. ${jsonString(rec, 'disclaimer')}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Widget _kv(String k, String v, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            k,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          v,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
      ],
    ),
  );

  Future<void> _printReceipt() async {
    final d = _detail;
    if (d == null) return;
    try {
      await _api.postJson(
        '/api/v1/bills/${d['id']}/print',
        body: {'idempotency_key': generateUuid()},
      );
      if (!mounted) return;
      showSnack(context, 'Recibo (não fiscal) colocado na fila de impressão.');
      setState(() => _showPrint = true);
      await _processCashierPrinters();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _processCashierPrinters() async {
    final rest = _restaurantId;
    if (rest == null) return;
    try {
      final printers =
          jsonMapList(await _api.getJson('/api/v1/restaurants/$rest/printers'))
              .where(
                (p) =>
                    jsonString(p, 'station') == 'cashier' &&
                    jsonBool(p, 'enabled'),
              )
              .toList();
      if (printers.isEmpty) {
        if (mounted)
          showSnack(
            context,
            'Sem impressora de caixa ativa. O trabalho fica pendente na fila.',
            error: true,
          );
        return;
      }
      var printed = 0;
      for (final p in printers) {
        final worker = PrintWorker(
          api: _api,
          database: widget.session.database,
          restaurantId: rest,
          printerId: jsonString(p, 'id'),
          station: 'cashier',
        );
        final results = await worker.drain(maxJobs: 10);
        printed += results
            .where((r) => r.outcome == PrintCycleOutcome.printed)
            .length;
        for (final r in results) {
          if (r.outcome == PrintCycleOutcome.needsReview ||
              r.outcome == PrintCycleOutcome.failed) {
            if (mounted)
              showSnack(
                context,
                r.message ??
                    'Impressão por confirmar. Verifique antes de reimprimir.',
                error: true,
              );
          }
        }
      }
      if (printed > 0 && mounted)
        showSnack(context, '$printed trabalho(s) impresso(s).');
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
  }

  Future<void> _refundPayment() async {
    final d = _detail;
    if (d == null) return;
    final payments = jsonMapList(d['payments'])
        .where((p) => jsonInt(p, 'refundable_cents') > 0)
        .toList();
    if (payments.isEmpty) {
      if (mounted)
        showSnack(
          context,
          'Não há pagamentos com valor reembolsável.',
          error: true,
        );
      return;
    }
    var paymentId = jsonString(payments.first, 'id');
    final amount = TextEditingController(
      text: formatCentsPlain(jsonInt(payments.first, 'refundable_cents')),
    );
    final reason = TextEditingController();
    final authorized = TextEditingController();
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final selectedPayment =
              payments.where((p) => p['id'] == paymentId).firstOrNull ??
              payments.first;
          final refundable = jsonInt(selectedPayment, 'refundable_cents');
          return AlertDialog(
            title: const Text('Emitir reembolso'),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (error != null) PosErrorMessage(message: error!),
                    DropdownButtonFormField<String>(
                      value: paymentId,
                      decoration: const InputDecoration(labelText: 'Pagamento'),
                      items: [
                        for (final p in payments)
                          DropdownMenuItem(
                            value: jsonString(p, 'id'),
                            child: Text(
                              '${methodLabel(jsonString(p, 'method'))} · ${formatCents(jsonInt(p, 'amount_cents'))} · reembolsável ${formatCents(jsonInt(p, 'refundable_cents'))}',
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        setLocal(() {
                          paymentId = v ?? paymentId;
                          final next = payments
                              .where((p) => p['id'] == paymentId)
                              .firstOrNull;
                          if (next != null)
                            amount.text = formatCentsPlain(
                              jsonInt(next, 'refundable_cents'),
                            );
                        });
                      },
                    ),
                    labeledField(
                      label:
                          'Valor do reembolso (€, máx. ${formatCents(refundable)})',
                      controller: amount,
                    ),
                    labeledField(
                      label: 'Motivo (obrigatório)',
                      controller: reason,
                    ),
                    labeledField(
                      label: 'Autorizado por (responsável)',
                      controller: authorized,
                    ),
                    const Text(
                      'Reembolsos nunca excedem o valor pago. A autorização fica registada.',
                      style: TextStyle(
                        fontSize: 12,
                        color: PosColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: PosColors.error),
                onPressed: () async {
                  final cents = parseCents(amount.text);
                  if (cents == null || cents <= 0 || cents > refundable) {
                    setLocal(
                      () => error =
                          'Valor inválido ou superior ao reembolsável (${formatCents(refundable)}).',
                    );
                    return;
                  }
                  if (reason.text.trim().isEmpty ||
                      authorized.text.trim().isEmpty) {
                    setLocal(
                      () => error = 'Indique o motivo e quem autorizou.',
                    );
                    return;
                  }
                  try {
                    final updated = jsonMap(
                      await _api.postJson(
                        '/api/v1/bills/${d['id']}/refunds',
                        body: {
                          'idempotency_key': generateUuid(),
                          'payment_id': paymentId,
                          'amount_cents': cents,
                          'reason': reason.text.trim(),
                          'authorized_by': authorized.text.trim(),
                        },
                      ),
                    );
                    if (!mounted) return;
                    setState(() => _detail = updated);
                    if (ctx.mounted) Navigator.pop(ctx, true);
                    _loadBills();
                    _loadHistory();
                    _loadShift();
                  } on PosApiException catch (e) {
                    setLocal(() => error = e.message);
                  }
                },
                child: const Text('Emitir reembolso'),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && mounted) showSnack(context, 'Reembolso registado.');
  }

  // --- Shift actions ---------------------------------------------------------

  Future<void> _openShift() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final float = TextEditingController(text: '0.00');
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Abrir turno de caixa'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                labeledField(label: 'Fundo de maneio (€)', controller: float),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final cents = parseCents(float.text.isEmpty ? '0' : float.text);
                if (cents == null || cents < 0) {
                  setLocal(() => error = 'Valor inválido.');
                  return;
                }
                try {
                  await _api.postJson(
                    '/api/v1/restaurants/$rest/shifts',
                    body: {'opening_float_cents': cents},
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Abrir turno'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) _loadShift();
  }

  Future<void> _addMovement() async {
    final shift = _currentShift;
    if (shift == null) return;
    var type = 'pay_in';
    final amount = TextEditingController();
    final reason = TextEditingController();
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Movimento de caixa'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: const [
                    DropdownMenuItem(
                      value: 'pay_in',
                      child: Text('Entrada de dinheiro'),
                    ),
                    DropdownMenuItem(
                      value: 'pay_out',
                      child: Text('Saída de dinheiro'),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => type = v ?? 'pay_in'),
                ),
                labeledField(label: 'Valor (€)', controller: amount),
                labeledField(label: 'Motivo', controller: reason),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final cents = parseCents(amount.text);
                if (cents == null || cents <= 0) {
                  setLocal(() => error = 'Indique um valor válido.');
                  return;
                }
                try {
                  await _api.postJson(
                    '/api/v1/shifts/${shift['id']}/movements',
                    body: {
                      'movement_type': type,
                      'amount_cents': cents,
                      'reason': reason.text.trim(),
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Registar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) _loadShift();
  }

  @override
  Widget build(BuildContext context) {
    final rest = _restaurantId;
    if (rest == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosEmptyState(
          icon: Icons.point_of_sale_outlined,
          title: 'Sem restaurante',
          message: 'A sua conta não tem acesso a nenhum restaurante ativo.',
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1100;
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 20 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosPageHeader(
                title: 'Caixa',
                subtitle: 'Contas de mesa e takeaway, descontos, divisão, pagamentos presenciais, reembolsos, recibos não fiscais e turnos.',
                trailing: PosConnectionIndicator(
                  status: widget.monitor.status,
                  compact: true,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Contas'),
                    selected: _tab == 0,
                    onSelected: (_) => setState(() => _tab = 0),
                  ),
                  ChoiceChip(
                    label: const Text('Histórico'),
                    selected: _tab == 1,
                    onSelected: (_) {
                      setState(() => _tab = 1);
                      _loadHistory();
                    },
                  ),
                  ChoiceChip(
                    label: Text(
                      'Turno${_currentShift != null ? ' (aberto)' : ''}',
                    ),
                    selected: _tab == 2,
                    onSelected: (_) {
                      setState(() => _tab = 2);
                      _loadShift();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Takeaway online'),
                    selected: _tab == 3,
                    onSelected: (_) {
                      setState(() => _tab = 3);
                      _loadCustomerOrders();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_tab == 0)
                wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _billsColumn()),
                          const SizedBox(width: 14),
                          Expanded(flex: 3, child: _detailColumn()),
                        ],
                      )
                    : Column(
                        children: [
                          _billsColumn(),
                          const SizedBox(height: 12),
                          _detailColumn(),
                        ],
                      ),
              if (_tab == 1) _historyTab(),
              if (_tab == 2) _shiftTab(),
              if (_tab == 3) _customerOrdersTab(),
            ],
          ),
        );
      },
    );
  }

  Widget _billsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ChoiceChip(
              label: const Text('Abertas'),
              selected: _billFilter == 0,
              onSelected: (_) {
                setState(() => _billFilter = 0);
                _loadBills();
              },
            ),
            const SizedBox(width: 6),
            ChoiceChip(
              label: const Text('Todas'),
              selected: _billFilter == 1,
              onSelected: (_) {
                setState(() => _billFilter = 1);
                _loadBills();
              },
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Atualizar',
              onPressed: _loadBills,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Mesa, nº pedido/recolha, referência…',
                  isDense: true,
                ),
                onSubmitted: (_) => _loadBills(),
              ),
            ),
            IconButton(onPressed: _loadBills, icon: const Icon(Icons.search)),
          ],
        ),
        const SizedBox(height: 8),
        if (_loadingBills) const PosLoadingIndicator(),
        if (_billsError != null)
          PosErrorMessage(message: _billsError!, onRetry: _loadBills),
        if (!_loadingBills && _billsError == null && _bills.isEmpty)
          const PosCard(
            child: PosEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Sem contas',
              message: 'Não existem contas para os filtros selecionados.',
            ),
          ),
        for (final b in _bills)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PosCard(
              padding: const EdgeInsets.all(12),
              borderColor: b['id'] == _selectedBillId ? PosColors.blue : null,
              onTap: () => _loadDetail(jsonString(b, 'id')),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          jsonString(b, 'type') == 'takeaway'
                              ? 'Takeaway${b['pickup_number'] != null ? ' · Nº ${b['pickup_number']}' : ''}'
                              : 'Mesa ${jsonString(b, 'table_label', '—')}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      PosStatusBadge(
                        label: statusLabel(jsonString(b, 'status')),
                        tone: toneForStatus(jsonString(b, 'status')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total ${formatCents(jsonInt(b, 'total_cents'))} · Pago ${formatCents(jsonInt(b, 'paid_cents'))} · Em falta ${formatCents(jsonInt(b, 'remaining_cents'))}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${shortId(jsonString(b, 'id'))} · ${formatDateTime(b['created_at'])}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PosColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _detailColumn() {
    if (_selectedBillId == null) {
      return const PosCard(
        child: PosEmptyState(
          icon: Icons.point_of_sale_outlined,
          title: 'Selecione uma conta',
          message: 'Escolha uma conta à esquerda para ver os itens, aplicar descontos, dividir e registar pagamentos.',
        ),
      );
    }
    final d = _detail;
    if (d == null || _loadingDetail) {
      return const PosCard(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: PosLoadingIndicator(),
        ),
      );
    }
    final remaining = jsonInt(d, 'remaining_cents');
    final paid = remaining == 0 && jsonInt(d, 'total_cents') > 0;
    final status = jsonString(d, 'status');
    final canPay = status == 'open' && remaining > 0;
    final items = jsonMapList(d['items']);
    final discounts = jsonMapList(d['discounts']);
    final payments = jsonMapList(d['payments']);
    final refunds = jsonMapList(d['refunds']);
    final amountCents = parseCents(_amount.text);
    final tenderedCents = parseCents(_tendered.text);
    final change =
        _method == 'cash' &&
            amountCents != null &&
            tenderedCents != null &&
            tenderedCents >= amountCents
        ? tenderedCents - amountCents
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      jsonString(d, 'type') == 'takeaway'
                          ? 'Takeaway${d['pickup_number'] != null ? ' · Nº ${d['pickup_number']}' : ''}'
                          : 'Mesa ${jsonString(d, 'table_label', '—')}${jsonInt(d, 'guest_count') > 0 ? ' · ${jsonInt(d, 'guest_count')} hóspedes' : ''}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  PosStatusBadge(
                    label: statusLabel(status),
                    tone: toneForStatus(status),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Atualizar',
                    onPressed: () => _loadDetail(jsonString(d, 'id')),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              Text(
                'Conta ${shortId(jsonString(d, 'id'))} · aberta ${formatDateTime(d['created_at'])}',
                style: const TextStyle(
                  fontSize: 12,
                  color: PosColors.textMuted,
                ),
              ),
              const Divider(height: 22),
              Text('Itens', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              for (final it in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (jsonString(it, 'modifiers_text').isNotEmpty)
                              Text(
                                jsonString(it, 'modifiers_text'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PosColors.textSecondary,
                                ),
                              ),
                            Text(
                              'IVA ${jsonInt(it, 'vat_rate_bps') / 100}% · ${formatCents(jsonInt(it, 'vat_cents'))} · ${jsonString(it, 'station') == 'bar' ? 'Bar' : 'Cozinha'}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PosColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatCents(jsonInt(it, 'line_total_cents')),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 22),
              _kv('Subtotal', formatCents(jsonInt(d, 'subtotal_cents'))),
              if (jsonInt(d, 'discount_cents') > 0)
                _kv(
                  'Desconto',
                  '-${formatCents(jsonInt(d, 'discount_cents'))}',
                ),
              _kv('IVA incluído', formatCents(jsonInt(d, 'vat_cents'))),
              _kv('Total', formatCents(jsonInt(d, 'total_cents')), bold: true),
              _kv('Pago', formatCents(jsonInt(d, 'paid_cents'))),
              _kv('Em falta', formatCents(remaining), bold: true),
              if (discounts.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Descontos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final disc in discounts)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '-${formatCents(jsonInt(disc, 'amount_cents'))} · ${jsonString(disc, 'reason')}${jsonString(disc, 'created_by_name').isEmpty ? '' : ' (${jsonString(disc, 'created_by_name')})'}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      if (status == 'open')
                        IconButton(
                          tooltip: 'Remover desconto',
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => _removeDiscount(disc),
                        ),
                    ],
                  ),
              ],
              if (status == 'open') ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: PosButton(
                    label: 'Adicionar desconto',
                    icon: Icons.discount_outlined,
                    variant: PosButtonVariant.secondary,
                    size: PosButtonSize.medium,
                    onPressed: _addDiscount,
                  ),
                ),
              ],
              if (payments.isNotEmpty) ...[
                const Divider(height: 22),
                const Text(
                  'Pagamentos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final p in payments)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${methodLabel(jsonString(p, 'method'))} · ${formatCents(jsonInt(p, 'amount_cents'))}${jsonString(p, 'reference').isEmpty ? '' : ' · Ref: ${jsonString(p, 'reference')}'}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              if (jsonString(p, 'method') == 'cash' &&
                                  p['tendered_cents'] != null)
                                Text(
                                  'Entregue ${formatCents(jsonInt(p, 'tendered_cents'))} · Troco ${formatCents(jsonInt(p, 'change_cents'))}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: PosColors.textSecondary,
                                  ),
                                ),
                              if (jsonInt(p, 'refunded_cents') > 0)
                                Text(
                                  'Reembolsado ${formatCents(jsonInt(p, 'refunded_cents'))}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: PosColors.error,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          formatDateTime(p['created_at']),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PosColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (refunds.isNotEmpty) ...[
                const Divider(height: 22),
                const Text(
                  'Reembolsos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final r in refunds)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '-${formatCents(jsonInt(r, 'amount_cents'))} · ${jsonString(r, 'reason')} · autorizado por ${jsonString(r, 'authorized_by')}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PosColors.error,
                      ),
                    ),
                  ),
              ],
              if (_payMessage != null)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (paid ? PosColors.success : PosColors.blue)
                        .withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _payMessage!,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              if (paid) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PosButton(
                      label: 'Fechar conta',
                      icon: Icons.lock_outlined,
                      onPressed: _closeBill,
                    ),
                    PosButton(
                      label: 'Pré-visualizar recibo',
                      icon: Icons.receipt_long_outlined,
                      variant: PosButtonVariant.secondary,
                      onPressed: _previewReceipt,
                    ),
                    PosButton(
                      label: 'Imprimir recibo (não fiscal)',
                      icon: Icons.print_outlined,
                      variant: PosButtonVariant.secondary,
                      onPressed: _printReceipt,
                    ),
                  ],
                ),
              ],
              if (payments.any((p) => jsonInt(p, 'refundable_cents') > 0)) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: PosButton(
                    label: 'Emitir reembolso',
                    icon: Icons.undo_rounded,
                    variant: PosButtonVariant.danger,
                    size: PosButtonSize.medium,
                    onPressed: _refundPayment,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (canPay) ...[
          const SizedBox(height: 12),
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Registar pagamento',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: Text('Completo (${formatCents(remaining)})'),
                      selected: false,
                      onSelected: (_) => setState(() {
                        _amount.text = formatCentsPlain(remaining);
                        _paymentKey = generateUuid();
                      }),
                    ),
                    ActionChip(
                      label: const Text('Dividir por itens'),
                      onPressed: _splitByItems,
                    ),
                    ActionChip(
                      label: const Text('Dividir igualmente'),
                      onPressed: _splitEqually,
                    ),
                    ActionChip(
                      label: const Text('Dividir por valor'),
                      onPressed: _splitByAmount,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in const ['cash', 'card', 'mb_way'])
                      ChoiceChip(
                        label: Text(methodLabel(m)),
                        selected: _method == m,
                        onSelected: (_) => setState(() {
                          _method = m;
                          _paymentKey = generateUuid();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: labeledField(
                        label: 'Valor a pagar (€)',
                        controller: _amount,
                        hint: formatCentsPlain(remaining),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: labeledField(
                        label: jsonString(d, 'type') == 'takeaway'
                            ? 'Referência pedido/recolha'
                            : 'Referência mesa/pedido',
                        controller: _reference,
                        hint: 'Opcional',
                      ),
                    ),
                  ],
                ),
                if (_method == 'cash') ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Dinheiro entregue (€)',
                          controller: _tendered,
                          hint: _amount.text.isEmpty ? '0.00' : _amount.text,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final quick in const [10, 20, 50])
                                ActionChip(
                                  label: Text('€$quick'),
                                  onPressed: () => setState(() {
                                    _tendered.text = '$quick.00';
                                    _paymentKey = generateUuid();
                                  }),
                                ),
                              ActionChip(
                                label: const Text('Exato'),
                                onPressed: () => setState(() {
                                  _tendered.text = _amount.text;
                                  _paymentKey = generateUuid();
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (change != null)
                    _kv('Troco', formatCents(change), bold: true),
                  const SizedBox(height: 4),
                ],
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Pagamentos presenciais apenas: dinheiro, terminal de cartão (registo manual) ou MB Way. Não são recolhidos dados de cartão nem efetuados pagamentos online. A conta só fecha após confirmação do servidor; nunca finalize contas offline.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ),
                Row(
                  children: [
                    PosButton(
                      label: 'Registar pagamento',
                      icon: Icons.payments_outlined,
                      isLoading: _paying,
                      onPressed: _paying ? null : _recordPayment,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Chave: ${shortId(_paymentKey)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: PosColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        PosCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Impressão local (Caixa)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _showPrint = !_showPrint),
                    icon: Icon(
                      _showPrint ? Icons.expand_less : Icons.expand_more,
                    ),
                    label: Text(_showPrint ? 'Ocultar' : 'Mostrar'),
                  ),
                ],
              ),
              if (_showPrint)
                PrintJobsPanel(session: widget.session, station: 'cashier'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _customerOrdersTab() {
    if (_loadingCustomerOrders && _customerOrders.isEmpty)
      return const PosLoadingIndicator();
    if (_customerOrdersError != null && _customerOrders.isEmpty) {
      return PosErrorMessage(
        message: _customerOrdersError!,
        onRetry: _loadCustomerOrders,
      );
    }
    final active = _customerOrders
        .where(
          (o) => ![
            'collected',
            'rejected',
            'cancelled',
          ].contains(jsonString(o, 'status')),
        )
        .toList();
    final history = _customerOrders
        .where(
          (o) => [
            'collected',
            'rejected',
            'cancelled',
          ].contains(jsonString(o, 'status')),
        )
        .toList();
    final knownIds = {
      ...active.map((o) => jsonString(o, 'id')),
      ...history.map((o) => jsonString(o, 'id')),
    };
    final others = _customerOrders
        .where((o) => !knownIds.contains(jsonString(o, 'id')))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pedidos takeaway online (${active.length} ativos)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Atualizar',
              onPressed: _loadCustomerOrders,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const Text(
          'Pague a conta na área "Contas" e depois marque o pedido como recolhido. A cobrança é sempre presencial.',
          style: TextStyle(fontSize: 12.5, color: PosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        if (others.isEmpty && active.isEmpty && history.isEmpty)
          const PosCard(
            child: PosEmptyState(
              icon: Icons.takeout_dining_outlined,
              title: 'Sem pedidos online',
              message:
                  'Ainda não existem pedidos submetidos pelo site do cliente.',
            ),
          ),
        for (final group in [
          ('Ativos', others),
          ('Por recolher', active),
          ('Histórico', history),
        ]) ...[
          if (group.$2.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6, top: 4),
              child: Text(
                group.$1,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: PosColors.darkNavy,
                ),
              ),
            ),
            for (final o in group.$2)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _customerOrderCard(o),
              ),
          ],
        ],
      ],
    );
  }

  Widget _customerOrderCard(Map<String, dynamic> o) {
    final status = jsonString(o, 'status');
    final items = jsonMapList(o['items']);
    final billTotal = jsonInt(o, 'bill_total_cents');
    final billPaid = jsonInt(o, 'bill_paid_cents');
    final paid = billTotal > 0 && billPaid >= billTotal;
    final canCollect = ['accepted', 'preparing', 'ready'].contains(status);
    final pickup = o['pickup_number'];
    return PosCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${jsonString(o, 'reference')} · ${jsonString(o, 'customer_name')}${pickup != null ? ' · Nº $pickup' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              PosStatusBadge(
                label: statusLabel(status),
                tone: toneForStatus(status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${jsonString(o, 'customer_phone')} · Recolha ${formatDateTime(o['pickup_at'])} · Total ${formatCents(jsonInt(o, 'total_cents'))}',
            style: const TextStyle(
              fontSize: 12.5,
              color: PosColors.textSecondary,
            ),
          ),
          if (jsonString(o, 'customer_email').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                jsonString(o, 'customer_email'),
                style: const TextStyle(
                  fontSize: 12,
                  color: PosColors.textSecondary,
                ),
              ),
            ),
          if (jsonString(o, 'notes').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'NOTA: ${jsonString(o, 'notes')}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (jsonString(o, 'rejection_reason').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Motivo: ${jsonString(o, 'rejection_reason')}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: PosColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 6),
          for (final it in items)
            Text(
              '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}${jsonString(it, 'notes').isNotEmpty ? ' — ${jsonString(it, 'notes')}' : ''}',
              style: const TextStyle(fontSize: 13),
            ),
          if (jsonString(o, 'bill_id').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Conta: total ${formatCents(billTotal)} · pago ${formatCents(billPaid)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: paid ? PosColors.success : PosColors.warning,
              ),
            ),
          ],
          if (canCollect) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!paid)
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Text(
                      'Aguarda pagamento total na conta',
                      style: TextStyle(
                        fontSize: 12,
                        color: PosColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: paid ? () => _markCollected(o) : null,
                  icon: const Icon(Icons.shopping_bag_rounded, size: 18),
                  label: const Text('Marcar recolhido'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _historyTab() {
    if (_loadingHistory) return const PosLoadingIndicator();
    if (_historyError != null)
      return PosErrorMessage(message: _historyError!, onRetry: _loadHistory);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pagamentos (${_payments.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: _loadHistory,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (_payments.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Sem pagamentos registados.',
              style: TextStyle(color: PosColors.textSecondary),
            ),
          )
        else
          for (final p in _payments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PosCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${methodLabel(jsonString(p, 'method'))} · ${formatCents(jsonInt(p, 'amount_cents'))}${jsonString(p, 'table_label').isNotEmpty ? ' · Mesa ${jsonString(p, 'table_label')}' : ''}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${formatDateTime(p['created_at'])}${jsonString(p, 'created_by_name').isEmpty ? '' : ' · ${jsonString(p, 'created_by_name')}'}${jsonString(p, 'reference').isEmpty ? '' : ' · Ref: ${jsonString(p, 'reference')}'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: PosColors.textSecondary,
                            ),
                          ),
                          if (jsonInt(p, 'refunded_cents') > 0)
                            Text(
                              'Reembolsado ${formatCents(jsonInt(p, 'refunded_cents'))} · reembolsável ${formatCents(jsonInt(p, 'refundable_cents'))}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PosColors.error,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (jsonString(p, 'method') == 'cash' &&
                        p['tendered_cents'] != null)
                      Text(
                        'Entregue ${formatCents(jsonInt(p, 'tendered_cents'))}\nTroco ${formatCents(jsonInt(p, 'change_cents'))}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: PosColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 16),
        Text(
          'Reembolsos (${_refunds.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        if (_refunds.isEmpty)
          const Text(
            'Sem reembolsos registados.',
            style: TextStyle(color: PosColors.textSecondary),
          )
        else
          for (final r in _refunds)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PosCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatCents(jsonInt(r, 'amount_cents'))} · ${jsonString(r, 'reason')}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: PosColors.error,
                      ),
                    ),
                    Text(
                      '${formatDateTime(r['created_at'])} · autorizado por ${jsonString(r, 'authorized_by')}${jsonString(r, 'created_by_name').isEmpty ? '' : ' · registado por ${jsonString(r, 'created_by_name')}'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: PosColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _shiftTab() {
    if (_loadingShift) return const PosLoadingIndicator();
    if (_shiftError != null)
      return PosErrorMessage(message: _shiftError!, onRetry: _loadShift);
    final shift = _currentShift;
    final summary = shift == null
        ? <String, dynamic>{}
        : jsonMap(shift['summary']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shift == null)
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Turno de caixa fechado',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Abra um turno com o fundo de maneio para registar vendas em dinheiro, movimentos e fecho.',
                  style: TextStyle(color: PosColors.textSecondary),
                ),
                const SizedBox(height: 12),
                PosButton(
                  label: 'Abrir turno',
                  icon: Icons.lock_open_rounded,
                  onPressed: _openShift,
                ),
              ],
            ),
          )
        else
          PosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Turno aberto · ${jsonString(shift, 'opened_by_name')}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    PosStatusBadge(label: 'Aberto', tone: PosBadgeTone.success),
                  ],
                ),
                Text(
                  'Aberto em ${formatDateTime(shift['opened_at'])}${jsonString(shift, 'notes').isEmpty ? '' : ' · ${jsonString(shift, 'notes')}'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PosColors.textSecondary,
                  ),
                ),
                const Divider(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _summaryTile(
                      'Fundo inicial',
                      jsonInt(
                        summary,
                        'opening_float_cents',
                        jsonInt(shift, 'opening_float_cents'),
                      ),
                    ),
                    _summaryTile(
                      'Vendas em dinheiro',
                      jsonInt(summary, 'cash_sales_cents'),
                    ),
                    _summaryTile(
                      'Reembolsos em dinheiro',
                      jsonInt(summary, 'cash_refunds_cents'),
                    ),
                    _summaryTile('Entradas', jsonInt(summary, 'pay_in_cents')),
                    _summaryTile('Saídas', jsonInt(summary, 'pay_out_cents')),
                    _summaryTile(
                      'Esperado em caixa',
                      jsonInt(summary, 'expected_closing_cents'),
                      highlight: true,
                    ),
                  ],
                ),
                if (jsonMapList(shift['movements']).isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Movimentos',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  for (final m in jsonMapList(shift['movements']))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        '${jsonString(m, 'movement_type') == 'pay_in' ? 'Entrada' : 'Saída'} · ${formatCents(jsonInt(m, 'amount_cents'))}${jsonString(m, 'reason').isEmpty ? '' : ' · ${jsonString(m, 'reason')}'} · ${formatDateTime(m['created_at'])}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    PosButton(
                      label: 'Movimento de caixa',
                      icon: Icons.swap_vert,
                      variant: PosButtonVariant.secondary,
                      onPressed: _addMovement,
                    ),
                    PosButton(
                      label: 'Fechar turno',
                      icon: Icons.lock_outlined,
                      onPressed: _showCloseShiftDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                'Histórico de turnos (${_shifts.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(onPressed: _loadShift, icon: const Icon(Icons.refresh)),
          ],
        ),
        const SizedBox(height: 6),
        if (_shifts.isEmpty)
          const Text(
            'Sem turnos registados.',
            style: TextStyle(color: PosColors.textSecondary),
          )
        else
          for (final s in _shifts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PosCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${formatDateTime(s['opened_at'])} · ${jsonString(s, 'opened_by_name')}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        PosStatusBadge(
                          label: jsonString(s, 'status') == 'open'
                              ? 'Aberto'
                              : 'Fechado',
                          tone: jsonString(s, 'status') == 'open'
                              ? PosBadgeTone.success
                              : PosBadgeTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fundo ${formatCents(jsonInt(s, 'opening_float_cents'))} · Esperado ${s['expected_closing_cents'] == null ? '—' : formatCents(jsonInt(s, 'expected_closing_cents'))} · Contado ${s['counted_closing_cents'] == null ? '—' : formatCents(jsonInt(s, 'counted_closing_cents'))} · Diferença ${s['difference_cents'] == null ? '—' : formatCents(jsonInt(s, 'difference_cents'))}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    if (jsonString(s, 'closed_by_name').isNotEmpty)
                      Text(
                        'Fechado por ${jsonString(s, 'closed_by_name')} em ${formatDateTime(s['closed_at'])}${jsonString(s, 'notes').isEmpty ? '' : ' · ${jsonString(s, 'notes')}'}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: PosColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _summaryTile(String label, int cents, {bool highlight = false}) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight
            ? PosColors.blue.withValues(alpha: 0.08)
            : PosColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight
              ? PosColors.blue.withValues(alpha: 0.4)
              : PosColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: PosColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatCents(cents),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: highlight ? PosColors.blue : PosColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCloseShiftDialog() async {
    final shift = _currentShift;
    if (shift == null) return;
    final summary = jsonMap(shift['summary']);
    final expected = jsonInt(
      summary,
      'expected_closing_cents',
      jsonInt(shift, 'opening_float_cents'),
    );
    final counted = TextEditingController(text: formatCentsPlain(expected));
    final notes = TextEditingController();
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final countedCents = parseCents(counted.text);
          final diff = countedCents == null ? null : countedCents - expected;
          return AlertDialog(
            title: const Text('Fechar turno de caixa'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  _kv('Esperado em caixa', formatCents(expected), bold: true),
                  labeledField(
                    label: 'Dinheiro contado (€)',
                    controller: counted,
                  ),
                  if (diff != null)
                    _kv('Diferença', formatCents(diff), bold: true),
                  labeledField(
                    label: 'Notas (opcional)',
                    controller: notes,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  if (countedCents == null || countedCents < 0) {
                    setLocal(() => error = 'Valor contado inválido.');
                    return;
                  }
                  try {
                    await _api.postJson(
                      '/api/v1/shifts/${shift['id']}/close',
                      body: {
                        'counted_closing_cents': countedCents,
                        'notes': notes.text.trim(),
                      },
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  } on PosApiException catch (e) {
                    setLocal(() => error = e.message);
                  }
                },
                child: const Text('Fechar turno'),
              ),
            ],
          );
        },
      ),
    );
    if (ok == true) _loadShift();
  }
}
