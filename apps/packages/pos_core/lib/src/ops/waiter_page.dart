import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'cashier_page.dart';
import 'ops_helpers.dart';
import 'ops_session.dart';
import 'waiter/waiter_floor_view.dart';
import 'waiter/waiter_menu_view.dart';
import 'waiter/waiter_models.dart';
import 'waiter/waiter_sheets.dart';
import 'waiter/waiter_ticket_panel.dart';
import 'waiter/waiter_realtime.dart';

class WaiterPage extends StatefulWidget {
  const WaiterPage({
    super.key,
    required this.session,
    required this.monitor,
    this.onLogout,
    this.localPrinterEnabled = false,
    this.printerService,
    this.socketFactory,
  });
  final OpsSession session;
  final ApiConnectionMonitor monitor;
  final VoidCallback? onLogout;
  final bool localPrinterEnabled;
  final DevicePrinterService? printerService;
  final WaiterSocketFactory? socketFactory;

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
  int _phoneTab = 0; // 0 Menu, 1 Pedidos
  int _railTab = 0; // 0 Carrinho, 1 Pedidos (desktop right rail)
  String? _categoryId;
  String _search = '';
  String _stationFilter = ''; // '', 'kitchen', 'bar'
  int _section = 0; // 0 Sala, 1 Contas, 2 Histórico, 3 Turno, 4 Takeaway online
  String? _cashierBillId;
  int _floorFilter = 0; // 0 Todas, 1 Livres, 2 Ocupadas, 3 A pagar, 4 Juntadas

  final List<BasketItem> _basket = [];
  String? _basketSubmissionId;
  String? _basketStatus;
  String? _basketError;
  String _basketKey = '';
  bool _sending = false;

  List<Map<String, dynamic>> _submissions = [];
  StreamSubscription<List<LocalDraft>>? _subs;
  WaiterRealtime? _realtime;
  final _floorGate = _LoaderGate();
  final _sessionGate = _LoaderGate();
  final _pendingQrGate = _LoaderGate();
  final _reservationsGate = _LoaderGate();
  int _floorSeq = 0;
  int _sessionSeq = 0;
  int _pendingQrSeq = 0;
  int _reservationsSeq = 0;
  bool _loadingSession = false;
  StateSetter? _sheetSetState;

  final TextEditingController _tableNumberController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String? _tableInputError;
  bool _openingTable = false;
  DevicePrinterService? _printerServiceInstance;

