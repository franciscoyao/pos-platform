import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';

@immutable
class PosNavDestination {
  const PosNavDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

/// Dark navy navigation sidebar shared by the Admin and Staff apps.
class PosSidebar extends StatelessWidget {
  const PosSidebar({
    super.key,
    required this.brandTitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.brandSubtitle,
    this.brandIcon = Icons.storefront_rounded,
    this.header,
    this.footer,
    this.width = PosBreakpoints.sidebarWidth,
  });

  final String brandTitle;
  final String? brandSubtitle;
  final IconData brandIcon;
  final List<PosNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      color: PosColors.darkNavy,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                PosSpacing.xl,
                PosSpacing.xl,
                PosSpacing.lg,
                PosSpacing.lg,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: PosColors.secondaryNavy,
                      borderRadius: PosRadii.mdBorder,
                      border: Border.all(color: PosColors.navyBorder),
                    ),
                    child: Icon(brandIcon, color: PosColors.white, size: 22),
                  ),
                  const SizedBox(width: PosSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          brandTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: PosColors.textOnNavy,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (brandSubtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              brandSubtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PosColors.textOnNavyMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                height: 1.2,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (header != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PosSpacing.lg,
                  0,
                  PosSpacing.lg,
                  PosSpacing.lg,
                ),
                child: header!,
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: PosSpacing.lg),
              child: Divider(color: PosColors.navyBorder, height: 1),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: PosSpacing.md,
                  vertical: PosSpacing.lg,
                ),
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    _SidebarItem(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
                    ),
                ],
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.all(PosSpacing.lg),
                child: footer!,
              ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final PosNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? PosColors.white : PosColors.textOnNavyMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: PosSpacing.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? PosColors.secondaryNavy : Colors.transparent,
          borderRadius: PosRadii.mdBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: PosColors.white.withValues(alpha: 0.08),
            highlightColor: PosColors.white.withValues(alpha: 0.04),
            child: Container(
              height: PosBreakpoints.minTouchTarget,
              padding: const EdgeInsets.symmetric(horizontal: PosSpacing.md),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? (destination.selectedIcon ?? destination.icon)
                        : destination.icon,
                    size: 20,
                    color: foreground,
                  ),
                  const SizedBox(width: PosSpacing.md),
                  Expanded(
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: foreground,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
