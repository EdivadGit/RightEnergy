import 'package:flutter/foundation.dart';
import '../l10n/app_strings.dart';
import '../models/appliance.dart';
import '../models/solar_estimator.dart';
import '../models/weather_day.dart';
import 'notification_service.dart';

/// Calcola e pianifica le notifiche secondo le regole di dominio.
///
/// **Regole**
/// 1. *Pre-allerta finestra solare* — 2h prima dell'inizio della finestra
///    ottimale per **lavatrice o lavastoviglie**. Max 1 al giorno: se
///    l'utente possiede entrambe, si privilegia la lavatrice. ID per
///    giorno: [_prealertBaseId] + indice giorno.
///
/// 2. *Piano serale* — alle 21:00 di ogni giorno, riepilogo testuale di
///    tutte le finestre ottimali del **giorno successivo**, per ogni
///    elettrodomestico posseduto. ID per giorno: [_dailyPlanBaseId] +
///    indice giorno.
///
/// Ogni chiamata a [reschedule] cancella TUTTE le notifiche precedenti
/// e ricalcola la finestra di 7 giorni — così il piano resta sempre
/// allineato all'ultimo forecast.
class NotificationScheduler {
  static const int _prealertBaseId = 100;
  static const int _dailyPlanBaseId = 200;
  static const int _prealertHoursBefore = 2;
  static const int _eveningRecapHour = 21;

  /// Categorie per cui sparare la pre-allerta 2h prima.
  /// Ordine = priorità in caso di possesso multiplo (vince la prima).
  static const List<ApplianceCategory> _prealertCategories = [
    ApplianceCategory.lavatrice,
    ApplianceCategory.lavastoviglie,
  ];

  final NotificationService _service;

  NotificationScheduler(this._service);

  /// Annulla tutto e ripianifica in base allo stato corrente.
  /// È idempotente — può essere chiamato dopo ogni weather refresh,
  /// dopo ogni toggle delle checkbox e dopo ogni cambio del flag enabled.
  Future<void> reschedule({
    required bool enabled,
    required List<WeatherDay> forecast,
    required List<ApplianceCategory> ownedCategories,
    required AppStrings strings,
  }) async {
    await _service.cancelAll();
    if (!enabled || forecast.isEmpty || ownedCategories.isEmpty) return;

    final now = DateTime.now();

    // 1) Pre-allerta laundry
    final eligible = _prealertCategories
        .where(ownedCategories.contains)
        .toList();
    if (eligible.isNotEmpty) {
      for (var i = 0; i < forecast.length; i++) {
        final day = forecast[i];
        final est = SolarEstimator(day);
        final chosen = eligible.first;
        final window = est.bestWindowFor(chosen);
        final fireAt = DateTime(
          day.date.year,
          day.date.month,
          day.date.day,
          window.start - _prealertHoursBefore,
        );
        if (!fireAt.isAfter(now)) continue;
        await _service.schedule(
          AppNotification(
            id: _prealertBaseId + i,
            channel: NotificationChannel.solarWindowOpening,
            title: strings.notifPreWindowTitle(strings.applianceCategory(chosen)),
            body: strings.notifPreWindowBody(
              strings.applianceCategory(chosen),
              _formatHour(window.start),
            ),
            when: fireAt,
          ),
        );
      }
    }

    // 2) Piano serale (21:00) → riepilogo del giorno successivo
    for (var i = 0; i < forecast.length - 1; i++) {
      final evening = forecast[i];
      final tomorrow = forecast[i + 1];
      final fireAt = DateTime(
        evening.date.year,
        evening.date.month,
        evening.date.day,
        _eveningRecapHour,
      );
      if (!fireAt.isAfter(now)) continue;
      final est = SolarEstimator(tomorrow);
      final lines = ownedCategories.map((c) {
        final w = est.bestWindowFor(c);
        return '• ${strings.applianceCategory(c)}: '
            '${_formatHour(w.start)}–${_formatHour(w.end)}';
      }).join('\n');
      await _service.schedule(
        AppNotification(
          id: _dailyPlanBaseId + i,
          channel: NotificationChannel.dailyPlan,
          title: strings.notifDailyPlanTitle,
          body: '${strings.notifDailyPlanIntro}\n$lines',
          when: fireAt,
        ),
      );
    }

    if (kDebugMode) {
      debugPrint(
        '[NotificationScheduler] rescheduled — '
        'days=${forecast.length} owned=${ownedCategories.length}',
      );
    }
  }

  static String _formatHour(int h) => '${h.toString().padLeft(2, '0')}:00';
}
