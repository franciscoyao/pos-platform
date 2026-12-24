import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/staff_session.dart';
import '../ui/staff_helpers.dart';

class _BasketItem {
  _BasketItem({
    required this.productId,
    required this.name,
    required this.station,
    required this.unitBaseCents,
    required this.modifiersCents,
    required this.quantity,
    required this.course,
    required this.notes,
    required this.optionIds,
    required this.modifierNames,
  });

  final String productId;
  final String name;
  final String station;
  final int unitBaseCents;
  final int modifiersCents;
  int quantity;
  String course;
  String notes;
  final List<String> optionIds;
  final List<String> modifierNames;

  int get unitCents => unitBaseCents + modifiersCents;
  int get lineTotal => unitCents * quantity;

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'name': name,
    'station': station,
    'unit_base_cents': unitBaseCents,
    'modifiers_cents': modifiersCents,
    'quantity': quantity,
    'course': course,
    'notes': notes,
    'option_ids': optionIds,
    'modifier_names': modifierNames,
  };

  static _BasketItem fromJson(Map<String, dynamic> map) => _BasketItem(
    productId: jsonString(map, 'product_id'),
    name: jsonString(map, 'name'),
    station: jsonString(map, 'station', 'kitchen'),
    unitBaseCents: jsonInt(map, 'unit_base_cents'),
    modifiersCents: jsonInt(map, 'modifiers_cents'),
    quantity: jsonInt(map, 'quantity', 1),
    course: jsonString(map, 'course'),
    notes: jsonString(map, 'notes'),
    optionIds: jsonStringList(map['option_ids']),
    modifierNames: jsonStringList(map['modifier_names']),
  );
}

class WaiterPage extends StatefulWidget {
  const WaiterPage({super.key, required this.session, required this.monitor});
  final StaffSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<WaiterPage> createState() => _WaiterPageState();
}

class _WaiterPageState extends State<WaiterPage> {
  List<Map<String, dynamic>> _floorZones = [];
  List<Map<String, dynamic>> _pendingQrOrders = [];
  List<Map<String, dynamic>> _reservations = [];
  List<Map<String, dynamic>> _menus = [];
  List<Map<String, dynamic>> _modifierGroups = [];
  bool _loadingFloor = true;
  bool _loadingMenu = true;
  bool _offline = false;
  String? _floorError;
  String? _menuError;

  String? _sessionId;
  Map<String, dynamic>? _sessionDetail;
  bool _takeawayMode = false;
  String? _categoryId;
  String _search = '';

  final List<_BasketItem> _basket = [];
  String? _basketSubmissionId;
  String? _basketStatus;
  String? _basketError;
  String _basketKey = '';
  bool _sending = false;

  List<Map<String, dynamic>> _submissions = [];
  StreamSubscription<List<LocalDraft>>? _subs;
  Timer? _floorTimer;
  bool _loadingSession = false;

