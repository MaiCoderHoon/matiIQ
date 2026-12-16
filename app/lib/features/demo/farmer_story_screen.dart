import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel, formatRupees;
import '../sell_smart/mandi_repository.dart';
import 'farmer_story.dart';

/// Keys for the story's buttons and recommendation, so tests find them.
const storyAskKey = Key('story-ask');
const storySellKey = Key('story-sell');
const storyPoolKey = Key('story-pool');
const storyFinalKey = Key('story-final');

/// One farmer, ten quintals of paddy: the question, where to sell, the price
/// outlook, the shared truck and the one thing to do. It reads the same data
/// as Sell Smart and Village Pool, so it works in demo mode and with a
/// backend, and can be shown from start to finish in under a minute.
class FarmerStoryScreen extends ConsumerWidget {
  const FarmerStoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final story = ref.watch(farmerStoryProvider);

    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(
          title: l10n.demoTitle,
          subtitle: l10n.demoSubtitle,
          art: BandArt.paddy,
        ),
        children: [
          _Step(
            title: l10n.demoStepAsk,
            children: [
              _Quote(l10n.demoQuestion),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: storyAskKey,
                onPressed: () =>
                    context.push(AppRoutes.chatWith(l10n.demoQuestion)),
                icon: const AppIcon(AppIcons.voiceChat),
                label: Text(l10n.demoAskButton),
              ),
            ],
          ),
          story.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) =>
                _Failed(onRetry: () => ref.invalidate(farmerStoryProvider)),
            data: (data) => data == null
                ? Text(
                    l10n.noPriceYet(storyCrop.label(l10n)),
                    style: Theme.of(context).textTheme.bodyLarge,
                  )
                : _Steps(story: data),
          ),
        ],
      ),
    );
  }
}

class _Steps extends ConsumerWidget {
  const _Steps({required this.story});

  final FarmerStory story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final place = _place(l10n, story.best, language);
    final forecast = story.forecast;
    final extra = story.extraOverMandiRupees;
    final pool = story.pool;
    final truck = story.truck;
    final waiting = story.action == StoryAction.waitThenSell;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Step(
          title: l10n.demoStepSell,
          children: [
            Text(
              l10n.demoSellLine(
                place,
                formatRupees(l10n, story.takeHomeRupees),
              ),
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (extra != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.demoSellExtra(formatRupees(l10n, extra)),
                style: text.bodyLarge,
              ),
            ],
            if (story.best.mandi.isProcurement) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.mspNote, style: text.bodySmall),
            ],
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              key: storySellKey,
              onPressed: () => context.push(AppRoutes.sellSmartFor(storyCrop)),
              child: Text(l10n.demoOpenSell),
            ),
          ],
        ),
        if (forecast != null)
          _Step(
            title: l10n.demoStepOutlook,
            children: [
              Text(
                l10n.forecastExpected(formatRupees(l10n, forecast.expected)),
                style: text.titleMedium,
              ),
              Text(
                l10n.forecastRange(
                  formatRupees(l10n, forecast.low),
                  formatRupees(l10n, forecast.high),
                ),
                style: text.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                story.best.mandi.isProcurement
                    ? l10n.demoOutlookFixed
                    : waiting
                    ? l10n.forecastWait
                    : l10n.forecastSellNow,
                style: text.bodyLarge,
              ),
            ],
          ),
        _Step(
          title: l10n.demoStepPool,
          children: [
            if (pool == null || truck == null)
              Text(l10n.demoPoolNone, style: text.bodyLarge)
            else ...[
              Text(
                l10n.demoPoolLine(
                  pool.villageName(language),
                  formatRupees(l10n, truck.sharedRupees),
                  formatRupees(l10n, truck.aloneRupees),
                  formatRupees(l10n, truck.savingRupees),
                ),
                style: text.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: storyPoolKey,
                onPressed: () => context.push(AppRoutes.poolDetail(pool.id)),
                icon: const AppIcon(AppIcons.villagePool),
                label: Text(l10n.demoOpenPool),
              ),
            ],
          ],
        ),
        _Step(
          key: storyFinalKey,
          title: l10n.demoStepFinal,
          highlight: true,
          children: [
            Text(
              waiting && forecast != null
                  ? l10n.demoFinalWait(
                      place,
                      formatRupees(l10n, forecast.expected),
                    )
                  : l10n.demoFinalNow(
                      place,
                      formatRupees(l10n, story.takeHomeRupees),
                    ),
              style: text.titleMedium,
            ),
            if (truck != null && truck.savingRupees > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.demoFinalPool(formatRupees(l10n, truck.savingRupees)),
                style: text.bodyLarge,
              ),
            ],
          ],
        ),
      ],
    );
  }

  static String _place(
    AppLocalizations l10n,
    MandiQuote quote,
    AppLanguage language,
  ) => quote.mandi.isProcurement
      ? l10n.demoPlaceMsp(quote.mandi.distanceKm)
      : l10n.demoPlaceMandi(quote.mandi.name(language), quote.mandi.distanceKm);
}

/// One numbered step: a heading and what it found, in a bordered card. The
/// last step is on sage so the answer stands out.
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.title,
    required this.children,
    this.highlight = false,
  });

  final String title;
  final List<Widget> children;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: highlight ? AppColors.sageSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.hero),
            border: Border.all(
              color: highlight ? AppColors.primary : AppColors.sage,
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleLarge),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The farmer's words, set apart like a spoken line.
class _Quote extends StatelessWidget {
  const _Quote(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.sage,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(words, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.demoRetry, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
