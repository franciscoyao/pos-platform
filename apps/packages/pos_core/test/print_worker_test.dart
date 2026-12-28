import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_core/pos_core.dart';

class RecordedRequest {
  RecordedRequest(this.method, this.path, this.headers, this.body);
  final String method;
  final String path;
  final Map<String, String> headers;
  final Map<String, dynamic> body;
}

class PrintHarness {
  PrintHarness({this.claimHandler, this.completeHandler});

  final http.Response Function(int claimCount)? claimHandler;
  final http.Response Function(String jobId, Map<String, dynamic> body)?
  completeHandler;

  final List<RecordedRequest> requests = [];
  final List<(String, int, Uint8List, Duration)> transportCalls = [];
  int claimCount = 0;
  bool failTransport = false;
  Object transportError = StateError('printer unreachable');
  Future<void> Function(String jobId)? duringTransport;

  late final AppDatabase db = AppDatabase(NativeDatabase.memory());
  late final PosApi api;
  late final PrintWorker worker;

  void init({RawPrinterTransport? transport}) {
    api = PosApi(
      config: PosApiConfig(baseUrl: 'http://test.local'),
      httpClient: MockClient((request) async {
        final decoded = request.body.isEmpty
            ? <String, dynamic>{}
            : Map<String, dynamic>.from(jsonDecode(request.body) as Map);
        requests.add(
          RecordedRequest(
            request.method,
            request.url.path,
            Map<String, String>.from(request.headers),
            decoded,
          ),
        );
        if (request.url.path.endsWith('/print-jobs/claim')) {
          claimCount++;
          if (claimHandler != null) return claimHandler!(claimCount);
          return http.Response(jsonEncode({'job': null}), 200);
        }
        if (request.url.path.contains('/print-jobs/') &&
            request.url.path.endsWith('/complete')) {
          final jobId = request.url.pathSegments[
              request.url.pathSegments.length - 2];
          if (completeHandler != null) {
            return completeHandler!(jobId, decoded);
          }
          return http.Response('{}', 200);
        }
        return http.Response('{"detail":"not found"}', 404);
      }),
    )..authToken = 'test-token';
    worker = PrintWorker(
      api: api,
      database: db,
      restaurantId: 'restaurant-1',
      printerId: 'printer-1',
      station: 'kitchen',
      printTimeout: const Duration(seconds: 2),
      transport: transport ??
          (host, port, payload, timeout) async {
            transportCalls.add((host, port, payload, timeout));
            if (duringTransport != null) {
              await duringTransport!('job-1');
            }
            if (failTransport) throw transportError;
          },
    );
  }

  Future<void> close() async {
    await db.close();
    api.close();
  }
}

