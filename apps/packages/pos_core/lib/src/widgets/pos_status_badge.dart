import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

enum PosBadgeTone { neutral, info, success, warning, error }

/// Small pill label for states such as "Active", "Draft" or "Offline".
class PosStatusBadge extends StatelessWidget {
  const PosStatusBadge({
    super.key,
    required this.label,
    this.tone = PosBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final PosBadgeTone tone;
  final IconData? icon;

  Color get _foreground => switch (tone) {
        PosBadgeTone.neutral => PosColors.textSecondary,
        PosBadgeTone.info => PosColors.blue,
        PosBadgeTone.success => PosColors.success,
        PosBadgeTone.warning => PosColors.warning,
        PosBadgeTone.error => PosColors.error,
      };

  @override
  Widget build(BuildContext context) {
    final foreground = _foreground;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.10),
        borderRadius: PosRadii.pillBorder,
        border: Border.all(color: foreground.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: foreground,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
