import 'package:flutter/material.dart';

import '../core/localization/app_localizations.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/prayer/presentation/prayer_screen.dart';
import '../features/qibla/presentation/qibla_screen.dart';
import '../features/quran/presentation/quran_screen.dart';
import '../features/tasbih/presentation/tasbih_screen.dart';
import 'app_shell_scope.dart';
import 'app_tabs.dart';

/// The application shell.
///
/// Five primary areas live behind a Material 3 [NavigationBar]. Tabs are kept
/// alive with an [IndexedStack] so scroll position and future feature state are
/// preserved when switching between areas.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _currentTab = AppTab.home;

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    QuranScreen(),
    PrayerScreen(),
    QiblaScreen(),
    TasbihScreen(),
  ];

  void _selectTab(AppTab tab) {
    if (tab == _currentTab) {
      return;
    }
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AppShellScope(
      selectTab: _selectTab,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _currentTab.index, children: _screens),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentTab.index,
          onDestinationSelected: (int index) =>
              _selectTab(AppTab.fromIndex(index)),
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book),
              label: l10n.navQuran,
            ),
            NavigationDestination(
              icon: const Icon(Icons.access_time),
              label: l10n.navPrayer,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore),
              label: l10n.navQibla,
            ),
            NavigationDestination(
              icon: const Icon(Icons.toll),
              label: l10n.navTasbih,
            ),
          ],
        ),
      ),
    );
  }
}
