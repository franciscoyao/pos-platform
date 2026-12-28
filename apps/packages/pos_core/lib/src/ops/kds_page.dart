import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'ops_session.dart';
import 'ops_helpers.dart';
import 'kds_printer_page.dart';

class KdsPage extends StatefulWidget {
  const KdsPage({
    super.key,
    required this.session,
    required this.monitor,
    required this.station,
    this.socketFactory,
    this.clock,
  });
  final OpsSession session;
  final ApiConnectionMonitor monitor;
  final String station;
  final PosSocket Function(Uri uri)? socketFactory;
  final DateTime Function()? clock;

  @override
  State<KdsPage> createState() => _KdsPageState();
}

class _KdsPageState extends State<KdsPage> {
  List<Map<String, dynamic>> _tickets = [];
  List<Map<String, dynamic>> _pendingOrders = [];
  bool _loading = true;
  bool _offline = false;
  String? _error;
  int _latestEventId = 0;
  PosSocket? _socket;
  StreamSubscription<PosSocketStatus>? _socketStatusSub;
  StreamSubscription<dynamic>? _socketMsgSub;
  Timer? _pollTimer;
  Timer? _clockTimer;
  late final ValueNotifier<DateTime> _now;
  int _snapshotSeq = 0;
  Timer? _debounce;
  final Set<String> _knownIncoming = {};
  final Set<String> _seenItemIds = {};
  final Set<String> _newItemIds = {};
  final Set<String> _busyKeys = {};
  bool _initialLoadDone = false;
  bool _autoPrint = true;
  bool _autoReceive = true;
  bool _autoAccept = false;
  bool _togglingAutoAccept = false;
  bool _autoAcceptBusy = false;
  String _notificationSound = 'alert';
  int _warningMinutes = 10;
  int _criticalMinutes = 20;
  bool _autoPrintBusy = false;

