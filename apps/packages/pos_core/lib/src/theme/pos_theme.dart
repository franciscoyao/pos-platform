import 'package:material_ui/material_ui.dart';

import 'pos_colors.dart';
import 'pos_tokens.dart';

/// The shared POS Platform theme: white workspace, dark navy navigation,
/// clear typography and large touch targets.
abstract final class PosTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: PosColors.blue,
      onPrimary: PosColors.white,
      secondary: PosColors.darkNavy,
      onSecondary: PosColors.white,
      error: PosColors.error,
      onError: PosColors.white,
      surface: PosColors.white,
      onSurface: PosColors.darkNavy,
      outline: PosColors.border,
      outlineVariant: PosColors.border,
    );

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: PosColors.textPrimary,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: PosColors.textPrimary,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: PosColors.textPrimary,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: PosColors.textPrimary,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: PosColors.textPrimary,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: PosColors.textMuted,
        height: 1.45,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: PosColors.textPrimary,
        height: 1.2,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: PosColors.textMuted,
        height: 1.2,
      ),
    );

    const inputBorder = OutlineInputBorder(
      borderRadius: PosRadii.mdBorder,
      borderSide: BorderSide(color: PosColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PosColors.background,
      canvasColor: PosColors.white,
      dividerColor: PosColors.border,
      textTheme: textTheme,
      iconTheme: const IconThemeData(color: PosColors.textSecondary, size: 20),
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: PosColors.white,
        foregroundColor: PosColors.darkNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        iconTheme: const IconThemeData(color: PosColors.darkNavy, size: 22),
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(bottom: BorderSide(color: PosColors.border)),
      ),
      cardTheme: const CardThemeData(
        color: PosColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: PosRadii.lgBorder,
          side: BorderSide(color: PosColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: PosColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PosColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        labelStyle: const TextStyle(
          color: PosColors.textSecondary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: const TextStyle(
          color: PosColors.blue,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(color: PosColors.textMuted, fontSize: 15),
        helperStyle: const TextStyle(color: PosColors.textMuted, fontSize: 12.5),
        helperMaxLines: 2,
        errorStyle: const TextStyle(
          color: PosColors.error,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        errorMaxLines: 2,
        prefixIconColor: PosColors.textMuted,
        suffixIconColor: PosColors.textMuted,
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder: inputBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: PosRadii.mdBorder,
          borderSide: BorderSide(color: PosColors.blue, width: 1.6),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: PosRadii.mdBorder,
          borderSide: BorderSide(color: PosColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: PosRadii.mdBorder,
          borderSide: BorderSide(color: PosColors.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PosColors.blue,
          foregroundColor: PosColors.white,
          disabledBackgroundColor: PosColors.border,
          disabledForegroundColor: PosColors.textMuted,
          minimumSize: const Size(64, PosBreakpoints.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.mdBorder),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: PosColors.white,
          foregroundColor: PosColors.darkNavy,
          disabledForegroundColor: PosColors.textMuted,
          minimumSize: const Size(64, PosBreakpoints.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: PosColors.border),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.mdBorder),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PosColors.blue,
          disabledForegroundColor: PosColors.textMuted,
          minimumSize: const Size(48, PosBreakpoints.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const RoundedRectangleBorder(borderRadius: PosRadii.mdBorder),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: PosColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: PosRadii.lgBorder),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: PosColors.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: PosColors.textSecondary,
          height: 1.5,
        ),
        insetPadding: EdgeInsets.all(PosSpacing.xl),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PosColors.blue,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: PosColors.textSecondary,
        textColor: PosColors.textPrimary,
      ),
    );
  }
}
