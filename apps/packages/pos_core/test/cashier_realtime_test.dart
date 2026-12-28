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
  final CashierRefreshSet set;
  final CashierRefreshReason reason;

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
  group('cashierRefreshForEvent', () {
    test('maps bills, payments, shifts and online orders', () {
      expect(
        cashierRefreshForEvent(eventType: 'bill.requested'),
        const CashierRefreshSet(bills: true),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'bill.updated',
          selectedBillId: 'b1',
          payload: {'bill_id': 'b1'},
        ),
        const CashierRefreshSet(bills: true, detail: true),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'bill.updated',
          selectedBillId: 'b1',
          payload: {'bill_id': 'b2'},
        ),
        const CashierRefreshSet(bills: true),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'payment.recorded',
          selectedBillId: 'b1',
          eventSessionId: 's1',
          payload: {'bill_id': 'b1', 'session_id': 's1'},
        ),
        const CashierRefreshSet(
          bills: true,
          detail: true,
          history: true,
          shift: true,
        ),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'refund.recorded',
          selectedBillId: 'b1',
          payload: {'bill_id': 'b2'},
        ),
        const CashierRefreshSet(bills: true, history: true, shift: true),
      );
      expect(
        cashierRefreshForEvent(eventType: 'shift.updated'),
        const CashierRefreshSet(shift: true),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'order.created',
          selectedSessionId: 's1',
          eventSessionId: 's1',
        ),
        const CashierRefreshSet(
          bills: true,
          detail: true,
          customerOrders: true,
        ),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'order.collected',
          eventSessionId: 's2',
        ),
        const CashierRefreshSet(bills: true, customerOrders: true),
      );
      expect(
        cashierRefreshForEvent(eventType: 'ticket.preparing'),
        CashierRefreshSet.none,
      );
    });

    test('tracks merged and separated sessions by any involved id', () {
      expect(
        cashierRefreshForEvent(
          eventType: 'sessions.merged',
          selectedSessionId: 'src',
          eventSessionId: 'dst',
          payload: {'source_session_id': 'src', 'target_session_id': 'dst'},
        ),
        const CashierRefreshSet(bills: true, detail: true),
      );
      expect(
        cashierRefreshForEvent(
          eventType: 'sessions.separated',
          selectedSessionId: 'other',
          eventSessionId: 'dst',
          payload: {'source_session_id': 'src', 'target_session_id': 'dst'},
        ),
        const CashierRefreshSet(bills: true),
      );
    });
  });

  group('CashierRealtime', () {
    late List<FakePosSocket> sockets;
    late List<RefreshCall> calls;
    String? selectedBill;
    String? selectedSession;
    bool throwOnConnect = false;

    PosApiConfig config() => PosApiConfig(baseUrl: 'http://127.0.0.1:9999');

    CashierRealtime controller({
      Duration eventDebounce = const Duration(milliseconds: 15),
      Duration fallbackPollInterval = const Duration(seconds: 30),
      Duration connectedPollInterval = const Duration(seconds: 60),
    }) {
      return CashierRealtime(
        config: config(),
        socketFactory: (uri) {
          final socket = FakePosSocket(uri, throwOnConnect: throwOnConnect);
          sockets.add(socket);
          return socket;
        },
        fullRefresh: () => CashierRefreshSet(
          bills: true,
          detail: selectedBill != null,
          customerOrders: true,
        ),
        selectedBillId: () => selectedBill,
        selectedSessionId: () => selectedSession,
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
      selectedBill = null;
      selectedSession = null;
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
        expect(calls.first.reason, CashierRefreshReason.connected);
        expect(
          calls.first.set,
          const CashierRefreshSet(bills: true, customerOrders: true),
        );

        socket.emitMessage({'type': 'connected', 'latest_event_id': 10});
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(calls.length, 1);

        selectedBill = 'b1';
        selectedSession = 's1';
        socket.emitMessage(
          eventMessage(
            11,
            'payment.recorded',
            sessionId: 's1',
            payload: {'bill_id': 'b1', 'session_id': 's1'},
          ),
        );
        await waitFor(() => calls.length == 2);
        expect(
          calls.last.set,
          const CashierRefreshSet(
            bills: true,
            detail: true,
            history: true,
            shift: true,
          ),
        );
        expect(calls.last.reason, CashierRefreshReason.event);

        socket.emitMessage(
          eventMessage(12, 'bill.updated', payload: {'bill_id': 'other'}),
        );
        socket.emitMessage(eventMessage(13, 'shift.updated'));
        socket.emitMessage(eventMessage(14, 'order.created', sessionId: 's1'));
        socket.emitMessage(eventMessage(15, 'ticket.preparing'));
        await waitFor(() => calls.length == 3);
        expect(
          calls.last.set,
          const CashierRefreshSet(
            bills: true,
            detail: true,
            shift: true,
            customerOrders: true,
          ),
        );

        socket.emitMessage(eventMessage(13, 'shift.updated'));
        socket.emitMessage(eventMessage(11, 'bill.updated'));
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(calls.length, 3);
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

      socket.emitMessage(jsonEncode(eventMessage(1, 'shift.updated')));
      await waitFor(() => calls.length == 1);
      expect(calls.last.set, const CashierRefreshSet(shift: true));

      socket.emitMessage(jsonEncode({'type': 'resync'}));
      await waitFor(() => calls.length == 2);
      expect(calls.last.reason, CashierRefreshReason.resync);
      expect(calls.last.set.bills, isTrue);
      expect(calls.last.set.customerOrders, isTrue);
      expect(calls.last.set.detail, isFalse);
      await realtime.dispose();
    });

    test(
      'polls as fallback while disconnected and reconciles while connected',
      () async {
        final realtime = controller(
          eventDebounce: const Duration(milliseconds: 5),
          fallbackPollInterval: const Duration(milliseconds: 25),
          connectedPollInterval: const Duration(milliseconds: 45),
        );
        selectedBill = 'b1';
        await realtime.start(restaurantId: 'rest-1', token: 'unit-test-token');
        final socket = sockets.single;

        await waitFor(
          () =>
              calls
                  .where((c) => c.reason == CashierRefreshReason.poll)
                  .length >=
              2,
        );
        for (final call in calls) {
          expect(call.reason, CashierRefreshReason.poll);
          expect(
            call.set,
            const CashierRefreshSet(
              bills: true,
              detail: true,
              customerOrders: true,
            ),
          );
        }
        calls.clear();

        socket.emitStatus(PosSocketStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(calls, isNotEmpty);
        expect(calls.first.reason, CashierRefreshReason.connected);
        calls.clear();
        await waitFor(
          () => calls.any((c) => c.reason == CashierRefreshReason.poll),
        );

        calls.clear();
        socket.emitStatus(PosSocketStatus.reconnecting);
        await waitFor(
          () =>
              calls
                  .where((c) => c.reason == CashierRefreshReason.poll)
                  .length >=
              2,
        );

        calls.clear();
        socket.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.isNotEmpty);
        expect(calls.first.reason, CashierRefreshReason.connected);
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

        socket.emitMessage(eventMessage(5, 'shift.updated'));
        await waitFor(() => calls.length == 1);

        socket.emitStatus(PosSocketStatus.reconnecting);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        socket.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.length == 2);
        expect(calls.last.reason, CashierRefreshReason.connected);

        socket.emitStatus(PosSocketStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(calls.length, 2);

        socket.emitMessage(eventMessage(5, 'shift.updated'));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(calls.length, 2);

        socket.emitMessage(eventMessage(6, 'shift.updated'));
        await waitFor(() => calls.length == 3);
        expect(calls.last.reason, CashierRefreshReason.event);
        await realtime.dispose();
      },
    );

    test(
      'restaurant switch disposes the old socket and resets event ids',
      () async {
        final realtime = controller(
          eventDebounce: const Duration(milliseconds: 30),
        );
        await realtime.start(restaurantId: 'rest-a', token: 'unit-test-token');
        final socketA = sockets.single;
        socketA.emitStatus(PosSocketStatus.connected);
        socketA.emitMessage({'type': 'connected', 'latest_event_id': 50});
        socketA.emitMessage(eventMessage(51, 'shift.updated'));
        await waitFor(() => calls.length == 2);
        expect(calls.last.reason, CashierRefreshReason.event);
        calls.clear();

        socketA.emitMessage(eventMessage(52, 'shift.updated'));
        await realtime.restart(
          restaurantId: 'rest-b',
          token: 'unit-test-token',
        );
        expect(socketA.disposed, isTrue);
        expect(sockets, hasLength(2));
        final socketB = sockets.last;
        expect(socketB.uri.queryParameters['restaurant_id'], 'rest-b');
        expect(realtime.latestEventId, 0);

        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(calls, isEmpty, reason: 'old pending refresh is cancelled');

        socketB.emitStatus(PosSocketStatus.connected);
        await waitFor(() => calls.length == 1);
        expect(calls.first.reason, CashierRefreshReason.connected);
        calls.clear();

        socketB.emitMessage(eventMessage(1, 'shift.updated'));
        await waitFor(() => calls.length == 1);
        expect(calls.last.set, const CashierRefreshSet(shift: true));
        await realtime.dispose();
      },
    );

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
              calls
                  .where((c) => c.reason == CashierRefreshReason.poll)
                  .length >=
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
              .where((c) => c.reason == CashierRefreshReason.poll)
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
        () => calls
            .where((c) => c.reason == CashierRefreshReason.poll)
            .isNotEmpty,
      );
      await realtime.stop();
      expect(socket.disposed, isTrue);
      calls.clear();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(calls, isEmpty);
    });
  });
}
