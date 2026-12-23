import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// Inline error panel with an optional retry action.
class PosErrorMessage extends StatelessWidget {
  const PosErrorMessage({
    super.key,
    required this.message,
    this.title = 'Something went wrong',
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String message;
  final String title;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(PosSpacing.lg),
      decoration: BoxDecoration(
        color: PosColors.error.withValues(alpha: 0.05),
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.error.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: PosColors.error, size: 22),
          const SizedBox(width: PosSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(color: PosColors.error),
                ),
                const SizedBox(height: PosSpacing.xs),
                Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: PosColors.textSecondary,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: PosSpacing.md),
                  _RetryButton(label: retryLabel, onPressed: onRetry!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.refresh, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: PosColors.error,
        side: BorderSide(color: PosColors.error.withValues(alpha: 0.4)),
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: PosSpacing.lg),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}
