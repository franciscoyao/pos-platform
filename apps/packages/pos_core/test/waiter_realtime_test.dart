import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

class FakePosSocket extends PosSocket {
  FakePosSocket(Uri uri, {this.throwOnConnect = false}) : super(uri: uri);

  final bool throwOnConnect;
  final StreamController<PosSocketStatus> _statuses =
      StreamController<PosSocketStatus>.broadcast();
  final StreamController<dynamic> _messages =
      StreamController<dynamic>.broadcast();
  int connectCalls = 0;
  bool disposed = false;

  @override
  Stream<PosSocketStatus> get statuses => _statuses.stream;

  @override
  Stream<dynamic> get messages => _messages.stream;

  @override
  Future<void> connect() async {
    connectCalls++;
    if (throwOnConnect) throw StateError('test-only connection failure');
  }

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    await _statuses.close();
    await _messages.close();
  }

  void emitStatus(PosSocketStatus status) {
    if (!_statuses.isClosed) _statuses.add(status);
  }

  void emitMessage(dynamic message) {
    if (!_messages.isClosed) _messages.add(message);
  }
}

class RefreshCall {
  RefreshCall(this.set, this.reason);
  final WaiterRefreshSet set;
  final WaiterRefreshReason reason;

  @override
  String toString() => 'RefreshCall($set, $reason)';
}

Future<void> waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw StateError('condition not met before timeout');
    }
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}

