import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database/database_helper.dart';
import 'l10n/app_strings.dart';
import 'screens/splash_screen.dart';
import 'services/app_scope.dart';
import 'services/appliance_repository.dart';
import 'services/local_notification_service.dart';
import 'services/locale_controller.dart';
import 'services/location_service.dart';
import 'services/notification_scheduler.dart';
import 'services/notification_service.dart';
import 'services/notifications_controller.dart';
import 'services/theme_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carico il file .env, ma non blocco l'avvio se manca o è invalido.
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('[main] dotenv.load failed: $e');
  }

  if (!kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Cablaggio dei controller: tutto è iniettato — niente singleton statici
  // se non i pochi service ereditati (DatabaseHelper, LocationService).
  final theme = ThemeController();
  final locale = LocaleController();
  final appliances = ApplianceRepository(DatabaseHelper.instance);
  final NotificationService notifications = LocalNotificationService();
  final notificationsEnabled = NotificationsController();
  final notificationScheduler = NotificationScheduler(notifications);
  final location = LocationService.instance;

  // Ogni init è isolato + timeoutato così l'app non resta mai sospesa
  // in attesa di un singolo plugin che non risponde.
  await Future.wait([
    _safeInit('ThemeController.load', theme.load),
    _safeInit('LocaleController.load', locale.load),
    _safeInit('ApplianceRepository.load', appliances.load),
    _safeInit('NotificationsController.load', notificationsEnabled.load),
    _safeInit('NotificationService.init', notifications.init),
  ]);

  runApp(
    EmsApp(
      theme: theme,
      locale: locale,
      appliances: appliances,
      notifications: notifications,
      notificationsEnabled: notificationsEnabled,
      notificationScheduler: notificationScheduler,
      location: location,
    ),
  );
}

/// Esegue [task] con timeout di 5s; logga e ignora qualsiasi errore così
/// l'avvio dell'app non si blocca mai per un init che fallisce o si appende.
Future<void> _safeInit(String label, Future<void> Function() task) async {
  try {
    await task().timeout(const Duration(seconds: 5));
  } catch (e) {
    debugPrint('[main] $label failed: $e');
  }
}

class EmsApp extends StatelessWidget {
  final ThemeController theme;
  final LocaleController locale;
  final ApplianceRepository appliances;
  final NotificationService notifications;
  final NotificationsController notificationsEnabled;
  final NotificationScheduler notificationScheduler;
  final LocationService location;

  const EmsApp({
    super.key,
    required this.theme,
    required this.locale,
    required this.appliances,
    required this.notifications,
    required this.notificationsEnabled,
    required this.notificationScheduler,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return AppScope(
      theme: theme,
      locale: locale,
      appliances: appliances,
      notifications: notifications,
      notificationsEnabled: notificationsEnabled,
      notificationScheduler: notificationScheduler,
      location: location,
      child: AnimatedBuilder(
        animation: Listenable.merge([theme, locale]),
        builder: (_, _) {
          final strings = AppStrings.forLocale(locale.locale);
          return MaterialApp(
            title: strings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: theme.mode,
            locale: locale.locale,
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
