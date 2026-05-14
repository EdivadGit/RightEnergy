import 'dart:math' as math;
import 'appliance.dart';
import 'weather_day.dart';

/// Singolo punto di verità per i calcoli energetici basati sulla radiazione
/// solare prevista (W/m²) per un determinato giorno.
///
/// Tutte le costanti che prima erano sparse in `home_screen.dart`,
/// `weekly_screen.dart` e nei widget legacy vivono qui.
class SolarEstimator {
  /// Impianto FV di riferimento ipotizzato per stimare i watt disponibili.
  /// 5.2 kWp è una taglia residenziale media.
  static const double referencePeakWatts = 5200;

  /// Soglia "utile" di radiazione: ~500 W/m² ≈ 2.6 kW di un impianto da
  /// 5.2 kW. Sotto questo valore l'autoconsumo è troppo basso per considerare
  /// un surplus energetico.
  static const double usefulRadiationThreshold = 500;

  /// Per "giornata ideale" si considera 7000 Wh/m² totali → 100%.
  static const double idealDailyRadiationDeciWh = 7000;

  final WeatherDay day;
  final DateTime now;

  SolarEstimator(this.day, {DateTime? now}) : now = now ?? DateTime.now();

  // ── Metriche istantanee ─────────────────────────────────────────────────

  /// Radiazione massima oraria registrata oggi (W/m²).
  double get peakRadiation {
    final rad = day.hourlyRadiation;
    if (rad.isEmpty) return 0;
    return rad.reduce(math.max);
  }

  /// Watt disponibili dall'impianto FV in questo momento.
  double get availableWatts => day.solarPercent / 100 * referencePeakWatts;

  /// Percentuale (0–1) del picco giornaliero raggiunta in questo momento,
  /// interpolata sul minuto corrente.
  double get progressOfDailyPeak {
    final maxRad = peakRadiation;
    if (maxRad <= 0) return 0;
    final rad = day.hourlyRadiation;
    final h = now.hour;
    final minFrac = now.minute / 60.0;
    final cur = h < rad.length ? rad[h] : 0.0;
    final nxt = (h + 1) < rad.length ? rad[h + 1] : 0.0;
    return ((cur + (nxt - cur) * minFrac) / maxRad).clamp(0.0, 1.0);
  }

  // ── Finestre solari ─────────────────────────────────────────────────────

  /// Ora di inizio (0–23) della prima finestra `now → fine-giornata` in cui
  /// la radiazione resta ≥ [usefulRadiationThreshold] per almeno 1h continua,
  /// considerando l'ora attuale come frazione.
  ///
  /// Ritorna `null` se nessuna finestra del genere esiste nel resto della
  /// giornata.
  int? nextGoodWindowStart() {
    final rad = day.hourlyRadiation;
    if (rad.isEmpty) return null;
    final h = now.hour;
    final minFrac = now.minute / 60.0;

    var i = h;
    while (i < rad.length) {
      if (rad[i] < usefulRadiationThreshold) {
        i++;
        continue;
      }
      var hoursAvailable = 0.0;
      var j = i;
      while (j < rad.length && rad[j] >= usefulRadiationThreshold) {
        hoursAvailable += (j == h) ? (1 - minFrac) : 1.0;
        j++;
      }
      if (hoursAvailable >= 1.0) return i;
      i = j;
    }
    return null;
  }

  bool get isInGoodWindowNow => nextGoodWindowStart() == now.hour;

  bool get hasNoGoodWindowToday => nextGoodWindowStart() == null;

  /// Tempo rimanente prima dell'inizio della prossima finestra utile.
  /// Ritorna `Duration.zero` se siamo già dentro la finestra o se non
  /// esiste alcuna finestra oggi.
  Duration get timeToNextGoodWindow {
    final start = nextGoodWindowStart();
    if (start == null || start == now.hour) return Duration.zero;
    final target = DateTime(now.year, now.month, now.day, start);
    return target.isAfter(now) ? target.difference(now) : Duration.zero;
  }

  /// Finestra continua di `hours` slot orari con la più alta radiazione
  /// cumulata, tra le 06:00 e le 20:00.
  ({int start, int end}) bestContinuousWindow(int hours) {
    final rad = day.hourlyRadiation;
    if (rad.isEmpty || hours <= 0) {
      return (start: 10, end: 10 + hours.clamp(1, 24));
    }
    double bestSum = -1;
    int bestStart = 10;
    for (int h = 6; h <= 20 - hours; h++) {
      double sum = 0;
      for (int j = 0; j < hours; j++) {
        final idx = h + j;
        sum += idx < rad.length ? rad[idx] : 0.0;
      }
      if (sum > bestSum) {
        bestSum = sum;
        bestStart = h;
      }
    }
    return (start: bestStart, end: bestStart + hours);
  }

  /// Finestra ottimale per la categoria, basata sul ciclo tipico.
  ({int start, int end}) bestWindowFor(ApplianceCategory category) =>
      bestContinuousWindow(category.typicalCycleHours);

  // ── Stima per singolo dispositivo ───────────────────────────────────────

  /// `true` se l'impianto può attualmente alimentare il consumo nominale.
  bool canRun(ApplianceCategory category) =>
      availableWatts >= category.defaultWatts;

  /// Watt mancanti rispetto al consumo nominale (≥0).
  int wattDeficit(ApplianceCategory category) =>
      math.max(0, category.defaultWatts - availableWatts).ceil();
}
