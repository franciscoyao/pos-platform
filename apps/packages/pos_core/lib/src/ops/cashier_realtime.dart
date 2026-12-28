import '../api/api_config.dart';
import '../api/pos_socket.dart';
import '../util/json_utils.dart';
import 'realtime_coordinator.dart';

enum CashierRefreshReason { event, connected, resync, poll }

/// Which cashier datasets a refresh should reload.
class CashierRefreshSet {
  const CashierRefreshSet({
    this.bills = false,
    this.detail = false,
    this.history = false,
    this.shift = false,
    this.customerOrders = false,
  });

  static const none = CashierRefreshSet();

  final bool bills;
  final bool detail;
  final bool history;
  final bool shift;
  final bool customerOrders;

  bool get isEmpty =>
      !bills && !detail && !history && !shift && !customerOrders;

  CashierRefreshSet merge(CashierRefreshSet other) {
    if (other.isEmpty) return this;
    if (isEmpty) return other;
    return CashierRefreshSet(
      bills: bills || other.bills,
      detail: detail || other.detail,
      history: history || other.history,
      shift: shift || other.shift,
      customerOrders: customerOrders || other.customerOrders,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CashierRefreshSet &&
        other.bills == bills &&
        other.detail == detail &&
        other.history == history &&
        other.shift == shift &&
        other.customerOrders == customerOrders;
  }

  @override
  int get hashCode =>
      Object.hash(bills, detail, history, shift, customerOrders);

  @override
  String toString() =>
      'CashierRefreshSet(bills: $bills, detail: $detail, history: $history, shift: $shift, customerOrders: $customerOrders)';
}

/// Maps a persisted backend event to the cashier datasets it can affect.
///
/// Selected bill detail refresh is limited to events that identify the
/// selected bill or its session; periodic reconciliation still runs while
/// connected and immediate polling resumes when the socket is down.
CashierRefreshSet cashierRefreshForEvent({
  required String eventType,
  String? selectedBillId,
  String? selectedSessionId,
  String? eventBillId,
  String? eventSessionId,
  Map<String, dynamic> payload = const {},
}) {
  final selectedBill = (selectedBillId ?? '').trim();
  final selectedSession = (selectedSessionId ?? '').trim();
  final billId = (eventBillId ?? jsonString(payload, 'bill_id')).trim();
  final sessionIds = <String>{
    (eventSessionId ?? '').trim(),
    jsonString(payload, 'session_id').trim(),
    jsonString(payload, 'target_session_id').trim(),
    jsonString(payload, 'source_session_id').trim(),
  }..remove('');

  final involved =
      (selectedBill.isNotEmpty && billId == selectedBill) ||
      (selectedSession.isNotEmpty && sessionIds.contains(selectedSession));

  switch (eventType) {
    case 'bill.requested':
    case 'bill.updated':
    case 'bill.closed':
      return CashierRefreshSet(bills: true, detail: involved);
    case 'payment.recorded':
    case 'refund.recorded':
      return CashierRefreshSet(
        bills: true,
        detail: involved,
        history: true,
        shift: true,
      );
    case 'shift.updated':
      return const CashierRefreshSet(shift: true);
    case 'sessions.merged':
    case 'sessions.separated':
    case 'table.transferred':
      return CashierRefreshSet(bills: true, detail: involved);
    case 'order.created':
    case 'order.item_cancelled':
    case 'order.accepted':
    case 'order.received':
    case 'order.rejected':
    case 'order.collected':
    case 'order.no_show':
      return CashierRefreshSet(
        bills: true,
        detail: involved,
        customerOrders: true,
      );
    default:
      return CashierRefreshSet.none;
  }
}

typedef CashierSocketFactory = PosSocket Function(Uri uri);
typedef CashierRefreshCallback = void Function(
  CashierRefreshSet refresh,
  CashierRefreshReason reason,
);

/// Event-driven refresh coordinator for the cashier screen.
///
/// Uses the existing staff WebSocket when connected, falls back to the
/// historical 5-second poll while disconnected, and reconciles periodically
/// while connected.
class CashierRealtime {
  CashierRealtime({
    required PosApiConfig config,
    required CashierSocketFactory socketFactory,
    required CashierRefreshSet Function() fullRefresh,
    required String? Function() selectedBillId,
    required String? Function() selectedSessionId,
    required CashierRefreshCallback onRefresh,
    Duration eventDebounce = const Duration(milliseconds: 120),
    Duration fallbackPollInterval = const Duration(seconds: 5),
    Duration connectedPollInterval = const Duration(seconds: 60),
  }) : _core = RealtimeCoordinator<CashierRefreshSet>(
         config: config,
         socketFactory: socketFactory,
         fullRefresh: fullRefresh,
         isEmpty: (refresh) => refresh.isEmpty,
         merge: (first, second) => first.merge(second),
         mapEvent: (message, payload) => cashierRefreshForEvent(
           eventType: jsonString(message, 'event'),
           selectedBillId: selectedBillId(),
           selectedSessionId: selectedSessionId(),
           eventBillId: jsonString(payload, 'bill_id'),
           eventSessionId: jsonString(message, 'session_id'),
           payload: payload,
         ),
         onRefresh: (refresh, reason) =>
             onRefresh(refresh, _cashierReason(reason)),
         eventDebounce: eventDebounce,
         fallbackPollInterval: fallbackPollInterval,
         connectedPollInterval: connectedPollInterval,
       );

  final RealtimeCoordinator<CashierRefreshSet> _core;

  bool get isConnected => _core.isConnected;
  int get latestEventId => _core.latestEventId;

  Future<void> start({required String restaurantId, required String? token}) =>
      _core.start(restaurantId: restaurantId, token: token);

  Future<void> restart({
    required String restaurantId,
    required String? token,
  }) => _core.restart(restaurantId: restaurantId, token: token);

  Future<void> stop() => _core.stop();

  Future<void> dispose() => _core.dispose();

  static CashierRefreshReason _cashierReason(RealtimeRefreshReason reason) {
    switch (reason) {
      case RealtimeRefreshReason.event:
        return CashierRefreshReason.event;
      case RealtimeRefreshReason.connected:
        return CashierRefreshReason.connected;
      case RealtimeRefreshReason.resync:
        return CashierRefreshReason.resync;
      case RealtimeRefreshReason.poll:
        return CashierRefreshReason.poll;
    }
  }
}
