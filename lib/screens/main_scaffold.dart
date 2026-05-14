import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../l10n/app_strings.dart';
import '../theme/app_brand_colors.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'weekly_screen.dart';

/// Descrizione di una destinazione di navigazione: tiene insieme schermata,
/// icona normale/attiva e funzione di label localizzata.
@immutable
class _NavDestination {
  final WidgetBuilder builder;
  final IconData icon;
  final IconData activeIcon;
  final String Function(AppStrings) label;

  const _NavDestination({
    required this.builder,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  static final List<_NavDestination> _destinations = [
    _NavDestination(
      builder: (_) => const HomeScreen(),
      icon: MdiIcons.homeOutline,
      activeIcon: MdiIcons.home,
      label: (s) => s.navHome,
    ),
    _NavDestination(
      builder: (_) => const WeeklyScreen(),
      icon: MdiIcons.calendarWeekOutline,
      activeIcon: MdiIcons.calendarWeek,
      label: (s) => s.navWeekly,
    ),
    _NavDestination(
      builder: (_) => const SettingsScreen(),
      icon: MdiIcons.cogOutline,
      activeIcon: MdiIcons.cog,
      label: (s) => s.navSettings,
    ),
  ];

  // IndexedStack mantiene lo stato delle schermate non visibili.
  late final List<Widget> _screens =
      _destinations.map((d) => Builder(builder: d.builder)).toList();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: _NavBar(
          destinations: _destinations,
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final List<_NavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NavBar({
    required this.destinations,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final brand = context.brand;
    final strings = AppStrings.of(context);
    return Container(
      decoration: BoxDecoration(
        color: brand.navBarBackground,
        border: const Border(
          top: BorderSide(color: Colors.white12, width: 0.5),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            _NavItem(
              destination: destinations[i],
              label: destinations[i].label(strings),
              selected: i == currentIndex,
              onTap: () => onTap(i),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavDestination destination;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final activeColor = brand.accentGreen;
    final inactiveColor = brand.navBarUnselected;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: selected
                      ? activeColor.withAlpha(30)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  selected ? destination.activeIcon : destination.icon,
                  color: selected ? activeColor : inactiveColor,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? activeColor : inactiveColor,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
