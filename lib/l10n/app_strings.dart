import 'package:flutter/material.dart';
import '../models/appliance.dart';
import 'strings_en.dart';
import 'strings_it.dart';

/// Tutti gli stringi dell'interfaccia accessibili via getter type-safe.
///
/// Implementazioni concrete: [StringsIt] (default) e [StringsEn] (skeleton).
/// Per aggiungere una nuova lingua basta:
///   1. creare `StringsXx extends AppStrings`
///   2. registrarla in [AppStrings.forLocale]
///   3. aggiungere la locale al `LocaleController.supportedLocales`
abstract class AppStrings {
  const AppStrings();

  Locale get locale;

  /// Recupera l'istanza per la locale corrente dal MaterialApp.
  /// Comodo: `final s = AppStrings.of(context);`
  static AppStrings of(BuildContext context) =>
      forLocale(Localizations.localeOf(context));

  /// Fabbrica statica: l'unica fonte di verità per la mappatura locale→strings.
  static AppStrings forLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return const StringsEn();
      case 'it':
      default:
        return const StringsIt();
    }
  }

  // ── App ─────────────────────────────────────────────────────────────────
  String get appTitle;

  // ── Nav ─────────────────────────────────────────────────────────────────
  String get navHome;
  String get navWeekly;
  String get navSettings;

  // ── Home ────────────────────────────────────────────────────────────────
  String get homeHeroTitle;
  String get homeSolarExposure;
  String get homeGreenEnergy;
  String get homeGreenEnergySubtitle;
  String get homeGreenEnergyFooter;
  String get homeWhenToTurnOn;
  String get homeNoSolarToday;
  String get homeWindowActive;
  String get homeWindowAt;
  String get homeNow;
  String get homeWindowLabel;
  String get homePeakOfDay;
  String homePeakHourBadge(int peakPercent);

  // ── Settings ────────────────────────────────────────────────────────────
  String get settingsTitle;
  String get settingsSubtitle;

  String get settingsLanguageSection;
  String get settingsLanguageItalian;
  String get settingsLanguageEnglish;

  String get settingsThemeSection;
  String get settingsThemeSystem;
  String get settingsThemeLight;
  String get settingsThemeDark;

  String get settingsDevicesSection;
  String get settingsDevicesHint;

  String get settingsNotificationsSection;
  String get settingsNotificationsEnable;
  String get settingsNotificationsHint;
  String get settingsNotificationsPermissionDenied;
  String get settingsNotificationsBatteryRestricted;
  String get settingsNotificationsBatteryAction;

  // ── Notification copy ───────────────────────────────────────────────────
  String notifPreWindowTitle(String applianceLabel);
  String notifPreWindowBody(String applianceLabel, String startHour);

  String get notifDailyPlanTitle;
  String get notifDailyPlanIntro;

  // ── Weekly ──────────────────────────────────────────────────────────────
  String get weeklyTitle;
  String get weeklySubtitle;
  String get weeklyRefresh;
  String get weeklyLoadError;
  String get weeklyRetry;
  String get weeklyOptimalScheduleToday;
  String weeklyOptimalScheduleForDay(String weekdayShort);
  String get weeklyDeviceWindowsHeader;
  String get weeklyDeviceWindowsHint;
  String get weeklyNoDevices;
  String get weeklyAnalysisTitle;
  String get weeklyEstimatedSolarLabel;
  String get weeklyInsightExcellent;
  String get weeklyInsightGood;
  String get weeklyInsightModerate;
  String get weeklyInsightPoor;
  String get weeklyInsightCritical;

  // ── Location ────────────────────────────────────────────────────────────
  String get locationCurrent;
  String get locationFallback;
  String get locationServiceDisabled;
  String get locationDenied;
  String get locationBlocked;
  String get locationOpenSettings;

  // ── Weather ─────────────────────────────────────────────────────────────
  String get weatherUnavailable;
  String get weatherClear;
  String get weatherMostlyClear;
  String get weatherPartlyCloudy;
  String get weatherCloudy;
  String get weatherFog;
  String get weatherRain;
  String get weatherSnow;
  String get weatherShowers;
  String get weatherThunderstorm;

  /// "Oggi", "Lun", "Mar", …
  String weekdayShort(DateTime date);

  // ── Appliance categories ────────────────────────────────────────────────
  String applianceCategory(ApplianceCategory c);
  String applianceCategoryShort(ApplianceCategory c);
}
