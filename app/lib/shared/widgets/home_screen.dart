import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/api/weather_now.dart';
import '../../core/app_language.dart';
import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../features/calendar/calendar_controller.dart';
import '../../features/chat/chat_controller.dart';
import '../../features/chat/chat_screen.dart' show SuggestionChip;
import '../../features/sell_smart/mandi_repository.dart';
import '../../l10n/app_localizations.dart';
import '../motion/count_up.dart';
import '../motion/entrance.dart';
import '../motion/looping.dart';
import '../motion/motion.dart';
import 'app_icon.dart';
import 'app_nav_bar.dart';
import 'brand_app_bar.dart';
import 'feature_tile.dart';
import 'offline_notice.dart';
import 'price_card.dart';
import 'sky.dart';
import 'title_band.dart';
import 'today_card.dart';
import 'verdict_card.dart';

/// Keys for Home's controls, so tests reach them in any language.
abstract final class HomeKeys {
  static const mic = Key('home-mic');
  static const price = Key('home-price');
  static const sellSmart = Key('tile-sell-smart');
  static const villagePool = Key('tile-village-pool');
  static const cropDoctor = Key('tile-crop-doctor');
  static const soilAdvisor = Key('tile-soil-advisor');
  static const schemes = Key('tile-schemes');
  static const alerts = Key('tile-alerts');
}

/// Above this text scale the tile grid drops from three columns to two.
const double _twoColumnScale = 1.3;

/// App home, top to bottom: greeting and weather, today's price (shown with
/// no tap, design decision 1A), the voice card with the mic and three example
/// questions, the Today card (the newest alert and one scheme), then the six
/// service tiles.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(farmerProfileProvider)?.name;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    return Scaffold(
      appBar: const BrandAppBar(showSettings: true),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          TitleBand(
            title: name == null || name.isEmpty
                ? l10n.homeGreeting
                : l10n.homeGreetingName(name),
            subtitle: ref.watch(apiClientProvider) == null
                ? l10n.homeWeather
                // The place stays tappable when its weather cannot be read.
                : ref
                          .watch(weatherNowProvider)
                          .valueOrNull
                          ?.words(l10n, language) ??
                      l10n.homeChangePlace,
            onSubtitleTap: ref.watch(apiClientProvider) == null
                ? null
                : () => context.push(AppRoutes.profile),
            subtitleTapHint: l10n.homeChangePlace,
            sky: SkyTime.of(DateTime.now()),
          ),
          const _HomeOfflineNotice(),
          const Entrance.onOpen(order: 1, child: _PriceBanner()),
          const Entrance.onOpen(order: 2, child: _VoiceCard()),
          // Below the mic: Home is voice first, so nothing pushes it down.
          const Entrance.onOpen(order: 3, child: TodayCard()),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l10n.homeServices,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const _ServiceGrid(),
        ],
      ),
      bottomNavigationBar: const AppNavBar(current: AppTab.home),
    );
  }
}

/// Says that Home shows saved prices because there is no connection. Not in
/// demo mode, where the price banner's own caption says it.
class _HomeOfflineNotice extends ConsumerWidget {
  const _HomeOfflineNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(apiClientProvider) == null) return const SizedBox.shrink();
    final savedAt = ref
        .watch(cropMarketProvider(Crop.paddy))
        .valueOrNull
        ?.cachedAt;
    if (savedAt == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: OfflineNotice(savedAt: savedAt),
    );
  }
}

/// The latest paddy price at the district mandi, with the verdict. A price
/// from an earlier day says which day instead of "today". Hidden while
/// loading (the data is local) and if it fails; Sell Smart shows the details.
class _PriceBanner extends ConsumerWidget {
  const _PriceBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final market = ref.watch(cropMarketProvider(Crop.paddy)).valueOrNull;
    if (market == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    if (market.history.isEmpty) {
      // No mandi has a recent price, but the government is buying.
      final support = market.procurement;
      if (support == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          0,
        ),
        child: PriceCard(
          key: HomeKeys.price,
          icon: const Icon(Icons.account_balance_outlined),
          title: l10n.homeGovernmentRate(market.crop.label(l10n)),
          amount: l10n.homePriceAmount(formatRupees(l10n, support.price)),
          amountBuilder: (style) => CountUp(
            value: support.price,
            format: (v) => l10n.homePriceAmount(formatRupees(l10n, v)),
            style: style,
          ),
          caption: market.cachedAt != null ? l10n.offlineSavedPrices : null,
          semanticsLabel:
              '${l10n.homeGovernmentRate(market.crop.label(l10n))}: '
              '${l10n.homePriceAmount(formatRupees(l10n, support.price))}',
          onTap: () => context.push(AppRoutes.sellSmartFor(market.crop)),
        ),
      );
    }
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final crop = market.crop.label(l10n);
    final price = market.history.last;
    final mandi = market.referenceMandi.name(language);
    final verdict = sellVerdict(market.history);
    final oldDay = market.olderThan(ref.watch(calendarTodayProvider));
    final day = oldDay == null ? null : formatPriceDay(l10n, oldDay);
    final word = verdict == null
        ? ''
        : verdict.action == VerdictAction.sellNow
        ? l10n.verdictSellNow
        : l10n.verdictHold;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: PriceCard(
        key: HomeKeys.price,
        icon: const Icon(Icons.trending_up_rounded),
        title: day == null
            ? l10n.homeBestPrice(crop)
            : l10n.homeLatestPrice(crop, day),
        amount: l10n.homePriceAmount(formatRupees(l10n, price)),
        amountBuilder: (style) => CountUp(
          value: price,
          format: (v) => l10n.homePriceAmount(formatRupees(l10n, v)),
          style: style,
        ),
        caption: market.cachedAt != null
            ? l10n.offlineSavedPrices
            : word.isEmpty
            ? null
            : l10n.homePriceCaption(mandi, word),
        semanticsLabel: [
          day == null
              ? l10n.homePriceSemantics(
                  crop,
                  formatRupees(l10n, price, symbol: false),
                  mandi,
                  word,
                )
              : l10n.homeLatestPriceSemantics(
                  crop,
                  day,
                  formatRupees(l10n, price, symbol: false),
                  mandi,
                  word,
                ),
          if (market.cachedAt != null) l10n.offlineSavedPrices,
        ].join('. '),
        onTap: () => context.push(AppRoutes.sellSmartFor(market.crop)),
      ),
    );
  }
}

