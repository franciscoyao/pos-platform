import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

void showSnack(
  BuildContext context,
  String message, {
  bool error = false,
  Duration duration = const Duration(seconds: 3),
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? PosColors.error : PosColors.darkNavy,
      duration: duration,
    ),
  );
}

String errorText(Object error) {
  if (error is PosApiException) return error.message;
  return error.toString();
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmar',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: PosColors.error)
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  bool obscure = false,
  String? description,
}) async {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (description != null && description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(description),
              ),
            TextField(
              controller: controller,
              autofocus: true,
              obscureText: obscure,
              decoration: InputDecoration(labelText: label),
              onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Widget labeledField({
  required String label,
  TextEditingController? controller,
  String? initialValue,
  String? hint,
  int maxLines = 1,
  TextInputType? keyboardType,
  String? errorText,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
      ),
    ),
  );
}

String generateUuid() {
  final rand = Random.secure();
  final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int start, int end) => bytes
      .sublist(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

DateTime? parseTime(dynamic raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.toString())?.toLocal();
}

String formatClock(dynamic raw) {
  final t = parseTime(raw);
  if (t == null) return '--:--';
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

String formatDateTime(dynamic raw) {
  final t = parseTime(raw);
  if (t == null) return '';
  return '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')} ${formatClock(raw)}';
}

String elapsedLabel(DateTime? since) {
  if (since == null) return '';
  final diff = DateTime.now().difference(since);
  final mins = diff.inMinutes;
  if (mins < 1) return '<1 min';
  if (mins < 60) return '$mins min';
  return '${diff.inHours}h${diff.inMinutes % 60}m';
}

Color elapsedColor(DateTime? since) {
  if (since == null) return PosColors.textMuted;
  final mins = DateTime.now().difference(since).inMinutes;
  if (mins < 5) return PosColors.success;
  if (mins < 10) return PosColors.warning;
  return PosColors.error;
}

String courseLabel(String course) {
  switch (course) {
    case 'starter':
      return 'Entrada';
    case 'main':
      return 'Prato principal';
    case 'dessert':
      return 'Sobremesa';
    case 'drink':
      return 'Bebida';
    default:
      return '';
  }
}

String methodLabel(String method) {
  switch (method) {
    case 'cash':
      return 'Dinheiro';
    case 'card':
      return 'Cartão (terminal)';
    case 'mb_way':
      return 'MB WAY';
    default:
      return method;
  }
}

PosBadgeTone toneForStatus(String status) {
  switch (status) {
    case 'free':
    case 'ready':
    case 'paid':
    case 'printed':
    case 'accepted':
    case 'collected':
    case 'open':
    case 'online':
      return PosBadgeTone.success;
    case 'occupied':
    case 'pending':
    case 'preparing':
    case 'incoming':
    case 'sending':
    case 'needs_review':
      return PosBadgeTone.warning;
    case 'bill_requested':
    case 'failed':
    case 'rejected':
    case 'cancelled':
      return PosBadgeTone.error;
    case 'merged':
      return PosBadgeTone.neutral;
    default:
      return PosBadgeTone.neutral;
  }
}

String statusLabel(String status) {
  switch (status) {
    case 'free':
      return 'Livre';
    case 'occupied':
      return 'Ocupada';
    case 'bill_requested':
      return 'Conta pedida';
    case 'open':
      return 'Aberta';
    case 'paid':
      return 'Paga';
    case 'closed':
      return 'Fechada';
    case 'merged':
      return 'Juntada';
    case 'cancelled':
      return 'Cancelada';
    case 'incoming':
    case 'received':
      return 'Recebido';
    case 'acknowledged':
      return 'Confirmado';
    case 'preparing':
      return 'Em preparação';
    case 'ready':
      return 'Pronto';
    case 'completed':
      return 'Concluído';
    case 'draft':
      return 'Rascunho';
    case 'pending':
      return 'Pendente';
    case 'sending':
      return 'A enviar';
    case 'accepted':
      return 'Aceite';
    case 'rejected':
      return 'Rejeitado';
    case 'collected':
      return 'Recolhido';
    case 'failed':
      return 'Falhou';
    case 'processing':
      return 'Em impressão';
    case 'printed':
      return 'Impresso';
    case 'needs_review':
      return 'Rever';
    default:
      return status;
  }
}
