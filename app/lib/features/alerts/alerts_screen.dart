import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/title_band.dart';

/// What an alert is about. It sets the icon and the filter it falls under.
enum AlertKind { weather, price }

/// One alert in the list. The demo alerts are scripted, so their words come
/// from the app's translations rather than from a server.
class FarmAlert {
  const FarmAlert({
    required this.kind,
    required this.title,
    required this.body,
    required this.hoursAgo,
  }) : assert(hoursAgo >= 0);

  final AlertKind kind;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) body;

  /// How long ago it came. Under a day shows in hours, then in days.
  final int hoursAgo;
}

/// The demo alerts, newest first.
final List<FarmAlert> demoAlerts = [
  FarmAlert(
    kind: AlertKind.weather,
    title: (l10n) => l10n.alertRainTitle,
    body: (l10n) => l10n.alertRainBody,
    hoursAgo: 2,
  ),
  FarmAlert(
    kind: AlertKind.price,
    title: (l10n) => l10n.alertPaddyTitle,
    body: (l10n) => l10n.alertPaddyBody,
    hoursAgo: 5,
  ),
  FarmAlert(
    kind: AlertKind.weather,
    title: (l10n) => l10n.alertHeatTitle,
    body: (l10n) => l10n.alertHeatBody,
    hoursAgo: 26,
  ),
  FarmAlert(
    kind: AlertKind.price,
    title: (l10n) => l10n.alertWheatTitle,
    body: (l10n) => l10n.alertWheatBody,
    hoursAgo: 50,
  ),
];

/// Weather and price alerts, with a filter for each kind. A price alert
/// leads to Sell Smart.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, this.alerts});

  /// The alerts to show; the demo alerts when null.
  final List<FarmAlert>? alerts;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  /// The kind shown, or null for all.
  AlertKind? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alerts = [
      for (final alert in widget.alerts ?? demoAlerts)
        if (_filter == null || alert.kind == _filter) alert,
    ];

    return Scaffold(
      appBar: const BrandAppBar(showBell: false),
      body: BandedList(
        band: TitleBand(
          title: l10n.alertsTitle,
          subtitle: l10n.alertsSubtitle,
          art: BandArt.none,
        ),
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (kind, label) in [
                (null, l10n.alertsFilterAll),
                (AlertKind.weather, l10n.alertsFilterWeather),
                (AlertKind.price, l10n.alertsFilterPrice),
              ])
                ChoicePill(
                  label: label,
                  selected: kind == _filter,
                  onTap: () => setState(() => _filter = kind),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final alert in alerts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _AlertCard(alert: alert),
            ),
        ],
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, AlertKind kind) => switch (kind) {
  AlertKind.weather => l10n.alertsFilterWeather,
  AlertKind.price => l10n.alertsFilterPrice,
};

String _when(AppLocalizations l10n, int hoursAgo) => hoursAgo < 24
    ? l10n.alertsHoursAgo(hoursAgo < 1 ? 1 : hoursAgo)
    : l10n.alertsDaysAgo(hoursAgo ~/ 24);

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final FarmAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final kind = _kindLabel(l10n, alert.kind);
    final when = _when(l10n, alert.hoursAgo);
    final title = alert.title(l10n);
    final body = alert.body(l10n);
    final isPrice = alert.kind == AlertKind.price;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              label: l10n.alertSemantics(kind, when, title, body),
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.sage,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(
                      isPrice ? AppIcons.mandiPrices : AppIcons.weather,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$kind · $when',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(title, style: text.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(body, style: text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isPrice) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AppSizes.tapTarget,
                      AppSizes.primaryControl,
                    ),
                  ),
                  onPressed: () => context.push(AppRoutes.sellSmart),
                  icon: const AppIcon(AppIcons.forward),
                  label: Text(l10n.alertsOpenSellSmart),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
