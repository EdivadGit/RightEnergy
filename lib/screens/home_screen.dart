import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../l10n/app_strings.dart';
import '../models/appliance.dart';
import '../models/solar_estimator.dart';
import '../models/watttime_signal.dart';
import '../models/weather_day.dart';
import '../services/app_scope.dart';
import '../services/watttime_service.dart';
import '../services/weather_service.dart';
import '../theme/app_brand_colors.dart';
import '../widgets/app_card.dart';

/// Schermata principale: casa + grafici sintetici + consiglio "quando avviare".
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  WeatherDay? _today;
  WattTimeSignal? _co2;
  bool _loading = true;
  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // didChangeDependencies è il primo posto in cui è lecito chiamare
    // dependOnInheritedWidgetOfExactType (e quindi AppScope.of).
    if (!_bootstrapped) {
      _bootstrapped = true;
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
      AppScope.of(context).location.invalidate();
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);

    final scope = AppScope.of(context);

    // Posizione: non solleva mai (ha sempre un fallback).
    final loc = await scope.location.resolve();

    // Carico ogni sorgente indipendentemente: se il meteo fallisce,
    // l'errore del CO₂ non doveva mai bloccarlo (e viceversa).
    // Gli errori finiscono nei log invece di essere nascosti.
    final results = await Future.wait([
      _safeFetchWeek(loc.lat, loc.lon),
      _safeFetchCo2(),
    ]);

    if (!mounted) return;
    final days = results[0] as List<WeatherDay>?;
    final co2 = results[1] as WattTimeSignal?;

    setState(() {
      _today = (days != null && days.isNotEmpty) ? days.first : null;
      _co2 = co2;
      _loading = false;
    });

    // Ricalcola le notifiche con il forecast appena scaricato (se attive).
    if (days != null && days.isNotEmpty) {
      unawaited(
        scope.notificationScheduler.reschedule(
          enabled: scope.notificationsEnabled.enabled,
          forecast: days,
          ownedCategories: scope.appliances.ownedCategories,
          strings: AppStrings.of(context),
        ),
      );
    }
  }

  Future<List<WeatherDay>?> _safeFetchWeek(double lat, double lon) async {
    try {
      return await WeatherService.fetchWeek(lat: lat, lon: lon);
    } catch (e, st) {
      debugPrint('[HomeScreen] WeatherService.fetchWeek error: $e\n$st');
      return null;
    }
  }

  Future<WattTimeSignal?> _safeFetchCo2() async {
    try {
      return await WattTimeService.fetchCo2Moer();
    } catch (e) {
      debugPrint('[HomeScreen] WattTimeService.fetchCo2Moer error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final screenH = MediaQuery.of(context).size.height;
    final repo = AppScope.of(context).appliances;

    return Scaffold(
      backgroundColor: brand.heroTop,
      body: _loading
          ? _LoadingView(brand: brand)
          : AnimatedBuilder(
              animation: repo,
              builder: (context, _) => SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: screenH * 0.46,
                      child: _HeroSection(
                        today: _today,
                        ownedCategories: repo.ownedCategories,
                      ),
                    ),
                    _BottomSection(today: _today, co2: _co2),
                  ],
                ),
              ),
            ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final AppBrandColors brand;
  const _LoadingView({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(child: CircularProgressIndicator(color: brand.cable)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero section
// ─────────────────────────────────────────────────────────────────────────────

// Posizioni in frazioni della dimensione naturale dell'SVG (612×399).
// Uno slot fisso per categoria — mostrato solo se posseduta.
const Map<ApplianceCategory, Offset> _kApplianceSlots = {
  ApplianceCategory.lavastoviglie: Offset(0.20, 0.78),
  ApplianceCategory.lavatrice: Offset(0.19, 0.45),
  ApplianceCategory.forno: Offset(0.35, 0.78),
  ApplianceCategory.condizionatore: Offset(0.75, 0.48),
  ApplianceCategory.automobile: Offset(0.8, 0.85),
};

class _HeroSection extends StatelessWidget {
  final WeatherDay? today;
  final List<ApplianceCategory> ownedCategories;

  const _HeroSection({required this.today, required this.ownedCategories});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final statusH = MediaQuery.of(context).padding.top;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brand.heroTop, brand.heroBot],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // House SVG + appliance overlays
              Positioned(
                right: 0,
                bottom: 10,
                child: Transform.scale(
                  scale: 1,
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: box.maxWidth,
                    height: box.maxWidth * 399 / 612,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SvgPicture.asset(
                          'assets/images/Casa.svg',
                          width: box.maxWidth,
                          fit: BoxFit.fitWidth,
                        ),
                        for (final entry in _kApplianceSlots.entries)
                          if (ownedCategories.contains(entry.key) &&
                              entry.key.svgName != null)
                            _ApplianceOverlay(
                              category: entry.key,
                              slot: entry.value,
                              svgWidth: box.maxWidth,
                            ),
                      ],
                    ),
                  ),
                ),
              ),

              // Green energy cables overlay
              Positioned.fill(
                child: CustomPaint(
                  painter: _CablesPainter(
                    w: box.maxWidth,
                    h: box.maxHeight,
                    cable: brand.cable,
                    glow: brand.cableGlow,
                  ),
                ),
              ),

              // Junction badge
              Positioned(
                left: box.maxWidth * 0.50 - 14,
                top: box.maxHeight * 0.68 - 14,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: brand.accentGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: brand.accentGreen.withAlpha(130),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),

              // UI content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: statusH),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.homeHeroTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 20, 0),
                    child: Row(
                      children: [
                        Icon(
                          today?.condition.icon ?? MdiIcons.weatherCloudy,
                          color: Colors.white38,
                          size: 14,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          today != null
                              ? '${today!.condition.describe(strings)}'
                                    '  ${today!.maxTemp.toInt()}°/${today!.minTemp.toInt()}°'
                              : strings.weatherUnavailable,
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cables CustomPainter (energy flow)
// ─────────────────────────────────────────────────────────────────────────────

class _CablesPainter extends CustomPainter {
  final double w;
  final double h;
  final Color cable;
  final Color glow;

  const _CablesPainter({
    required this.w,
    required this.h,
    required this.cable,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = cable
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final glowPaint = Paint()
      ..color = glow
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final solar = Offset(0, size.height * 0.97);
    final inverter = Offset(size.width * 0.5, size.height * 0.97);
    final junction = Offset(size.width * 0.50, size.height * 0.68);
    final rete = Offset(size.width * 0.50, size.height * 0.88);

    final main = Path()
      ..moveTo(solar.dx, solar.dy)
      ..lineTo(inverter.dx, inverter.dy)
      ..lineTo(junction.dx, junction.dy)
      ..lineTo(rete.dx, rete.dy);

    final branch = Path()..moveTo(junction.dx, junction.dy);

    canvas.drawPath(main, glowPaint);
    canvas.drawPath(branch, glowPaint);
    canvas.drawPath(main, stroke);

    canvas.drawCircle(inverter, 3, Paint()..color = cable);
  }

  @override
  bool shouldRepaint(_CablesPainter old) =>
      old.w != w || old.h != h || old.cable != cable;
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom section: due card affiancate + smart advice
// ─────────────────────────────────────────────────────────────────────────────

class _BottomSection extends StatelessWidget {
  final WeatherDay? today;
  final WattTimeSignal? co2;

  const _BottomSection({required this.today, required this.co2});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ResaCard(
                    solarPercent: today?.solarPercent ?? 0,
                    hourlyRadiation: today?.hourlyRadiation ?? const [],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: _Co2Card(co2: co2)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SmartAdviceCard(today: today, co2: co2),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Solar yield card
// ─────────────────────────────────────────────────────────────────────────────

class _ResaCard extends StatelessWidget {
  final double solarPercent;
  final List<double> hourlyRadiation;

  const _ResaCard({required this.solarPercent, required this.hourlyRadiation});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final valueColor = solarPercent >= 70
        ? brand.accentGreen
        : solarPercent >= 40
        ? brand.warning
        : cs.onSurfaceVariant;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(MdiIcons.weatherSunny, size: 16, color: valueColor),
              const SizedBox(width: 6),
              Text(
                strings.homeSolarExposure,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${solarPercent.toInt()}',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                    letterSpacing: -0.5,
                  ),
                ),
                TextSpan(
                  text: ' %',
                  style: TextStyle(
                    fontSize: 12,
                    color: valueColor.withAlpha(180),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 58,
            child: CustomPaint(
              size: const Size(double.infinity, 58),
              painter: _SolarCurvePainter(
                values: hourlyRadiation,
                lineColor: brand.cable,
                emptyColor: cs.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '00:00',
                style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
              ),
              Text(
                '24:00',
                style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Solar area chart painter
// ─────────────────────────────────────────────────────────────────────────────

class _SolarCurvePainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color emptyColor;

  const _SolarCurvePainter({
    required this.values,
    required this.lineColor,
    required this.emptyColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxVal = values.reduce(math.max);
    if (maxVal <= 0) {
      canvas.drawLine(
        Offset(0, size.height),
        Offset(size.width, size.height),
        Paint()
          ..color = emptyColor
          ..strokeWidth = 1.5,
      );
      return;
    }

    final norm = values.map((v) => v / maxVal).toList();
    final n = norm.length;
    final stepX = size.width / (n - 1);

    final pts = List.generate(
      n,
      (i) => Offset(i * stepX, size.height * (1 - norm[i])),
    );

    final curvePath = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 0; i < n - 1; i++) {
      final midX = (pts[i].dx + pts[i + 1].dx) / 2;
      curvePath.cubicTo(
        midX,
        pts[i].dy,
        midX,
        pts[i + 1].dy,
        pts[i + 1].dx,
        pts[i + 1].dy,
      );
    }

    final fillPath = Path.from(curvePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [lineColor.withAlpha(100), lineColor.withAlpha(0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      curvePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final h = math.min(DateTime.now().hour, n - 1);
    final dot = pts[h];
    canvas.drawCircle(dot, 4.5, Paint()..color = lineColor);
    canvas.drawCircle(
      dot,
      4.5,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_SolarCurvePainter old) =>
      old.values != values || old.lineColor != lineColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// CO₂ donut card
// ─────────────────────────────────────────────────────────────────────────────

class _Co2Card extends StatelessWidget {
  final WattTimeSignal? co2;

  const _Co2Card({required this.co2});

  double get _cleanPercent =>
      co2 != null ? (100 - co2!.value).clamp(0.0, 100.0) : 0;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final color = brand.accentGreen;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(MdiIcons.leaf, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                strings.homeGreenEnergy,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            strings.homeGreenEnergySubtitle,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              width: 110,
              height: 110,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.infinite,
                    painter: _DonutPainter(
                      cleanFraction: _cleanPercent / 100,
                      color: color,
                      backgroundColor: cs.outlineVariant.withAlpha(102),
                    ),
                  ),
                  Text(
                    co2 != null ? '${_cleanPercent.toInt()}%' : '--',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              strings.homeGreenEnergyFooter,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: color.withAlpha(200),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double cleanFraction;
  final Color color;
  final Color backgroundColor;

  const _DonutPainter({
    required this.cleanFraction,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    const strokeW = 14.0;
    const startAngle = -math.pi / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = backgroundColor
        ..strokeWidth = strokeW
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    if (cleanFraction <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      math.pi * 2 * cleanFraction,
      false,
      Paint()
        ..color = color
        ..strokeWidth = strokeW
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.cleanFraction != cleanFraction || old.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
// Appliance overlay icon
// ─────────────────────────────────────────────────────────────────────────────

class _ApplianceOverlay extends StatelessWidget {
  final ApplianceCategory category;
  final Offset slot;
  final double svgWidth;

  static const double _size = 40.0;

  const _ApplianceOverlay({
    required this.category,
    required this.slot,
    required this.svgWidth,
  });

  @override
  Widget build(BuildContext context) {
    final svgHeight = svgWidth * 399 / 612;
    return Positioned(
      left: slot.dx * svgWidth - _size / 2,
      top: slot.dy * svgHeight - _size / 2,
      child: SvgPicture.asset(
        'assets/images/elettrodomestici/${category.svgName!}_off.svg',
        width: _size * 1.3,
        height: _size * 1.3,
        fit: BoxFit.contain,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Smart advice card — countdown alla prossima finestra solare
// ─────────────────────────────────────────────────────────────────────────────

class _SmartAdviceCard extends StatefulWidget {
  final WeatherDay? today;
  final WattTimeSignal? co2;

  const _SmartAdviceCard({required this.today, required this.co2});

  @override
  State<_SmartAdviceCard> createState() => _SmartAdviceCardState();
}

class _SmartAdviceCardState extends State<_SmartAdviceCard> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _pad(int v) => v.toString().padLeft(2, '0');

  String _formatCountdown(Duration d, String nowLabel) {
    if (d == Duration.zero) return nowLabel;
    final h = d.inHours;
    final m = _pad(d.inMinutes.remainder(60));
    final s = _pad(d.inSeconds.remainder(60));
    return h > 0 ? '${h}h $m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today;
    if (today == null) return const SizedBox.shrink();

    final brand = context.brand;
    final strings = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    final estimator = SolarEstimator(today, now: _now);
    final noWindow = estimator.hasNoGoodWindowToday;
    final isNow = estimator.isInGoodWindowNow;
    final remaining = estimator.timeToNextGoodWindow;
    final progress = estimator.progressOfDailyPeak;
    final peakPct = (estimator.peakRadiation / 10).toInt();
    final windowStart = estimator.nextGoodWindowStart();
    final countdown = _formatCountdown(remaining, strings.homeNow);

    final solarPct = today.solarPercent;
    final greenPct = widget.co2 != null
        ? (100 - widget.co2!.value).clamp(0.0, 100.0)
        : 0.0;

    final Color mainColor;
    final Color bgColor;
    if (noWindow) {
      mainColor = cs.onSurfaceVariant;
      bgColor = cs.surfaceContainerHighest;
    } else if (isNow) {
      mainColor = brand.accentGreen;
      bgColor = brand.accentGreenSoft;
    } else {
      mainColor = brand.warning;
      bgColor = brand.warningSoft;
    }

    final String message;
    if (noWindow) {
      message = strings.homeNoSolarToday;
    } else if (isNow) {
      message = strings.homeWindowActive;
    } else {
      final tpl = strings.homePeakHourBadge(peakPct);
      message = tpl.replaceAll('%hour%', '${_pad(windowStart!)}:00');
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                strings.homeWhenToTurnOn,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              _InfoChip('☀ ${solarPct.toInt()}%', brand.warning),
              const SizedBox(width: 6),
              _InfoChip('🌿 ${greenPct.toInt()}%', brand.accentGreen),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 90,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      noWindow
                          ? MdiIcons.weatherCloudy
                          : isNow
                          ? MdiIcons.checkCircle
                          : MdiIcons.clockOutline,
                      color: mainColor,
                      size: 20,
                    ),
                    const SizedBox(height: 6),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.25),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Text(
                        noWindow ? '—' : countdown,
                        key: ValueKey(noWindow ? 'none' : countdown),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: (isNow && !noWindow) ? 18 : 15,
                          fontWeight: FontWeight.w900,
                          color: mainColor,
                          height: 1.1,
                        ),
                      ),
                    ),
                    if (!isNow && !noWindow && windowStart != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${strings.homeWindowLabel}\n${_pad(windowStart)}:00',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          color: mainColor.withAlpha(191),
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (_, box) => Stack(
                        children: [
                          Container(
                            height: 7,
                            decoration: BoxDecoration(
                              color: cs.outlineVariant.withAlpha(102),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeInOut,
                            height: 7,
                            width: box.maxWidth * progress,
                            decoration: BoxDecoration(
                              color: mainColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(progress * 100).toInt()}% ${strings.homePeakOfDay}',
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
