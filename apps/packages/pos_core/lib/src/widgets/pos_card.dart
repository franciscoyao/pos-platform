import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

/// White rounded card with a subtle border, optionally tappable.
class PosCard extends StatelessWidget {
  const PosCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PosSpacing.xl),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? PosColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: PosRadii.lgBorder,
        side: BorderSide(color: borderColor ?? PosColors.border),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
