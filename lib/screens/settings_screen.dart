import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../l10n/app_strings.dart';
import '../models/appliance.dart';
import '../services/app_scope.dart';
import '../services/appliance_repository.dart';
import '../services/locale_controller.dart';
import '../services/notifications_controller.dart';
import '../services/theme_controller.dart';
import '../services/weather_service.dart';
import '../theme/app_brand_colors.dart';

/// Schermata Impostazioni: lingua, tema, elettrodomestici, notifiche.
/// Sostituisce la vecchia DevicesScreen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busyNotifications = false;
  String? _notificationsError;
  bool _batteryRestricted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkBattery());
  }

  Future<void> _checkBattery() async {
    final scope = AppScope.of(context);
    if (!scope.notificationsEnabled.enabled) return;
    final ignored = await scope.notifications.isBatteryOptimizationIgnored();
    if (mounted) setState(() => _batteryRestricted = !ignored);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        scope.theme,
        scope.locale,
        scope.appliances,
        scope.notificationsEnabled,
      ]),
      builder: (context, _) => _buildBody(context, scope),
    );
  }

  Widget _buildBody(BuildContext context, AppScope scope) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final statusH = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              statusH: statusH,
              title: strings.settingsTitle,
              subtitle: strings.settingsSubtitle,
              brand: brand,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate.fixed([
                _LanguageSection(
                  controller: scope.locale,
                  strings: strings,
                ),
                const SizedBox(height: 14),
                _ThemeSection(
                  controller: scope.theme,
                  strings: strings,
                ),
                const SizedBox(height: 14),
                _DevicesSection(
                  repo: scope.appliances,
                  strings: strings,
                  onChanged: () => _rescheduleNotifications(scope),
                ),
                const SizedBox(height: 14),
                _NotificationsSection(
                  controller: scope.notificationsEnabled,
                  strings: strings,
                  busy: _busyNotifications,
                  error: _notificationsError,
                  batteryRestricted: _batteryRestricted,
                  onToggle: (v) => _handleNotificationsToggle(scope, v),
                  onFixBattery: () async {
                    await scope.notifications.requestBatteryOptimizationIgnore();
                    await _checkBattery();
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNotificationsToggle(AppScope scope, bool value) async {
    setState(() {
      _busyNotifications = true;
      _notificationsError = null;
    });

    try {
      if (value) {
        final granted = await scope.notifications.requestPermission();
        if (!granted) {
          if (!mounted) return;
          setState(() {
            _notificationsError =
                AppStrings.of(context).settingsNotificationsPermissionDenied;
          });
          return;
        }
        final ignored = await scope.notifications.isBatteryOptimizationIgnored();
        if (mounted) setState(() => _batteryRestricted = !ignored);
      } else {
        if (mounted) setState(() => _batteryRestricted = false);
      }
      await scope.notificationsEnabled.setEnabled(value);
      await _rescheduleNotifications(scope);
    } finally {
      if (mounted) setState(() => _busyNotifications = false);
    }
  }

  /// Ricalcola e riprogramma le notifiche con i dati attuali.
  /// Fa una piccola fetch del meteo (timeout 8s); se fallisce, cancella
  /// soltanto le notifiche in coda — meglio non-show che show-sbagliato.
  Future<void> _rescheduleNotifications(AppScope scope) async {
    final scheduler = scope.notificationScheduler;
    final strings = AppStrings.of(context);
    final enabled = scope.notificationsEnabled.enabled;
    final owned = scope.appliances.ownedCategories;

    if (!enabled || owned.isEmpty) {
      await scheduler.reschedule(
        enabled: false,
        forecast: const [],
        ownedCategories: const [],
        strings: strings,
      );
      return;
    }

    try {
      final loc = await scope.location.resolve();
      final forecast = await WeatherService.fetchWeek(
        lat: loc.lat,
        lon: loc.lon,
      );
      await scheduler.reschedule(
        enabled: true,
        forecast: forecast,
        ownedCategories: owned,
        strings: strings,
      );
    } catch (_) {
      // Forecast non disponibile: lascia il piano vuoto.
      await scheduler.reschedule(
        enabled: false,
        forecast: const [],
        ownedCategories: owned,
        strings: strings,
      );
    }
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final double statusH;
  final String title;
  final String subtitle;
  final AppBrandColors brand;

  const _Header({
    required this.statusH,
    required this.title,
    required this.subtitle,
    required this.brand,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brand.heroTop, brand.heroBot],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, statusH + 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ─── Section card ────────────────────────────────────────────────────────────
class _Section extends StatelessWidget {
  final String title;
  final String? hint;
  final IconData icon;
  final List<Widget> children;

  const _Section({
    required this.title,
    required this.icon,
    required this.children,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final brand = context.brand;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: brand.accentGreen),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint!,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

// ─── Language ─────────────────────────────────────────────────────────────────
class _LanguageSection extends StatelessWidget {
  final LocaleController controller;
  final AppStrings strings;

  const _LanguageSection({required this.controller, required this.strings});

  String _label(Locale l) => switch (l.languageCode) {
        'it' => strings.settingsLanguageItalian,
        'en' => strings.settingsLanguageEnglish,
        _ => l.languageCode.toUpperCase(),
      };

  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: MdiIcons.translate,
      title: strings.settingsLanguageSection,
      children: [
        RadioGroup<Locale>(
          groupValue: controller.locale,
          onChanged: (v) {
            if (v != null) controller.setLocale(v);
          },
          child: Column(
            children: [
              for (final l in LocaleController.supportedLocales)
                _RadioTile<Locale>(
                  label: _label(l),
                  value: l,
                  selected: controller.locale == l,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Theme ────────────────────────────────────────────────────────────────────
class _ThemeSection extends StatelessWidget {
  final ThemeController controller;
  final AppStrings strings;

  const _ThemeSection({required this.controller, required this.strings});

  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: MdiIcons.themeLightDark,
      title: strings.settingsThemeSection,
      children: [
        RadioGroup<ThemeMode>(
          groupValue: controller.mode,
          onChanged: (v) {
            if (v != null) controller.setMode(v);
          },
          child: Column(
            children: [
              _RadioTile<ThemeMode>(
                label: strings.settingsThemeSystem,
                value: ThemeMode.system,
                selected: controller.mode == ThemeMode.system,
              ),
              _RadioTile<ThemeMode>(
                label: strings.settingsThemeLight,
                value: ThemeMode.light,
                selected: controller.mode == ThemeMode.light,
              ),
              _RadioTile<ThemeMode>(
                label: strings.settingsThemeDark,
                value: ThemeMode.dark,
                selected: controller.mode == ThemeMode.dark,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Devices (checkbox) ───────────────────────────────────────────────────────
class _DevicesSection extends StatelessWidget {
  final ApplianceRepository repo;
  final AppStrings strings;
  final Future<void> Function() onChanged;

  const _DevicesSection({
    required this.repo,
    required this.strings,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final cs = Theme.of(context).colorScheme;
    return _Section(
      icon: MdiIcons.flash,
      title: strings.settingsDevicesSection,
      hint: strings.settingsDevicesHint,
      children: [
        for (final cat in ApplianceCategory.values)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await repo.toggleOwned(cat);
              await onChanged();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  Icon(cat.icon, size: 22, color: brand.accentGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.applianceCategory(cat),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Checkbox(
                    value: repo.isOwned(cat),
                    onChanged: (v) async {
                      await repo.setOwned(cat, v ?? false);
                      await onChanged();
                    },
                    activeColor: brand.accentGreen,
                    side: BorderSide(color: cs.outline, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Notifications ────────────────────────────────────────────────────────────
class _NotificationsSection extends StatelessWidget {
  final NotificationsController controller;
  final AppStrings strings;
  final bool busy;
  final String? error;
  final bool batteryRestricted;
  final ValueChanged<bool> onToggle;
  final VoidCallback onFixBattery;

  const _NotificationsSection({
    required this.controller,
    required this.strings,
    required this.busy,
    required this.error,
    required this.batteryRestricted,
    required this.onToggle,
    required this.onFixBattery,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final brand = context.brand;
    return _Section(
      icon: MdiIcons.bellOutline,
      title: strings.settingsNotificationsSection,
      hint: strings.settingsNotificationsHint,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            strings.settingsNotificationsEnable,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          value: controller.enabled,
          activeThumbColor: brand.accentGreen,
          onChanged: busy ? null : onToggle,
        ),
        if (busy)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: LinearProgressIndicator(
              minHeight: 2,
              color: brand.accentGreen,
              backgroundColor: cs.outlineVariant,
            ),
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text(
              error!,
              style: TextStyle(
                fontSize: 12,
                color: brand.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (batteryRestricted && controller.enabled)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Container(
              decoration: BoxDecoration(
                color: brand.danger.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: brand.danger.withAlpha(80)),
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.battery_alert_rounded,
                        size: 16,
                        color: brand.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.settingsNotificationsBatteryRestricted,
                          style: TextStyle(
                            fontSize: 12,
                            color: brand.danger,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onFixBattery,
                    child: Text(
                      strings.settingsNotificationsBatteryAction,
                      style: TextStyle(
                        fontSize: 13,
                        color: brand.danger,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: brand.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Reusable radio row ───────────────────────────────────────────────────────
/// Da inserire sempre dentro un [RadioGroup] ancestor che gestisce
/// groupValue + onChanged a livello di sezione.
class _RadioTile<T> extends StatelessWidget {
  final String label;
  final T value;
  final bool selected;

  const _RadioTile({
    required this.label,
    required this.value,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final brand = context.brand;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => RadioGroup.maybeOf<T>(context)?.onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            Radio<T>(value: value, activeColor: brand.accentGreen),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: cs.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

