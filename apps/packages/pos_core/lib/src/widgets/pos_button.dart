import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

enum PosButtonVariant { primary, secondary, danger, ghost }

enum PosButtonSize { medium, large }

/// Primary touch control used across the platform.
///
/// While [isLoading] is true the button keeps its active styling, ignores
/// taps and shows a small spinner in place of its icon.
class PosButton extends StatelessWidget {
  const PosButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PosButtonVariant.primary,
    this.size = PosButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PosButtonVariant variant;
  final PosButtonSize size;
  final IconData? icon;
  final bool isLoading;

  /// Stretches the button to the available width (needs a bounded parent).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final height = size == PosButtonSize.large
        ? PosBreakpoints.largeTouchTarget
        : PosBreakpoints.minTouchTarget;
    final minSize = Size(expand ? double.infinity : 64, height);
    final padding = EdgeInsets.symmetric(
      horizontal: size == PosButtonSize.large ? PosSpacing.xl : 20,
    );
    final textStyle = TextStyle(
      fontSize: size == PosButtonSize.large ? 16 : 15,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );

    // Keep the enabled look while loading, but swallow taps.
    final effectiveOnPressed = isLoading ? () {} : onPressed;
    final spinnerColor = switch (variant) {
      PosButtonVariant.primary || PosButtonVariant.danger => PosColors.white,
      PosButtonVariant.secondary => PosColors.darkNavy,
      PosButtonVariant.ghost => PosColors.blue,
    };

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(spinnerColor),
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (isLoading || icon != null) const SizedBox(width: PosSpacing.sm),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );

    final Widget button;
    switch (variant) {
      case PosButtonVariant.primary:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            textStyle: textStyle,
          ),
          child: child,
        );
      case PosButtonVariant.danger:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            textStyle: textStyle,
            backgroundColor: PosColors.error,
            foregroundColor: PosColors.white,
          ),
          child: child,
        );
      case PosButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            textStyle: textStyle,
          ),
          child: child,
        );
      case PosButtonVariant.ghost:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            minimumSize: minSize,
            padding: padding,
            textStyle: textStyle,
          ),
          child: child,
        );
    }

    return expand
        ? SizedBox(width: double.infinity, height: height, child: button)
        : button;
  }
}
