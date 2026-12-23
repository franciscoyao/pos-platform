import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

void showSnack(BuildContext context, String message, {bool error = false}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? PosColors.error : PosColors.darkNavy,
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
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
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
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: controller,
          autofocus: true,
          obscureText: obscure,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}

/// Saves bytes to the user's Downloads folder when available, otherwise to the
/// system temp directory. Returns the written path.
Future<String> saveBytes(String filename, List<int> bytes) async {
  String? dir;
  if (Platform.isMacOS || Platform.isLinux) {
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final downloads = Directory('$home/Downloads');
      if (await downloads.exists()) dir = downloads.path;
    }
  }
  dir ??= Directory.systemTemp.path;
  final file = File('$dir${Platform.pathSeparator}$filename');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Widget labeledField({
  required String label,
  required TextEditingController controller,
  bool obscure = false,
  String? hint,
  bool enabled = true,
  int maxLines = 1,
  String? helper,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      enabled: enabled,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, hintText: hint, helperText: helper),
    ),
  );
}

Widget statusBadge(String label, PosBadgeTone tone) => PosStatusBadge(label: label, tone: tone);
