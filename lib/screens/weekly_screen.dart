import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../l10n/app_strings.dart';
import '../models/appliance.dart';
import '../models/solar_estimator.dart';
import '../models/weather_day.dart';
import '../services/app_scope.dart';
import '../services/appliance_repository.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../theme/app_brand_colors.dart';

class WeeklyScreen extends StatefulWidget {
  const WeeklyScreen({super.key});

  @override
  State<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends State<WeeklyScreen>
    with WidgetsBindingObserver {
  List<WeatherDay> _days = [];
  int _selectedIndex = 0;
  bool _loading = true;
  String? _errorKey;
  LocationStatus _locationStatus = LocationStatus.fallback;

  ApplianceRepository? _repo;
  LocationService? _locationService;

  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_bootstrapped) {
      _bootstrapped = true;
      final scope = AppScope.of(context);
      _repo = scope.appliances;
      _locationService = scope.location;
      _load();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_loading) {
      _locationService?.invalidate();
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    try {
      final scope = AppScope.of(context);
      final loc = await scope.location.resolve();
      final days = await WeatherService.fetchWeek(lat: loc.lat, lon: loc.lon);
      if (!mounted) return;
      setState(() {
        _days = days;
        _locationStatus = loc.status;
        _selectedIndex = 0;
        _loading = false;
      });

      // Ricalcola le notifiche con il forecast appena scaricato.
      unawaited(
        scope.notificationScheduler.reschedule(
          enabled: scope.notificationsEnabled.enabled,
          forecast: days,
          ownedCategories: scope.appliances.ownedCategories,
          strings: AppStrings.of(context),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorKey = 'weekly_load';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _loading
          ? _LoadingView(brand: context.brand)
          : _errorKey != null
          ? _ErrorView(
              message: AppStrings.of(context).weeklyLoadError,
              buttonLabel: AppStrings.of(context).weeklyRetry,
              onRetry: _load,
            )
          : AnimatedBuilder(
              animation: _repo!,
              builder: (context, _) => _buildContent(_repo!.items),
            ),
    );
  }

  Widget _buildContent(List<Appliance> appliances) {
    final statusH = MediaQuery.of(context).padding.top;
    final brand = context.brand;
    final strings = AppStrings.of(context);

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [brand.heroTop, brand.heroBot],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, statusH + 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        strings.weeklyTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        MdiIcons.refresh,
                        color: Colors.white70,
                        size: 22,
                      ),
                      tooltip: strings.weeklyRefresh,
                      onPressed: _loading ? null : _load,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _LocationBanner(
                  status: _locationStatus,
                  onOpenSettings: Geolocator.openAppSettings,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.weeklySubtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SizedBox(
              height: 172,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _days.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _DayCard(
                    day: _days[i],
                    selected: i == _selectedIndex,
                    onTap: () => setState(() => _selectedIndex = i),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_days.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _ScheduleSection(
                  day: _days[_selectedIndex],
                  appliances: appliances,
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  final AppBrandColors brand;
  const _LoadingView({required this.brand});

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
      child: Center(child: CircularProgressIndicator(color: brand.accentGreen)),
    );
  }
}

// ─── Location banner ──────────────────────────────────────────────────────────
class _LocationBanner extends StatelessWidget {
  final LocationStatus status;
  final VoidCallback onOpenSettings;

  const _LocationBanner({required this.status, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    switch (status) {
      case LocationStatus.gps:
        return Row(
          children: [
            Icon(Icons.gps_fixed_rounded, size: 13, color: brand.accentGreen),
            const SizedBox(width: 4),
            Text(
              strings.locationCurrent,
              style: TextStyle(
                fontSize: 12,
                color: brand.accentGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      case LocationStatus.fallback:
        return Row(
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 13,
              color: Colors.white54,
            ),
            const SizedBox(width: 4),
            Text(
              strings.locationFallback,
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        );
      case LocationStatus.serviceDisabled:
        return Row(
          children: [
            const Icon(
              Icons.location_disabled_outlined,
              size: 13,
              color: Colors.orange,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                strings.locationServiceDisabled,
                style: const TextStyle(fontSize: 12, color: Colors.orange),
              ),
            ),
          ],
        );
      case LocationStatus.denied:
        return Row(
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 13,
              color: Colors.white54,
            ),
            const SizedBox(width: 4),
            Text(
              strings.locationDenied,
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        );
      case LocationStatus.deniedForever:
        return Row(
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 13,
              color: Colors.redAccent,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                strings.locationBlocked,
                style: const TextStyle(fontSize: 12, color: Colors.redAccent),
              ),
            ),
            GestureDetector(
              onTap: onOpenSettings,
              child: Text(
                strings.locationOpenSettings,
                style: TextStyle(
                  fontSize: 12,
                  color: brand.accentGreen,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: brand.accentGreen,
                ),
              ),
            ),
          ],
        );
    }
  }
}

// ─── Day card ─────────────────────────────────────────────────────────────────
class _DayCard extends StatelessWidget {
  final WeatherDay day;
  final bool selected;
  final VoidCallback onTap;

  const _DayCard({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  Color _iconColor(int code, AppBrandColors brand) {
    if (code == 0) return Colors.amber.shade600;
    if (code <= 2) return Colors.amber.shade400;
    if (code == 3) return Colors.grey.shade500;
    return brand.chartBarMedium;
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 88,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? brand.accentGreen.withAlpha(20) : cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? brand.accentGreen : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(selected ? 20 : 10),
              blurRadius: selected ? 10 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  strings.weekdayShort(day.date).toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: selected ? brand.accentGreen : cs.onSurfaceVariant,
                  ),
                ),
                if (day.isToday) ...[
                  const SizedBox(width: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: brand.accentGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
            Column(
              children: [
                Icon(
                  day.conditionDetailed.icon,
                  color: _iconColor(day.weatherCode, brand),
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  '${day.maxTemp.round()}°',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            _SolarBattery(solarPercent: day.solarPercent),
            Text(
              '${day.solarPercent.toInt()}%\nSolar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Solar battery widget ─────────────────────────────────────────────────────
class _SolarBattery extends StatelessWidget {
  final double solarPercent;

  const _SolarBattery({required this.solarPercent});

  Color _color(AppBrandColors brand) {
    if (solarPercent >= 70) return brand.accentGreen;
    if (solarPercent >= 40) return brand.warning;
    return brand.danger;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context.brand);
    return SizedBox(
      width: 50,
      height: 22,
      child: CustomPaint(
        painter: _BatteryPainter(
          fill: (solarPercent / 100).clamp(0.0, 1.0),
          color: color,
        ),
      ),
    );
  }
}

class _BatteryPainter extends CustomPainter {
  final double fill;
  final Color color;

  const _BatteryPainter({required this.fill, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const nubW = 4.0;
    const nubH = 9.0;
    final bodyW = size.width - nubW - 2;
    final bodyH = size.height;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, bodyW, bodyH),
      const Radius.circular(4),
    );
    final nubRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyW + 2, (bodyH - nubH) / 2, nubW, nubH),
      const Radius.circular(2),
    );

    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRRect(
      nubRect,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    if (fill > 0) {
      const pad = 3.0;
      final innerW = (bodyW - pad * 2) * fill;
      if (innerW > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(pad, pad, innerW, bodyH - pad * 2),
            const Radius.circular(2),
          ),
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BatteryPainter old) =>
      old.fill != fill || old.color != color;
}

// ─── Schedule section ─────────────────────────────────────────────────────────
class _ScheduleSection extends StatelessWidget {
  final WeatherDay day;
  final List<Appliance> appliances;

  const _ScheduleSection({required this.day, required this.appliances});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final seen = <ApplianceCategory>{};
    final sorted = [...appliances]
      ..sort(
        (a, b) => b.category.defaultWatts.compareTo(a.category.defaultWatts),
      );
    final deduped = sorted.where((a) => seen.add(a.category)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day.isToday
              ? strings.weeklyOptimalScheduleToday
              : strings.weeklyOptimalScheduleForDay(
                  strings.weekdayShort(day.date),
                ),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        _DeviceScheduleCard(day: day, appliances: deduped),
        const SizedBox(height: 12),
        _InsightCard(day: day),
      ],
    );
  }
}

// ─── Per-device schedule card ─────────────────────────────────────────────────
class _DeviceScheduleCard extends StatelessWidget {
  final WeatherDay day;
  final List<Appliance> appliances;

  const _DeviceScheduleCard({required this.day, required this.appliances});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final estimator = SolarEstimator(day);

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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.weeklyDeviceWindowsHeader,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: brand.accentGreen,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.weeklyDeviceWindowsHint,
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          if (appliances.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                strings.weeklyNoDevices,
                style: TextStyle(fontSize: 12),
              ),
            )
          else
            ...appliances.map((a) {
              final w = estimator.bestWindowFor(a.category);
              return _DeviceWindowRow(
                appliance: a,
                label: strings.applianceCategory(a.category),
                startHour: w.start,
                endHour: w.end,
              );
            }),
        ],
      ),
    );
  }
}

class _DeviceWindowRow extends StatelessWidget {
  final Appliance appliance;
  final String label;
  final int startHour;
  final int endHour;

  const _DeviceWindowRow({
    required this.appliance,
    required this.label,
    required this.startHour,
    required this.endHour,
  });

  static String _h(int h) => '${h.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(appliance.category.icon, size: 20, color: brand.accentGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: brand.accentGreen.withAlpha(22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_h(startHour)} – ${_h(endHour)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: brand.accentGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Daily insight card ───────────────────────────────────────────────────────
class _InsightCard extends StatelessWidget {
  final WeatherDay day;

  const _InsightCard({required this.day});

  String _text(AppStrings strings) {
    final s = day.solarPercent;
    if (s >= 80) return strings.weeklyInsightExcellent;
    if (s >= 60) return strings.weeklyInsightGood;
    if (s >= 40) return strings.weeklyInsightModerate;
    if (s >= 20) return strings.weeklyInsightPoor;
    return strings.weeklyInsightCritical;
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brand.heroTop, brand.heroBot],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                strings.weeklyAnalysisTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _text(strings),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            strings.weeklyEstimatedSolarLabel,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white54,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: day.solarPercent / 100,
              backgroundColor: Colors.white.withAlpha(50),
              valueColor: AlwaysStoppedAnimation<Color>(brand.accentGreen),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${day.solarPercent.toInt()}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error view ───────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final String buttonLabel;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.buttonLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brand.heroTop, brand.heroBot],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(20),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  MdiIcons.weatherCloudy,
                  size: 48,
                  color: brand.accentGreen,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brand.accentGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onRetry,
                icon: Icon(MdiIcons.refresh),
                label: Text(buttonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
