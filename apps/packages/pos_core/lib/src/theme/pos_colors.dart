import 'package:material_ui/material_ui.dart';

/// Official POS Platform palette.
abstract final class PosColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkNavy = Color(0xFF102A43);
  static const Color secondaryNavy = Color(0xFF163B65);
  static const Color blue = Color(0xFF2563EB);
  static const Color background = Color(0xFFF5F7FA);
  static const Color border = Color(0xFFDCE3EB);
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);

  // Supporting navy-tinted neutrals used for text hierarchy only.
  static const Color textPrimary = darkNavy;
  static const Color textSecondary = Color(0xFF486581);
  static const Color textMuted = Color(0xFF627D98);
  static const Color textOnNavy = white;
  static const Color textOnNavyMuted = Color(0xFFBCCCDC);
  static const Color navyBorder = Color(0xFF1E3A5F);
}
