import 'dart:math';
import 'weather_condition.dart';

/// Previsione meteo per un singolo giorno.
///
/// Immutabile, indipendente dall'i18n e dal theme: contiene solo i dati
/// numerici grezzi più le proiezioni derivate (es. `solarPercent`).
class WeatherDay {
  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;

  /// 24 valori (0–23h) in W/m² presi da Open-Meteo.
  final List<double> hourlyRadiation;

  const WeatherDay({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
    required this.hourlyRadiation,
  });

  WeatherCondition get condition => WeatherCondition.fromCode(weatherCode);

  WeatherCondition get conditionDetailed =>
      WeatherCondition.fromCodeDetailed(weatherCode);

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// - Oggi: radiazione attuale interpolata (istantanea) → 0–100%.
  /// - Giorni futuri: somma totale della radiazione oraria normalizzata
  ///   contro 7000 Wh/m² (giornata ideale soleggiata).
  double get solarPercent {
    if (isToday) {
      final now = DateTime.now();
      final h = now.hour;
      final minFrac = now.minute / 60.0;
      final cur = h < hourlyRadiation.length ? hourlyRadiation[h] : 0.0;
      final nxt = (h + 1) < hourlyRadiation.length
          ? hourlyRadiation[h + 1]
          : 0.0;
      return ((cur + (nxt - cur) * minFrac) / 10).clamp(0.0, 100.0);
    }
    final total = hourlyRadiation.fold(0.0, (s, v) => s + v);
    return (total / 70).clamp(0.0, 100.0);
  }

  /// Finestra di picco solare calcolata dai dati orari reali.
  /// Soglia: 65% del massimo orario.
  ({int start, int end}) get peakWindow {
    if (hourlyRadiation.isEmpty) return (start: 10, end: 15);

    final maxRad = hourlyRadiation.reduce(max);
    if (maxRad < 50) return (start: 10, end: 15);

    final threshold = maxRad * 0.65;
    int start = -1, end = -1;
    for (int h = 6; h < min(21, hourlyRadiation.length); h++) {
      if (hourlyRadiation[h] >= threshold) {
        if (start == -1) start = h;
        end = h;
      }
    }
    if (start == -1) {
      int peakH = 10;
      for (int h = 6; h < min(21, hourlyRadiation.length); h++) {
        if (hourlyRadiation[h] > hourlyRadiation[peakH]) peakH = h;
      }
      return (start: max(6, peakH - 1), end: min(20, peakH + 2));
    }
    if (end <= start) end = start + 1;
    return (start: start, end: end + 1);
  }

  /// Parser della risposta Open-Meteo `/v1/forecast`.
  static List<WeatherDay> parseList(Map<String, dynamic> json) {
    final daily = json['daily'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;

    final times = (daily['time'] as List).cast<String>();
    final codes = (daily['weathercode'] as List)
        .map((v) => (v as num).toInt())
        .toList();
    final maxTemps = (daily['temperature_2m_max'] as List)
        .map((v) => (v as num).toDouble())
        .toList();
    final minTemps = (daily['temperature_2m_min'] as List)
        .map((v) => (v as num).toDouble())
        .toList();
    final radiation = (hourly['shortwave_radiation'] as List)
        .map((v) => (v as num).toDouble())
        .toList();

    return List.generate(times.length, (i) {
      final s = i * 24;
      final e = min(s + 24, radiation.length);
      final dayRad = s < radiation.length
          ? radiation.sublist(s, e)
          : List<double>.filled(24, 0.0);

      return WeatherDay(
        date: DateTime.parse(times[i]),
        weatherCode: codes[i],
        maxTemp: maxTemps[i],
        minTemp: minTemps[i],
        hourlyRadiation: dayRad,
      );
    });
  }
}
