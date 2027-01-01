import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/places.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../profile/place_picker.dart';
import 'crop_requirements.dart';
import 'soil_advisor_controller.dart';
import 'soil_crop_name.dart';
import 'soil_repository.dart';
import 'suitability.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/title_band.dart';

/// Keys for the soil advisor, so tests reach them in any language.
abstract final class SoilKeys {
  static const district = Key('soil-district');
}

/// Soil and Crop Advisor: pick a district and a season and see which crops
/// suit the soil there, best first, with a reason each. With a backend the
/// district is any in India; the demo has three with sample soil. The crops'
/// needs are sample values.
class SoilAdvisorScreen extends ConsumerWidget {
  const SoilAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final district = ref.watch(selectedDistrictProvider);
    final season = ref.watch(selectedSeasonProvider);
    final advice = ref.watch(adviceProvider);
    final live = ref.watch(apiClientProvider) != null;

    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(
          title: l10n.soilAdvisorTitle,
          subtitle: l10n.soilAdvisorSubtitle,
        ),
        // The list sets its own padding, so it adds the navigation bar's height
        // itself, or the last button ends up under the bar.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.soilAdvisorDistrictLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (live)
            OutlinedButton.icon(
              key: SoilKeys.district,
              onPressed: () => _pickPlace(context, ref),
              icon: const Icon(Icons.place_outlined),
              label: Text(_placeName(context, ref, district)),
            )
          else
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final value in District.values)
                  ChoicePill(
                    label: _districtName(l10n, value),
                    selected: value == district,
                    onTap: () =>
                        ref.read(selectedDistrictProvider.notifier).state =
                            value,
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.soilAdvisorSeasonLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in Season.values)
                ChoicePill(
                  label: _seasonName(l10n, value),
                  selected: value == season,
                  onTap: () =>
                      ref.read(selectedSeasonProvider.notifier).state = value,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            live ? l10n.soilAdvisorMapNote : l10n.soilAdvisorDemoNote,
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          advice.when(
            loading: () => const _Loading(),
            error: (_, _) => _ErrorView(
              onRetry: () => ref.invalidate(soilProfileProvider(district)),
            ),
            data: (data) => _Result(advice: data),
          ),
        ],
      ),
    );
  }
}

/// The three demo districts in the app's language, any other as it is listed.
String _districtName(AppLocalizations l10n, District district) =>
    switch (district.name.toLowerCase()) {
      'bargarh' => l10n.districtBargarh,
      'sambalpur' => l10n.districtSambalpur,
      'koraput' => l10n.districtKoraput,
      _ => district.name,
    };

/// "Pune, Maharashtra", with the state in the app's language.
String _placeName(BuildContext context, WidgetRef ref, District district) {
  final name = _districtName(AppLocalizations.of(context), district);
  if (district.state.isEmpty) return name;
  final language =
      ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
  return '$name, ${stateNameIn(district.state, language)}';
}

/// Asks for a state, then one of its districts.
Future<void> _pickPlace(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final language =
      ref.read(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
  final places = await ref.read(indiaPlacesProvider.future);
  if (!context.mounted) return;
  final state = await pickPlace(
    context,
    title: l10n.profileState,
    names: places.states,
    labelOf: (name) => stateNameIn(name, language),
  );
  if (state == null || !context.mounted) return;
  final district = await pickPlace(
    context,
    title: l10n.profileDistrict,
    names: places.districtsOf(state),
  );
  if (district == null || !context.mounted) return;
  ref.read(selectedDistrictProvider.notifier).state = District(district, state);
}

String _seasonName(AppLocalizations l10n, Season season) => switch (season) {
  Season.kharif => l10n.seasonKharif,
  Season.rabi => l10n.seasonRabi,
  Season.zaid => l10n.seasonZaid,
};

/// The name of a soil value in a "low" or "high" reason. Texture is never low
/// or high, so it has no name here: [_reasonText] words it on its own.
String _factorName(AppLocalizations l10n, SoilFactor factor) =>
    switch (factor) {
      SoilFactor.ph => l10n.soilFactorPh,
      SoilFactor.organicCarbon => l10n.soilFactorOrganicCarbon,
      SoilFactor.nitrogen => l10n.soilFactorNitrogen,
      SoilFactor.phosphorus => l10n.soilFactorPhosphorus,
      SoilFactor.potassium => l10n.soilFactorPotassium,
      SoilFactor.texture => '',
    };

/// The one line under a crop that says why it ranks where it does.
String _reasonText(AppLocalizations l10n, SuitabilityReason reason) {
  final factor = reason.factor;
  final miss = reason.miss;
  if (factor == null || miss == null) return l10n.soilReasonFitsWell;
  if (factor == SoilFactor.texture) return l10n.soilReasonTexture;
  return switch (miss) {
    FactorMiss.low => l10n.soilReasonLow(_factorName(l10n, factor)),
    FactorMiss.high => l10n.soilReasonHigh(_factorName(l10n, factor)),
    FactorMiss.notSuited => l10n.soilReasonTexture,
  };
}

/// The ranked crops, or the reason there are none.
class _Result extends StatelessWidget {
  const _Result({required this.advice});

  final Advice advice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    switch (advice.status) {
      case AdviceStatus.noCropsForSeason:
        return _Message(l10n.soilAdvisorNoSeason);
      case AdviceStatus.noMatch:
        return _Message(l10n.soilAdvisorNoMatch);
      case AdviceStatus.ranked:
        break;
    }

    final matches = advice.matches;
    final top = matches.first.crop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.soilAdvisorBestCrops, style: text.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < matches.length; i++) ...[
          _CropCard(rank: i + 1, match: matches[i]),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => context.push(
            AppRoutes.chatWith(
              l10n.soilAdvisorAskTopCrop(soilCropName(l10n, top)),
            ),
          ),
          icon: const AppIcon(AppIcons.voiceChat),
          label: Text(l10n.soilAdvisorAskByVoice),
        ),
      ],
    );
  }
}

/// One suggested crop: its rank, name, how well it suits the soil, and why.
/// Styled like the price panel on Sell Smart: a surface card with a sage edge.
class _CropCard extends StatelessWidget {
  const _CropCard({required this.rank, required this.match});

  final int rank;
  final CropMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.hero),
          border: Border.all(color: AppColors.sage, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grows with the text, like the rank on Sell Smart's mandi rows.
              ExcludeSemantics(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.tapTarget - AppSpacing.sm,
                    minHeight: AppSizes.tapTarget - AppSpacing.sm,
                  ),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$rank',
                    style: text.labelLarge?.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      soilCropName(l10n, match.crop),
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.soil,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        // The number that decides the ranking, so it is the
                        // largest text on the card.
                        child: Text(
                          l10n.soilAdvisorSuitability(match.percent),
                          style: text.headlineSmall?.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _reasonText(l10n, match.reason),
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(message, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.soilAdvisorLoading,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.soilAdvisorError,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.alert),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