Map<String, dynamic> jobPayload({
  String id = 'job-1',
  String payloadBase64 = 'G0AbdBPT',
  String printerIp = '10.0.0.50',
  int printerPort = 9100,
}) {
  return {
    'job': {
      'id': id,
      'payload_base64': payloadBase64,
      'printer_ip': printerIp,
      'printer_port': printerPort,
    },
  };
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('prints a claimed job and records completion', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.printed);
    expect(result.jobId, 'job-1');

    expect(h.transportCalls.length, 1);
    final (host, port, payload, timeout) = h.transportCalls.single;
    expect(host, '10.0.0.50');
    expect(port, 9100);
    expect(payload, base64Decode('G0AbdBPT'));
    expect(timeout, const Duration(seconds: 2));

    final claimReq = h.requests.first;
    expect(claimReq.method, 'POST');
    expect(claimReq.path, '/api/v1/restaurants/restaurant-1/print-jobs/claim');
    expect(claimReq.headers['Authorization'], 'Bearer test-token');
    expect(claimReq.body, {'printer_id': 'printer-1', 'station': 'kitchen'});

    final completeReq = h.requests.last;
    expect(completeReq.path, '/api/v1/print-jobs/job-1/complete');
    expect(completeReq.body, {'status': 'printed', 'error': ''});

    expect(await h.db.draftById('print_done_job-1'), isNotNull);
    expect(await h.db.draftById('print_attempt_job-1'), isNotNull);
  });

  test('persists the attempt before sending bytes to the printer', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);

    var sawAttempt = false;
    h.duringTransport = (jobId) async {
      sawAttempt = await h.db.draftById('print_attempt_$jobId') != null;
    };
    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.printed);
    expect(sawAttempt, isTrue);
  });

  test('returns idle when there are no pending jobs', () async {
    final h = PrintHarness(
      claimHandler: (count) => http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);
    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.idle);
    expect(h.transportCalls, isEmpty);
    expect(h.requests.length, 1);
  });

  test('marks job failed and clears the attempt when transport fails', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);
    h.failTransport = true;

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.failed);
    expect(result.jobId, 'job-1');
    expect(result.message, contains('10.0.0.50:9100'));
    expect(await h.db.draftById('print_attempt_job-1'), isNull);
    expect(await h.db.draftById('print_done_job-1'), isNull);
    expect(h.requests.last.body['status'], 'failed');
    expect(h.requests.last.body['error'], contains('10.0.0.50:9100'));
  });

  test('sends an unconfirmed prior attempt to needs_review without printing', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);
    await h.db.saveDraft(
      id: 'print_attempt_job-1',
      draftType: 'print_attempt',
      restaurantId: 'restaurant-1',
      payload: '{}',
    );

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.needsReview);
    expect(result.jobId, 'job-1');
    expect(result.message, contains('uncertain result'));
    expect(h.transportCalls, isEmpty);
    expect(h.requests.last.body['status'], 'needs_review');
    expect(await h.db.draftById('print_attempt_job-1'), isNotNull);
  });

  test('confirms completion for a locally recorded successful print', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);
    await h.db.saveDraft(
      id: 'print_done_job-1',
      draftType: 'print_done',
      restaurantId: 'restaurant-1',
      payload: '{}',
    );

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.printed);
    expect(result.jobId, 'job-1');
    expect(h.transportCalls, isEmpty);
    expect(h.requests.last.body['status'], 'printed');
  });

  test('reports needsReview when the server rejects completion after printing', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(jsonEncode(jobPayload()), 200)
          : http.Response(jsonEncode({'job': null}), 200),
      completeHandler: (jobId, body) =>
          http.Response('{"detail":"server down"}', 500),
    )..init();
    addTearDown(h.close);

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.needsReview);
    expect(result.jobId, 'job-1');
    expect(result.message, contains('não confirmou'));
    expect(h.transportCalls.length, 1);
    // The done marker is kept so the server-side retry is confirmed without
    // sending duplicate bytes to the printer.
    expect(await h.db.draftById('print_done_job-1'), isNotNull);
  });

  test('claim transport failures are offline, HTTP errors are failed', () async {
    final offline = PrintHarness()..init();
    addTearDown(offline.close);
    final offlineApi = PosApi(
      config: PosApiConfig(baseUrl: 'http://test.local'),
      httpClient: MockClient((request) async {
        throw http.ClientException('offline', request.url);
      }),
    );
    final offlineWorker = PrintWorker(
      api: offlineApi,
      database: offline.db,
      restaurantId: 'r',
      printerId: 'p',
      transport: (host, port, payload, timeout) async {},
    );
    final offlineResult = await offlineWorker.runOnce();
    expect(offlineResult.outcome, PrintCycleOutcome.offline);
    offlineApi.close();

    final serverError = PrintHarness(
      claimHandler: (count) =>
          http.Response('{"detail":"printer disabled"}', 409),
    )..init();
    addTearDown(serverError.close);
    final failed = await serverError.worker.runOnce();
    expect(failed.outcome, PrintCycleOutcome.failed);
    expect(failed.message, 'printer disabled');
  });

  test('drain prints consecutive jobs and stops when idle', () async {
    final jobs = [
      jobPayload(id: 'job-1', payloadBase64: 'AQID'),
      jobPayload(id: 'job-2', payloadBase64: 'BAUG'),
    ];
    final h = PrintHarness(
      claimHandler: (count) => count <= jobs.length
          ? http.Response(jsonEncode(jobs[count - 1]), 200)
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);

    final results = await h.worker.drain();
    expect(results.map((r) => r.outcome), [
      PrintCycleOutcome.printed,
      PrintCycleOutcome.printed,
      PrintCycleOutcome.idle,
    ]);
    expect(results.map((r) => r.jobId), ['job-1', 'job-2', null]);
    expect(h.transportCalls.map((c) => c.$3), [
      base64Decode('AQID'),
      base64Decode('BAUG'),
    ]);
  });

  test('payload defaults to empty bytes when base64 is missing', () async {
    final h = PrintHarness(
      claimHandler: (count) => count == 1
          ? http.Response(
              jsonEncode({
                'job': {'id': 'job-1'},
              }),
              200,
            )
          : http.Response(jsonEncode({'job': null}), 200),
    )..init();
    addTearDown(h.close);

    final result = await h.worker.runOnce();
    expect(result.outcome, PrintCycleOutcome.printed);
    final (host, port, payload, _) = h.transportCalls.single;
    expect(host, '');
    expect(port, 9100);
    expect(payload, isEmpty);
  });
}