class _VoiceCard extends ConsumerWidget {
  const _VoiceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final examples = ref
        .read(voiceAssistantProvider)
        .exampleQuestions(language)
        .take(3);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.sage],
        ),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.sage),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.homeAskTitle, style: text.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.homeAskSubtitle, style: text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Semantics(
                button: true,
                label: l10n.homeAskButton,
                excludeSemantics: true,
                child: _Halo(
                  child: SizedBox.square(
                    dimension: 72,
                    child: FilledButton(
                      key: HomeKeys.mic,
                      onPressed: () => context.push(AppRoutes.chat),
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size.square(72),
                        elevation: AppElevation.high,
                        shadowColor: AppColors.shadow,
                      ),
                      child: const AppIcon(AppIcons.voiceChat, size: 32),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final question in examples)
                SuggestionChip(
                  text: question,
                  onTap: () => context.push(AppRoutes.chatWith(question)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Two soft rings that spread from the mic, inviting a tap.
class _Halo extends StatelessWidget {
  const _Halo({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(milliseconds: 2800),
    child: child,
    builder: (context, t, child) => Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (Motion.loops(context))
          for (final phase in const [0.0, 0.5])
            _ring(Curves.easeOut.transform((t + phase) % 1)),
        child!,
      ],
    ),
  );

  Widget _ring(double p) => Positioned.fill(
    child: Transform.scale(
      scale: 1 + 0.55 * p,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withValues(alpha: 0.28 * (1 - p)),
        ),
      ),
    ),
  );
}

class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      FeatureTile(
        key: HomeKeys.sellSmart,
        icon: const AppIcon(AppIcons.sellSmart),
        label: l10n.tileSellSmart,
        tint: AppTileColors.sell,
        onTap: () => context.push(AppRoutes.sellSmart),
      ),
      FeatureTile(
        key: HomeKeys.villagePool,
        icon: const AppIcon(AppIcons.villagePool),
        label: l10n.tileVillagePool,
        tint: AppTileColors.pool,
        onTap: () => context.push(AppRoutes.villagePool),
      ),
      FeatureTile(
        key: HomeKeys.cropDoctor,
        icon: const AppIcon(AppIcons.cropDoctor),
        label: l10n.tileCropDoctor,
        tint: AppTileColors.doctor,
        onTap: () => context.push(AppRoutes.cropDoctor),
      ),
      FeatureTile(
        key: HomeKeys.soilAdvisor,
        icon: const AppIcon(AppIcons.soilAdvisor),
        label: l10n.tileSoilAdvisor,
        tint: AppTileColors.soil,
        onTap: () => context.push(AppRoutes.soilAdvisor),
      ),
      FeatureTile(
        key: HomeKeys.schemes,
        icon: const AppIcon(AppIcons.schemes),
        label: l10n.tileSchemes,
        tint: AppTileColors.schemes,
        onTap: () => context.push(AppRoutes.schemes),
      ),
      FeatureTile(
        key: HomeKeys.alerts,
        icon: const AppIcon(AppIcons.alerts),
        label: l10n.alertsTitle,
        tint: AppTileColors.alerts,
        onTap: () => context.push(AppRoutes.alerts),
      ),
    ];
    final columns = MediaQuery.textScalerOf(context).scale(1) > _twoColumnScale
        ? 2
        : 3;

    // Each row is as tall as its tallest tile, so a long label makes the row
    // taller instead of overflowing a fixed cell.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i += columns) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: i + c < tiles.length
                          ? Entrance.onOpen(
                              order: i + c + 3,
                              offset: const Offset(0, 36),
                              scaleFrom: 0.8,
                              curve: Motion.overshoot,
                              child: tiles[i + c],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
