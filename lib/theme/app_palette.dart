import 'package:flutter/material.dart';

/// Palette di colori semantici, indipendente dal brightness.
/// Istanze concrete: [AppPalette.light] e [AppPalette.dark].
///
/// I valori qui contenuti sono mappati su [ColorScheme] in [AppTheme],
/// mentre i colori "brand" specifici dell'app (gradienti hero, accenti
/// energia, barre chart, ecc.) vivono in [AppBrandColors].
@immutable
class AppPalette {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;

  final Color background;
  final Color surface;
  final Color surfaceVariant;

  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  final Color border;

  const AppPalette({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
  });

  static const AppPalette light = AppPalette(
    primary: Color(0xFF1D4ED8),
    primaryLight: Color(0xFF3B82F6),
    primaryDark: Color(0xFF1E3A8A),
    background: Color(0xFFF0F4F8),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE8EDF8),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF64748B),
    textDisabled: Color(0xFF94A3B8),
    border: Color.fromARGB(255, 184, 189, 194),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFF60A5FA),
    primaryLight: Color(0xFF93C5FD),
    primaryDark: Color(0xFF1E3A8A),
    background: Color(0xFF0F172A),
    surface: Color(0xFF1E293B),
    surfaceVariant: Color(0xFF334155),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textDisabled: Color(0xFF64748B),
    border: Color(0xFF334155),
  );
}
