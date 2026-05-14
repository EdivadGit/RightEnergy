import 'package:flutter/material.dart';
import '../models/appliance.dart';
import 'app_strings.dart';

/// Skeleton English translations — ready for future activation.
/// To enable: add `Locale('en')` to `LocaleController.supportedLocales`.
class StringsEn extends AppStrings {
  const StringsEn();

  @override
  Locale get locale => const Locale('en');

  @override
  String get appTitle => 'EMS Energy Manager';

  @override
  String get navHome => 'Home';
  @override
  String get navWeekly => 'Weekly';
  @override
  String get navSettings => 'Settings';

  @override
  String get homeHeroTitle => 'Your energy-smart home';
  @override
  String get homeSolarExposure => 'Solar exposure';
  @override
  String get homeGreenEnergy => 'Green energy';
  @override
  String get homeGreenEnergySubtitle => 'Grid, live';
  @override
  String get homeGreenEnergyFooter => 'from renewable sources on the grid';
  @override
  String get homeWhenToTurnOn => 'When to turn on';
  @override
  String get homeNoSolarToday =>
      'Not enough continuous sunlight today.\nAvoid high-consumption devices.';
  @override
  String get homeWindowActive =>
      'Solar window active (≥1h).\nRun high-consumption devices now.';
  @override
  String homePeakHourBadge(int peakPercent) =>
      'Window opens at %hour%\n(daily peak $peakPercent%).';
  @override
  String get homeNow => 'NOW';
  @override
  String get homeWindowAt => 'Window opens at';
  @override
  String get homeWindowLabel => 'window';
  @override
  String get homePeakOfDay => 'of daily peak';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get settingsSubtitle => 'Customise the app and alerts';

  @override
  String get settingsLanguageSection => 'Language';
  @override
  String get settingsLanguageItalian => 'Italian';
  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsThemeSection => 'Theme';
  @override
  String get settingsThemeSystem => 'System';
  @override
  String get settingsThemeLight => 'Light';
  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDevicesSection => 'Appliances';
  @override
  String get settingsDevicesHint =>
      'Select the appliances you have at home.';

  @override
  String get settingsNotificationsSection => 'Notifications';
  @override
  String get settingsNotificationsEnable => 'Enable notifications';
  @override
  String get settingsNotificationsHint =>
      'You will be alerted 2h before the best time to run your washer or dishwasher, and every evening at 9pm with tomorrow\'s plan.';
  @override
  String get settingsNotificationsPermissionDenied =>
      'System denied permission — enable notifications from device settings.';
  @override
  String get settingsNotificationsBatteryRestricted =>
      'This device restricts background activity. Scheduled notifications may not arrive.';
  @override
  String get settingsNotificationsBatteryAction => 'Remove restrictions';

  @override
  String notifPreWindowTitle(String applianceLabel) =>
      'In 2h: time to run the $applianceLabel';
  @override
  String notifPreWindowBody(String applianceLabel, String startHour) =>
      'At $startHour the ideal solar window for the $applianceLabel opens. Get ready to start it to maximise self-consumption.';

  @override
  String get notifDailyPlanTitle => 'Tomorrow\'s plan';
  @override
  String get notifDailyPlanIntro =>
      'Best times for your appliances:';

  @override
  String get weeklyTitle => 'Weekly Forecast';
  @override
  String get weeklySubtitle => 'Plan loads around solar peaks';
  @override
  String get weeklyRefresh => 'Refresh';
  @override
  String get weeklyLoadError =>
      'Could not load the forecast.\nCheck your connection.';
  @override
  String get weeklyRetry => 'Retry';
  @override
  String get weeklyOptimalScheduleToday => "Today's Optimal Schedule";
  @override
  String weeklyOptimalScheduleForDay(String weekdayShort) =>
      'Optimal Schedule – $weekdayShort';
  @override
  String get weeklyDeviceWindowsHeader => 'OPTIMAL WINDOWS PER DEVICE';
  @override
  String get weeklyDeviceWindowsHint =>
      'Run each device within its ideal solar window.';
  @override
  String get weeklyNoDevices =>
      'Add devices to get personalised suggestions.';
  @override
  String get weeklyAnalysisTitle => 'Daily Analysis';
  @override
  String get weeklyEstimatedSolarLabel => 'ESTIMATED SOLAR YIELD';
  @override
  String get weeklyInsightExcellent =>
      'Excellent solar conditions. You have enough energy to power every device through the peak window without relying on the grid.';
  @override
  String get weeklyInsightGood =>
      'Good solar production. Optimise consumption around midday to maximise savings.';
  @override
  String get weeklyInsightModerate =>
      'Moderate solar production. Concentrate heavy device usage during peak hours to reduce grid dependency.';
  @override
  String get weeklyInsightPoor =>
      'Low solar production today. Use heavy devices sparingly and try to shift them to cheaper night-time slots.';
  @override
  String get weeklyInsightCritical =>
      'Very limited solar production. Prefer cheaper night-time slots for heavy loads.';

  @override
  String get locationCurrent => 'Current location';
  @override
  String get locationFallback => 'Rome (default location)';
  @override
  String get locationServiceDisabled =>
      'Location service disabled — using Rome';
  @override
  String get locationDenied => 'Location denied — using Rome';
  @override
  String get locationBlocked => 'Location blocked — ';
  @override
  String get locationOpenSettings => 'Open Settings';

  @override
  String get weatherUnavailable => 'Weather --';
  @override
  String get weatherClear => 'Clear';
  @override
  String get weatherMostlyClear => 'Mostly clear';
  @override
  String get weatherPartlyCloudy => 'Partly cloudy';
  @override
  String get weatherCloudy => 'Cloudy';
  @override
  String get weatherFog => 'Fog';
  @override
  String get weatherRain => 'Rain';
  @override
  String get weatherSnow => 'Snow';
  @override
  String get weatherShowers => 'Showers';
  @override
  String get weatherThunderstorm => 'Thunderstorm';

  static const _weekdayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  @override
  String weekdayShort(DateTime date) {
    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
    if (isToday) return 'Today';
    return _weekdayNames[date.weekday - 1];
  }

  @override
  String applianceCategory(ApplianceCategory c) => switch (c) {
        ApplianceCategory.lavastoviglie => 'Dishwasher',
        ApplianceCategory.lavatrice => 'Washing machine',
        ApplianceCategory.forno => 'Oven',
        ApplianceCategory.condizionatore => 'Air conditioner',
        ApplianceCategory.automobile => 'Electric car',
      };

  @override
  String applianceCategoryShort(ApplianceCategory c) => switch (c) {
        ApplianceCategory.lavastoviglie => 'Dish.',
        ApplianceCategory.lavatrice => 'Wash.',
        ApplianceCategory.forno => 'Oven',
        ApplianceCategory.condizionatore => 'A/C',
        ApplianceCategory.automobile => 'Car',
      };
}
