import 'package:flutter/material.dart';
import 'appliance_repository.dart';
import 'locale_controller.dart';
import 'location_service.dart';
import 'notification_scheduler.dart';
import 'notification_service.dart';
import 'notifications_controller.dart';
import 'theme_controller.dart';

/// Container DI minimale: espone i controller/services ai discendenti
/// tramite un [InheritedWidget].
///
/// Uso:
///   final scope = AppScope.of(context);
///   scope.theme.setMode(ThemeMode.dark);
///   AnimatedBuilder(animation: scope.appliances, builder: …);
class AppScope extends InheritedWidget {
  final ThemeController theme;
  final LocaleController locale;
  final ApplianceRepository appliances;
  final NotificationService notifications;
  final NotificationsController notificationsEnabled;
  final NotificationScheduler notificationScheduler;
  final LocationService location;

  const AppScope({
    super.key,
    required this.theme,
    required this.locale,
    required this.appliances,
    required this.notifications,
    required this.notificationsEnabled,
    required this.notificationScheduler,
    required this.location,
    required super.child,
  });

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope non trovato nell\'albero dei widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      theme != oldWidget.theme ||
      locale != oldWidget.locale ||
      appliances != oldWidget.appliances ||
      notifications != oldWidget.notifications ||
      notificationsEnabled != oldWidget.notificationsEnabled ||
      notificationScheduler != oldWidget.notificationScheduler ||
      location != oldWidget.location;
}
