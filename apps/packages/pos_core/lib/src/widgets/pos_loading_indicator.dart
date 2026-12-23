import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// Centered spinner with an optional caption.
class PosLoadingIndicator extends StatelessWidget {
  const PosLoadingIndicator({
    super.key,
    this.label,
    this.compact = false,
  });

  final String? label;

  /// Renders a small inline spinner (for buttons, cards and bars).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PosSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            if (label != null) ...[
              const SizedBox(height: PosSpacing.md),
              Text(
                label!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PosColors.textSecondary,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
