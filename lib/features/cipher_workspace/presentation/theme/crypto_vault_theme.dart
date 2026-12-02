import 'package:flutter/material.dart';

/// Color tokens for the CryptoVault Studio dark cyber-minimalist palette.
abstract final class CryptoVaultColors {
  static const Color bgObsidian = Color(0xFF0B1120);
  static const Color surfaceTerminal = Color(0xFF0F172A);
  static const Color surfaceCharcoal = Color(0xFF151E32);
  static const Color surfaceElevated = Color(0xFF1C2841);
  static const Color borderSubtle = Color(0xFF24324D);
  static const Color borderBright = Color(0xFF33476B);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color dangerRose = Color(0xFFFB7185);
}

/// Material 3 dark theme and monospace helpers for CryptoVault Studio.
abstract final class CryptoVaultTheme {
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? CryptoVaultColors.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static ThemeData get darkTheme {
    const ColorScheme colorScheme = ColorScheme.dark(
      primary: CryptoVaultColors.accentEmerald,
      onPrimary: Color(0xFF032318),
      primaryContainer: Color(0xFF093A2D),
      onPrimaryContainer: Color(0xFF6EE7B7),
      secondary: CryptoVaultColors.accentCyan,
      onSecondary: Color(0xFF04262E),
      secondaryContainer: Color(0xFF0A3442),
      onSecondaryContainer: Color(0xFF67E8F9),
      tertiary: CryptoVaultColors.accentAmber,
      onTertiary: Color(0xFF2C1900),
      tertiaryContainer: Color(0xFF3E2605),
      onTertiaryContainer: Color(0xFFFCD34D),
      error: CryptoVaultColors.dangerRose,
      onError: Color(0xFF3A0712),
      errorContainer: Color(0xFF47121E),
      onErrorContainer: Color(0xFFFDA4AF),
      surface: CryptoVaultColors.surfaceCharcoal,
      onSurface: CryptoVaultColors.textPrimary,
      onSurfaceVariant: CryptoVaultColors.textSecondary,
      outline: CryptoVaultColors.borderBright,
      outlineVariant: CryptoVaultColors.borderSubtle,
      surfaceContainerLowest: CryptoVaultColors.surfaceTerminal,
      surfaceContainerLow: CryptoVaultColors.surfaceCharcoal,
      surfaceContainer: CryptoVaultColors.surfaceCharcoal,
      surfaceContainerHigh: CryptoVaultColors.surfaceElevated,
      surfaceContainerHighest: CryptoVaultColors.surfaceElevated,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CryptoVaultColors.bgObsidian,
      canvasColor: CryptoVaultColors.bgObsidian,
      cardTheme: CardThemeData(
        elevation: 0,
        color: CryptoVaultColors.surfaceCharcoal,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: CryptoVaultColors.borderSubtle),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CryptoVaultColors.bgObsidian,
        foregroundColor: CryptoVaultColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: CryptoVaultColors.surfaceCharcoal,
        surfaceTintColor: Colors.transparent,
        indicatorColor: CryptoVaultColors.accentEmerald.withValues(alpha: 0.18),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? CryptoVaultColors.accentEmerald
                : CryptoVaultColors.textSecondary,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? CryptoVaultColors.accentEmerald
                : CryptoVaultColors.textSecondary,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: CryptoVaultColors.accentEmerald,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: CryptoVaultColors.borderSubtle,
        labelColor: CryptoVaultColors.accentEmerald,
        unselectedLabelColor: CryptoVaultColors.textSecondary,
        labelStyle: mono(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: mono(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      dividerTheme: const DividerThemeData(
        color: CryptoVaultColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CryptoVaultColors.surfaceElevated,
        contentTextStyle: mono(
          fontSize: 12,
          color: CryptoVaultColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: CryptoVaultColors.accentEmerald.withValues(alpha: 0.55),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CryptoVaultColors.surfaceTerminal,
        hintStyle: mono(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: CryptoVaultColors.textMuted,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: CryptoVaultColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: CryptoVaultColors.accentEmerald,
            width: 1.4,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: CryptoVaultColors.borderSubtle),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return CryptoVaultColors.bgObsidian;
          }
          return CryptoVaultColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return CryptoVaultColors.accentEmerald;
          }
          return CryptoVaultColors.surfaceTerminal;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return CryptoVaultColors.accentEmerald;
          }
          return CryptoVaultColors.borderBright;
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CryptoVaultColors.surfaceTerminal,
        disabledColor: CryptoVaultColors.surfaceTerminal.withValues(alpha: 0.5),
        selectedColor: CryptoVaultColors.accentEmerald.withValues(alpha: 0.18),
        side: const BorderSide(color: CryptoVaultColors.borderSubtle),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: mono(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