  DevicePrinterService get _printerService =>
      widget.printerService ??
      (_printerServiceInstance ??= DevicePrinterService());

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
    _initRealtime();
    _reloadAll();
    _startRealtime();
  }

  void _initRealtime() {
    _realtime = WaiterRealtime(
      config: _api.config,
      socketFactory:
          widget.socketFactory ??
          (uri) => PosSocket(
            uri: uri,
            reconnectDelay: const Duration(seconds: 2),
            maxReconnectAttempts: 1000,
          ),
      selectedSessionId: () => _sessionId,
      onRefresh: _handleRealtimeRefresh,
    );
  }

  void _startRealtime() {
    final rest = _restaurantId;
    final realtime = _realtime;
    if (realtime == null || rest == null) return;
    unawaited(realtime.start(restaurantId: rest, token: _api.authToken));
  }

  void _restartRealtime() {
    final realtime = _realtime;
    if (realtime == null) return;
    final rest = _restaurantId;
    if (rest == null) {
      unawaited(realtime.stop());
      return;
    }
    unawaited(realtime.restart(restaurantId: rest, token: _api.authToken));
  }

  void _handleRealtimeRefresh(
    WaiterRefreshSet refresh,
    WaiterRefreshReason reason,
  ) {
    if (!mounted) return;
    if (reason == WaiterRefreshReason.poll &&
        widget.monitor.status != ApiConnectionStatus.online) {
      return;
    }
    if (refresh.floor) unawaited(_loadFloor(silent: true));
    if (refresh.session && _sessionId != null && !_takeawayMode) {
      unawaited(_loadSessionDetail(silent: true));
    }
    if (refresh.pendingQr) unawaited(_loadPendingQrOrders());
    if (refresh.reservations) unawaited(_loadReservations());
  }

  @override
  void dispose() {
    unawaited(_realtime?.dispose());
    _realtime = null;
    _subs?.cancel();
    _tableNumberController.dispose();
    _searchController.dispose();
    widget.session.removeListener(_onSession);
    widget.monitor.removeListener(_onMonitor);
    super.dispose();
  }

  void _onSession() {
    _floorSeq++;
    _sessionSeq++;
    _pendingQrSeq++;
    _reservationsSeq++;
    _restartRealtime();
    _cashierBillId = null;
    _floorFilter = 0;
    _categoryId = null;
    _stationFilter = '';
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

  Future<void> _loadReservations() {
    return _reservationsGate.run(
      silent: true,
      task: (_) => _performLoadReservations(),
    );
  }

  Future<void> _performLoadReservations() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final seq = ++_reservationsSeq;
    final now = DateTime.now();
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    try {
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/reservations',
        query: {'from': fmt(now), 'to': fmt(now.add(const Duration(days: 1)))},
      );
      if (!mounted || seq != _reservationsSeq || rest != _restaurantId) return;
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
        showSnack(
          context,
          'Mesa aberta para a reserva ${jsonString(r, 'reference')}.',
        );
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _noShowReservation(Map<String, dynamic> r) async {
    final ok = await confirmDialog(
      context,
      title: 'Não compareceu',
      message:
          'Marcar a reserva ${jsonString(r, 'reference')} como não compareceu?',
      confirmLabel: 'Não compareceu',
      destructive: true,
    );
    if (!ok) return;
    try {
      await _api.postJson('/api/v1/reservations/${r['id']}/no-show', body: {});
      await _loadReservations();
      if (mounted) {
        showSnack(
          context,
          'Reserva ${jsonString(r, 'reference')} marcada como não compareceu.',
        );
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _loadPendingQrOrders() {
    return _pendingQrGate.run(
      silent: true,
      task: (_) => _performLoadPendingQrOrders(),
    );
  }

  Future<void> _performLoadPendingQrOrders() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final seq = ++_pendingQrSeq;
    try {
      final raw = await _api.getJson(
        '/api/v1/restaurants/$rest/customer-orders?status=received',
      );
      if (!mounted || seq != _pendingQrSeq || rest != _restaurantId) return;
      setState(() {
        _pendingQrOrders = jsonMapList(raw)
            .where((o) => jsonString(o, 'channel') == 'qr')
            .toList();
      });
    } on PosApiException {
      // Periodic floor refresh surfaces connectivity problems.
    }
  }

  Future<void> _loadFloor({bool silent = false}) {
    return _floorGate.run(
      silent: silent,
      task: (isSilent) => _performLoadFloor(silent: isSilent),
    );
  }

  Future<void> _performLoadFloor({required bool silent}) async {
    final rest = _restaurantId;
    if (rest == null) return;
    final seq = ++_floorSeq;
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
      if (!mounted || seq != _floorSeq || rest != _restaurantId) return;
      setState(() => _floorZones = jsonMapList(raw['zones']));
    } on PosApiException catch (e) {
      if (mounted && !silent && seq == _floorSeq) {
        setState(() => _floorError = e.message);
      }
    } finally {
      if (mounted && !silent && seq == _floorSeq) {
        setState(() => _loadingFloor = false);
      }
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

  int get _basketTotal => _basket.fold(0, (sum, it) => sum + it.lineTotal);
  int get _basketQty => _basket.fold(0, (sum, it) => sum + it.quantity);

  Map<String, int> get _basketQtyByProduct {
    final map = <String, int>{};
    for (final it in _basket) {
      map[it.productId] = (map[it.productId] ?? 0) + it.quantity;
    }
    return map;
  }

  Set<String> get _hasPlainBasketItemByProduct {
    final set = <String>{};
    for (final it in _basket) {
      if (it.isPlain) set.add(it.productId);
    }
    return set;
  }

  void _syncSheet() {
    final setSheet = _sheetSetState;
    if (setSheet != null) setSheet(() {});
  }

  Future<void> _showBasketSheet() async {
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          _sheetSetState = setSheet;
          return Container(
            height: MediaQuery.sizeOf(ctx).height * 0.86,
            decoration: const BoxDecoration(
              color: PosColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildTicketPanel(
              inSheet: true,
              closeSheet: () => Navigator.of(ctx).maybePop(),
            ),
          );
        },
      ),
    );
    _sheetSetState = null;
  }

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
        _basket.addAll(jsonMapList(payload['items']).map(BasketItem.fromJson));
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

  Future<bool> _openTable(Map<String, dynamic> table) async {
    final capacity = jsonInt(table, 'capacity', 0);
    final guests = capacity > 0 ? capacity : 1;
    try {
      final created = jsonMap(
        await _api.postJson(
          '/api/v1/tables/${table['id']}/session',
          body: {'guest_count': guests},
        ),
      );
      if (!mounted) return false;
      setState(() {
        _sessionId = jsonString(created, 'id');
        _sessionDetail = created;
        _takeawayMode = false;
        _phoneTab = 0;
        _railTab = 0;
        _tableInputError = null;
      });
      await _loadBasketForTarget();
      await _loadFloor();
      if (mounted) {
        showSnack(
          context,
          'Mesa ${jsonString(table, 'label')} aberta. Escolha os produtos e envie a primeira rodada.',
          duration: const Duration(seconds: 2),
        );
      }
      return true;
    } on PosApiException catch (e) {
      if (e.statusCode == 409) {
        await _loadFloor(silent: true);
        final tableId = jsonString(table, 'id');
        Map<String, dynamic>? fresh;
        for (final t in _allFloorTables()) {
          if (jsonString(t, 'id') == tableId) {
            fresh = t;
            break;
          }
        }
        final sessionId = fresh == null ? '' : jsonString(fresh, 'session_id');
        if (mounted && sessionId.isNotEmpty) {
          await _selectSession(sessionId);
          if (mounted) {
            showSnack(
              context,
              'Mesa ${jsonString(table, 'label')} já foi aberta por outro utilizador. Abrimos a mesa existente.',
              duration: const Duration(seconds: 2),
            );
          }
          return true;
        }
      }
      if (mounted) showSnack(context, e.message, error: true);
      return false;
    }
  }

  List<Map<String, dynamic>> _allFloorTables() =>
      _floorZones.expand((z) => jsonMapList(z['tables'])).toList();

  Map<String, dynamic>? _findFloorTable(String raw) {
    final key = tableLookupKey(raw);
    if (key.isEmpty) return null;
    for (final t in _allFloorTables()) {
      final label = jsonString(t, 'label');
      if (tableLookupKey(label) == key ||
          label.trim().toLowerCase() == raw.trim().toLowerCase()) {
        return t;
      }
    }
    return null;
  }

  Future<void> _onTapTable(Map<String, dynamic> t) async {
    final status = jsonString(t, 'status', 'free');
    final sessionId = t['session_id'] as String?;
    final mergedInto = jsonString(t, 'merged_into_session_id');
    final mergedIntoLabel = jsonString(t, 'merged_into_table_label');
    final isMerged = status == 'merged' && mergedInto.isNotEmpty;
    final label = jsonString(t, 'label');
    if (isMerged) {
      await _selectSession(mergedInto);
      if (mounted && mergedIntoLabel.isNotEmpty) {
        showSnack(
          context,
          'A Mesa $label está juntada à Mesa $mergedIntoLabel.',
        );
      }
      return;
    }
    if (sessionId != null && sessionId.isNotEmpty) {
      await _selectSession(sessionId);
    } else {
      await _openTable(t);
    }
  }

  Future<void> _openTableKeypad() async {
    final picked = await showTableKeypadSheet(
      context,
      tables: _allFloorTables(),
      initial: _tableNumberController.text,
    );
    if (picked == null || picked.trim().isEmpty || !mounted) return;
    _tableNumberController.text = picked;
    await _resolveTableNumber();
  }

  Future<void> _resolveTableNumber() async {
    if (_openingTable) return;
    final raw = _tableNumberController.text;
    if (raw.trim().isEmpty) {
      setState(() => _tableInputError = 'Introduza o número da mesa.');
      return;
    }
    setState(() {
      _openingTable = true;
      _tableInputError = null;
    });
    try {
      var table = _findFloorTable(raw);
      if (table == null) {
        await _loadFloor(silent: true);
        table = _findFloorTable(raw);
      }
      if (!mounted) return;
      if (table == null) {
        setState(
          () => _tableInputError =
              'Mesa "$raw" não encontrada. Confirme o número ou escolha na sala.',
        );
        return;
      }
      final label = jsonString(table, 'label');
      if (jsonBool(table, 'disabled')) {
        setState(() => _tableInputError = 'A Mesa $label está desativada.');
        return;
      }
      if (jsonString(table, 'status') == 'merged') {
        final targetSession = jsonString(table, 'merged_into_session_id');
        if (targetSession.isNotEmpty) {
          final targetLabel = jsonString(table, 'merged_into_table_label');
          await _selectSession(targetSession);
          if (!mounted) return;
          _tableNumberController.clear();
          showSnack(
            context,
            targetLabel.isEmpty
                ? 'Mesa $label está juntada. Abrimos a mesa de destino.'
                : 'A Mesa $label está juntada à Mesa $targetLabel. Abrimos essa mesa.',
          );
          return;
        }
      }
      final sessionId = table['session_id'] as String?;
      if (sessionId != null && sessionId.isNotEmpty) {
        await _selectSession(sessionId);
        if (!mounted) return;
        _tableNumberController.clear();
        showSnack(
          context,
          'Mesa $label aberta. Pode acrescentar mais itens a esta conta.',
        );
        return;
      }
      final opened = await _openTable(table);
      if (opened && mounted) {
        _tableNumberController.clear();
      }
    } finally {
      if (mounted) setState(() => _openingTable = false);
    }
  }

  Future<void> _selectSession(String? sessionId) async {
    if (sessionId == null) {
      setState(() {
        _sessionId = null;
        _sessionDetail = null;
        _tableInputError = null;
      });
      await _loadBasketForTarget();
      return;
    }
    setState(() {
      _sessionId = sessionId;
      _takeawayMode = false;
      _phoneTab = 0;
      _railTab = 0;
      _loadingSession = true;
      _tableInputError = null;
    });
    await _loadSessionDetail();
    await _loadBasketForTarget();
  }

  void _goToSection(int index) {
    setState(() => _section = index);
    if (index == 0) {
      _loadFloor(silent: true);
      if (_sessionId != null) _loadSessionDetail();
    }
  }

  Future<void> _startNewOrder() async {
    if (_sending) return;
    final hadBasket = _basket.isNotEmpty;
    final leaveLabel = _takeawayMode
        ? 'Takeaway'
        : jsonString(_sessionDetail ?? {}, 'table_label');
    setState(() {
      _section = 0;
      _phoneTab = 0;
      _railTab = 0;
      _takeawayMode = false;
      _sessionId = null;
      _sessionDetail = null;
      _tableInputError = null;
      _loadingSession = false;
    });
    _tableNumberController.clear();
    await _loadBasketForTarget();
    await _loadFloor(silent: true);
    if (!mounted) return;
    final kept = leaveLabel.isEmpty
        ? 'O carrinho ficou guardado.'
        : leaveLabel == 'Takeaway'
        ? 'O carrinho Takeaway ficou guardado.'
        : 'O carrinho da Mesa $leaveLabel ficou guardado.';
    showSnack(
      context,
      hadBasket
          ? 'Novo pedido. $kept'
          : 'Novo pedido. Escolha Mesa ou Takeaway.',
      duration: const Duration(milliseconds: 1400),
    );
  }

  Future<void> _loadSessionDetail({bool silent = false}) {
    return _sessionGate.run(
      silent: silent,
      task: (isSilent) => _performLoadSessionDetail(silent: isSilent),
    );
  }

  Future<void> _performLoadSessionDetail({required bool silent}) async {
    final id = _sessionId;
    if (id == null) return;
    final seq = ++_sessionSeq;
    if (!silent) setState(() => _loadingSession = true);
    try {
      final detail = jsonMap(await _api.getJson('/api/v1/sessions/$id'));
      if (!mounted || seq != _sessionSeq || _sessionId != id) return;
      setState(() => _sessionDetail = detail);
    } on PosApiException catch (e) {
      if (mounted && !silent) showSnack(context, e.message, error: true);
    } finally {
      if (mounted && !silent && seq == _sessionSeq && _sessionId == id) {
        setState(() => _loadingSession = false);
      }
    }
  }

  Future<void> _setTakeaway(bool value) async {
    if (value && !_takeawayMode && _basket.isNotEmpty) {
      final ok = await confirmDialog(
        context,
        title: 'Mudar para Takeaway',
        message: _sessionDetail != null
            ? 'A mesa atual continua aberta no servidor. O carrinho fica guardado e inicia um pedido Takeaway separado.'
            : 'Tem itens no carrinho atual. Mudar de modo irá guardar esse carrinho e abrir um novo carrinho Takeaway.',
      );
      if (!ok) return;
    }
    setState(() {
      _takeawayMode = value;
      _phoneTab = 0;
      _railTab = 0;
      _tableInputError = null;
      if (value) {
        _sessionId = null;
        _sessionDetail = null;
      }
    });
    await _loadBasketForTarget();
  }

  Future<void> _switchToDineIn() async {
    if (!_takeawayMode) return;
    if (_basket.isNotEmpty) {
      final ok = await confirmDialog(
        context,
        title: 'Mudar para Mesa',
        message: 'Tem itens no carrinho Takeaway. Mudar de modo irá guardar esse carrinho e iniciar um carrinho de mesa.',
      );
      if (!ok) return;
    }
    setState(() {
      _takeawayMode = false;
      _phoneTab = 0;
      _railTab = 0;
      _sessionId = null;
      _sessionDetail = null;
      _tableInputError = null;
    });
    await _loadBasketForTarget();
  }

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
              initialValue: tableId,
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
              initialValue: source,
              decoration: const InputDecoration(
                labelText: 'Mesa a juntar a esta',
              ),
              items: [
                for (final t in others)
                  DropdownMenuItem(
                    value: jsonString(t, 'session_id'),
                    child: Text('Mesa ${jsonString(t, 'label')}'),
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
      final sourceLabel = others
          .where((t) => jsonString(t, 'session_id') == source)
          .map((t) => jsonString(t, 'label'))
          .firstOrNull;
      final updated = jsonMap(
        await _api.postJson(
          '/api/v1/sessions/$id/merge',
          body: {'source_session_id': source},
        ),
      );
      if (mounted) {
        setState(() => _sessionDetail = updated);
        if (sourceLabel != null) {
          showSnack(
            context,
            'Mesa $sourceLabel juntada à Mesa ${jsonString(target, 'table_label')}. Os pedidos entram na mesma conta.',
          );
        }
      }
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _separateSession(Map<String, dynamic> merged) async {
    final id = _sessionId;
    if (id == null) return;
    final label = jsonString(merged, 'table_label');
    final sourceId = jsonString(merged, 'session_id');
    Map<String, dynamic> target;
    try {
      target = jsonMap(await _api.getJson('/api/v1/sessions/$id'));
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    setState(() => _sessionDetail = target);
    final targetLabel = jsonString(target, 'table_label');
    final result = await showSeparateTableDialog(
      context,
      sourceSessionId: sourceId,
      sourceLabel: label,
      targetLabel: targetLabel,
      targetSession: target,
    );
    if (result == null || !mounted) return;
    try {
      final updated = jsonMap(
        await _api.postJson(
          '/api/v1/sessions/$id/separate',
          body: {'source_session_id': sourceId, 'bill_item_ids': result},
        ),
      );
      if (!mounted) return;
      setState(() => _sessionDetail = updated);
      await _loadFloor();
      if (mounted) {
        final moved = result.length;
        showSnack(
          context,
          moved == 0
              ? 'Mesa $label separada da Mesa $targetLabel.'
              : 'Mesa $label separada com $moved ${moved == 1 ? 'item' : 'itens'}.',
        );
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _separateFromShortcut() async {
    final detail = _sessionDetail;
    if (detail == null) return;
    final merged = jsonMapList(detail['merged_sessions']);
    if (merged.isEmpty) {
      showSnack(
        context,
        'Esta mesa não tem mesas juntadas para separar.',
        error: true,
      );
      return;
    }
    if (merged.length == 1) {
      await _separateSession(merged.first);
      return;
    }
    final chosen = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Separar qual mesa?'),
        children: [
          for (final m in merged)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, m),
              child: Row(
                children: [
                  const Icon(Icons.call_split_rounded, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Mesa ${jsonString(m, 'table_label')}')),
                  Text(
                    '${jsonInt(m, 'order_count')} pedido${jsonInt(m, 'order_count') == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (chosen != null) await _separateSession(chosen);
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

  void _openBillInCashier(String billId) {
    setState(() {
      _cashierBillId = billId;
      _section = 1;
    });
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
      final goCashier = await showDialog<bool>(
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
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Fechar'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.point_of_sale_rounded, size: 18),
              label: const Text('Pagar / Gerir conta'),
            ),
          ],
        ),
      );
      if (goCashier == true && mounted) {
        _openBillInCashier(billId);
      }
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

  Future<void> _cancelOrderItem(
    Map<String, dynamic> item,
    Map<String, dynamic> order,
  ) async {
    final pin = await promptText(
      context,
      title: 'Cancelar item',
      label: 'PIN de administrador',
      obscure: true,
      description:
          'Cancelar "${jsonString(item, 'name_pt')}"?\n\n'
          'Itens enviados à cozinha/bar só podem ser cancelados nos primeiros 3 minutos após o envio e com o PIN de proprietário/gerente. A cozinha/bar e a conta serão atualizadas. (Pedido enviado às ${formatClock(order['created_at'])})',
    );
    if (pin == null) return;
    if (pin.isEmpty) {
      if (mounted) {
        showSnack(context, 'Introduza o PIN de administrador.', error: true);
      }
      return;
    }
    try {
      await _api.postJson(
        '/api/v1/order-items/${item['id']}/cancel',
        body: {'pin': pin},
      );
      await _loadSessionDetail();
      await _loadFloor();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _addProduct(Map<String, dynamic> product) async {
    if (_basketStatus == 'failed') {
      if (mounted) {
        showSnack(
          context,
          'Existe um envio falhado. Repita o envio ou descarte o rascunho antes de adicionar novos itens.',
          error: true,
        );
      }
      return;
    }
    final productId = jsonString(product, 'id');
    final productName = jsonString(product, 'name_pt');
    final basePrice = jsonInt(product, 'price_cents');
    final station = jsonString(product, 'station', 'kitchen');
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
    if (groups.isEmpty) {
      BasketItem? existing;
      for (final it in _basket) {
        if (it.productId == productId &&
            it.isPlain &&
            it.unitBaseCents == basePrice) {
          existing = it;
          break;
        }
      }
      setState(() {
        _railTab = 0;
        if (existing != null) {
          existing.quantity++;
        } else {
          _basket.add(
            BasketItem(
              productId: productId,
              name: productName,
              station: station,
              unitBaseCents: basePrice,
              modifiersCents: 0,
              quantity: 1,
              course: '',
              notes: '',
              optionIds: const <String>[],
              modifierNames: const <String>[],
            ),
          );
        }
      });
      await _saveBasket();
      _syncSheet();
      return;
    }

    final result = await showProductModifierSheet(
      context,
      product: product,
      groups: groups,
    );
    if (result != null) {
      setState(() {
        _railTab = 0;
        _basket.add(result);
      });
      await _saveBasket();
      _syncSheet();
    }
  }

  Future<void> _decrementPlainProduct(String productId) async {
    if (_basketStatus == 'failed') return;
    final idx = _basket.lastIndexWhere(
      (it) => it.productId == productId && it.isPlain,
    );
    if (idx < 0) return;
    setState(() {
      if (_basket[idx].quantity > 1) {
        _basket[idx].quantity--;
      } else {
        _basket.removeAt(idx);
      }
    });
    await _saveBasket();
    _syncSheet();
  }

  Future<void> _decrementBasketIndex(int index) async {
    setState(() {
      if (_basket[index].quantity > 1) {
        _basket[index].quantity--;
      } else {
        _basket.removeAt(index);
      }
    });
    await _saveBasket();
    _syncSheet();
  }

  Future<void> _incrementBasketIndex(int index) async {
    setState(() => _basket[index].quantity++);
    await _saveBasket();
    _syncSheet();
  }

  Future<void> _removeBasketIndex(int index) async {
    setState(() => _basket.removeAt(index));
    await _saveBasket();
    _syncSheet();
  }

  Future<void> _editBasketIndex(int index) async {
    final item = _basket[index];
    final changed = await showBasketItemEditSheet(context, item: item);
    if (!changed || !mounted) return;
    setState(() {});
    await _saveBasket();
    _syncSheet();
  }

  Future<void> _clearBasket() async {
    if (_basket.isEmpty || _basketStatus == 'failed') return;
    if (_basket.length >= 2) {
      final ok = await confirmDialog(
        context,
        title: 'Limpar carrinho',
        message: 'Remover todos os $_basketQty itens não enviados?',
        confirmLabel: 'Limpar',
        destructive: true,
      );
      if (!ok) return;
    }
    setState(() => _basket.clear());
    await _saveBasket();
    _syncSheet();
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
      itemCount: _basketQty,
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
        itemCount: _basketQty,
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
      _syncSheet();
      final pickup = order['pickup_number'];
      showSnack(
        context,
        _takeawayMode
            ? 'Pedido Takeaway enviado${pickup != null ? ' · Nº $pickup' : ''}.'
            : 'Nova rodada enviada para cozinha/bar. Pode continuar a acrescentar itens a esta mesa.',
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
        itemCount: _basketQty,
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _basketStatus = 'failed';
        _basketError = e.isNetworkError || e.isTimeout
            ? 'Sem ligação ao servidor. O pedido NÃO foi confirmado; pode repetir o envio em segurança (mesmo submission_id, sem duplicar).'
            : e.message;
      });
      _syncSheet();
    }
  }

  Future<void> _sendFromBasket({VoidCallback? closeSheet}) async {
    await _sendOrder();
    if (closeSheet != null && _basket.isEmpty) closeSheet();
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
      if (mounted) {
        showSnack(
          context,
          'O rascunho local deste envio já não existe. Consulte os pedidos da mesa.',
          error: true,
        );
      }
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
      if (mounted) {
        showSnack(
          context,
          'O rascunho local deste envio está vazio.',
          error: true,
        );
      }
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
    _syncSheet();
  }

  Future<void> _dismissSubmission(String submissionId) async {
    await widget.session.database.deleteDraft('submission_$submissionId');
  }

  void _openQuickNavSheet() {
    final detail = _sessionDetail;
    final tableLabel = detail == null ? '' : jsonString(detail, 'table_label');
    final merged = _takeawayMode || detail == null
        ? const <Map<String, dynamic>>[]
        : jsonMapList(detail['merged_sessions']);
    showWaiterQuickNavSheet(
      context,
      currentSection: _section,
      sending: _sending,
      tableLabel: tableLabel,
      hasMergedSessions: merged.isNotEmpty,
      onNewOrder: _startNewOrder,
      onSeparate: _separateFromShortcut,
      onSelectSection: _goToSection,
      onOpenSettings: _openSettingsSheet,
    );
  }

  void _openSettingsSheet() {
    final rest = _restaurantId;
    if (rest == null) return;
    showWaiterSettingsSheet(
      context,
      session: widget.session,
      monitor: widget.monitor,
      currentRestaurantId: rest,
      onRefresh: _reloadAll,
      onLogout: widget.onLogout,
      onOpenPrinterSettings: widget.localPrinterEnabled
          ? _openPrinterSettings
          : null,
    );
  }

  Future<void> _openPrinterSettings() async {
    final rest = _restaurantId;
    if (rest == null) return;
    final prefKey = waiterPrinterPrefKey(rest);
    final initial = await loadDevicePrinterConfig(
      widget.session.database,
      prefKey,
    );
    if (!mounted) return;
    final updated = await showDevicePrinterSettingsDialog(
      context,
      initial: initial,
      service: _printerService,
      restaurantName: jsonString(
        widget.session.selectedRestaurant ?? {},
        'name',
      ),
      scopeLabel: 'Sala',
      onRemove: () async {
        await deleteDevicePrinterConfig(widget.session.database, prefKey);
        if (!mounted) return;
        showSnack(context, 'Impressora local removida.');
      },
    );
    if (updated == null || !mounted) return;
    await saveDevicePrinterConfig(widget.session.database, prefKey, updated);
    if (!mounted) return;
    showSnack(context, 'Impressora guardada.');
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
        if (_section > 0) return _sectionView(context, wide);
        if (!wide) return _phoneSala(context);
        return _desktopSala(context);
      },
    );
  }

  Widget _sectionView(BuildContext context, bool wide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? 20 : 4,
            wide ? 14 : 2,
            wide ? 20 : 4,
            wide ? 8 : 0,
          ),
          child: wide ? _desktopTopBar(context) : _phoneTopBar(context),
        ),
        Expanded(
          child: CashierPage(
            key: ValueKey('waiter-cashier-$_restaurantId'),
            session: widget.session,
            monitor: widget.monitor,
            embedded: true,
            selectedTab: _section - 1,
            selectedBillId: _cashierBillId,
            printerService: widget.printerService,
            socketFactory: widget.socketFactory,
            onDataChanged: () {
              _loadFloor(silent: true);
              if (_sessionId != null) _loadSessionDetail();
            },
          ),
        ),
      ],
    );
  }

  Widget _desktopTopBar(BuildContext context) {
    final restName = jsonString(
      widget.session.selectedRestaurant ?? {},
      'name',
    );
    final user = widget.session.user ?? const <String, dynamic>{};
    const sections = [
      (0, 'Sala', Icons.table_restaurant_outlined),
      (1, 'Contas', Icons.receipt_long_outlined),
      (2, 'Histórico', Icons.history_rounded),
      (3, 'Turno', Icons.point_of_sale_outlined),
      (4, 'Takeaway online', Icons.delivery_dining_outlined),
    ];
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  restName.isEmpty ? 'Sala & Caixa' : restName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
                const SizedBox(width: 14),
                for (final s in sections)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: PosRadii.pillBorder,
                      onTap: () => _goToSection(s.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 130),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _section == s.$1
                              ? PosColors.darkNavy
                              : PosColors.white,
                          borderRadius: PosRadii.pillBorder,
                          border: Border.all(
                            color: _section == s.$1
                                ? PosColors.darkNavy
                                : PosColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              s.$3,
                              size: 15,
                              color: _section == s.$1
                                  ? PosColors.white
                                  : PosColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.$2,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _section == s.$1
                                    ? PosColors.white
                                    : PosColors.darkNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        ListenableBuilder(
          listenable: widget.monitor,
          builder: (_, _) => PosConnectionIndicator(
            status: widget.monitor.status,
            compact: true,
          ),
        ),
        if (jsonString(user, 'name').isNotEmpty) ...[
          const SizedBox(width: 10),
          Text(
            '${jsonString(user, 'name')} · ${waiterRoleLabel(widget.session.roleFor(_restaurantId!))}',
            style: const TextStyle(
              color: PosColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _desktopSala(BuildContext context) {
    final hasTarget = _takeawayMode || _sessionDetail != null;
    final loadingTarget = !hasTarget && _sessionId != null;

    if (!hasTarget && !loadingTarget) {
      // Full-width floor view — no wasted empty 380px basket rail.
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _desktopTopBar(context),
            const SizedBox(height: 12),
            _offlineBanner(),
            WaiterFloorView(
              compact: false,
              loadingFloor: _loadingFloor,
              floorError: _floorError,
              floorZones: _floorZones,
              floorFilter: _floorFilter,
              pendingQrOrders: _pendingQrOrders,
              reservations: _reservations,
              tableNumberController: _tableNumberController,
              tableInputError: _tableInputError,
              openingTable: _openingTable,
              onSelectTakeaway: () => _setTakeaway(true),
              onSubmitTableNumber: _resolveTableNumber,
              onOpenKeypad: _openTableKeypad,
              onFilterChanged: (f) => setState(() => _floorFilter = f),
              onRefreshFloor: _loadFloor,
              onReloadAll: _reloadAll,
              onTapTable: _onTapTable,
              onSelectSession: _selectSession,
              onRefreshReservations: _loadReservations,
              onConfirmReservation: _confirmReservation,
              onSeatReservation: _seatReservation,
              onNoShowReservation: _noShowReservation,
              trailingSection: _buildSubmissionsCard(),
            ),
          ],
        ),
      );
    }

    // Active table or takeaway: left pane puts the menu IMMEDIATELY at eye level,
    // right 390px rail holds both the live basket AND sent rounds / bill actions.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: PosColors.white,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _offlineBanner(),
                    _desktopActiveContextBar(context),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: loadingTarget
                    ? const Center(child: PosLoadingIndicator())
                    : WaiterMenuView(
                        compact: false,
                        loadingMenu: _loadingMenu,
                        menuError: _menuError,
                        activeMenu: _activeMenu,
                        offline: _offline,
                        searchController: _searchController,
                        search: _search,
                        categoryId: _categoryId,
                        stationFilter: _stationFilter,
                        basketQtyByProduct: _basketQtyByProduct,
                        hasPlainBasketItemByProduct:
                            _hasPlainBasketItemByProduct,
                        onRetryMenu: _loadMenuData,
                        onSearchChanged: (v) => setState(() => _search = v),
                        onCategoryChanged: (id) =>
                            setState(() => _categoryId = id),
                        onStationFilterChanged: (s) =>
                            setState(() => _stationFilter = s),
                        onTapProduct: _addProduct,
                        onDecrementPlainProduct: _decrementPlainProduct,
                      ),
              ),
            ],
          ),
        ),
        SizedBox(width: 390, child: _buildTicketPanel(inSheet: false)),
      ],
    );
  }

  Widget _desktopActiveContextBar(BuildContext context) {
    if (_takeawayMode) {
      return Row(
        children: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: _switchToDineIn,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Mesas'),
          ),
          const SizedBox(width: 12),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: PosColors.blue.withValues(alpha: 0.1),
              borderRadius: PosRadii.smBorder,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: PosColors.blue,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Takeaway',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
                Text(
                  'Para levar · nº de recolha atribuído no envio',
                  style: TextStyle(
                    fontSize: 12,
                    color: PosColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: widget.monitor,
            builder: (_, _) => PosConnectionIndicator(
              status: widget.monitor.status,
              compact: true,
            ),
          ),
        ],
      );
    }

    final detail = _sessionDetail;
    if (detail == null) return const SizedBox.shrink();
    final status = jsonString(detail, 'status');
    final merged = jsonMapList(detail['merged_sessions']);
    final bill = detail['bill'] == null ? null : jsonMap(detail['bill']);
    final billId = bill == null ? '' : jsonString(bill, 'id');
    final billTotal = bill == null ? 0 : jsonInt(bill, 'total_cents');
    final label = jsonString(detail, 'table_label');
    final zoneName = jsonString(detail, 'zone_name');
    final guests = jsonInt(detail, 'guest_count');
    final elapsed = compactElapsed(detail['opened_at']);

    return Row(
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          onPressed: () => _selectSession(null),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Mesas'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  'Mesa $label',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PosStatusBadge(
                label: statusLabel(status),
                tone: toneForStatus(status),
              ),
              if (merged.isNotEmpty) ...[
                const SizedBox(width: 6),
                PosStatusBadge(
                  label:
                      '${merged.length} juntada${merged.length == 1 ? '' : 's'}',
                  tone: PosBadgeTone.info,
                ),
              ],
              if (zoneName.isNotEmpty || guests > 0 || elapsed.isNotEmpty) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    [
                      if (zoneName.isNotEmpty) zoneName,
                      if (guests > 0) '$guests lug.',
                      if (elapsed.isNotEmpty) elapsed,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: PosColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (_loadingSession) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
        ),
        if (billTotal > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: PosColors.background,
              borderRadius: PosRadii.smBorder,
              border: Border.all(color: PosColors.border),
            ),
            child: Text(
              formatCents(billTotal),
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: PosColors.darkNavy,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (status == 'open') ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: _requestBill,
            icon: const Icon(Icons.request_quote_outlined, size: 17),
            label: const Text('Pedir conta'),
          ),
          const SizedBox(width: 6),
        ],
        if (billId.isNotEmpty && billTotal > 0) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: () => _openBillInCashier(billId),
            icon: const Icon(Icons.point_of_sale_rounded, size: 17),
            label: const Text('Cobrar'),
          ),
          const SizedBox(width: 4),
        ],
        _contextOverflowMenu(
          billId: billId,
          billTotal: billTotal,
          status: status,
          hasMerged: merged.isNotEmpty,
        ),
      ],
    );
  }

  Widget _phoneSala(BuildContext context) {
    final hasTarget = _takeawayMode || _sessionDetail != null;
    final loadingTarget = !hasTarget && _sessionId != null;
    if (!hasTarget && !loadingTarget) {
      return Scaffold(
        backgroundColor: PosColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _phoneTopBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _offlineBanner(),
                      WaiterFloorView(
                        compact: true,
                        loadingFloor: _loadingFloor,
                        floorError: _floorError,
                        floorZones: _floorZones,
                        floorFilter: _floorFilter,
                        pendingQrOrders: _pendingQrOrders,
                        reservations: _reservations,
                        tableNumberController: _tableNumberController,
                        tableInputError: _tableInputError,
                        openingTable: _openingTable,
                        onSelectTakeaway: () => _setTakeaway(true),
                        onSubmitTableNumber: _resolveTableNumber,
                        onOpenKeypad: _openTableKeypad,
                        onFilterChanged: (f) =>
                            setState(() => _floorFilter = f),
                        onRefreshFloor: _loadFloor,
                        onReloadAll: _reloadAll,
                        onTapTable: _onTapTable,
                        onSelectSession: _selectSession,
                        onRefreshReservations: _loadReservations,
                        onConfirmReservation: _confirmReservation,
                        onSeatReservation: _seatReservation,
                        onNoShowReservation: _noShowReservation,
                        trailingSection: _buildSubmissionsCard(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final status = jsonString(_sessionDetail ?? {}, 'status');
    final sessionOpen =
        _takeawayMode || status == 'open' || status == 'bill_requested';
    return Scaffold(
      backgroundColor: PosColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _phoneTopBar(context),
            if (loadingTarget)
              const Expanded(child: Center(child: PosLoadingIndicator()))
            else ...[
              if (_offline ||
                  widget.monitor.status == ApiConnectionStatus.offline)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _offlineBanner(),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
                child: _phoneContextBar(context),
              ),
              if (!_takeawayMode) _phoneWorkspaceTabs(context),
              Expanded(child: _phoneWorkspaceBody(context)),
            ],
          ],
        ),
      ),
      bottomNavigationBar: (!loadingTarget && hasTarget)
          ? WaiterPhoneBottomBar(
              basketQty: _basketQty,
              basketTotal: _basketTotal,
              basketStatus: _basketStatus,
              targetReady: _takeawayMode || _sessionId != null,
              sessionOpen: sessionOpen,
              sending: _sending,
              onNewOrder: _startNewOrder,
              onOpenBasket: _showBasketSheet,
              onSend: _sendOrder,
            )
          : null,
    );
  }

  Widget _phoneTopBar(BuildContext context) {
    const titles = {
      0: 'Mesas',
      1: 'Contas',
      2: 'Histórico',
      3: 'Turno / Caixa',
      4: 'Takeaway online',
    };
    return Container(
      height: 48,
      color: PosColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Menu rápido',
            onPressed: _openQuickNavSheet,
            icon: const Icon(Icons.menu_rounded, size: 25),
          ),
          Expanded(
            child: Text(
              titles[_section] ?? 'Mesas',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: PosColors.darkNavy,
              ),
            ),
          ),
          if (_section > 0)
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => _goToSection(0),
              child: const Text('Mesas'),
            ),
          ListenableBuilder(
            listenable: widget.monitor,
            builder: (_, _) {
              final dotColor = switch (widget.monitor.status) {
                ApiConnectionStatus.online => PosColors.success,
                ApiConnectionStatus.degraded ||
                ApiConnectionStatus.checking => PosColors.warning,
                ApiConnectionStatus.offline => PosColors.error,
                ApiConnectionStatus.unknown => PosColors.textMuted,
              };
              return GestureDetector(
                onTap: _openSettingsSheet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Ajustes',
            visualDensity: VisualDensity.compact,
            onPressed: _openSettingsSheet,
            icon: const Icon(Icons.settings_outlined, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _phoneContextBar(BuildContext context) {
    if (_takeawayMode) return _phoneTakeawayBar(context);
    final detail = _sessionDetail;
    if (detail == null) return const SizedBox.shrink();
    final status = jsonString(detail, 'status');
    final merged = jsonMapList(detail['merged_sessions']);
    final bill = detail['bill'] == null ? null : jsonMap(detail['bill']);
    final billId = bill == null ? '' : jsonString(bill, 'id');
    final billTotal = bill == null ? 0 : jsonInt(bill, 'total_cents');
    final label = jsonString(detail, 'table_label');
    final elapsed = compactElapsed(detail['opened_at']);
    final parts = <String>[
      statusLabel(status),
      if (billTotal > 0) 'Conta ${formatCents(billTotal)}',
      if (elapsed.isNotEmpty) elapsed,
      if (merged.isNotEmpty)
        '${merged.length} juntada${merged.length == 1 ? '' : 's'}',
    ];
    final accent = status == 'bill_requested'
        ? PosColors.warning
        : PosColors.blue;
    return Material(
      color: PosColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: PosRadii.mdBorder,
        side: BorderSide(color: accent, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 2, 7),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.table_restaurant_outlined,
                color: accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Mesa $label',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: PosColors.darkNavy,
                          ),
                        ),
                      ),
                      if (_loadingSession) ...[
                        const SizedBox(width: 6),
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    parts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: status == 'bill_requested'
                          ? PosColors.warning
                          : PosColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (billId.isNotEmpty && billTotal > 0)
              SizedBox(
                height: 36,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => _openBillInCashier(billId),
                  child: const Text('Cobrar'),
                ),
              )
            else
              IconButton(
                tooltip: 'Ver conta',
                visualDensity: VisualDensity.compact,
                onPressed: _viewBill,
                icon: const Icon(Icons.receipt_long_outlined, size: 21),
              ),
            _contextOverflowMenu(
              billId: billId,
              billTotal: billTotal,
              status: status,
              hasMerged: merged.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }

  Widget _contextOverflowMenu({
    required String billId,
    required int billTotal,
    required String status,
    required bool hasMerged,
  }) {
    return PopupMenuButton<String>(
      tooltip: 'Mais ações',
      icon: const Icon(Icons.more_vert),
      padding: EdgeInsets.zero,
      onSelected: (v) {
        switch (v) {
          case 'bill':
            _viewBill();
            break;
          case 'request_bill':
            _requestBill();
            break;
          case 'merge':
            _mergeSession();
            break;
          case 'separate':
            _separateFromShortcut();
            break;
          case 'transfer':
            _transferSession();
            break;
          case 'switch':
            _selectSession(null);
            break;
        }
      },
      itemBuilder: (_) => [
        if (billId.isNotEmpty && billTotal > 0)
          const PopupMenuItem(
            value: 'bill',
            child: Row(
              children: [
                Icon(Icons.receipt_long_outlined, size: 18),
                SizedBox(width: 8),
                Text('Ver conta'),
              ],
            ),
          ),
        if (status == 'open')
          const PopupMenuItem(
            value: 'request_bill',
            child: Row(
              children: [
                Icon(Icons.request_quote_outlined, size: 18),
                SizedBox(width: 8),
                Text('Pedir conta'),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'merge',
          child: Row(
            children: [
              Icon(Icons.merge_type, size: 18),
              SizedBox(width: 8),
              Text('Juntar mesa'),
            ],
          ),
        ),
        if (hasMerged)
          const PopupMenuItem(
            value: 'separate',
            child: Row(
              children: [
                Icon(Icons.call_split_rounded, size: 18),
                SizedBox(width: 8),
                Text('Separar mesa'),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'transfer',
          child: Row(
            children: [
              Icon(Icons.swap_horiz, size: 18),
              SizedBox(width: 8),
              Text('Transferir mesa'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'switch',
          child: Row(
            children: [
              Icon(Icons.grid_view_rounded, size: 18),
              SizedBox(width: 8),
              Text('Trocar mesa'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _phoneTakeawayBar(BuildContext context) {
    return Material(
      color: PosColors.blue.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: PosRadii.mdBorder,
        side: const BorderSide(color: PosColors.blue, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: PosColors.blue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: PosColors.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Takeaway',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: PosColors.darkNavy,
                    ),
                  ),
                  Text(
                    'Para levar · nº de recolha no envio',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _switchToDineIn,
              child: const Text('Voltar à mesa'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _phoneWorkspaceTabs(BuildContext context) {
    final count = jsonMapList(_sessionDetail?['orders']).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: PosColors.white,
          borderRadius: PosRadii.mdBorder,
          border: Border.all(color: PosColors.border),
        ),
        child: Row(
          children: [
            _phoneTabButton(
              index: 0,
              label: 'Menu',
              icon: Icons.restaurant_menu_rounded,
            ),
            const SizedBox(width: 4),
            _phoneTabButton(
              index: 1,
              label: 'Pedidos${count > 0 ? ' ($count)' : ''}',
              icon: Icons.receipt_long_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _phoneTabButton({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final selected = _phoneTab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () => setState(() => _phoneTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 38,
          decoration: BoxDecoration(
            color: selected ? PosColors.darkNavy : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? PosColors.white : PosColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? PosColors.white : PosColors.darkNavy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _phoneWorkspaceBody(BuildContext context) {
    if (_takeawayMode || _phoneTab == 0) {
      return WaiterMenuView(
        compact: true,
        loadingMenu: _loadingMenu,
        menuError: _menuError,
        activeMenu: _activeMenu,
        offline: _offline,
        searchController: _searchController,
        search: _search,
        categoryId: _categoryId,
        stationFilter: _stationFilter,
        basketQtyByProduct: _basketQtyByProduct,
        hasPlainBasketItemByProduct: _hasPlainBasketItemByProduct,
        onRetryMenu: _loadMenuData,
        onSearchChanged: (v) => setState(() => _search = v),
        onCategoryChanged: (id) => setState(() => _categoryId = id),
        onStationFilterChanged: (s) => setState(() => _stationFilter = s),
        onTapProduct: _addProduct,
        onDecrementPlainProduct: _decrementPlainProduct,
        footer: _takeawayMode ? _buildSubmissionsCard() : null,
      );
    }
    final orders = _buildOrdersContent(compact: true);
    if (orders == null) return const SizedBox.shrink();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
      child: orders,
    );
  }

  Widget? _buildOrdersContent({required bool compact}) {
    final detail = _sessionDetail;
    if (detail == null) return null;
    return WaiterOrdersContent(
      detail: detail,
      compact: compact,
      onAddItems: () {
        if (compact) {
          setState(() => _phoneTab = 0);
        } else {
          setState(() => _railTab = 0);
        }
      },
      onMerge: _mergeSession,
      onSeparateShortcut: _separateFromShortcut,
      onSeparateMerged: _separateSession,
      onTransfer: _transferSession,
      onSwitchTable: () => _selectSession(null),
      onRequestBill: _requestBill,
      onViewBill: _viewBill,
      onOpenCashier: _openBillInCashier,
      onCancelOrderItem: _cancelOrderItem,
      submissionsSection: _buildSubmissionsCard(),
    );
  }

  Widget _buildTicketPanel({required bool inSheet, VoidCallback? closeSheet}) {
    return WaiterTicketPanel(
      takeawayMode: _takeawayMode,
      sessionId: _sessionId,
      sessionDetail: _sessionDetail,
      basket: _basket,
      basketStatus: _basketStatus,
      basketError: _basketError,
      basketSubmissionId: _basketSubmissionId,
      sending: _sending,
      inSheet: inSheet,
      railTab: _railTab,
      onRailTabChanged: (t) => setState(() => _railTab = t),
      onCloseSheet: closeSheet,
      onDecrementItem: _decrementBasketIndex,
      onIncrementItem: _incrementBasketIndex,
      onEditItem: _editBasketIndex,
      onRemoveItem: _removeBasketIndex,
      onClearBasket: _clearBasket,
      onSend: () => _sendFromBasket(closeSheet: closeSheet),
      onDiscardFailed: _discardFailedDraft,
      ordersContent: inSheet ? null : _buildOrdersContent(compact: false),
    );
  }

  Widget? _buildSubmissionsCard() {
    if (_submissions.isEmpty) return null;
    return WaiterSubmissionsCard(
      submissions: _submissions,
      onRetry: _retrySubmission,
      onDismiss: _dismissSubmission,
    );
  }

  Widget _offlineBanner() {
    if (!_offline && widget.monitor.status != ApiConnectionStatus.offline) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: PosColors.warning.withValues(alpha: 0.12),
        borderRadius: PosRadii.smBorder,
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
}

class _LoaderGate {
  Future<void>? _active;
  bool _queued = false;
  bool _queuedSilent = true;
  Completer<void>? _queuedCompleter;

  Future<void> run({
    required bool silent,
    required Future<void> Function(bool silent) task,
  }) {
    if (_active != null) {
      _queued = true;
      _queuedSilent = _queuedSilent && silent;
      return (_queuedCompleter ??= Completer<void>()).future;
    }
    final active = _run(silent, task);
    _active = active;
    return active;
  }

  Future<void> _run(
    bool silent,
    Future<void> Function(bool silent) task,
  ) async {
    var nextSilent = silent;
    try {
      while (true) {
        _queued = false;
        _queuedSilent = true;
        await task(nextSilent);
        if (!_queued) break;
        nextSilent = _queuedSilent;
      }
    } finally {
      _active = null;
      final completer = _queuedCompleter;
      _queuedCompleter = null;
      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }
    }
  }
}