void main() {
  group('waiterRefreshForEvent', () {
    test('maps floor, session, QR and reservation events', () {
      expect(
        waiterRefreshForEvent(eventType: 'floor.updated'),
        const WaiterRefreshSet(floor: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'session.opened',
          eventSessionId: 's1',
        ),
        const WaiterRefreshSet(floor: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'ticket.preparing',
          selectedSessionId: 's1',
          eventSessionId: 's1',
        ),
        const WaiterRefreshSet(session: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'ticket.preparing',
          selectedSessionId: 's1',
          eventSessionId: 's2',
        ),
        WaiterRefreshSet.none,
      );
      expect(
        waiterRefreshForEvent(eventType: 'reservation.created'),
        const WaiterRefreshSet(reservations: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'reservation.seated',
          selectedSessionId: 's1',
          payload: {'session_id': 's1'},
        ),
        const WaiterRefreshSet(floor: true, session: true, reservations: true),
      );
      expect(
        waiterRefreshForEvent(eventType: 'shift.updated'),
        WaiterRefreshSet.none,
      );
    });

    test('distinguishes dine-in and takeaway orders plus QR channels', () {
      expect(
        waiterRefreshForEvent(
          eventType: 'order.created',
          payload: {'channel': 'customer_web'},
        ),
        WaiterRefreshSet.none,
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'order.created',
          selectedSessionId: 's1',
          eventSessionId: 's1',
        ),
        const WaiterRefreshSet(floor: true, session: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'order.received',
          payload: {'channel': 'qr'},
        ),
        const WaiterRefreshSet(pendingQr: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'order.received',
          payload: {'channel': 'customer_web'},
        ),
        WaiterRefreshSet.none,
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'order.accepted',
          selectedSessionId: 's1',
          eventSessionId: 's1',
          payload: {'channel': 'qr'},
        ),
        const WaiterRefreshSet(floor: true, session: true, pendingQr: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'order.rejected',
          eventSessionId: 's1',
          payload: {'channel': 'customer_web'},
        ),
        WaiterRefreshSet.none,
      );
    });

    test('matches merged and separated sessions by target or source', () {
      expect(
        waiterRefreshForEvent(
          eventType: 'sessions.merged',
          selectedSessionId: 'src',
          eventSessionId: 'dst',
          payload: {'source_session_id': 'src', 'target_session_id': 'dst'},
        ),
        const WaiterRefreshSet(floor: true, session: true),
      );
      expect(
        waiterRefreshForEvent(
          eventType: 'sessions.separated',
          selectedSessionId: 'other',
          eventSessionId: 'dst',
          payload: {'source_session_id': 'src', 'target_session_id': 'dst'},
        ),
        const WaiterRefreshSet(floor: true),
      );
    });
  });

  group('WaiterRealtime', () {
    late List<FakePosSocket> sockets;
    late List<RefreshCall> calls;
    String? selected;
    bool throwOnConnect = false;

    PosApiConfig config() => PosApiConfig(baseUrl: 'http://127.0.0.1:9999');

    WaiterRealtime controller({
      Duration eventDebounce = const Duration(milliseconds: 15),
      Duration fallbackPollInterval = const Duration(seconds: 30),
      Duration connectedPollInterval = const Duration(seconds: 60),
    }) {
      return WaiterRealtime(
        config: config(),
        socketFactory: (uri) {
          final socket = FakePosSocket(uri, throwOnConnect: throwOnConnect);
          sockets.add(socket);
          return socket;
        },
        selectedSessionId: () => selected,
        onRefresh: (set, reason) => calls.add(RefreshCall(set, reason)),
        eventDebounce: eventDebounce,
        fallbackPollInterval: fallbackPollInterval,
        connectedPollInterval: connectedPollInterval,
      );
    }

    Map<String, dynamic> eventMessage(
      int id,
      String type, {
      String? sessionId,
      Map<String, dynamic> payload = const {},
    }) {
      return {
        'type': 'event',
        'id': id,
        'event': type,
        'session_id': sessionId,
        'payload': payload,
      };
    }

    setUp(() {
      sockets = [];
      calls = [];
      selected = null;
      throwOnConnect = false;
    });

    test(
      'selectively refreshes, coalesces rapid events and deduplicates ids',
      () async {
        final realtime = controller();
        await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
        expect(sockets, hasLength(1));
        final socket = sockets.single;
        expect(socket.connectCalls, 1);
        expect(socket.uri.path, '/api/v1/ws');
        expect(socket.uri.queryParameters['token'], 'unit-test-token');
        expect(socket.uri.queryParameters['restaurant_id'], 'rest-1');

        socket.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.length == 1);
        expect(calls.first.reason, WaiterRefreshReason.connected);
        expect(
          calls.first.set,
          const WaiterRefreshSet(
            floor: true,
            pendingQr: true,
            reservations: true,
          ),
        );

        socket.emitMessage({'type': 'connected', 'latest_event_id': 10});
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(calls.length, 1);

        selected = 's1';
        socket.emitMessage(
          eventMessage(11, 'ticket.preparing', sessionId: 's1'),
        );
        await waitFor(() => calls.length == 2);
        expect(calls.last.set, const WaiterRefreshSet(session: true));
        expect(calls.last.reason, WaiterRefreshReason.event);

        // Rapid burst: merged into one refresh after the debounce window.
        socket.emitMessage(eventMessage(12, 'floor.updated'));
        socket.emitMessage(eventMessage(13, 'reservation.created'));
        socket.emitMessage(
          eventMessage(14, 'order.received', payload: {'channel': 'qr'}),
        );
        socket.emitMessage(
          eventMessage(15, 'ticket.item_status_changed', sessionId: 's2'),
        );
        socket.emitMessage(
          eventMessage(
            16,
            'order.created',
            payload: {'channel': 'customer_web'},
          ),
        );
        await waitFor(() => calls.length == 3);
        expect(
          calls.last.set,
          const WaiterRefreshSet(
            floor: true,
            pendingQr: true,
            reservations: true,
          ),
        );

        // Duplicate and stale ids are ignored.
        socket.emitMessage(eventMessage(13, 'floor.updated'));
        socket.emitMessage(eventMessage(11, 'reservation.created'));
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(calls.length, 3);

        // Events after the debounce window schedule a new batch instead of being lost.
        socket.emitMessage(eventMessage(17, 'floor.updated'));
        socket.emitMessage(eventMessage(18, 'bill.closed', sessionId: 's1'));
        await waitFor(() => calls.length == 4);
        expect(
          calls.last.set,
          const WaiterRefreshSet(floor: true, session: true),
        );
      },
    );

    test('handles JSON string messages, resync and malformed frames', () async {
      final realtime = controller();
      await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
      final socket = sockets.single;
      socket.emitStatus(PosSocketStatus.connected);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      calls.clear();

      socket.emitMessage('not json');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(calls, isEmpty);

      socket.emitMessage(jsonEncode(eventMessage(1, 'floor.updated')));
      await waitFor(() => calls.length == 1);
      expect(calls.last.set, const WaiterRefreshSet(floor: true));

      socket.emitMessage(jsonEncode({'type': 'resync'}));
      await waitFor(() => calls.length == 2);
      expect(calls.last.reason, WaiterRefreshReason.resync);
      expect(calls.last.set.floor, isTrue);
      expect(calls.last.set.pendingQr, isTrue);
      expect(calls.last.set.reservations, isTrue);
      expect(calls.last.set.session, isFalse);
    });

    test(
      'polls as fallback while disconnected and reconciles while connected',
      () async {
        final realtime = controller(
          eventDebounce: const Duration(milliseconds: 5),
          fallbackPollInterval: const Duration(milliseconds: 25),
          connectedPollInterval: const Duration(milliseconds: 45),
        );
        selected = 's1';
        await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
        final socket = sockets.single;

        await waitFor(
          () =>
              calls.where((c) => c.reason == WaiterRefreshReason.poll).length >=
              2,
        );
        for (final call in calls) {
          expect(call.reason, WaiterRefreshReason.poll);
          expect(
            call.set,
            const WaiterRefreshSet(
              floor: true,
              session: true,
              pendingQr: true,
              reservations: true,
            ),
          );
        }
        calls.clear();

        socket.emitStatus(PosSocketStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(calls, isNotEmpty);
        expect(calls.first.reason, WaiterRefreshReason.connected);
        expect(
          calls.first.set,
          const WaiterRefreshSet(
            floor: true,
            session: true,
            pendingQr: true,
            reservations: true,
          ),
        );
        calls.clear();
        await waitFor(
          () => calls.any((c) => c.reason == WaiterRefreshReason.poll),
        );
        final connectedPoll = calls.last;
        expect(connectedPoll.reason, WaiterRefreshReason.poll);

        // Disconnect resumes the short fallback cadence.
        calls.clear();
        socket.emitStatus(PosSocketStatus.reconnecting);
        await waitFor(
          () =>
              calls.where((c) => c.reason == WaiterRefreshReason.poll).length >=
              2,
        );

        // Reconnect triggers an immediate authoritative full refresh.
        calls.clear();
        socket.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.isNotEmpty);
        expect(calls.first.reason, WaiterRefreshReason.connected);
        expect(
          calls.first.set,
          const WaiterRefreshSet(
            floor: true,
            session: true,
            pendingQr: true,
            reservations: true,
          ),
        );
        await realtime.dispose();
      },
    );

    test(
      'reconnect refreshes authoritative state and recovers missed events',
      () async {
        final realtime = controller();
        await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
        final socket = sockets.single;
        socket.emitStatus(PosSocketStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        calls.clear();

        socket.emitMessage(eventMessage(5, 'floor.updated'));
        await waitFor(() => calls.length == 1);

        // No events can arrive while disconnected; the reconnect itself must resync.
        socket.emitStatus(PosSocketStatus.reconnecting);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        socket.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.length == 2);
        expect(calls.last.reason, WaiterRefreshReason.connected);
        expect(
          calls.last.set,
          const WaiterRefreshSet(
            floor: true,
            pendingQr: true,
            reservations: true,
          ),
        );

        // A repeated connected status does not duplicate the refresh.
        socket.emitStatus(PosSocketStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(calls.length, 2);

        // Replayed duplicate event id after reconnect is ignored.
        socket.emitMessage(eventMessage(5, 'floor.updated'));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(calls.length, 2);

        socket.emitMessage(eventMessage(6, 'floor.updated'));
        await waitFor(() => calls.length == 3);
        expect(calls.last.reason, WaiterRefreshReason.event);
      },
    );

    test('restaurant switch disposes the old socket and resets event ids', () async {
      final realtime = controller(
        eventDebounce: const Duration(milliseconds: 30),
      );
      await realtime.start(restaurantId: 'rest-a', token: 'unit-test-token');
      final socketA = sockets.single;
      socketA.emitStatus(PosSocketStatus.connected);
      socketA.emitMessage({'type': 'connected', 'latest_event_id': 50});
      socketA.emitMessage(eventMessage(51, 'floor.updated'));
      await waitFor(() => calls.length == 2);
      expect(calls.last.reason, WaiterRefreshReason.event);
      expect(calls.last.set, const WaiterRefreshSet(floor: true));
      calls.clear();

      // Queue an event that would flush after debounce, then switch restaurants.
      socketA.emitMessage(eventMessage(52, 'floor.updated'));
      await realtime.restart(restaurantId: 'rest-b', token: 'unit-test-token');
      expect(socketA.disposed, isTrue);
      expect(sockets, hasLength(2));
      final socketB = sockets.last;
      expect(socketB.uri.queryParameters['restaurant_id'], 'rest-b');
      expect(realtime.latestEventId, 0);

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(calls, isEmpty, reason: 'old pending refresh is cancelled');

      socketB.emitStatus(PosSocketStatus.connected);
      await waitFor(() => calls.length == 1);
      expect(calls.first.reason, WaiterRefreshReason.connected);
      expect(
        calls.first.set,
        const WaiterRefreshSet(
          floor: true,
          pendingQr: true,
          reservations: true,
        ),
      );
      calls.clear();

      // Low ids from the new room are accepted because the event cursor reset.
      socketB.emitMessage(eventMessage(1, 'floor.updated'));
      await waitFor(() => calls.length == 1);
      expect(calls.last.set, const WaiterRefreshSet(floor: true));
      await realtime.dispose();
    });

    test(
      'connection failure keeps fallback polling without throwing',
      () async {
        throwOnConnect = true;
        final realtime = controller(
          fallbackPollInterval: const Duration(milliseconds: 25),
        );
        await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
        await waitFor(
          () =>
              calls.where((c) => c.reason == WaiterRefreshReason.poll).length >=
              2,
        );
        expect(sockets.single.connectCalls, 1);
        expect(realtime.isConnected, isFalse);
        await realtime.dispose();
      },
    );

    test(
      'missing token uses polling only and does not create a socket',
      () async {
        final realtime = controller(
          fallbackPollInterval: const Duration(milliseconds: 25),
        );
        await realtime.start(restaurantId: 'rest-1', token: null);
        await waitFor(
          () => calls
              .where((c) => c.reason == WaiterRefreshReason.poll)
              .isNotEmpty,
        );
        expect(sockets, isEmpty);
        await realtime.dispose();
      },
    );

    test('stop cancels polling and late messages are ignored', () async {
      final realtime = controller(
        fallbackPollInterval: const Duration(milliseconds: 20),
        connectedPollInterval: const Duration(milliseconds: 20),
      );
      await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
      final socket = sockets.single;
      socket.emitStatus(PosSocketStatus.connected);
      await waitFor(
        () =>
            calls.where((c) => c.reason == WaiterRefreshReason.poll).isNotEmpty,
      );
      await realtime.stop();
      expect(socket.disposed, isTrue);
      calls.clear();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(calls, isEmpty);
    });
  });
}