  String? get _restaurantId => widget.session.selectedRestaurantId;
  PosApi get _api => widget.session.api;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    widget.monitor.addListener(_onMonitor);
    _subs = widget.session.database.watchDrafts(draftType: 'submission').listen(
      (rows) {
        if (!mounted) return;
        setState(() {
          _submissions = rows
              .map((r) {
                try {
                  return jsonMap(jsonDecode(r.payload));
                } catch (_) {
                  return <String, dynamic>{};
                }
              })
              .where((e) => e.isNotEmpty)
              .toList();
        });
      },
    );
    _reloadAll();
    _floorTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _loadingFloor) return;
      if (widget.monitor.status != ApiConnectionStatus.online) return;
      _loadFloor(silent: true);
      _loadPendingQrOrders();
      _loadReservations();
    });
  }

  @override
  void dispose() {
    _floorTimer?.cancel();
    _subs?.cancel();
    widget.session.removeListener(_onSession);
    widget.monitor.removeListener(_onMonitor);
    super.dispose();
  }

  void _onSession() {
    if (mounted) _reloadAll();
  }

  void _onMonitor() {
    if (mounted &&
        widget.monitor.status == ApiConnectionStatus.online &&
        _offline) {
      _reloadAll();
    }
  }

  Future<void> _reloadAll() async {
    await Future.wait([
      _loadFloor(),
      _loadMenuData(),
      _loadPendingQrOrders(),
      _loadReservations(),
    ]);
  }

  Future<void> _loadReservations() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final now = DateTime.now();
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    try {
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/reservations',
        query: {
          'from': fmt(now),
          'to': fmt(now.add(const Duration(days: 1))),
        },
      );
      if (!mounted) return;
      final rows = jsonMapList(raw)
          .where(
            (r) =>
                jsonString(r, 'status') == 'pending' ||
                jsonString(r, 'status') == 'confirmed',
          )
          .toList();
      setState(() => _reservations = rows);
    } on PosApiException {
      // Reservations are best-effort on the floor screen; floor load surfaces connectivity.
    }
  }

  Future<void> _confirmReservation(Map<String, dynamic> r) async {
    try {
      await _api.postJson('/api/v1/reservations/${r['id']}/confirm', body: {});
      await _loadReservations();
      if (mounted) {
        showSnack(context, 'Reserva ${jsonString(r, 'reference')} confirmada.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _seatReservation(Map<String, dynamic> r) async {
    final ok = await confirmDialog(
      context,
      title: 'Sentar reserva',
      message:
          'Abrir mesa para ${jsonString(r, 'customer_name')} (${jsonInt(r, 'party_size')} pessoas)?',
      confirmLabel: 'Sentar',
    );
    if (!ok) return;
    try {
      final updated = jsonMap(
        await _api.postJson('/api/v1/reservations/${r['id']}/seat', body: {}),
      );
      await _loadFloor();
      await _loadReservations();
      final sessionId = jsonString(updated, 'session_id');
      if (sessionId.isNotEmpty) {
        await _selectSession(sessionId);
      }
      if (mounted) {
        showSnack(context, 'Mesa aberta para a reserva ${jsonString(r, 'reference')}.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _noShowReservation(Map<String, dynamic> r) async {
    final ok = await confirmDialog(
      context,
      title: 'Não compareceu',
      message: 'Marcar a reserva ${jsonString(r, 'reference')} como não compareceu?',
      confirmLabel: 'Não compareceu',
      destructive: true,
    );
    if (!ok) return;
    try {
      await _api.postJson('/api/v1/reservations/${r['id']}/no-show', body: {});
      await _loadReservations();
      if (mounted) {
        showSnack(context, 'Reserva ${jsonString(r, 'reference')} marcada como não compareceu.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _loadPendingQrOrders() async {
    final rest = _restaurantId;
    if (rest == null) return;
    try {
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/customer-orders?status=received',
      );
      if (!mounted) return;
      setState(() {
        _pendingQrOrders = jsonMapList(raw)
            .where((o) => jsonString(o, 'channel') == 'qr')
            .toList();
      });
    } on PosApiException {
      // The periodic floor refresh already surfaces connectivity problems.
    }
  }

  Future<void> _loadFloor({bool silent = false}) async {
    final rest = _restaurantId;
    if (rest == null) return;
    if (!silent) {
      setState(() {
        _loadingFloor = true;
        _floorError = null;
      });
    }
    try {
      final raw = jsonMap(
        await _api.getJson('/api/v1/restaurants/$rest/floor'),
      );
      if (!mounted) return;
      setState(() => _floorZones = jsonMapList(raw['zones']));
    } on PosApiException catch (e) {
      if (mounted && !silent) setState(() => _floorError = e.message);
    } finally {
      if (mounted && !silent) setState(() => _loadingFloor = false);
    }
  }

  Future<void> _loadMenuData() async {
    final rest = _restaurantId;
    if (rest == null) return;
    setState(() {
      _loadingMenu = true;
      _menuError = null;
    });
    try {
      final results = await Future.wait([
        _api.getJson('/api/v1/restaurants/$rest/menus'),
        _api.getJson('/api/v1/restaurants/$rest/modifier-groups'),
      ]);
      final menus = jsonMapList(results[0]);
      if (!mounted) return;
      setState(() {
        _menus = menus;
        _modifierGroups = jsonMapList(results[1]);
        _offline = false;
      });
      for (final m in menus) {
        await widget.session.database.upsertCachedMenu(
          id: jsonString(m, 'id'),
          restaurantId: rest,
          name: jsonString(m, 'name'),
          payload: jsonEncode(m),
        );
      }
    } on PosApiException catch (e) {
      final cached = await widget.session.database.cachedMenusForRestaurant(
        rest,
      );
      if (!mounted) return;
      if (cached.isNotEmpty) {
        setState(() {
          _menus = cached.map((c) => jsonMap(jsonDecode(c.payload))).toList();
          _offline = true;
          _menuError = null;
        });
      } else {
        setState(() => _menuError = e.message);
      }
    } finally {
      if (mounted) setState(() => _loadingMenu = false);
    }
  }

  Map<String, dynamic>? get _activeMenu {
    if (_menus.isEmpty) return null;
    final wanted = _takeawayMode ? 'takeaway' : 'dine_in';
    for (final m in _menus) {
      if (jsonString(m, 'type') == wanted) return m;
    }
    return _menus.first;
  }

  List<Map<String, dynamic>> get _products {
    final menu = _activeMenu;
    if (menu == null) return const [];
    final q = _search.trim().toLowerCase();
    return jsonMapList(menu['products']).where((p) {
      if (p['archived_at'] != null) return false;
      if (!jsonBool(p, 'enabled', true)) return false;
      if (_categoryId != null &&
          _categoryId!.isNotEmpty &&
          p['category_id'] != _categoryId)
        return false;
      if (q.isNotEmpty) {
        final name = '${jsonString(p, 'name_pt')} ${jsonString(p, 'name_en')}'
            .toLowerCase();
        if (!name.contains(q)) return false;
      }
      return true;
    }).toList()..sort(
      (a, b) => jsonString(a, 'name_pt').compareTo(jsonString(b, 'name_pt')),
    );
  }

  int get _basketTotal => _basket.fold(0, (sum, it) => sum + it.lineTotal);

  String _targetKey() {
    if (_takeawayMode) return 'takeaway';
    if (_sessionId != null) return 'session_$_sessionId';
    return '';
  }

  String _basketStoreId(String rest, String key) => 'basket_${rest}_$key';

  Future<void> _loadBasketForTarget() async {
    final rest = _restaurantId;
    final key = _targetKey();
    if (rest == null) return;
    _basketKey = key;
    _basket.clear();
    _basketSubmissionId = null;
    _basketStatus = null;
    _basketError = null;
    if (key.isEmpty) {
      if (mounted) setState(() {});
      return;
    }
    final draft = await widget.session.database.draftById(
      _basketStoreId(rest, key),
    );
    if (draft == null) {
      if (mounted) setState(() {});
      return;
    }
    try {
      final payload = jsonMap(jsonDecode(draft.payload));
      if (!mounted) return;
      setState(() {
        _basketSubmissionId = payload['submission_id'] as String?;
        _basket.clear();
        _basket.addAll(jsonMapList(payload['items']).map(_BasketItem.fromJson));
      });
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _saveBasket() async {
    final rest = _restaurantId;
    final key = _basketKey;
    if (rest == null || key.isEmpty) return;
    final id = _basketStoreId(rest, key);
    if (_basket.isEmpty) {
      await widget.session.database.deleteDraft(id);
      return;
    }
    _basketSubmissionId ??= generateUuid();
    await widget.session.database.saveDraft(
      id: id,
      draftType: 'basket',
      restaurantId: rest,
      payload: jsonEncode({
        'submission_id': _basketSubmissionId,
        'type': _takeawayMode ? 'takeaway' : 'dine_in',
        'session_id': _takeawayMode ? '' : (_sessionId ?? ''),
        'table_label': _takeawayMode
            ? 'Takeaway'
            : jsonString(_sessionDetail ?? {}, 'table_label'),
        'items': _basket.map((e) => e.toJson()).toList(),
      }),
    );
  }

  Future<void> _saveSubmissionRecord({
    required String submissionId,
    required String status,
    String? error,
    String? orderId,
    String tableLabel = '',
    int totalCents = 0,
    int itemCount = 0,
  }) {
    final rest = _restaurantId;
    if (rest == null) return Future.value();
    final existing = _submissions
        .where((s) => s['submission_id'] == submissionId)
        .firstOrNull;
    return widget.session.database.saveDraft(
      id: 'submission_$submissionId',
      draftType: 'submission',
      restaurantId: rest,
      payload: jsonEncode({
        'submission_id': submissionId,
        'restaurant_id': rest,
        'status': status,
        'error': error ?? '',
        'order_id': orderId ?? existing?['order_id'] ?? '',
        'table_label': tableLabel.isNotEmpty
            ? tableLabel
            : (existing?['table_label'] ?? ''),
        'total_cents': totalCents,
        'item_count': itemCount,
        'type': _takeawayMode ? 'takeaway' : 'dine_in',
        'created_at':
            existing?['created_at'] ?? DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  Future<void> _openTable(Map<String, dynamic> table) async {
    final guests = await promptText(
      context,
      title: 'Abrir mesa ${jsonString(table, 'label')}',
      label: 'Número de hóspedes',
      initial: '2',
    );
    if (guests == null) return;
    final count = int.tryParse(guests.trim()) ?? 1;
    try {
      final created = jsonMap(
        await _api.postJson(
          '/api/v1/tables/${table['id']}/session',
          body: {'guest_count': count},
        ),
      );
      if (!mounted) return;
      setState(() {
        _sessionId = jsonString(created, 'id');
        _sessionDetail = created;
        _takeawayMode = false;
      });
      await _loadBasketForTarget();
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _selectSession(String? sessionId) async {
    if (sessionId == null) {
      setState(() {
        _sessionId = null;
        _sessionDetail = null;
      });
      await _loadBasketForTarget();
      return;
    }
    setState(() {
      _sessionId = sessionId;
      _takeawayMode = false;
      _loadingSession = true;
    });
    await _loadSessionDetail();
    await _loadBasketForTarget();
  }

  Future<void> _loadSessionDetail() async {
    final id = _sessionId;
    if (id == null) return;
    setState(() => _loadingSession = true);
    try {
      final detail = jsonMap(await _api.getJson('/api/v1/sessions/$id'));
      if (!mounted) return;
      setState(() => _sessionDetail = detail);
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingSession = false);
    }
  }

  Future<void> _setTakeaway(bool value) async {
    if (value && _basket.isNotEmpty) {
      final ok = await confirmDialog(
        context,
        title: 'Mudar para Takeaway',
        message: 'Tem itens no carrinho da mesa atual. Mudar de modo irá guardar o carrinho da mesa e abrir um novo carrinho Takeaway.',
      );
      if (!ok) return;
    }
    setState(() {
      _takeawayMode = value;
      if (value) {
        _sessionId = null;
        _sessionDetail = null;
      }
    });
    await _loadBasketForTarget();
  }

  Future<void> _editGuests() async {
    final detail = _sessionDetail;
    final id = _sessionId;
    if (detail == null || id == null) return;
    final value = await promptText(
      context,
      title: 'Atualizar hóspedes',
      label: 'Número de hóspedes',
      initial: '${jsonInt(detail, 'guest_count', 1)}',
    );
    if (value == null) return;
    final count = int.tryParse(value.trim());
    if (count == null || count < 1) return;
    try {
      final updated = jsonMap(
        await _api.putJson(
          '/api/v1/sessions/$id/guests',
          body: {'guest_count': count},
        ),
      );
      if (mounted) setState(() => _sessionDetail = updated);
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  List<Map<String, dynamic>> _allFloorTables() =>
      _floorZones.expand((z) => jsonMapList(z['tables'])).toList();

  Future<void> _transferSession() async {
    final id = _sessionId;
    if (id == null) return;
    final free = _allFloorTables()
        .where(
          (t) => jsonString(t, 'status') == 'free' && !jsonBool(t, 'disabled'),
        )
        .toList();
    if (free.isEmpty) {
      showSnack(context, 'Não há mesas livres para transferir.', error: true);
      return;
    }
    var tableId = jsonString(free.first, 'id');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Transferir mesa'),
          content: SizedBox(
            width: 360,
            child: DropdownButtonFormField<String>(
              value: tableId,
              decoration: const InputDecoration(labelText: 'Mesa de destino'),
              items: [
                for (final t in free)
                  DropdownMenuItem(
                    value: jsonString(t, 'id'),
                    child: Text('Mesa ${jsonString(t, 'label')}'),
                  ),
              ],
              onChanged: (v) => setLocal(() => tableId = v ?? tableId),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Transferir'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      final updated = jsonMap(
        await _api.postJson(
          '/api/v1/sessions/$id/transfer',
          body: {'table_id': tableId},
        ),
      );
      if (mounted) setState(() => _sessionDetail = updated);
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _mergeSession() async {
    final target = _sessionDetail;
    final id = _sessionId;
    if (target == null || id == null) return;
    final others = _allFloorTables()
        .where(
          (t) =>
              t['session_id'] != null &&
              t['session_id'] != id &&
              jsonString(t, 'status') != 'free',
        )
        .toList();
    if (others.isEmpty) {
      showSnack(
        context,
        'Não há outras mesas ocupadas para juntar.',
        error: true,
      );
      return;
    }
    var source = jsonString(others.first, 'session_id');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Juntar mesa'),
          content: SizedBox(
            width: 380,
            child: DropdownButtonFormField<String>(
              value: source,
              decoration: const InputDecoration(
                labelText: 'Mesa a juntar a esta',
              ),
              items: [
                for (final t in others)
                  DropdownMenuItem(
                    value: jsonString(t, 'session_id'),
                    child: Text(
                      'Mesa ${jsonString(t, 'label')} (${jsonInt(t, 'guest_count')} hóspedes)',
                    ),
                  ),
              ],
              onChanged: (v) => setLocal(() => source = v ?? source),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Juntar'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      final updated = jsonMap(
        await _api.postJson(
          '/api/v1/sessions/$id/merge',
          body: {'source_session_id': source},
        ),
      );
      if (mounted) setState(() => _sessionDetail = updated);
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _requestBill() async {
    final id = _sessionId;
    if (id == null) return;
    try {
      final updated = jsonMap(
        await _api.postJson('/api/v1/sessions/$id/request-bill', body: {}),
      );
      if (mounted) setState(() => _sessionDetail = updated);
      await _loadFloor();
      if (mounted) showSnack(context, 'Conta pedida para a mesa.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _viewBill() async {
    final bill = _sessionDetail?['bill'];
    if (bill == null) {
      showSnack(
        context,
        'Ainda não existe conta para esta mesa. Use "Pedir conta".',
        error: true,
      );
      return;
    }
    final billId = jsonString(jsonMap(bill), 'id');
    if (billId.isEmpty) return;
    try {
      final detail = jsonMap(await _api.getJson('/api/v1/bills/$billId'));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Conta · ${jsonString(detail, 'table_label')}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  PosStatusBadge(
                    label: statusLabel(jsonString(detail, 'status')),
                    tone: toneForStatus(jsonString(detail, 'status')),
                  ),
                  const SizedBox(height: 10),
                  for (final it in jsonMapList(detail['items']))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}${jsonString(it, 'modifiers_text').isEmpty ? '' : '\n  ${jsonString(it, 'modifiers_text')}'}',
                            ),
                          ),
                          Text(formatCents(jsonInt(it, 'line_total_cents'))),
                        ],
                      ),
                    ),
                  const Divider(),
                  _row(
                    'Subtotal',
                    formatCents(jsonInt(detail, 'subtotal_cents')),
                  ),
                  if (jsonInt(detail, 'discount_cents') > 0)
                    _row(
                      'Desconto',
                      '-${formatCents(jsonInt(detail, 'discount_cents'))}',
                    ),
                  _row(
                    'IVA incluído',
                    formatCents(jsonInt(detail, 'vat_cents')),
                  ),
                  _row(
                    'Total',
                    formatCents(jsonInt(detail, 'total_cents')),
                    bold: true,
                  ),
                  _row('Pago', formatCents(jsonInt(detail, 'paid_cents'))),
                  _row(
                    'Em falta',
                    formatCents(jsonInt(detail, 'remaining_cents')),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O pagamento e fecho são efetuados pelo caixa.',
                    style: TextStyle(
                      color: PosColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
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

  Widget _row(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    ),
  );

  Future<void> _cancelOrderItem(Map<String, dynamic> item) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancelar item',
      message:
          'Cancelar "${jsonString(item, 'name_pt')}"? A cozinha/bar é notificada e a conta é atualizada.',
      destructive: true,
      confirmLabel: 'Cancelar item',
    );
    if (!ok) return;
    try {
      await _api.postJson('/api/v1/order-items/${item['id']}/cancel', body: {});
      await _loadSessionDetail();
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _addProduct(Map<String, dynamic> product) async {
    final groups = <Map<String, dynamic>>[];
    final productSettings = <String, Map<String, dynamic>>{};
    for (final mg in jsonMapList(product['modifier_groups'])) {
      productSettings[jsonString(mg, 'id')] = mg;
    }
    for (final gid in jsonStringList(product['modifier_group_ids'])) {
      for (final g in _modifierGroups) {
        if (g['id'] == gid) {
          final merged = Map<String, dynamic>.from(g);
          final settings = productSettings[gid];
          if (settings != null) {
            merged['required'] = jsonBool(settings, 'required');
            merged['min_selections'] = jsonInt(settings, 'min_selections', 0);
            merged['max_selections'] = jsonInt(settings, 'max_selections', 1);
          }
          groups.add(merged);
        }
      }
    }
    final selected = <String, Set<String>>{};
    var qty = 1;
    var course = '';
    final notes = TextEditingController();
    String? error;
    final result = await showDialog<_BasketItem>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          int modsTotal() {
            var total = 0;
            for (final g in groups) {
              final gid = jsonString(g, 'id');
              for (final o in jsonMapList(g['options'])) {
                if (selected[gid]?.contains(o['id']) ?? false)
                  total += jsonInt(o, 'price_adjustment_cents');
              }
            }
            return total;
          }

          return AlertDialog(
            title: Text(jsonString(product, 'name_pt')),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (error != null) PosErrorMessage(message: error!),
                    Text(
                      '${formatCents(jsonInt(product, 'price_cents'))} · ${jsonString(product, 'station') == 'bar' ? 'Bar' : 'Cozinha'}${jsonString(product, 'description_pt').isEmpty ? '' : '\n${jsonString(product, 'description_pt')}'}',
                      style: const TextStyle(color: PosColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    for (final g in groups) ...[
                      Text(
                        '${jsonString(g, 'name_pt')}${jsonBool(g, 'required') ? ' *' : ''} (${jsonInt(g, 'min_selections')}–${jsonInt(g, 'max_selections')})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      for (final o in jsonMapList(g['options']))
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${jsonString(o, 'name_pt')}${jsonInt(o, 'price_adjustment_cents') > 0 ? ' (+${formatCents(jsonInt(o, 'price_adjustment_cents'))})' : ''}',
                          ),
                          value:
                              selected[jsonString(g, 'id')]?.contains(
                                o['id'],
                              ) ??
                              false,
                          onChanged: (v) {
                            final gid = jsonString(g, 'id');
                            final set = selected.putIfAbsent(
                              gid,
                              () => <String>{},
                            );
                            final max = jsonInt(g, 'max_selections', 1);
                            if (v == true) {
                              if (max == 1) {
                                set.clear();
                                set.add(jsonString(o, 'id'));
                              } else if (set.length < max) {
                                set.add(jsonString(o, 'id'));
                              } else {
                                setLocal(
                                  () => error =
                                      'Máximo de ${max} opções em ${jsonString(g, 'name_pt')}.',
                                );
                                return;
                              }
                            } else {
                              set.remove(jsonString(o, 'id'));
                            }
                            setLocal(() => error = null);
                          },
                        ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      children: [
                        const Text(
                          'Quantidade',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: qty > 1
                              ? () => setLocal(() => qty--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$qty',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          onPressed: qty < 99
                              ? () => setLocal(() => qty++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    DropdownButtonFormField<String>(
                      value: course,
                      decoration: const InputDecoration(
                        labelText: 'Fase da refeição',
                      ),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Sem fase')),
                        DropdownMenuItem(
                          value: 'starter',
                          child: Text('Entrada'),
                        ),
                        DropdownMenuItem(
                          value: 'main',
                          child: Text('Prato principal'),
                        ),
                        DropdownMenuItem(
                          value: 'dessert',
                          child: Text('Sobremesa'),
                        ),
                        DropdownMenuItem(value: 'drink', child: Text('Bebida')),
                      ],
                      onChanged: (v) => setLocal(() => course = v ?? ''),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notes,
                      decoration: const InputDecoration(
                        labelText: 'Notas (ex.: sem cebola, alergia)',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Total da linha: ${formatCents((jsonInt(product, 'price_cents') + modsTotal()) * qty)}',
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
                onPressed: () {
                  final optionIds = <String>[];
                  final optionNames = <String>[];
                  for (final g in groups) {
                    final gid = jsonString(g, 'id');
                    final chosen = selected[gid] ?? <String>{};
                    final minSel = jsonBool(g, 'required')
                        ? (jsonInt(g, 'min_selections') < 1
                              ? 1
                              : jsonInt(g, 'min_selections'))
                        : jsonInt(g, 'min_selections');
                    if (chosen.length < minSel) {
                      setLocal(
                        () => error =
                            'Escolha pelo menos $minSel opção(ões) em ${jsonString(g, 'name_pt')}.',
                      );
                      return;
                    }
                    for (final o in jsonMapList(g['options'])) {
                      if (chosen.contains(o['id'])) {
                        optionIds.add(jsonString(o, 'id'));
                        optionNames.add(
                          '${jsonString(g, 'name_pt')}: ${jsonString(o, 'name_pt')}',
                        );
                      }
                    }
                  }
                  Navigator.pop(
                    ctx,
                    _BasketItem(
                      productId: jsonString(product, 'id'),
                      name: jsonString(product, 'name_pt'),
                      station: jsonString(product, 'station', 'kitchen'),
                      unitBaseCents: jsonInt(product, 'price_cents'),
                      modifiersCents: modsTotal(),
                      quantity: qty,
                      course: course,
                      notes: notes.text.trim(),
                      optionIds: optionIds,
                      modifierNames: optionNames,
                    ),
                  );
                },
                child: const Text('Adicionar'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null) {
      if (_basketStatus == 'failed') {
        if (mounted)
          showSnack(
            context,
            'Existe um envio falhado. Repita o envio ou descarte o rascunho antes de adicionar novos itens.',
            error: true,
          );
        return;
      }
      setState(() => _basket.add(result));
      await _saveBasket();
    }
  }

  Future<void> _sendOrder() async {
    final rest = _restaurantId;
    if (rest == null || _basket.isEmpty || _sending) return;
    if (!_takeawayMode && _sessionId == null) return;
    setState(() {
      _sending = true;
      _basketStatus = 'sending';
      _basketError = null;
    });
    final submissionId = _basketSubmissionId ??= generateUuid();
    final tableLabel = _takeawayMode
        ? 'Takeaway'
        : jsonString(_sessionDetail ?? {}, 'table_label', 'Mesa');
    await _saveBasket();
    await _saveSubmissionRecord(
      submissionId: submissionId,
      status: 'sending',
      tableLabel: tableLabel,
      totalCents: _basketTotal,
      itemCount: _basket.length,
    );
    final body = {
      'session_id': _takeawayMode ? '' : (_sessionId ?? ''),
      'type': _takeawayMode ? 'takeaway' : 'dine_in',
      'submission_id': submissionId,
      'notes': '',
      'items': [
        for (final it in _basket)
          {
            'product_id': it.productId,
            'quantity': it.quantity,
            'course': it.course,
            'notes': it.notes,
            'modifier_option_ids': it.optionIds,
          },
      ],
    };
    try {
      final path = _takeawayMode
          ? '/api/v1/restaurants/$rest/takeaway-orders'
          : '/api/v1/restaurants/$rest/orders';
      final order = jsonMap(await _api.postJson(path, body: body));
      await _saveSubmissionRecord(
        submissionId: submissionId,
        status: 'accepted',
        orderId: jsonString(order, 'id'),
        tableLabel: tableLabel,
        totalCents: _basketTotal,
        itemCount: _basket.length,
      );
      await widget.session.database.deleteDraft(
        _basketStoreId(rest, _basketKey),
      );
      if (!mounted) return;
      setState(() {
        _basket.clear();
        _basketSubmissionId = null;
        _basketStatus = null;
        _basketError = null;
        _sending = false;
      });
      final pickup = order['pickup_number'];
      showSnack(
        context,
        _takeawayMode
            ? 'Pedido Takeaway enviado${pickup != null ? ' · Nº $pickup' : ''}.'
            : 'Rodada enviada para cozinha/bar.',
      );
      await _loadFloor();
      if (!_takeawayMode) await _loadSessionDetail();
    } on PosApiException catch (e) {
      await _saveSubmissionRecord(
        submissionId: submissionId,
        status: 'failed',
        error: e.message,
        tableLabel: tableLabel,
        totalCents: _basketTotal,
        itemCount: _basket.length,
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _basketStatus = 'failed';
        _basketError = e.isNetworkError || e.isTimeout
            ? 'Sem ligação ao servidor. O pedido NÃO foi confirmado; pode repetir o envio em segurança (mesmo submission_id, sem duplicar).'
            : e.message;
      });
    }
  }

  Future<void> _retrySubmission(Map<String, dynamic> sub) async {
    final subId = jsonString(sub, 'submission_id');
    if (subId.isEmpty) return;
    final rest = _restaurantId;
    if (rest == null) return;
    final baskets = await widget.session.database.drafts(draftType: 'basket');
    Map<String, dynamic>? matching;
    for (final b in baskets) {
      try {
        final p = jsonMap(jsonDecode(b.payload));
        if (jsonString(p, 'submission_id') == subId) {
          matching = p;
          break;
        }
      } catch (_) {}
    }
    if (matching == null) {
      if (mounted)
        showSnack(
          context,
          'O rascunho local deste envio já não existe. Consulte os pedidos da mesa.',
          error: true,
        );
      return;
    }
    final takeaway = jsonString(matching, 'type') == 'takeaway';
    if (takeaway) {
      setState(() {
        _takeawayMode = true;
        _sessionId = null;
        _sessionDetail = null;
      });
    } else {
      final sessionId = jsonString(matching, 'session_id');
      if (sessionId != (_sessionId ?? '') || _takeawayMode) {
        await _selectSession(sessionId.isEmpty ? null : sessionId);
      }
    }
    await _loadBasketForTarget();
    if (_basket.isEmpty) {
      if (mounted)
        showSnack(
          context,
          'O rascunho local deste envio está vazio.',
          error: true,
        );
      return;
    }
    await _sendOrder();
  }

  Future<void> _discardFailedDraft() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Descartar rascunho',
      message: 'Descartar o rascunho não confirmado? Se o servidor já tiver aceite, o pedido pode aparecer na mesa.',
      destructive: true,
      confirmLabel: 'Descartar',
    );
    if (!ok) return;
    await widget.session.database.deleteDraft(_basketStoreId(rest, _basketKey));
    if (!mounted) return;
    setState(() {
      _basket.clear();
      _basketSubmissionId = null;
      _basketStatus = null;
      _basketError = null;
    });
  }

  Future<void> _dismissSubmission(String submissionId) async {
    await widget.session.database.deleteDraft('submission_$submissionId');
  }

  @override
  Widget build(BuildContext context) {
    final rest = _restaurantId;
    if (rest == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosEmptyState(
          icon: Icons.storefront_outlined,
          title: 'Sem restaurante',
          message: 'A sua conta não tem acesso a nenhum restaurante ativo. Contacte o responsável.',
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        final content = SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 20 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 12),
              _offlineBanner(),
              if (_pendingQrOrders.isNotEmpty) ...[
                _pendingQrBanner(context),
                const SizedBox(height: 12),
              ],
              _reservationsPanel(context),
              const SizedBox(height: 12),
              _sessionPanel(context),
              if (_sessionDetail == null && !_takeawayMode) ...[
                const SizedBox(height: 12),
                _floorSection(context),
              ],
              if (_sessionDetail != null || _takeawayMode) ...[
                const SizedBox(height: 12),
                _menuSection(context),
              ] else if (_floorError != null || _loadingFloor) ...[
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 16),
              _submissionsSection(context),
            ],
          ),
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: content),
              Container(
                width: 380,
                color: PosColors.white,
                child: SafeArea(child: _basketPanel(context)),
              ),
            ],
          );
        }
        return Scaffold(
          backgroundColor: PosColors.background,
          body: SafeArea(child: content),
          bottomNavigationBar:
              (_sessionDetail != null || _takeawayMode || _basket.isNotEmpty)
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: PosButton(
                      label:
                          'Carrinho (${_basket.length}) · ${formatCents(_basketTotal)}',
                      icon: Icons.shopping_basket_outlined,
                      size: PosButtonSize.large,
                      expand: true,
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (ctx) => SizedBox(
                          height: MediaQuery.of(ctx).size.height * 0.85,
                          child: _basketPanel(ctx),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _reservationsPanel(BuildContext context) {
    final rows = [..._reservations]..sort(
      (a, b) => ('${jsonString(a, 'local_date')} ${jsonString(a, 'local_time')}')
          .compareTo('${jsonString(b, 'local_date')} ${jsonString(b, 'local_time')}'),
    );
    return PosCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Reservas e chegadas (${rows.length})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'Atualizar reservas',
                onPressed: _loadReservations,
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ],
          ),
          if (rows.isEmpty)
            const Text(
              'Sem reservas pendentes ou confirmadas para hoje.',
              style: TextStyle(fontSize: 12.5, color: PosColors.textSecondary),
            )
          else
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${jsonString(r, 'local_date')} ${jsonString(r, 'local_time')} · ${jsonString(r, 'customer_name')} · ${jsonInt(r, 'party_size')}p'
                      '${jsonString(r, 'table_label').isEmpty ? '' : ' · Mesa ${jsonString(r, 'table_label')}'}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    PosStatusBadge(
                      label: jsonString(r, 'status') == 'pending' ? 'Pendente' : 'Confirmada',
                      tone: jsonString(r, 'status') == 'pending'
                          ? PosBadgeTone.warning
                          : PosBadgeTone.success,
                    ),
                    if (jsonString(r, 'status') == 'pending')
                      OutlinedButton(
                        onPressed: () => _confirmReservation(r),
                        child: const Text('Confirmar'),
                      ),
                    if (jsonString(r, 'status') == 'confirmed')
                      FilledButton(
                        onPressed: () => _seatReservation(r),
                        child: const Text('Sentar'),
                      ),
                    OutlinedButton(
                      onPressed: () => _noShowReservation(r),
                      child: const Text('Não compareceu'),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _pendingQrBanner(BuildContext context) {
    final orders = _pendingQrOrders;
    return PosCard(
      padding: const EdgeInsets.all(12),
      borderColor: PosColors.warning,
      color: PosColors.warning.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pedidos QR por aceitar (${orders.length})',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Aceite ou rejeite no Cozinha/Bar (KDS). O pedido fica ligado à mesa e à conta partilhada.',
            style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
          ),
          const SizedBox(height: 6),
          for (final o in orders)
            InkWell(
              onTap: () {
                final sid = jsonString(o, 'session_id');
                if (sid.isNotEmpty) _selectSession(sid);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Mesa ${jsonString(o, 'table_label', '?')} · Ronda ${jsonInt(o, 'round_number', 1)} · ${jsonString(o, 'customer_name')} · ${formatCents(jsonInt(o, 'total_cents'))}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (jsonString(o, 'session_id').isNotEmpty)
                      const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final restName = jsonString(
      widget.session.selectedRestaurant ?? {},
      'name',
    );
    final user = widget.session.user ?? {};
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Sala · $restName',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        PosConnectionIndicator(status: widget.monitor.status, compact: true),
        ChoiceChip(
          label: const Text('Takeaway'),
          selected: _takeawayMode,
          onSelected: (v) => _setTakeaway(v),
        ),
        if (_sessionId != null && !_takeawayMode)
          TextButton.icon(
            onPressed: () => _selectSession(null),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Fechar mesa'),
          ),
        Text(
          '${jsonString(user, 'name')} · ${widget.session.roleFor(_restaurantId!)}',
          style: const TextStyle(
            color: PosColors.textSecondary,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }

  Widget _offlineBanner() {
    if (!_offline && widget.monitor.status != ApiConnectionStatus.offline)
      return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: PosColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: PosColors.warning.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: PosColors.warning, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sem ligação: menu em cache disponível para consulta e rascunhos locais. Os pedidos só contam como enviados após confirmação do servidor. Contas nunca são finalizadas offline.',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _floorSection(BuildContext context) {
    if (_loadingFloor)
      return const Padding(
        padding: EdgeInsets.all(16),
        child: PosLoadingIndicator(),
      );
    if (_floorError != null)
      return PosErrorMessage(message: _floorError!, onRetry: _reloadAll);
    if (_floorZones.isEmpty) {
      return const PosEmptyState(
        icon: Icons.table_restaurant_outlined,
        title: 'Sem mesas',
        message: 'O responsável ainda não configurou zonas e mesas.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mesas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Atualizar',
              onPressed: _loadFloor,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _legend('Livre', PosColors.success),
            _legend('Ocupada', PosColors.blue),
            _legend('Conta pedida', PosColors.warning),
          ],
        ),
        const SizedBox(height: 8),
        for (final z in _floorZones) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: Text(
              jsonString(z, 'name'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final t in jsonMapList(z['tables'])) _tableCard(t)],
          ),
        ],
      ],
    );
  }

  Widget _legend(String label, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: PosColors.textSecondary),
      ),
    ],
  );

  Widget _tableCard(Map<String, dynamic> t) {
    final status = jsonString(t, 'status', 'free');
    final disabled = jsonBool(t, 'disabled');
    final sessionId = t['session_id'] as String?;
    Color border;
    Color bg;
    if (disabled) {
      border = PosColors.border;
      bg = PosColors.background;
    } else if (status == 'bill_requested') {
      border = PosColors.warning;
      bg = PosColors.warning.withValues(alpha: 0.08);
    } else if (status == 'occupied') {
      border = PosColors.blue;
      bg = PosColors.blue.withValues(alpha: 0.06);
    } else {
      border = PosColors.success;
      bg = PosColors.white;
    }
    return SizedBox(
      width: 148,
      child: PosCard(
        padding: const EdgeInsets.all(10),
        borderColor: border,
        color: bg,
        onTap: disabled
            ? null
            : () async {
                if (sessionId != null && sessionId.isNotEmpty) {
                  await _selectSession(sessionId);
                } else {
                  await _openTable(t);
                }
              },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mesa ${jsonString(t, 'label')}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (disabled)
                  const PosStatusBadge(
                    label: 'Desativada',
                    tone: PosBadgeTone.neutral,
                  )
                else
                  PosStatusBadge(
                    label: statusLabel(status),
                    tone: toneForStatus(status),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${jsonInt(t, 'capacity')} lug.${jsonInt(t, 'guest_count') > 0 ? ' · ${jsonInt(t, 'guest_count')} hósp.' : ''}',
              style: const TextStyle(
                fontSize: 12,
                color: PosColors.textSecondary,
              ),
            ),
            if (jsonInt(t, 'bill_total_cents') > 0)
              Text(
                'Conta: ${formatCents(jsonInt(t, 'bill_total_cents'))}${jsonInt(t, 'bill_paid_cents') > 0 ? ' (pago ${formatCents(jsonInt(t, 'bill_paid_cents'))})' : ''}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: PosColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sessionPanel(BuildContext context) {
    if (_takeawayMode) {
      return PosCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.shopping_bag_outlined, color: PosColors.blue),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Pedido Takeaway — escolha os produtos e envie. O número de recolha é atribuído pelo servidor.',
              ),
            ),
            TextButton(
              onPressed: () => _setTakeaway(false),
              child: const Text('Voltar à sala'),
            ),
          ],
        ),
      );
    }
    final detail = _sessionDetail;
    if (detail == null) return const SizedBox.shrink();
    final status = jsonString(detail, 'status');
    final orders = jsonMapList(detail['orders']);
    return PosCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Mesa ${jsonString(detail, 'table_label')} · ${jsonString(detail, 'zone_name')}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              PosStatusBadge(
                label: statusLabel(status),
                tone: toneForStatus(status),
              ),
              Text(
                '${jsonInt(detail, 'guest_count')} hóspedes',
                style: const TextStyle(color: PosColors.textSecondary),
              ),
              if (_loadingSession)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              TextButton.icon(
                onPressed: _editGuests,
                icon: const Icon(Icons.group_outlined, size: 18),
                label: const Text('Hóspedes'),
              ),
              TextButton.icon(
                onPressed: _transferSession,
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Transferir'),
              ),
              TextButton.icon(
                onPressed: _mergeSession,
                icon: const Icon(Icons.merge_type, size: 18),
                label: const Text('Juntar'),
              ),
              TextButton.icon(
                onPressed: _viewBill,
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: const Text('Ver conta'),
              ),
              if (status == 'open')
                PosButton(
                  label: 'Pedir conta',
                  variant: PosButtonVariant.secondary,
                  onPressed: _requestBill,
                ),
            ],
          ),
          if (orders.isNotEmpty) ...[
            const Divider(height: 18),
            Text(
              'Rodadas enviadas (${orders.length})',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            for (final o in orders) _orderBlock(o),
          ],
        ],
      ),
    );
  }

  Widget _orderBlock(Map<String, dynamic> o) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rodada ${jsonInt(o, 'round_number')} · ${formatClock(o['created_at'])}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PosColors.textSecondary,
            ),
          ),
          for (final it in jsonMapList(o['items']))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}${jsonString(it, 'name_en').isNotEmpty ? ' (${jsonString(it, 'name_en')})' : ''}',
                          style: TextStyle(
                            decoration: jsonString(it, 'status') == 'cancelled'
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (jsonMapList(it['modifiers']).isNotEmpty)
                          Text(
                            jsonMapList(it['modifiers'])
                                .map((m) => jsonString(m, 'option_name_pt'))
                                .join(', '),
                            style: const TextStyle(
                              fontSize: 12,
                              color: PosColors.textSecondary,
                            ),
                          ),
                        if (jsonString(it, 'notes').isNotEmpty)
                          Text(
                            'Nota: ${jsonString(it, 'notes')}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: PosColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (jsonStringList(it['allergens']).isNotEmpty)
                          Text(
                            'Alergénios: ${jsonStringList(it['allergens']).join(', ')}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: PosColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PosStatusBadge(
                    label: statusLabel(jsonString(it, 'status')),
                    tone: toneForStatus(jsonString(it, 'status')),
                  ),
                  if (jsonString(it, 'status') != 'cancelled')
                    IconButton(
                      tooltip: 'Cancelar item',
                      icon: const Icon(
                        Icons.cancel_outlined,
                        size: 18,
                        color: PosColors.error,
                      ),
                      onPressed: () => _cancelOrderItem(it),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _menuSection(BuildContext context) {
    if (_loadingMenu)
      return const Padding(
        padding: EdgeInsets.all(16),
        child: PosLoadingIndicator(),
      );
    if (_menuError != null)
      return PosErrorMessage(message: _menuError!, onRetry: _loadMenuData);
    final menu = _activeMenu;
    if (menu == null) {
      return const PosEmptyState(
        icon: Icons.restaurant_menu_outlined,
        title: 'Sem menu',
        message:
            'O responsável precisa de criar um menu para este restaurante.',
      );
    }
    final categories = jsonMapList(menu['categories']);
    final products = _products;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Menu · ${jsonString(menu, 'name')}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_offline)
              const PosStatusBadge(
                label: 'Menu em cache',
                tone: PosBadgeTone.warning,
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Pesquisar produto…',
            isDense: true,
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Todos'),
              selected: _categoryId == null || _categoryId!.isEmpty,
              onSelected: (_) => setState(() => _categoryId = null),
            ),
            for (final c in categories)
              ChoiceChip(
                label: Text(jsonString(c, 'name_pt')),
                selected: _categoryId == jsonString(c, 'id'),
                onSelected: (_) =>
                    setState(() => _categoryId = jsonString(c, 'id')),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Sem produtos disponíveis.',
              style: TextStyle(color: PosColors.textSecondary),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth > 900 ? 4 : (c.maxWidth > 560 ? 3 : 2);
              const spacing = 8.0;
              final w = (c.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final p in products)
                    SizedBox(width: w < 150 ? 150 : w, child: _productCard(p)),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _productCard(Map<String, dynamic> p) {
    final outOfStock = !jsonBool(p, 'in_stock', true);
    final allergens = jsonStringList(p['allergens']);
    return PosCard(
      padding: const EdgeInsets.all(10),
      onTap: outOfStock ? null : () => _addProduct(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            jsonString(p, 'name_pt'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (jsonString(p, 'name_en').isNotEmpty)
            Text(
              jsonString(p, 'name_en'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: PosColors.textMuted,
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                formatCents(jsonInt(p, 'price_cents')),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PosColors.blue,
                ),
              ),
              const Spacer(),
              Icon(
                jsonString(p, 'station') == 'bar'
                    ? Icons.local_bar_outlined
                    : Icons.soup_kitchen_outlined,
                size: 16,
                color: PosColors.textMuted,
              ),
            ],
          ),
          if (allergens.isNotEmpty)
            Text(
              'Alerg: ${allergens.join(', ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: PosColors.error),
            ),
          if (outOfStock)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: PosStatusBadge(
                label: 'Sem stock',
                tone: PosBadgeTone.warning,
              ),
            ),
        ],
      ),
    );
  }

  Widget _basketPanel(BuildContext context) {
    final targetReady = _takeawayMode || _sessionId != null;
    final label = _takeawayMode
        ? 'Takeaway'
        : (_sessionDetail == null
              ? 'Selecione uma mesa'
              : 'Mesa ${jsonString(_sessionDetail!, 'table_label')}');
    final failed = _basketStatus == 'failed';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
          child: Row(
            children: [
              const Icon(Icons.shopping_basket_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Carrinho · $label',
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_basketStatus != null && _basketStatus != 'failed')
                PosStatusBadge(
                  label: statusLabel(_basketStatus!),
                  tone: toneForStatus(_basketStatus!),
                ),
            ],
          ),
        ),
        if (failed && _basketError != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: PosColors.error.withValues(alpha: 0.08),
                border: Border.all(
                  color: PosColors.error.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: PosColors.error,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Envio não confirmado',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: PosColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(_basketError!, style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 6),
                  Text(
                    'Submission ID: ${shortId(_basketSubmissionId ?? '')}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: PosColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: _basket.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      targetReady
                          ? 'Carrinho vazio. Toque num produto para adicionar.'
                          : 'Escolha uma mesa livre ou o modo Takeaway para começar.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: PosColors.textSecondary),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: _basket.length,
                  itemBuilder: (context, index) {
                    final it = _basket[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: PosCard(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    it.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  formatCents(it.lineTotal),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            if (it.modifierNames.isNotEmpty)
                              Text(
                                it.modifierNames.join(', '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PosColors.textSecondary,
                                ),
                              ),
                            if (it.course.isNotEmpty)
                              Text(
                                courseLabel(it.course),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PosColors.blue,
                                ),
                              ),
                            if (it.notes.isNotEmpty)
                              Text(
                                'Nota: ${it.notes}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PosColors.warning,
                                ),
                              ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 20,
                                  ),
                                  onPressed: failed
                                      ? null
                                      : () async {
                                          setState(() {
                                            if (it.quantity > 1) {
                                              it.quantity--;
                                            } else {
                                              _basket.removeAt(index);
                                            }
                                          });
                                          await _saveBasket();
                                        },
                                ),
                                Text(
                                  '${it.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 20,
                                  ),
                                  onPressed: failed
                                      ? null
                                      : () async {
                                          setState(() => it.quantity++);
                                          await _saveBasket();
                                        },
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Remover',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: PosColors.error,
                                  ),
                                  onPressed: failed
                                      ? null
                                      : () async {
                                          setState(
                                            () => _basket.removeAt(index),
                                          );
                                          await _saveBasket();
                                        },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: PosColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total estimado (IVA incluído)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    formatCents(_basketTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: PosColors.darkNavy,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 2, bottom: 8),
                child: Text(
                  'Os preços finais, IVA e totais são calculados pelo servidor.',
                  style: TextStyle(fontSize: 11.5, color: PosColors.textMuted),
                ),
              ),
              if (failed) ...[
                PosButton(
                  label: 'Repetir envio seguro',
                  icon: Icons.refresh_rounded,
                  expand: true,
                  isLoading: _sending,
                  onPressed: _sendOrder,
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _discardFailedDraft,
                  child: const Text('Descartar rascunho não confirmado'),
                ),
              ] else
                PosButton(
                  label: _takeawayMode
                      ? 'Enviar Takeaway'
                      : 'Enviar para cozinha/bar',
                  icon: Icons.send_rounded,
                  expand: true,
                  size: PosButtonSize.large,
                  isLoading: _sending,
                  onPressed: (_basket.isEmpty || !targetReady || _sending)
                      ? null
                      : _sendOrder,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _submissionsSection(BuildContext context) {
    if (_submissions.isEmpty) return const SizedBox.shrink();
    final recent = _submissions.take(8).toList();
    return PosCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Envios desta estação',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          for (final s in recent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${jsonString(s, 'table_label').isEmpty ? (jsonString(s, 'type') == 'takeaway' ? 'Takeaway' : 'Mesa') : jsonString(s, 'table_label')} · ${jsonInt(s, 'item_count')} itens · ${formatCents(jsonInt(s, 'total_cents'))}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${shortId(jsonString(s, 'submission_id'))}${jsonString(s, 'error').isEmpty ? '' : ' · ${jsonString(s, 'error')}'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PosStatusBadge(
                    label: statusLabel(jsonString(s, 'status')),
                    tone: toneForStatus(jsonString(s, 'status')),
                  ),
                  if (jsonString(s, 'status') == 'failed')
                    TextButton(
                      onPressed: () => _retrySubmission(s),
                      child: const Text('Repetir'),
                    ),
                  IconButton(
                    tooltip: 'Limpar registo',
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () =>
                        _dismissSubmission(jsonString(s, 'submission_id')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
