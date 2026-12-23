import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// Honest placeholder shown when a list or workspace has nothing to display.
class PosEmptyState extends StatelessWidget {
  const PosEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(PosSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: PosColors.background,
                  borderRadius: PosRadii.lgBorder,
                  border: Border.all(color: PosColors.border),
                ),
                child: Icon(icon, size: 28, color: PosColors.textSecondary),
              ),
              const SizedBox(height: PosSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: PosSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: PosColors.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: PosSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
