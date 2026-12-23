import 'package:material_ui/material_ui.dart';

import '../api/connection_monitor.dart';
import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// Visual indicator of backend reachability.
///
/// Set [onDark] when placed on the dark navy navigation surface.
class PosConnectionIndicator extends StatelessWidget {
  const PosConnectionIndicator({
    super.key,
    required this.status,
    this.compact = false,
    this.onDark = false,
  });

  final ApiConnectionStatus status;

  /// Shows only a colored dot and short label (for app bars and footers).
  final bool compact;
  final bool onDark;

  static String labelFor(ApiConnectionStatus status) => switch (status) {
        ApiConnectionStatus.online => 'Online',
        ApiConnectionStatus.checking => 'Checking…',
        ApiConnectionStatus.degraded => 'API degraded',
        ApiConnectionStatus.offline => 'Offline',
        ApiConnectionStatus.unknown => 'Not checked',
      };

  static String descriptionFor(ApiConnectionStatus status) => switch (status) {
        ApiConnectionStatus.online => 'Connected to the POS API.',
        ApiConnectionStatus.checking => 'Checking the connection to the POS API…',
        ApiConnectionStatus.degraded =>
          'The POS API answered but is not fully healthy.',
        ApiConnectionStatus.offline => 'The POS API could not be reached.',
        ApiConnectionStatus.unknown => 'No health check has run yet.',
      };

  Color get _tone => switch (status) {
        ApiConnectionStatus.online => PosColors.success,
        ApiConnectionStatus.checking => PosColors.blue,
        ApiConnectionStatus.degraded => PosColors.warning,
        ApiConnectionStatus.offline => PosColors.error,
        ApiConnectionStatus.unknown => PosColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final label = labelFor(status);
    final labelColor = onDark ? PosColors.textOnNavy : PosColors.textPrimary;
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: _tone,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: _tone.withValues(alpha: 0.35), spreadRadius: 2),
        ],
      ),
    );

    if (compact) {
      return Semantics(
        label: 'API connection: $label',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot,
            const SizedBox(width: PosSpacing.sm),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: labelColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      );
    }

    final secondaryColor =
        onDark ? PosColors.textOnNavyMuted : PosColors.textSecondary;
    return Semantics(
      label: 'API connection: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PosSpacing.md,
          vertical: PosSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: onDark
              ? PosColors.secondaryNavy
              : PosColors.white,
          borderRadius: PosRadii.mdBorder,
          border: Border.all(
            color: onDark ? PosColors.navyBorder : PosColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot,
            const SizedBox(width: PosSpacing.sm),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    descriptionFor(status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: secondaryColor,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
