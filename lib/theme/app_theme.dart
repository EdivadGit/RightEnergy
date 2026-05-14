import 'package:flutter/material.dart';
import 'app_brand_colors.dart';
import 'app_palette.dart';

/// Builder dei [ThemeData] light/dark dell'app.
///
/// I tre punti di estensione sono:
///   * [AppPalette]      → mappato in [ColorScheme]
///   * [AppBrandColors]  → esposto come [ThemeExtension]
///   * [_textTheme]      → tipografia coerente con il foreground richiesto
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(
        brightness: Brightness.light,
        palette: AppPalette.light,
        brand: AppBrandColors.light,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        palette: AppPalette.dark,
        brand: AppBrandColors.dark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required AppBrandColors brand,
  }) {
    final isLight = brightness == Brightness.light;
    final onPrimary = isLight ? Colors.white : Colors.black;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: onPrimary,
      primaryContainer: brand.chartBarLight,
      onPrimaryContainer: palette.primaryDark,
      secondary: palette.primaryLight,
      onSecondary: onPrimary,
      secondaryContainer: brand.chartBarLight,
      onSecondaryContainer: palette.primaryDark,
      tertiary: brand.accentGreen,
      onTertiary: onPrimary,
      tertiaryContainer: brand.accentGreenSoft,
      onTertiaryContainer: brand.accentGreen,
      error: brand.danger,
      onError: Colors.white,
      errorContainer: isLight
          ? const Color(0xFFFEE2E2)
          : const Color(0xFF7F1D1D),
      onErrorContainer: brand.danger,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      surfaceContainerHighest: palette.surfaceVariant,
      onSurfaceVariant: palette.textSecondary,
      outline: palette.border,
      outlineVariant: palette.border,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: palette.textPrimary,
      onInverseSurface: palette.surface,
      inversePrimary: brand.chartBarLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      extensions: [brand],
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      textTheme: _textTheme(palette),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: brand.navBarBackground,
        indicatorColor: brand.accentGreen,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: brand.accentGreen, size: 24);
          }
          return IconThemeData(color: brand.navBarUnselected, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: brand.accentGreen,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: brand.navBarUnselected,
          );
        }),
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  static TextTheme _textTheme(AppPalette p) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: p.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: p.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: p.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      ),
      bodyLarge: TextStyle(fontSize: 15, color: p.textSecondary),
      bodyMedium: TextStyle(fontSize: 14, color: p.textSecondary),
      bodySmall: TextStyle(fontSize: 12, color: p.textDisabled),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: p.primary,
      ),
    );
  }
}
