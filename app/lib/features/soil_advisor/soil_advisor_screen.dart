import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'crop_requirements.dart';
import 'soil_advisor_controller.dart';
import 'soil_repository.dart';
import 'suitability.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// Soil and Crop Advisor: pick a district and a season and see which crops
/// suit the soil there, best first, with a reason each. Demo mode: the soil
/// values and the crops' needs are sample data.
class SoilAdvisorScreen extends ConsumerWidget {
  const SoilAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final district = ref.watch(selectedDistrictProvider);
    final season = ref.watch(selectedSeasonProvider);
    final advice = ref.watch(adviceProvider);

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
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in District.values)
                _ChoiceButton(
                  label: _districtName(l10n, value),
                  selected: value == district,
                  onTap: () =>
                      ref.read(selectedDistrictProvider.notifier).state = value,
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
                _ChoiceButton(
                  label: _seasonName(l10n, value),
                  selected: value == season,
                  onTap: () =>
                      ref.read(selectedSeasonProvider.notifier).state = value,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.soilAdvisorDemoNote, style: text.bodySmall),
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

String _districtName(AppLocalizations l10n, District district) =>
    switch (district) {
      District.bargarh => l10n.districtBargarh,
      District.sambalpur => l10n.districtSambalpur,
      District.koraput => l10n.districtKoraput,
    };

String _seasonName(AppLocalizations l10n, Season season) => switch (season) {
  Season.kharif => l10n.seasonKharif,
  Season.rabi => l10n.seasonRabi,
  Season.zaid => l10n.seasonZaid,
};

String _cropName(AppLocalizations l10n, SoilCrop crop) => switch (crop) {
  SoilCrop.paddy => l10n.cropPaddy,
  SoilCrop.maize => l10n.cropMaize,
  SoilCrop.groundnut => l10n.cropGroundnut,
  SoilCrop.wheat => l10n.cropWheat,
  SoilCrop.mustard => l10n.cropMustard,
  SoilCrop.chickpea => l10n.cropChickpea,
  SoilCrop.moong => l10n.cropMoong,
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
              l10n.soilAdvisorAskTopCrop(_cropName(l10n, top)),
            ),
          ),
          icon: const Icon(Icons.mic),
          label: Text(l10n.soilAdvisorAskByVoice),
        ),
      ],
    );
  }
}

/// One suggested crop: its rank, name, how well it suits the soil, and why.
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
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.secondary,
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
                    Text(_cropName(l10n, match.crop), style: text.titleLarge),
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
                        child: Text(
                          l10n.soilAdvisorSuitability(match.percent),
                          style: text.labelLarge?.copyWith(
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

/// A pill-shaped button in a group where one is selected, like the crop
/// buttons on Sell Smart. Always at least as tall as a primary control.
class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.line),
    );
    final color = selected ? AppColors.onPrimary : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.primaryControl,
              minWidth: AppSizes.tapTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    Icon(Icons.check, size: 20, color: color),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
