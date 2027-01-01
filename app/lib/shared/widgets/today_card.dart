import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../features/alerts/alerts_screen.dart';
import '../../features/calendar/calendar_controller.dart';
import '../../features/calendar/calendar_strings.dart';
import '../../features/schemes/scheme_strings.dart';
import '../../features/schemes/scheme_widgets.dart';
import '../../features/schemes/schemes_controller.dart';
import '../../l10n/app_localizations.dart';
import 'app_icon.dart';

/// Keys for the Today card's rows, so tests reach them in any language.
abstract final class TodayKeys {
  static const card = Key('home-today');
  static const alert = Key('home-today-alert');
  static const scheme = Key('home-today-scheme');
  static const calendar = Key('home-today-calendar');
}

/// Home's "Today for you" card: the newest alert and one scheme the farmer may
/// get. Each row opens its own screen. A row with nothing to show (no alert,
/// or no scheme that fits) is left out, and with both gone the card is too,
/// so a failed lookup never breaks Home. The alerts are the same ones the
/// Alerts screen shows: live with a backend, sample data in demo mode.
class TodayCard extends ConsumerWidget {
  const TodayCard({super.key, this.alerts});

  /// The alerts to pick from, newest first; [alertsProvider]'s when null.
  final List<FarmAlert>? alerts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list =
        alerts ?? ref.watch(alertsProvider).valueOrNull ?? const <FarmAlert>[];
    final alert = list.isEmpty ? null : list.first;
    final scheme = ref.watch(todaySchemeProvider);
    final due = ref.watch(calendarDueProvider);
    final job = due.isEmpty ? null : due.first;
    if (alert == null && scheme == null && job == null) {
      return const SizedBox.shrink();
    }

    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: SchemeSurface(
        key: TodayKeys.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.homeTodayTitle, style: text.titleLarge),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (alert != null)
              _TodayRow(
                key: TodayKeys.alert,
                icon: AppIcon(
                  alert.kind == AlertKind.weather
                      ? AppIcons.weather
                      : AppIcons.mandiPrices,
                ),
                title: l10n.homeTodayAlert(alert.title(l10n)),
                onTap: () => context.push(AppRoutes.alerts),
              ),
            if (job != null)
              _TodayRow(
                key: TodayKeys.calendar,
                icon: const AppIcon(AppIcons.calendar),
                title: l10n.homeTodayCalendar(
                  calendarTaskTitle(l10n, job.task, job.crop),
                ),
                detail:
                    '${calendarStatusLabel(l10n, job.status)} · ${calendarMonthsText(l10n, job.window)}',
                onTap: () => context.push(AppRoutes.calendar),
              ),
            if (scheme != null)
              _TodayRow(
                key: TodayKeys.scheme,
                icon: const AppIcon(AppIcons.schemes),
                title: l10n.homeTodayScheme(schemeName(l10n, scheme.id, scheme)),
                detail: schemeBenefit(l10n, scheme.id, scheme),
                onTap: () => context.push(AppRoutes.schemeDetail(scheme.id)),
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
  });

  final Widget icon;
  final String title;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: detail == null ? title : '$title. $detail',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.primaryControl),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                IconTheme(
                  data: IconThemeData(
                    color: AppColors.primary,
                    size: MediaQuery.textScalerOf(context).scale(24),
                  ),
                  child: icon,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.bodyLarge),
                      if (detail != null) Text(detail!, style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
