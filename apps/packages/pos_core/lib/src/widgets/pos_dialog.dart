import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';
import 'pos_button.dart';

/// Dialog surface matching the shared design system.
class PosDialog extends StatelessWidget {
  const PosDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.icon,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final Widget? content;
  final IconData? icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(PosSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(PosSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 22, color: PosColors.blue),
                    const SizedBox(width: PosSpacing.md),
                  ],
                  Expanded(child: Text(title, style: textTheme.titleLarge)),
                ],
              ),
              if (message != null) ...[
                const SizedBox(height: PosSpacing.md),
                Text(
                  message!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: PosColors.textSecondary,
                  ),
                ),
              ],
              if (content != null) ...[
                const SizedBox(height: PosSpacing.lg),
                Flexible(child: SingleChildScrollView(child: content)),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: PosSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: PosSpacing.sm,
                  runSpacing: PosSpacing.sm,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Convenience wrapper around [showDialog] for [PosDialog] content.
Future<T?> showPosDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: builder,
  );
}

/// Shows a confirmation dialog and resolves to true only when confirmed.
Future<bool> showPosConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => PosDialog(
      title: title,
      message: message,
      actions: [
        PosButton(
          label: cancelLabel,
          variant: PosButtonVariant.secondary,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        PosButton(
          label: confirmLabel,
          variant: destructive
              ? PosButtonVariant.danger
              : PosButtonVariant.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
