import 'package:flutter/foundation.dart';

/// Categoria/canale di notifica.
/// Su Android viene mappato in un NotificationChannel dedicato.
enum NotificationChannel {
  /// Pre-allerta 2h prima dell'apertura di una finestra solare utile.
  solarWindowOpening,

  /// Riepilogo serale "domani avvia X alle Y".
  dailyPlan,
}

/// Payload neutro di una notifica pianificata.
@immutable
class AppNotification {
  final int id;
  final NotificationChannel channel;
  final String title;
  final String body;
  final DateTime when;

  const AppNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    required this.when,
  });
}

/// Contratto astratto del sistema di notifiche.
abstract class NotificationService {
  Future<void> init();

  /// Richiede il permesso a inviare notifiche. Ritorna `true` se concesso.
  Future<bool> requestPermission();

  /// Ritorna `true` se l'app è esclusa dall'ottimizzazione batteria Android.
  /// Su altre piattaforme ritorna sempre `true`.
  Future<bool> isBatteryOptimizationIgnored();

  /// Apre il dialog di sistema per richiedere l'esenzione dalla battery
  /// optimization. No-op su piattaforme diverse da Android.
  Future<void> requestBatteryOptimizationIgnore();

  Future<void> schedule(AppNotification notification);

  Future<void> cancel(int id);

  Future<void> cancelAll();
}

/// Implementazione di default: non invia nulla.
/// Utile per test o quando il device non supporta notifiche locali.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> init() async {
    if (kDebugMode) debugPrint('[Notifications] init (noop)');
  }

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> isBatteryOptimizationIgnored() async => true;

  @override
  Future<void> requestBatteryOptimizationIgnore() async {}

  @override
  Future<void> schedule(AppNotification notification) async {
    if (kDebugMode) {
      debugPrint(
        '[Notifications] schedule (noop) ${notification.id} '
        '@ ${notification.when}: ${notification.title}',
      );
    }
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}
}
