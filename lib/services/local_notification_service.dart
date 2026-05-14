import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'notification_service.dart';

/// Implementazione "vera" di [NotificationService] basata su
/// `flutter_local_notifications`.
///
/// Per ora il pacchetto è inizializzato con timezone hard-coded
/// `Europe/Rome` (target del concorso EMS). Per geolocalizzazioni diverse
/// si potrà aggiungere `flutter_timezone` in futuro.
///
/// Permessi necessari su Android (manifest):
///   * `android.permission.POST_NOTIFICATIONS` (Android 13+)
///   * `android.permission.SCHEDULE_EXACT_ALARM` o
///     `USE_EXACT_ALARM` (Android 12+, per fire-time precisi)
///   * `RECEIVE_BOOT_COMPLETED` (per sopravvivere ai reboot)
class LocalNotificationService implements NotificationService {
  static const String _androidChannelSolarId = 'solar_window';
  static const String _androidChannelSolarName = 'Finestre solari';
  static const String _androidChannelDailyId = 'daily_plan';
  static const String _androidChannelDailyName = 'Piano giornaliero';

  static const _batteryChannel = MethodChannel('com.example.ems_cer/battery');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// `true` se il plugin non è registrato (es. hot restart dopo aver aggiunto
  /// la dipendenza, o piattaforma non supportata). In quel caso ogni
  /// chiamata pubblica diventa no-op invece di propagare l'eccezione.
  bool _unavailable = false;

  @override
  Future<void> init() async {
    if (_initialized || _unavailable) return;

    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Rome'));
    } catch (_) {
      // Fallback: timezone UTC se il DB non contiene Rome.
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const macosInit = DarwinInitializationSettings();

    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: androidInit,
          iOS: iosInit,
          macOS: macosInit,
        ),
      );

      final android =
          _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        await android.createNotificationChannel(
          const AndroidNotificationChannel(
            _androidChannelSolarId,
            _androidChannelSolarName,
            description: 'Avvisi prima dell\'inizio della finestra solare.',
            importance: Importance.high,
          ),
        );
        await android.createNotificationChannel(
          const AndroidNotificationChannel(
            _androidChannelDailyId,
            _androidChannelDailyName,
            description:
                'Riepilogo serale con il piano del giorno seguente.',
            importance: Importance.defaultImportance,
          ),
        );
      }

      _initialized = true;
    } on MissingPluginException catch (e) {
      _unavailable = true;
      debugPrint(
        '[LocalNotificationService] plugin non disponibile: $e — '
        'serve un full rebuild (flutter clean && flutter run)',
      );
    } catch (e) {
      debugPrint('[LocalNotificationService] init error: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    if (_unavailable) return false;
    try {
      if (Platform.isAndroid) {
        final android =
            _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await android?.requestNotificationsPermission();
        final exact = await android?.requestExactAlarmsPermission();
        return (granted ?? false) && (exact ?? true);
      }
      if (Platform.isIOS) {
        final ios =
            _plugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      if (Platform.isMacOS) {
        final mac =
            _plugin.resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >();
        return await mac?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } on MissingPluginException catch (e) {
      _unavailable = true;
      debugPrint('[LocalNotificationService] requestPermission: $e');
    } catch (e) {
      debugPrint('[LocalNotificationService] requestPermission error: $e');
    }
    return false;
  }

  @override
  Future<bool> isBatteryOptimizationIgnored() async {
    if (!Platform.isAndroid) return true;
    try {
      return await _batteryChannel.invokeMethod<bool>(
            'isIgnoringBatteryOptimizations',
          ) ??
          true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> requestBatteryOptimizationIgnore() async {
    if (!Platform.isAndroid) return;
    try {
      await _batteryChannel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }

  @override
  Future<void> schedule(AppNotification notification) async {
    await init();
    if (_unavailable) return;

    final when = tz.TZDateTime.from(notification.when, tz.local);
    if (when.isBefore(tz.TZDateTime.now(tz.local))) {
      // Notifica nel passato: non programmare.
      return;
    }

    final channelId = switch (notification.channel) {
      NotificationChannel.solarWindowOpening => _androidChannelSolarId,
      NotificationChannel.dailyPlan => _androidChannelDailyId,
    };
    final channelName = switch (notification.channel) {
      NotificationChannel.solarWindowOpening => _androidChannelSolarName,
      NotificationChannel.dailyPlan => _androidChannelDailyName,
    };

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        priority: Priority.high,
        importance: Importance.high,
        styleInformation: BigTextStyleInformation(notification.body),
      ),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        notification.id,
        notification.title,
        notification.body,
        when,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[LocalNotificationService] schedule ${notification.id} '
            'failed: $e');
      }
    }
  }

  @override
  Future<void> cancel(int id) async {
    await init();
    if (_unavailable) return;
    try {
      await _plugin.cancel(id);
    } catch (e) {
      debugPrint('[LocalNotificationService] cancel($id) error: $e');
    }
  }

  @override
  Future<void> cancelAll() async {
    await init();
    if (_unavailable) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('[LocalNotificationService] cancelAll error: $e');
    }
  }
}