  String? get _restaurantId => widget.session.selectedRestaurantId;
  PosApi get _api => widget.session.api;
  DateTime _clockNow() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _now = ValueNotifier<DateTime>(_clockNow());
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now.value = _clockNow();
    });
    _loadSnapshot(initial: true);
    _pollTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      if (_socket?.isConnected != true) {
        _loadSnapshot();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pollTimer?.cancel();
    _clockTimer?.cancel();
    _now.dispose();
    _socketMsgSub?.cancel();
    _socketStatusSub?.cancel();
    _socket?.dispose();
    widget.session.removeListener(_onSession);
    super.dispose();
  }

  void _onSession() {
    _disconnectSocket();
    if (mounted) _loadSnapshot(initial: true);
  }

  Future<void> _disconnectSocket() async {
    await _socketMsgSub?.cancel();
    await _socketStatusSub?.cancel();
    _socketMsgSub = null;
    _socketStatusSub = null;
    final sock = _socket;
    _socket = null;
    if (sock != null) await sock.dispose();
  }

  Future<void> _loadSnapshot({bool initial = false}) async {
    final rest = _restaurantId;
    if (rest == null) return;
    final seq = ++_snapshotSeq;
    if (initial && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final snap = jsonMap(
        await _api.getJson(
          '/api/v1/restaurants/$rest/kds?station=${widget.station}',
        ),
      );
      if (!mounted || seq != _snapshotSeq || rest != _restaurantId) return;
      final tickets = jsonMapList(snap['tickets']);
      final pending = jsonMapList(snap['pending_orders']);
      _detectNewIncoming(tickets, pending);
      _detectItemChanges(tickets);
      setState(() {
        _tickets = tickets;
        _pendingOrders = pending;
        _latestEventId = jsonInt(snap, 'latest_event_id', _latestEventId);
        _autoReceive = jsonBool(snap, 'auto_receive', _autoReceive);
        _autoAccept = jsonBool(snap, 'auto_accept', _autoAccept);
        _autoPrint = jsonBool(snap, 'auto_print', _autoPrint);
        final sound = jsonString(snap, 'notification_sound');
        if (sound.isNotEmpty) _notificationSound = sound;
        final warning = jsonInt(snap, 'warning_minutes', _warningMinutes);
        final critical = jsonInt(snap, 'critical_minutes', _criticalMinutes);
        if (warning > 0) _warningMinutes = warning;
        if (critical >= warning && critical > 0) _criticalMinutes = critical;
        _offline = false;
        _error = null;
        _loading = false;
      });
      if (_autoAccept) unawaited(_autoAcceptOrders());
      if (_autoPrint) unawaited(_autoProcessPrinters());
      if (_initialLoadDone == false || initial) {
        _initialLoadDone = true;
        unawaited(_connectSocket());
      }
    } on PosApiException catch (e) {
      if (!mounted || seq != _snapshotSeq) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _snapshotSeq) return;
      setState(() {
        _error = errorText(e);
        _loading = false;
      });
    }
  }

  Future<void> _toggleAutoAccept(bool next) async {
    final rest = _restaurantId;
    if (rest == null || _togglingAutoAccept) return;
    setState(() => _togglingAutoAccept = true);
    try {
      await _api.putJson(
        '/api/v1/restaurants/$rest/station-settings/${widget.station}',
        body: {
          'auto_receive': _autoReceive,
          'auto_accept': next,
          'auto_print': _autoPrint,
          'notification_sound': _notificationSound,
          'warning_minutes': _warningMinutes,
          'critical_minutes': _criticalMinutes,
        },
      );
      if (!mounted) return;
      setState(() => _autoAccept = next);
      showSnack(
        context,
        next
            ? 'Aceitação automática ativada.'
            : 'Aceitação automática desativada.',
      );
      if (next) {
        await _autoAcceptOrders();
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _togglingAutoAccept = false);
    }
  }

  Future<void> _autoAcceptOrders() async {
    if (_autoAcceptBusy || !_autoAccept || _restaurantId == null) return;
    _autoAcceptBusy = true;
    var changed = false;
    try {
      for (final o in List<Map<String, dynamic>>.from(_pendingOrders)) {
        final id = jsonString(o, 'id');
        if (id.isEmpty) continue;
        final key = 'accept:$id';
        if (_busyKeys.contains(key)) continue;
        _busyKeys.add(key);
        try {
          await _api.postJson('/api/v1/customer-orders/$id/accept', body: {});
          changed = true;
        } on PosApiException {
          // Another station or user may have acted on this order.
        } finally {
          _busyKeys.remove(key);
        }
      }
      for (final t in List<Map<String, dynamic>>.from(_tickets)) {
        final id = jsonString(t, 'id');
        if (id.isEmpty) continue;
        if (jsonString(t, 'status') != 'incoming' || jsonBool(t, 'held')) {
          continue;
        }
        final key = 'ticket:$id:acknowledge';
        if (_busyKeys.contains(key)) continue;
        _busyKeys.add(key);
        try {
          await _api.postJson('/api/v1/kds/tickets/$id/acknowledge', body: {});
          changed = true;
        } on PosApiException {
          // Ticket status may have already advanced.
        } finally {
          _busyKeys.remove(key);
        }
      }
    } finally {
      _autoAcceptBusy = false;
    }
    if (changed && mounted) {
      await _loadSnapshot();
    }
  }

  Future<void> _openPrinterPage() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => KdsPrinterPage(
          session: widget.session,
          monitor: widget.monitor,
          station: widget.station,
        ),
      ),
    );
    if (mounted) {
      await _loadSnapshot();
    }
  }

  void _detectNewIncoming(
    List<Map<String, dynamic>> tickets,
    List<Map<String, dynamic>> pending,
  ) {
    final incomingIds = <String>{};
    for (final t in tickets) {
      if (jsonString(t, 'status') == 'incoming') {
        incomingIds.add(jsonString(t, 'id'));
      }
    }
    for (final o in pending) {
      incomingIds.add('pending:${jsonString(o, 'id')}');
    }
    if (_initialLoadDone) {
      final fresh = incomingIds.difference(_knownIncoming);
      if (fresh.isNotEmpty) {
        _notifyNewOrder();
        if (_autoPrint) unawaited(_autoProcessPrinters());
      }
    }
    _knownIncoming
      ..clear()
      ..addAll(incomingIds);
  }

  void _detectItemChanges(List<Map<String, dynamic>> tickets) {
    for (final t in tickets) {
      if (jsonString(t, 'status') == 'completed') continue;
      for (final it in jsonMapList(t['items'])) {
        final id = jsonString(it, 'id');
        if (id.isEmpty) continue;
        if (!_seenItemIds.contains(id)) {
          if (_initialLoadDone) {
            _newItemIds.add(id);
            _notifyNewOrder();
          }
          _seenItemIds.add(id);
        }
      }
    }
  }

  void _notifyNewOrder() {
    switch (_notificationSound) {
      case 'none':
        return;
      case 'chime':
        SystemSound.play(SystemSoundType.click);
        HapticFeedback.selectionClick();
      default:
        SystemSound.play(SystemSoundType.alert);
        HapticFeedback.mediumImpact();
    }
  }

  String _elapsedLabelAt(DateTime? since, DateTime now) {
    if (since == null) return '';
    final diff = now.difference(since);
    final mins = diff.inMinutes;
    if (mins < 1) return '<1 min';
    if (mins < 60) return '$mins min';
    return '${diff.inHours}h${diff.inMinutes % 60}m';
  }

  Color _elapsedColor(DateTime? since, DateTime now) {
    if (since == null) return PosColors.textMuted;
    final mins = now.difference(since).inMinutes;
    if (mins < _warningMinutes) return PosColors.success;
    if (mins < _criticalMinutes) return PosColors.warning;
    return PosColors.error;
  }

  Future<void> _autoProcessPrinters() async {
    if (_autoPrintBusy || !_autoPrint) return;
    final rest = _restaurantId;
    if (rest == null) return;
    _autoPrintBusy = true;
    try {
      final printers =
          jsonMapList(await _api.getJson('/api/v1/restaurants/$rest/printers'))
              .where(
                (p) =>
                    jsonString(p, 'station') == widget.station &&
                    jsonBool(p, 'enabled'),
              )
              .toList();
      for (final p in printers) {
        final worker = PrintWorker(
          api: _api,
          database: widget.session.database,
          restaurantId: rest,
          printerId: jsonString(p, 'id'),
          station: widget.station,
        );
        final results = await worker.drain(maxJobs: 10);
        if (!mounted) return;
        for (final r in results) {
          if (r.outcome == PrintCycleOutcome.needsReview ||
              r.outcome == PrintCycleOutcome.failed) {
            showSnack(
              context,
              r.message ??
                  'Impressão por confirmar. Verifique antes de reimprimir.',
              error: true,
            );
          }
        }
      }
    } catch (_) {
      // Printing is best-effort; the persisted print queue keeps jobs pending.
    } finally {
      _autoPrintBusy = false;
    }
  }

  bool _isBusy(String key) => _busyKeys.contains(key);

  Future<void> _runOnce(String key, Future<void> Function() action) async {
    if (_busyKeys.contains(key)) return;
    setState(() => _busyKeys.add(key));
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busyKeys.remove(key));
    }
  }

  Future<void> _connectSocket() async {
    final rest = _restaurantId;
    final token = _api.authToken;
    if (rest == null || token == null) return;
    await _disconnectSocket();
    final uri = _api.config.webSocketUri(
      '/api/v1/ws?token=$token&restaurant_id=$rest&after=$_latestEventId',
    );
    final sock =
        widget.socketFactory?.call(uri) ??
        PosSocket(
          uri: uri,
          reconnectDelay: const Duration(seconds: 2),
          maxReconnectAttempts: 1000,
        );
    _socket = sock;
    _socketStatusSub = sock.statuses.listen((status) {
      if (status == PosSocketStatus.connected && mounted) {
        // Catch up on anything missed during the outage.
        _scheduleReload();
      }
      if (mounted) setState(() {});
    });
    _socketMsgSub = sock.messages.listen((raw) {
      Map<String, dynamic> msg = {};
      if (raw is Map) {
        msg = jsonMap(raw);
      } else if (raw is String) {
        try {
          msg = jsonMap(jsonDecode(raw));
        } catch (_) {}
      }
      final type = jsonString(msg, 'type');
      if (type == 'event') {
        final id = jsonInt(msg, 'id');
        if (id > _latestEventId) _latestEventId = id;
        _scheduleReload();
      } else if (type == 'resync' || type == 'connected') {
        _scheduleReload();
      }
    });
    unawaited(sock.connect());
    if (mounted) setState(() {});
  }

  void _scheduleReload() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _loadSnapshot();
    });
  }

  Future<void> _acceptPending(Map<String, dynamic> order) async {
    await _runOnce('accept:${order['id']}', () async {
      try {
        await _api.postJson(
          '/api/v1/customer-orders/${order['id']}/accept',
          body: {},
        );
        await _loadSnapshot();
        if (mounted) {
          showSnack(
            context,
            'Pedido ${jsonString(order, 'reference')} aceite.',
          );
        }
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Future<void> _rejectPending(Map<String, dynamic> order) async {
    final reason = await promptText(
      context,
      title: 'Rejeitar pedido ${jsonString(order, 'reference')}',
      label: 'Motivo comunicado ao cliente',
      initial: '',
    );
    if (reason == null) return;
    try {
      await _api.postJson(
        '/api/v1/customer-orders/${order['id']}/reject',
        body: {'reason': reason},
      );
      await _loadSnapshot();
      if (mounted) showSnack(context, 'Pedido rejeitado.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _ticketAction(Map<String, dynamic> ticket, String action) async {
    await _runOnce('ticket:${ticket['id']}:$action', () async {
      try {
        await _api.postJson(
          '/api/v1/kds/tickets/${ticket['id']}/$action',
          body: {},
        );
        await _loadSnapshot();
        if (action == 'release' && _autoPrint) {
          unawaited(_autoProcessPrinters());
        }
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Future<void> _itemStatus(Map<String, dynamic> item, String status) async {
    await _runOnce('item:${item['id']}:$status', () async {
      try {
        await _api.putJson(
          '/api/v1/order-items/${item['id']}/status',
          body: {'status': status},
        );
        await _loadSnapshot();
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Future<void> _itemHold(Map<String, dynamic> item, bool held) async {
    await _runOnce('itemhold:${item['id']}:$held', () async {
      try {
        await _api.putJson(
          '/api/v1/order-items/${item['id']}/hold',
          body: {'held': held},
        );
        await _loadSnapshot();
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Future<void> _orderAction(
    Map<String, dynamic> ticket,
    String action, {
    String? confirm,
  }) async {
    if (confirm != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirmar'),
          content: Text(confirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    await _runOnce('order:${ticket['order_id']}:$action', () async {
      try {
        await _api.postJson(
          '/api/v1/customer-orders/${ticket['order_id']}/$action',
          body: {},
        );
        await _loadSnapshot();
        if (mounted) {
          showSnack(
            context,
            action == 'collected'
                ? 'Takeaway marcado como recolhido.'
                : 'Takeaway marcado como não comparado.',
          );
        }
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Future<void> _reprint(Map<String, dynamic> ticket) async {
    await _runOnce('reprint:${ticket['id']}', () async {
      try {
        final jobsRaw = await _api.postJson(
          '/api/v1/kds/tickets/${ticket['id']}/reprint',
          body: {'idempotency_key': generateUuid()},
        );
        final jobs = jsonMapList(jobsRaw);
        if (mounted) {
          if (_autoPrint && jobs.isNotEmpty) {
            unawaited(_autoProcessPrinters());
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                jobs.isEmpty
                    ? 'Sem trabalhos de reimpressão criados.'
                    : '${jobs.length} reimpressão(ões) colocada(s) na fila.',
              ),
              backgroundColor: PosColors.darkNavy,
              action: jobs.isEmpty
                  ? null
                  : SnackBarAction(
                      label: 'Impressora',
                      textColor: Colors.white,
                      onPressed: _openPrinterPage,
                    ),
            ),
          );
        }
      } on PosApiException catch (e) {
        if (mounted) showSnack(context, e.message, error: true);
      }
    });
  }

  Widget _restaurantControl({
    required bool compact,
    required List<Map<String, dynamic>> restaurants,
    required String restName,
  }) {
    if (restaurants.length <= 1) {
      return Text(
        restName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: PosColors.textOnNavyMuted,
          fontSize: compact ? 12 : 13.5,
        ),
      );
    }
    final selectedId = widget.session.selectedRestaurantId;
    final value = restaurants.any((r) => jsonString(r, 'id') == selectedId)
        ? selectedId!
        : jsonString(restaurants.first, 'id');
    return Tooltip(
      message: 'Escolher restaurante',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? 220 : 230),
        child: Container(
          height: compact ? 30 : 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: PosColors.secondaryNavy,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: PosColors.navyBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: PosColors.secondaryNavy,
              iconEnabledColor: PosColors.white,
              iconSize: compact ? 20 : 22,
              style: TextStyle(
                color: PosColors.white,
                fontSize: compact ? 12 : 13.5,
                fontWeight: FontWeight.w600,
              ),
              items: [
                for (final r in restaurants)
                  DropdownMenuItem(
                    value: jsonString(r, 'id'),
                    child: Text(
                      jsonString(r, 'name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (next) {
                if (next != null &&
                    next != widget.session.selectedRestaurantId) {
                  widget.session.selectRestaurant(next);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rest = _restaurantId;
    if (rest == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosEmptyState(
          icon: Icons.soup_kitchen_outlined,
          title: 'Sem restaurante',
          message: 'A sua conta não tem acesso a nenhum restaurante ativo.',
        ),
      );
    }
    final incoming = _tickets
        .where(
          (t) => ['incoming', 'acknowledged'].contains(jsonString(t, 'status')),
        )
        .toList();
    final preparing = _tickets
        .where((t) => jsonString(t, 'status') == 'preparing')
        .toList();
    final ready = _tickets
        .where((t) => jsonString(t, 'status') == 'ready')
        .toList();
    final completed =
        _tickets.where((t) => jsonString(t, 'status') == 'completed').toList()
          ..sort(
            (a, b) => jsonString(
              b,
              'completed_at',
            ).compareTo(jsonString(a, 'completed_at')),
          );
    final stationLabel = widget.station == 'bar' ? 'BAR' : 'COZINHA';
    final restName = jsonString(
      widget.session.selectedRestaurant ?? {},
      'name',
    );
    final restaurants = widget.session.restaurants
        .where(
          (r) =>
              !jsonBool(r, 'archived') &&
              widget.session.roleFor(jsonString(r, 'id')).isNotEmpty,
        )
        .toList();

    return Container(
      color: PosColors.white,
      child: Column(
        children: [
          Container(
            color: PosColors.darkNavy,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 1300;
                final title = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'KDS · $stationLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: PosColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 17 : 20,
                        letterSpacing: 1,
                      ),
                    ),
                    if (compact &&
                        (restName.isNotEmpty || restaurants.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: _restaurantControl(
                          compact: true,
                          restaurants: restaurants,
                          restName: restName,
                        ),
                      ),
                  ],
                );
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.local_dining_rounded,
                            color: PosColors.white,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: title),
                          IconButton(
                            tooltip: 'Atualizar',
                            icon: const Icon(
                              Icons.refresh,
                              color: PosColors.white,
                            ),
                            onPressed: _loadSnapshot,
                          ),
                          IconButton(
                            tooltip: 'Impressora e definições',
                            icon: const Icon(
                              Icons.print_rounded,
                              color: Colors.white,
                            ),
                            onPressed: _openPrinterPage,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _socketBadge(),
                          PosConnectionIndicator(
                            status: widget.monitor.status,
                            compact: true,
                            onDark: true,
                          ),
                          _autoAcceptChip(),
                          if (!_autoReceive)
                            const PosStatusBadge(
                              label: 'Receção manual',
                              tone: PosBadgeTone.warning,
                            ),
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    const Icon(
                      Icons.local_dining_rounded,
                      color: PosColors.white,
                    ),
                    const SizedBox(width: 8),
                    title,
                    const SizedBox(width: 10),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _restaurantControl(
                          compact: false,
                          restaurants: restaurants,
                          restName: restName,
                        ),
                      ),
                    ),
                    if (!_autoReceive) ...[
                      const SizedBox(width: 8),
                      const PosStatusBadge(
                        label: 'Receção manual',
                        tone: PosBadgeTone.warning,
                      ),
                    ],
                    const Spacer(),
                    _autoAcceptChip(),
                    const SizedBox(width: 8),
                    _socketBadge(),
                    const SizedBox(width: 8),
                    PosConnectionIndicator(
                      status: widget.monitor.status,
                      compact: true,
                      onDark: true,
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Atualizar',
                      icon: const Icon(Icons.refresh, color: PosColors.white),
                      onPressed: _loadSnapshot,
                    ),
                    TextButton.icon(
                      onPressed: _openPrinterPage,
                      icon: Icon(
                        Icons.print_rounded,
                        color: PosColors.white.withValues(alpha: 0.9),
                        size: 20,
                      ),
                      label: const Text(
                        'Impressora',
                        style: TextStyle(color: PosColors.white),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (_offline)
            Container(
              width: double.infinity,
              color: PosColors.error,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: const Text(
                'Sem ligação ao servidor — a mostrar o último estado conhecido. A ligação é restabelecida automaticamente.',
                style: TextStyle(color: PosColors.white, fontSize: 12.5),
              ),
            ),
          if (_pendingOrders.isNotEmpty) _pendingStrip(),
          if (_error != null && _tickets.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: PosErrorMessage(message: _error!, onRetry: _loadSnapshot),
            ),
          if (_loading && _tickets.isEmpty)
            const Expanded(child: Center(child: PosLoadingIndicator()))
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 720) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _column('Recebidos', incoming, PosColors.blue),
                        ),
                        Expanded(
                          child: _column(
                            'Em preparação',
                            preparing,
                            PosColors.warning,
                          ),
                        ),
                        Expanded(
                          child: _column('Prontos', ready, PosColors.success),
                        ),
                        Expanded(
                          child: _column(
                            'Concluídos',
                            completed,
                            PosColors.textMuted,
                          ),
                        ),
                      ],
                    );
                  }
                  const columnWidth = 300.0;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: columnWidth,
                          child: _column('Recebidos', incoming, PosColors.blue),
                        ),
                        SizedBox(
                          width: columnWidth,
                          child: _column(
                            'Em preparação',
                            preparing,
                            PosColors.warning,
                          ),
                        ),
                        SizedBox(
                          width: columnWidth,
                          child: _column('Prontos', ready, PosColors.success),
                        ),
                        SizedBox(
                          width: columnWidth,
                          child: _column(
                            'Concluídos',
                            completed,
                            PosColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _pendingStrip() {
    final stripHeight = math.min(
      230.0,
      math.max(150.0, MediaQuery.sizeOf(context).height * 0.34),
    );
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: stripHeight),
      color: PosColors.warning.withValues(alpha: 0.12),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    size: 18,
                    color: PosColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Pedidos online por aceitar (${_pendingOrders.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: PosColors.darkNavy,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Text(
                'Aceite para enviar à cozinha/bar e criar a conta.',
                style: TextStyle(fontSize: 12, color: PosColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _pendingOrders.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, index) =>
                  _pendingOrderCard(_pendingOrders[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingOrderCard(Map<String, dynamic> o) {
    final items = jsonMapList(o['items']);
    final pickupAt = parseTime(o['pickup_at']);
    final etaAt = parseTime(o['estimated_pickup_at']) ?? pickupAt;
    final channel = jsonString(o, 'channel');
    final isQr = channel == 'qr';
    final tableLabel = jsonString(o, 'table_label');
    final round = jsonInt(o, 'round_number', 1);
    final channelLabel = channel == 'customer_web'
        ? 'Website'
        : isQr
        ? (tableLabel.isEmpty ? 'QR' : 'QR · Mesa $tableLabel')
        : channel;
    final contextLine = isQr
        ? '${tableLabel.isEmpty ? 'QR' : 'Mesa $tableLabel'} · Ronda $round · ${formatCents(jsonInt(o, 'total_cents'))}'
        : '${jsonString(o, 'customer_phone')} · Recolha ${etaAt != null ? formatClock(etaAt.toIso8601String()) : '--:--'} · ${formatCents(jsonInt(o, 'total_cents'))}';
    final cardWidth = (MediaQuery.sizeOf(context).width - 40)
        .clamp(260.0, 360.0)
        .toDouble();
    return SizedBox(
      width: cardWidth,
      child: PosCard(
        padding: const EdgeInsets.all(10),
        borderColor: PosColors.warning,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${jsonString(o, 'reference')} · ${jsonString(o, 'customer_name')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                PosStatusBadge(label: channelLabel, tone: PosBadgeTone.warning),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              contextLine,
              style: const TextStyle(
                fontSize: 12.5,
                color: PosColors.textSecondary,
              ),
            ),
            if (!isQr && jsonString(o, 'customer_email').isNotEmpty)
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
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const Divider(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final it in items)
                      Text(
                        '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}${jsonString(it, 'notes').isNotEmpty ? ' — ${jsonString(it, 'notes')}' : ''}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _rejectPending(o),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Rejeitar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PosColors.error,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _acceptPending(o),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Aceitar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _autoAcceptChip() {
    final active = _autoAccept;
    return Tooltip(
      message: 'Aceitar pedidos automaticamente ao chegar à estação',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _togglingAutoAccept ? null : () => _toggleAutoAccept(!active),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: active
                ? PosColors.blue.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? PosColors.blue
                  : Colors.white.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? Icons.bolt_rounded : Icons.pan_tool_alt_outlined,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                active ? 'Auto-aceitar: ON' : 'Auto-aceitar: OFF',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socketBadge() {
    final connected = _socket?.isConnected ?? false;
    final status = _socket?.status;
    final label = connected
        ? 'Tempo real'
        : status == PosSocketStatus.reconnecting
        ? 'A reconectar…'
        : status == PosSocketStatus.connecting
        ? 'A ligar…'
        : 'Sondagem';
    final color = connected ? PosColors.success : PosColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(connected ? Icons.bolt : Icons.sync, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _column(
    String title,
    List<Map<String, dynamic>> tickets,
    Color accent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: PosColors.background,
        border: Border(left: BorderSide(color: PosColors.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              border: Border(
                bottom: BorderSide(
                  color: accent.withValues(alpha: 0.4),
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: PosColors.darkNavy,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${tickets.length}',
                    style: const TextStyle(
                      color: PosColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: tickets.isEmpty
                ? Center(
                    child: Text(
                      title == 'Concluídos'
                          ? 'Sem histórico recente'
                          : 'Sem pedidos',
                      style: const TextStyle(
                        color: PosColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) =>
                        _ticketCard(tickets[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _ticketCard(Map<String, dynamic> t) {
    final ticketId = jsonString(t, 'id');
    final status = jsonString(t, 'status');
    final createdAt = parseTime(t['order_created_at'] ?? t['created_at']);
    var prepMinutes = 0;
    for (final it in jsonMapList(t['items'])) {
      if (jsonString(it, 'status') == 'cancelled') continue;
      final pm = jsonInt(it, 'prep_minutes');
      if (pm > prepMinutes) prepMinutes = pm;
    }
    final estimatedReady = prepMinutes > 0 && createdAt != null
        ? createdAt.add(Duration(minutes: prepMinutes))
        : null;
    final isTakeaway = jsonString(t, 'order_type') == 'takeaway';
    final held = jsonBool(t, 'held');
    final pickup = t['pickup_number'];
    final title = isTakeaway
        ? (pickup != null ? 'TAKEAWAY · Nº $pickup' : 'TAKEAWAY')
        : 'Mesa ${jsonString(t, 'table_label', '?')}';
    final items = jsonMapList(t['items']);
    final activeItems = items
        .where((it) => jsonString(it, 'status') != 'cancelled')
        .toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PosCard(
        padding: const EdgeInsets.all(10),
        borderColor: held
            ? const Color(0xFF7C3AED)
            : (status == 'ready'
                  ? PosColors.success
                  : (status == 'preparing'
                        ? PosColors.warning
                        : PosColors.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _now,
                  builder: (context, now, _) {
                    final elapsed = _elapsedLabelAt(createdAt, now);
                    final elapsedCol = _elapsedColor(createdAt, now);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: elapsedCol.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: elapsedCol.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: elapsedCol,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            elapsed,
                            style: TextStyle(
                              color: elapsedCol,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rodada ${jsonInt(t, 'round_number', 1)} · ${formatClock(t['order_created_at'])}${estimatedReady != null ? ' · previsto ${formatClock(estimatedReady.toIso8601String())}' : ''}${jsonInt(t, 'guest_count') > 0 ? ' · ${jsonInt(t, 'guest_count')} pess.' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (held)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: PosStatusBadge(
                      label: 'EM ESPERA',
                      tone: PosBadgeTone.warning,
                    ),
                  ),
                PosStatusBadge(
                  label: statusLabel(status),
                  tone: toneForStatus(status),
                ),
              ],
            ),
            if (jsonString(t, 'order_notes').isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: PosColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'NOTA DO PEDIDO: ${jsonString(t, 'order_notes')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            const Divider(height: 14),
            for (final it in items) _itemRow(it, status, ticketHeld: held),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                if (status != 'completed' && status != 'cancelled')
                  PosButton(
                    label: held ? 'Retomar' : 'Espera',
                    icon: held
                        ? Icons.play_circle_outline_rounded
                        : Icons.pause_circle_outline_rounded,
                    size: PosButtonSize.medium,
                    variant: PosButtonVariant.secondary,
                    onPressed:
                        _isBusy('ticket:$ticketId:${held ? 'release' : 'hold'}')
                        ? null
                        : () => _ticketAction(t, held ? 'release' : 'hold'),
                  ),
                if (!held && status == 'incoming') ...[
                  PosButton(
                    label: 'Aceitar',
                    icon: Icons.visibility_outlined,
                    size: PosButtonSize.medium,
                    variant: PosButtonVariant.secondary,
                    onPressed: () => _ticketAction(t, 'acknowledge'),
                  ),
                  PosButton(
                    label: 'Iniciar',
                    icon: Icons.play_arrow_rounded,
                    size: PosButtonSize.medium,
                    onPressed: () => _ticketAction(t, 'start'),
                  ),
                ] else if (!held && status == 'acknowledged')
                  PosButton(
                    label: 'Iniciar',
                    icon: Icons.play_arrow_rounded,
                    size: PosButtonSize.medium,
                    onPressed: () => _ticketAction(t, 'start'),
                  ),
                if (!held && status == 'preparing')
                  PosButton(
                    label: 'Tudo pronto',
                    icon: Icons.done_all_rounded,
                    size: PosButtonSize.medium,
                    variant: PosButtonVariant.secondary,
                    onPressed: activeItems.isEmpty
                        ? null
                        : () => _ticketAction(t, 'ready'),
                  ),
                if (!held && status == 'ready')
                  PosButton(
                    label: 'Concluir',
                    icon: Icons.check_rounded,
                    size: PosButtonSize.medium,
                    onPressed: () => _ticketAction(t, 'complete'),
                  ),
                if (!held && status == 'completed')
                  PosButton(
                    label: 'Relembrar',
                    icon: Icons.replay_rounded,
                    size: PosButtonSize.medium,
                    variant: PosButtonVariant.secondary,
                    onPressed: () => _ticketAction(t, 'recall'),
                  ),
                if (isTakeaway &&
                    !held &&
                    (status == 'preparing' || status == 'ready')) ...[
                  TextButton(
                    onPressed: () => _orderAction(
                      t,
                      'no-show',
                      confirm: 'Marcar o takeaway como não comparado? O cliente será notificado no acompanhamento.',
                    ),
                    child: const Text(
                      'Não comparado',
                      style: TextStyle(color: PosColors.error),
                    ),
                  ),
                  if (status == 'ready')
                    TextButton(
                      onPressed: () => _orderAction(t, 'collected'),
                      child: const Text('Recolhido'),
                    ),
                ],
                TextButton.icon(
                  onPressed: () => _reprint(t),
                  icon: const Icon(Icons.print_outlined, size: 16),
                  label: const Text('Reimprimir'),
                ),
              ],
            ),
            if (ticketId.isEmpty) const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(
    Map<String, dynamic> it,
    String ticketStatus, {
    bool ticketHeld = false,
  }) {
    final itemStatus = jsonString(it, 'status');
    final itemId = jsonString(it, 'id');
    final itemHeld = jsonBool(it, 'held');
    final isNew = _newItemIds.contains(itemId);
    final startedAt = parseTime(it['started_at']);
    final cancelled = itemStatus == 'cancelled';
    final ready = itemStatus == 'ready';
    final preparing = itemStatus == 'preparing';
    final readinessBlocked = ticketHeld || itemHeld;
    final active =
        ticketStatus == 'preparing' ||
        ticketStatus == 'acknowledged' ||
        ticketStatus == 'incoming' ||
        ticketStatus == 'ready';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: cancelled
            ? PosColors.error.withValues(alpha: 0.08)
            : (ready
                  ? PosColors.success.withValues(alpha: 0.07)
                  : PosColors.white),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: cancelled
              ? PosColors.error.withValues(alpha: 0.4)
              : PosColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    decoration: cancelled ? TextDecoration.lineThrough : null,
                    color: cancelled ? PosColors.error : PosColors.darkNavy,
                  ),
                ),
              ),
              if (itemHeld)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: PosStatusBadge(
                    label: 'EM ESPERA',
                    tone: PosBadgeTone.warning,
                  ),
                ),
              if (isNew && !cancelled && !ready)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: PosStatusBadge(
                    label: 'ADICIONADO',
                    tone: PosBadgeTone.info,
                  ),
                ),
              if (cancelled)
                const PosStatusBadge(
                  label: 'CANCELADO',
                  tone: PosBadgeTone.error,
                )
              else if (ready)
                const PosStatusBadge(
                  label: 'Pronto',
                  tone: PosBadgeTone.success,
                )
              else if (preparing)
                const PosStatusBadge(
                  label: 'Em preparação',
                  tone: PosBadgeTone.warning,
                ),
            ],
          ),
          if (jsonString(it, 'course').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '[${courseLabel(jsonString(it, 'course'))}]',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: PosColors.blue,
                ),
              ),
            ),
          if (jsonMapList(it['modifiers']).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                jsonMapList(it['modifiers'])
                    .map((m) => '+ ${jsonString(m, 'option_name_pt')}')
                    .join('\n'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (jsonStringList(it['allergens']).isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: PosColors.error,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ALÉRGENOS: ${jsonStringList(it['allergens']).join(', ').toUpperCase()}',
                style: const TextStyle(
                  color: PosColors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ),
          if (startedAt != null && itemStatus == 'preparing')
            ValueListenableBuilder<DateTime>(
              valueListenable: _now,
              builder: (context, now, _) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Em preparação há ${_elapsedLabelAt(startedAt, now)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: PosColors.warning,
                  ),
                ),
              ),
            ),
          if (jsonString(it, 'notes').isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: PosColors.warning.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'NOTA: ${jsonString(it, 'notes')}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          if (active && !cancelled && ticketStatus != 'completed')
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: readinessBlocked
                        ? null
                        : () => _itemHold(it, !itemHeld),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: Text(
                      itemHeld ? 'Retomar' : 'Espera',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: itemHeld || preparing || ready
                        ? null
                        : () => _itemStatus(it, 'preparing'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text(
                      'Preparar',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: itemHeld || ready
                        ? null
                        : () => _itemStatus(it, 'ready'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text('Pronto', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
