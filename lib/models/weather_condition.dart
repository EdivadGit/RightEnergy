import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../l10n/app_strings.dart';

/// Mapping centralizzato tra "weather code" di Open-Meteo e icona/i18n.
///
/// Open-Meteo WMO codes:
///   0           → sereno
///   1, 2        → quasi/parzialmente nuvoloso
///   3           → nuvoloso
///   45, 48      → nebbia
///   51..67      → pioggia
///   71..77      → neve
///   80..82      → rovesci
///   95+         → temporale
enum WeatherCondition {
  clear,
  mostlyClear,
  partlyCloudy,
  cloudy,
  fog,
  rain,
  snow,
  showers,
  thunderstorm;

  static WeatherCondition fromCode(int code) {
    if (code == 0) return clear;
    if (code == 1) return mostlyClear;
    if (code == 2) return partlyCloudy;
    if (code == 3) return cloudy;
    if (code <= 48) return fog;
    if (code <= 67) return rain;
    if (code <= 77) return snow;
    if (code <= 82) return showers;
    return thunderstorm;
  }

  /// Variante "schedule view" che distingue meglio neve/pioggia leggere.
  static WeatherCondition fromCodeDetailed(int code) {
    if (code == 0) return clear;
    if (code <= 2) return partlyCloudy;
    if (code == 3) return cloudy;
    if (code <= 48) return fog;
    if (code <= 55) return rain;
    if (code <= 65) return rain;
    if (code <= 75) return snow;
    if (code <= 82) return showers;
    if (code <= 86) return snow;
    return thunderstorm;
  }

  IconData get icon => switch (this) {
        WeatherCondition.clear => MdiIcons.weatherSunny,
        WeatherCondition.mostlyClear => MdiIcons.weatherPartlyCloudy,
        WeatherCondition.partlyCloudy => MdiIcons.weatherPartlyCloudy,
        WeatherCondition.cloudy => MdiIcons.weatherCloudy,
        WeatherCondition.fog => MdiIcons.weatherFog,
        WeatherCondition.rain => MdiIcons.weatherRainy,
        WeatherCondition.snow => MdiIcons.weatherSnowy,
        WeatherCondition.showers => MdiIcons.weatherPouring,
        WeatherCondition.thunderstorm => MdiIcons.weatherLightning,
      };

  String describe(AppStrings s) => switch (this) {
        WeatherCondition.clear => s.weatherClear,
        WeatherCondition.mostlyClear => s.weatherMostlyClear,
        WeatherCondition.partlyCloudy => s.weatherPartlyCloudy,
        WeatherCondition.cloudy => s.weatherCloudy,
        WeatherCondition.fog => s.weatherFog,
        WeatherCondition.rain => s.weatherRain,
        WeatherCondition.snow => s.weatherSnow,
        WeatherCondition.showers => s.weatherShowers,
        WeatherCondition.thunderstorm => s.weatherThunderstorm,
      };
}
