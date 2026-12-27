import 'package:material_ui/material_ui.dart';

import '../theme/pos_colors.dart';
import '../theme/pos_tokens.dart';
import 'pos_sidebar.dart';

/// Responsive application frame: a permanent sidebar on desktop widths and
/// a navigation drawer below [PosBreakpoints.desktop].
class PosAppShell extends StatelessWidget {
  const PosAppShell({
    super.key,
    required this.brandTitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.brandSubtitle,
    this.brandIcon = Icons.storefront_rounded,
    this.appBarTitle,
    this.actions = const [],
    this.sidebarHeader,
    this.footer,
  });

  final String brandTitle;
  final String? brandSubtitle;
  final IconData brandIcon;
  final List<PosNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;

  /// Title shown in the compact app bar; defaults to [brandTitle].
  final String? appBarTitle;

  /// Extra app bar actions shown on compact layouts.
  final List<Widget> actions;

  /// Optional widget shown at the top of the sidebar (desktop and drawer).
  final Widget? sidebarHeader;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= PosBreakpoints.desktop;
        if (isDesktop) {
          return Scaffold(
            backgroundColor: PosColors.background,
            body: Row(
              children: [
                PosSidebar(
                  brandTitle: brandTitle,
                  brandSubtitle: brandSubtitle,
                  brandIcon: brandIcon,
                  destinations: destinations,
                  selectedIndex: selectedIndex,
                  onSelected: onSelected,
                  header: sidebarHeader,
                  footer: footer,
                ),
                Expanded(
                  child: ColoredBox(color: PosColors.background, child: body),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: PosColors.background,
          appBar: AppBar(
            title: Text(appBarTitle ?? brandTitle),
            actions: [
              ...actions,
              const SizedBox(width: PosSpacing.sm),
            ],
          ),
          drawer: Builder(
            builder: (drawerContext) => Drawer(
              backgroundColor: PosColors.darkNavy,
              child: PosSidebar(
                width: double.infinity,
                brandTitle: brandTitle,
                brandSubtitle: brandSubtitle,
                brandIcon: brandIcon,
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelected: (index) {
                  Navigator.of(drawerContext).pop();
                  onSelected(index);
                },
                header: sidebarHeader,
                footer: footer,
              ),
            ),
          ),
          body: body,
        );
      },
    );
  }
}
