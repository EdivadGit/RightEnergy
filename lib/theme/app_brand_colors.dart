import 'package:flutter/material.dart';

/// Colori specifici del dominio (energia, meteo, grafici) che non hanno
/// un equivalente diretto in [ColorScheme]. Esposti come [ThemeExtension]
/// così da seguire automaticamente light/dark mode.
///
/// Si recuperano via `Theme.of(context).extension<AppBrandColors>()!`
/// oppure tramite la shortcut `context.brand` definita in `theme_x.dart`.
@immutable
class AppBrandColors extends ThemeExtension<AppBrandColors> {
  /// Gradiente "hero" — sfondo scuro usato nelle header.
  final Color heroTop;
  final Color heroBot;

  /// Verde "energia rinnovabile" — accento per finestre solari, valori sani.
  final Color accentGreen;
  final Color accentGreenSoft;

  /// Avviso (giallo/ambra) — produzione moderata, finestra futura.
  final Color warning;
  final Color warningSoft;

  /// Errore (rosso) — produzione critica/insufficiente.
  final Color danger;

  /// "Cavo elettrico" verde + alone, usato nelle illustrazioni Home.
  final Color cable;
  final Color cableGlow;

  /// Barre del chart 24h.
  final Color chartBarActive;
  final Color chartBarMedium;
  final Color chartBarLight;

  /// Nav bar custom (sfondo + colore item non selezionato).
  final Color navBarBackground;
  final Color navBarUnselected;

  /// Colore "sole" (decorativo).
  final Color sun;

  const AppBrandColors({
    required this.heroTop,
    required this.heroBot,
    required this.accentGreen,
    required this.accentGreenSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.cable,
    required this.cableGlow,
    required this.chartBarActive,
    required this.chartBarMedium,
    required this.chartBarLight,
    required this.navBarBackground,
    required this.navBarUnselected,
    required this.sun,
  });

  static const AppBrandColors light = AppBrandColors(
    heroTop: Color(0xFF182636),
    heroBot: Color(0xFF243447),
    accentGreen: Color(0xFF22C55E),
    accentGreenSoft: Color(0xFFDCFCE7),
    warning: Color(0xFFF59E0B),
    warningSoft: Color(0xFFFEF3C7),
    danger: Color(0xFFEF4444),
    cable: Color(0xFF22C55E),
    cableGlow: Color(0x5522C55E),
    chartBarActive: Color(0xFF1D4ED8),
    chartBarMedium: Color(0xFF60A5FA),
    chartBarLight: Color(0xFFBFDBFE),
    navBarBackground: Color(0xFF182636),
    navBarUnselected: Color(0x99FFFFFF),
    sun: Color.fromARGB(255, 237, 213, 0),
  );

  static const AppBrandColors dark = AppBrandColors(
    heroTop: Color(0xFF0B1220),
    heroBot: Color(0xFF111B2E),
    accentGreen: Color(0xFF34D399),
    accentGreenSoft: Color(0xFF064E3B),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF422006),
    danger: Color(0xFFF87171),
    cable: Color(0xFF34D399),
    cableGlow: Color(0x5534D399),
    chartBarActive: Color(0xFF60A5FA),
    chartBarMedium: Color(0xFF3B82F6),
    chartBarLight: Color(0xFF1E40AF),
    navBarBackground: Color(0xFF0B1220),
    navBarUnselected: Color(0x99FFFFFF),
    sun: Color(0xFFFCD34D),
  );

  @override
  AppBrandColors copyWith({
    Color? heroTop,
    Color? heroBot,
    Color? accentGreen,
    Color? accentGreenSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? cable,
    Color? cableGlow,
    Color? chartBarActive,
    Color? chartBarMedium,
    Color? chartBarLight,
    Color? navBarBackground,
    Color? navBarUnselected,
    Color? sun,
  }) {
    return AppBrandColors(
      heroTop: heroTop ?? this.heroTop,
      heroBot: heroBot ?? this.heroBot,
      accentGreen: accentGreen ?? this.accentGreen,
      accentGreenSoft: accentGreenSoft ?? this.accentGreenSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      cable: cable ?? this.cable,
      cableGlow: cableGlow ?? this.cableGlow,
      chartBarActive: chartBarActive ?? this.chartBarActive,
      chartBarMedium: chartBarMedium ?? this.chartBarMedium,
      chartBarLight: chartBarLight ?? this.chartBarLight,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navBarUnselected: navBarUnselected ?? this.navBarUnselected,
      sun: sun ?? this.sun,
    );
  }

  @override
  AppBrandColors lerp(ThemeExtension<AppBrandColors>? other, double t) {
    if (other is! AppBrandColors) return this;
    return AppBrandColors(
      heroTop: Color.lerp(heroTop, other.heroTop, t)!,
      heroBot: Color.lerp(heroBot, other.heroBot, t)!,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
      accentGreenSoft: Color.lerp(accentGreenSoft, other.accentGreenSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      cable: Color.lerp(cable, other.cable, t)!,
      cableGlow: Color.lerp(cableGlow, other.cableGlow, t)!,
      chartBarActive: Color.lerp(chartBarActive, other.chartBarActive, t)!,
      chartBarMedium: Color.lerp(chartBarMedium, other.chartBarMedium, t)!,
      chartBarLight: Color.lerp(chartBarLight, other.chartBarLight, t)!,
      navBarBackground: Color.lerp(navBarBackground, other.navBarBackground, t)!,
      navBarUnselected:
          Color.lerp(navBarUnselected, other.navBarUnselected, t)!,
      sun: Color.lerp(sun, other.sun, t)!,
    );
  }
}

/// Shortcut ergonomico per i brand colors.
extension BrandColorsX on BuildContext {
  AppBrandColors get brand =>
      Theme.of(this).extension<AppBrandColors>() ?? AppBrandColors.light;
}
