import 'package:material_ui/material_ui.dart';

/// Spacing scale used across every layout in the platform.
abstract final class PosSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii for cards, controls and overlays.
abstract final class PosRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillBorder = BorderRadius.all(Radius.circular(pill));
}

/// Layout breakpoints and touch target sizes.
abstract final class PosBreakpoints {
  /// Width at which the permanent desktop sidebar replaces the drawer.
  static const double desktop = 1024;

  /// Width below which content is laid out for phones.
  static const double tablet = 600;

  static const double sidebarWidth = 256;

  /// Minimum height for primary touch controls.
  static const double minTouchTarget = 48;
  static const double largeTouchTarget = 56;
}
