import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../api/pos_api.dart';
import '../local/app_database.dart';
import 'device_printer.dart';

/// Outcome of one print worker cycle.
enum PrintCycleOutcome { idle, printed, failed, needsReview, offline }

/// Result of [PrintWorker.runOnce].
class PrintCycleResult {
  const PrintCycleResult(this.outcome, {this.jobId, this.message});
  final PrintCycleOutcome outcome;
  final String? jobId;
  final String? message;
}

/// Sends raw ESC/POS bytes to a network printer. Injectable for tests.
typedef RawPrinterTransport = Future<void> Function(
  String host,
  int port,
  Uint8List payload,
  Duration timeout,
);

Future<void> tcpPrinterTransport(
  String host,
  int port,
  Uint8List payload,
  Duration timeout,
) async {
  final socket = await Socket.connect(host, port, timeout: timeout);
  try {
    socket.add(payload);
    await socket.flush();
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await socket.close();
  } finally {
    socket.destroy();
  }
}

/// Claims pending print jobs from the backend and prints them on the local
/// network, recording each attempt on-device so reconnects never duplicate a
/// ticket whose outcome is uncertain.
class PrintWorker {
  PrintWorker({
    required this.api,
    required this.database,
    required this.restaurantId,
    required this.printerId,
    this.station = '',
    RawPrinterTransport? transport,
    DevicePrinterService? devicePrinterService,
    this.printTimeout = const Duration(seconds: 5),
  }) : transport = transport ?? tcpPrinterTransport,
       devicePrinterService = devicePrinterService ?? DevicePrinterService();

  final PosApi api;
  final AppDatabase database;
  final String restaurantId;
  final String printerId;
  final String station;
  final RawPrinterTransport transport;
  final DevicePrinterService devicePrinterService;
  final Duration printTimeout;

  String _doneKey(String jobId) => 'print_done_$jobId';
  String _attemptKey(String jobId) => 'print_attempt_$jobId';

  Future<bool> _alreadyHandled(String jobId) async =>
      await database.draftById(_doneKey(jobId)) != null;

  /// Runs a single claim/print/complete cycle. Never creates orders or bills.
  Future<PrintCycleResult> runOnce() async {
    final dynamic claim;
    try {
      claim = await api.postJson(
        '/api/v1/restaurants/$restaurantId/print-jobs/claim',
        body: {'printer_id': printerId, 'station': station},
      );
    } on PosApiException catch (error) {
      if (error.isNetworkError || error.isTimeout) {
        return PrintCycleResult(PrintCycleOutcome.offline, message: error.message);
      }
      return PrintCycleResult(PrintCycleOutcome.failed, message: error.message);
    }
    final job = claim is Map ? claim['job'] : null;
    if (job == null) return const PrintCycleResult(PrintCycleOutcome.idle);
    final jobMap = Map<String, dynamic>.from(job as Map);
    final jobId = jobMap['id'] as String;

    // A prior local attempt without server confirmation must be reviewed by
    // staff instead of blindly printed again.
    if (await _alreadyHandled(jobId)) {
      await _complete(jobId, 'printed', '');
      return PrintCycleResult(PrintCycleOutcome.printed, jobId: jobId);
    }
    final priorAttempt = await database.draftById(_attemptKey(jobId));
    if (priorAttempt != null) {
      final message = 'A previous print attempt has an uncertain result. Review before reprinting.';
      await _complete(jobId, 'needs_review', message);
      return PrintCycleResult(PrintCycleOutcome.needsReview, jobId: jobId, message: message);
    }

    final payload = base64Decode(jobMap['payload_base64'] as String? ?? '');
    final connType = parseDevicePrinterKind(
      (jobMap['printer_connection_type'] as String? ?? 'lan'),
    );
    final host = jobMap['printer_ip'] as String? ?? '';
    final port = (jobMap['printer_port'] as num?)?.toInt() ?? 9100;
    final deviceAddress = jobMap['printer_device_address'] as String? ?? '';
    final deviceName = jobMap['printer_device_name'] as String? ?? '';
    final targetLabel = switch (connType) {
      DevicePrinterKind.lan => '$host:$port',
      DevicePrinterKind.wifi => 'Wi-Fi $host:$port',
      DevicePrinterKind.bluetooth =>
        deviceName.isNotEmpty
            ? 'Bluetooth $deviceName ($deviceAddress)'
            : 'Bluetooth $deviceAddress',
      DevicePrinterKind.usb => 'USB $deviceName',
    };

    // Persist the attempt before sending bytes. If the app crashes or the
    // network drops mid-flight, the next run marks the job for staff review.
    await database.saveDraft(
      id: _attemptKey(jobId),
      draftType: 'print_attempt',
      restaurantId: restaurantId,
      payload: jsonEncode({'job_id': jobId, 'at': DateTime.now().toUtc().toIso8601String()}),
    );

    try {
      final bytes = Uint8List.fromList(payload);
      if (connType.isNetwork) {
        await transport(host, port, bytes, printTimeout);
      } else {
        await devicePrinterService.send(
          DevicePrinterConfig(
            kind: connType,
            deviceAddress: deviceAddress,
            deviceName: deviceName,
          ),
          bytes,
        );
      }
    } catch (error) {
      final message = 'Falha ao comunicar com a impressora $targetLabel ($error).';
      // The transport failed before a confirmed print; clear the attempt so a
      // server-side retry of this same job can print normally.
      await database.deleteDraft(_attemptKey(jobId));
      await _complete(jobId, 'failed', message);
      return PrintCycleResult(PrintCycleOutcome.failed, jobId: jobId, message: message);
    }

    await database.saveDraft(
      id: 'print_done_$jobId',
      draftType: 'print_done',
      restaurantId: restaurantId,
      payload: jsonEncode({'job_id': jobId, 'status': 'printed', 'at': DateTime.now().toUtc().toIso8601String()}),
    );
    final confirmed = await _complete(jobId, 'printed', '');
    if (!confirmed) {
      return PrintCycleResult(
        PrintCycleOutcome.needsReview,
        jobId: jobId,
        message: 'Impressão enviada, mas o servidor não confirmou. Verifique antes de reimprimir.',
      );
    }
    return PrintCycleResult(PrintCycleOutcome.printed, jobId: jobId);
  }

  Future<bool> _complete(String jobId, String status, String error) async {
    try {
      await api.postJson(
        '/api/v1/print-jobs/$jobId/complete',
        body: {'status': status, 'error': error},
      );
      return true;
    } on PosApiException {
      return false;
    }
  }

  /// Drains up to [maxJobs] pending jobs. Stops on offline or error.
  Future<List<PrintCycleResult>> drain({int maxJobs = 10}) async {
    final results = <PrintCycleResult>[];
    for (var i = 0; i < maxJobs; i++) {
      final result = await runOnce();
      results.add(result);
      if (result.outcome != PrintCycleOutcome.printed) break;
    }
    return results;
  }
}
