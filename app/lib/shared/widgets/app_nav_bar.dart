import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../motion/entrance.dart';
import '../motion/motion.dart';
import 'app_icon.dart';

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
            icon: const AppIcon(AppIcons.home, color: AppColors.inkSecondary),
            selectedIcon: const _Popped(
              AppIcon(AppIcons.home, color: AppColors.primaryDark),
            ),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const _Resting(AppIcons.sellSmart),
            selectedIcon: const _Popped(AppIcon(AppIcons.sellSmart)),
            label: l10n.navSell,
          ),
          NavigationDestination(
            icon: const _Resting(AppIcons.villagePool),
            selectedIcon: const _Popped(AppIcon(AppIcons.villagePool)),
            label: l10n.navVillage,
          ),
          NavigationDestination(
            icon: const _Resting(AppIcons.cropDoctor),
            selectedIcon: const _Popped(AppIcon(AppIcons.cropDoctor)),
            label: l10n.navDoctor,
          ),
        ],
      ),
    );
  }
}

/// A multi-colour tab icon that is not the current tab: the same drawing,
/// faded, so the selected tab stands out without a second set of icons.
class _Resting extends StatelessWidget {
  const _Resting(this.icon);

  final AppIcons icon;

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: 0.6, child: AppIcon(icon));
}

/// The current tab's icon, which jumps up when its screen opens.
class _Popped extends StatelessWidget {
  const _Popped(this.icon);

  final Widget icon;

  @override
  Widget build(BuildContext context) => Entrance(
    offset: const Offset(0, 14),
    scaleFrom: 0.5,
    curve: Motion.overshoot,
    child: icon,
  );
}
