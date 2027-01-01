import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/places.dart' show indiaStates;
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/offline_notice.dart';
import '../../shared/widgets/title_band.dart';
import '../profile/place_picker.dart';
import '../soil_advisor/crop_requirements.dart' show SoilCrop;
import '../soil_advisor/soil_crop_name.dart';
import 'scheme_repository.dart';
import 'scheme_strings.dart';
import 'scheme_widgets.dart';
import 'schemes_controller.dart';

/// Keys for Scheme Finder's controls that tests tap.
abstract final class SchemesKeys {
  static const askByVoice = Key('schemes-ask-by-voice');
  static const state = Key('schemes-state');
}

/// Scheme Finder: pick a state and a crop and see the government schemes the
/// farmer can get, the benefit first. Each scheme opens a detail view.
class SchemesScreen extends ConsumerWidget {
  const SchemesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(selectedStateProvider);
    final crop = ref.watch(selectedSchemeCropProvider);
    final land = ref.watch(landBandProvider);
    final matches = ref.watch(matchingSchemesProvider);

    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(
          title: l10n.schemesTitle,
          subtitle: l10n.schemesSubtitle,
        ),
        // The list sets its own padding, so it adds the navigation bar's height
        // itself, or the last card ends up under the bar.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          OutlinedButton.icon(
            key: SchemesKeys.askByVoice,
            onPressed: () =>
                context.push(AppRoutes.chatWith(l10n.schemesAskQuestion)),
            icon: const AppIcon(AppIcons.voiceChat),
            label: Text(l10n.schemesAskByVoice),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.schemesStateLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: SchemesKeys.state,
              onPressed: () => _pickState(context, ref),
              icon: const Icon(Icons.arrow_drop_down),
              label: Text(stateName(l10n, state)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.schemesCropLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in SoilCrop.values)
                ChoicePill(
                  label: soilCropName(l10n, value),
                  selected: value == crop,
                  onTap: () =>
                      ref.read(selectedSchemeCropProvider.notifier).state =
                          value,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.schemesLandLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in LandBand.values)
                ChoicePill(
                  label: landBandLabel(l10n, value),
                  selected: value == land,
                  onTap: () =>
                      ref.read(selectedLandBandProvider.notifier).state = value,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const _LandNote(),
          Text(l10n.schemesResultHint, style: text.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          if (ref.watch(schemeCatalogueSavedAtProvider)
              case final savedAt?) ...[
            OfflineNotice(savedAt: savedAt),
            const SizedBox(height: AppSpacing.md),
          ],
          matches.when(
            loading: () => const SchemeLoading(),
            error: (_, _) => SchemeError(
              onRetry: () => ref.invalidate(schemeCatalogueProvider),
            ),
            data: (schemes) => _Result(schemes: schemes),
          ),
        ],
      ),
    );
  }
}

Future<void> _pickState(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  // Held while the list is open, so the pick is not lost with the screen's
  // own auto-disposed choice.
  final chosen = ref.read(selectedStateProvider.notifier);
  final name = await pickPlace(
    context,
    title: l10n.schemesStateLabel,
    names: indiaStates,
    labelOf: (name) => stateName(l10n, IndiaState(name)),
  );
  if (name != null && context.mounted) chosen.state = IndiaState(name);
}

/// Says the list was matched with the land on the profile. Shown only until
/// the farmer picks a land size of their own, and only when there is profile
/// land to say so about.
class _LandNote extends ConsumerWidget {
  const _LandNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acres = ref.watch(landAcresProvider);
    if (acres == null || ref.watch(selectedLandBandProvider) != null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        AppLocalizations.of(context).schemesLandKnown(formatNumber(acres)),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// The matching schemes, or the reason there are none.
class _Result extends ConsumerWidget {
  const _Result({required this.schemes});

  final List<Scheme> schemes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (schemes.isEmpty) {
      // Nothing matched: either the catalogue is empty, or the pick is.
      final catalogueEmpty =
          ref.watch(schemeCatalogueProvider).valueOrNull?.isEmpty ?? false;
      return SchemeMessage(
        catalogueEmpty ? l10n.schemesEmpty : l10n.schemesNoMatch,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.schemesResultTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final scheme in schemes) ...[
          _SchemeCard(scheme: scheme),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// One scheme: what the farmer gets first, then its name and a line about it.
/// The card is the same one as on Soil Advisor and Sell Smart.
class _SchemeCard extends StatelessWidget {
  const _SchemeCard({required this.scheme});

  final Scheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: SchemeSurface(
        onTap: () => context.push(AppRoutes.schemeDetail(scheme.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The benefit leads: it is what the farmer is looking for.
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  schemeBenefit(l10n, scheme.id, scheme),
                  style: text.titleMedium?.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(schemeName(l10n, scheme.id, scheme), style: text.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(schemeAbout(l10n, scheme.id, scheme), style: text.bodyLarge),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.schemesSeeDetails,
                    style: text.labelLarge?.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
