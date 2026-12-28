import '../../api/api_config.dart';
import '../../api/pos_socket.dart';
import '../../util/json_utils.dart';
import '../realtime_coordinator.dart';

enum WaiterRefreshReason { event, connected, resync, poll }

/// Which waiter datasets a refresh should reload.
class WaiterRefreshSet {
  const WaiterRefreshSet({
    this.floor = false,
    this.session = false,
    this.pendingQr = false,
    this.reservations = false,
  });

  static const none = WaiterRefreshSet();
  static const all = WaiterRefreshSet(
    floor: true,
    session: true,
    pendingQr: true,
    reservations: true,
  );

  final bool floor;
  final bool session;
  final bool pendingQr;
  final bool reservations;

  bool get isEmpty => !floor && !session && !pendingQr && !reservations;

  WaiterRefreshSet merge(WaiterRefreshSet other) {
    if (other.isEmpty) return this;
    if (isEmpty) return other;
    return WaiterRefreshSet(
      floor: floor || other.floor,
      session: session || other.session,
      pendingQr: pendingQr || other.pendingQr,
      reservations: reservations || other.reservations,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WaiterRefreshSet &&
        other.floor == floor &&
        other.session == session &&
        other.pendingQr == pendingQr &&
        other.reservations == reservations;
  }

  @override
  int get hashCode => Object.hash(floor, session, pendingQr, reservations);

  @override
  String toString() =>
      'WaiterRefreshSet(floor: $floor, session: $session, pendingQr: $pendingQr, reservations: $reservations)';
}

/// Maps a persisted backend event to the waiter datasets it can affect.
///
/// When an event payload does not identify the selected session, session
/// detail is not refreshed; the waiter's periodic reconciliation still runs.
WaiterRefreshSet waiterRefreshForEvent({
  required String eventType,
  String? selectedSessionId,
  String? eventSessionId,
  Map<String, dynamic> payload = const {},
}) {
  final selected = (selectedSessionId ?? '').trim();
  final eventSession = (eventSessionId ?? '').trim();
  final payloadSession = jsonString(payload, 'session_id').trim();
  final targetSession = jsonString(payload, 'target_session_id').trim();
  final sourceSession = jsonString(payload, 'source_session_id').trim();
  final channel = jsonString(payload, 'channel').trim();

  final hasSessionLink =
      eventSession.isNotEmpty ||
      payloadSession.isNotEmpty ||
      targetSession.isNotEmpty ||
      sourceSession.isNotEmpty;

  bool selectedInvolved() {
    if (selected.isEmpty) return false;
    return eventSession == selected ||
        payloadSession == selected ||
        targetSession == selected ||
        sourceSession == selected;
  }

  final isQrChannel = channel == 'qr' || (channel.isEmpty && hasSessionLink);

  switch (eventType) {
    case 'floor.updated':
    case 'session.opened':
      return const WaiterRefreshSet(floor: true);
    case 'table.transferred':
    case 'sessions.merged':
    case 'sessions.separated':
      return WaiterRefreshSet(floor: true, session: selectedInvolved());
    case 'bill.requested':
    case 'bill.updated':
    case 'payment.recorded':
    case 'bill.closed':
    case 'refund.recorded':
      return WaiterRefreshSet(floor: true, session: selectedInvolved());
    case 'order.created':
    case 'order.item_cancelled':
      return hasSessionLink
          ? WaiterRefreshSet(floor: true, session: selectedInvolved())
          : WaiterRefreshSet.none;
    case 'order.accepted':
      return WaiterRefreshSet(
        floor: hasSessionLink,
        session: hasSessionLink && selectedInvolved(),
        pendingQr: isQrChannel,
      );
    case 'order.received':
    case 'order.rejected':
      return WaiterRefreshSet(pendingQr: isQrChannel);
    case 'reservation.seated':
      return WaiterRefreshSet(
        floor: true,
        session: selectedInvolved(),
        reservations: true,
      );
    default:
      if (eventType.startsWith('reservation.')) {
        return const WaiterRefreshSet(reservations: true);
      }
      if (eventType.startsWith('ticket.')) {
        return WaiterRefreshSet(session: selectedInvolved());
      }
      return WaiterRefreshSet.none;
  }
}

typedef WaiterSocketFactory = PosSocket Function(Uri uri);
typedef WaiterRefreshCallback = void Function(
  WaiterRefreshSet refresh,
  WaiterRefreshReason reason,
);

/// Event-driven refresh coordinator for the waiter screen.
///
/// Uses the existing staff WebSocket when connected, falls back to the
/// historical 5-second full poll when disconnected, and still reconciles
/// all waiter datasets periodically while connected.
class WaiterRealtime {
  WaiterRealtime({
    required PosApiConfig config,
    required WaiterSocketFactory socketFactory,
    required String? Function() selectedSessionId,
    required WaiterRefreshCallback onRefresh,
    Duration eventDebounce = const Duration(milliseconds: 120),
    Duration fallbackPollInterval = const Duration(seconds: 5),
    Duration connectedPollInterval = const Duration(seconds: 60),
  }) : _core = RealtimeCoordinator<WaiterRefreshSet>(
         config: config,
         socketFactory: socketFactory,
         fullRefresh: () {
           final selected = (selectedSessionId() ?? '').trim();
           return WaiterRefreshSet(
             floor: true,
             session: selected.isNotEmpty,
             pendingQr: true,
             reservations: true,
           );
         },
         isEmpty: (refresh) => refresh.isEmpty,
         merge: (first, second) => first.merge(second),
         mapEvent: (message, payload) => waiterRefreshForEvent(
           eventType: jsonString(message, 'event'),
           selectedSessionId: selectedSessionId(),
           eventSessionId: jsonString(message, 'session_id'),
           payload: payload,
         ),
         onRefresh: (refresh, reason) =>
             onRefresh(refresh, _waiterReason(reason)),
         eventDebounce: eventDebounce,
         fallbackPollInterval: fallbackPollInterval,
         connectedPollInterval: connectedPollInterval,
       );

  final RealtimeCoordinator<WaiterRefreshSet> _core;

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

  static WaiterRefreshReason _waiterReason(RealtimeRefreshReason reason) {
    switch (reason) {
      case RealtimeRefreshReason.event:
        return WaiterRefreshReason.event;
      case RealtimeRefreshReason.connected:
        return WaiterRefreshReason.connected;
      case RealtimeRefreshReason.resync:
        return WaiterRefreshReason.resync;
      case RealtimeRefreshReason.poll:
        return WaiterRefreshReason.poll;
    }
  }
}
