import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';

/// The four tabs of the bottom navigation, in order.
enum AppTab {
  home(AppRoutes.home),
  sell(AppRoutes.sellSmart),
  village(AppRoutes.villagePool),
  doctor(AppRoutes.cropDoctor);

  const AppTab(this.route);
  final String route;
}

/// Bottom navigation on the four tab screens. Choosing a tab replaces the
/// stack with that screen; the current tab does nothing.
///
/// Labels scale to at most 1.3x text so four tabs always fit on a small
/// phone; every other text on the screen scales to 2x.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.current});

  final AppTab current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: NavigationBar(
        selectedIndex: current.index,
        onDestinationSelected: (i) {
          final tab = AppTab.values[i];
          if (tab != current) context.go(tab.route);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.sell_outlined),
            selectedIcon: const Icon(Icons.sell),
            label: l10n.navSell,
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups),
            label: l10n.navVillage,
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco),
            label: l10n.navDoctor,
          ),
        ],
      ),
    );
  }
}
