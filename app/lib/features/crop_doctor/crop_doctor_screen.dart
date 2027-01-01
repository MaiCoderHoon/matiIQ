import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'crop_doctor_controller.dart';
import 'diagnosis_repository.dart';
import 'leaf_scanner.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/app_nav_bar.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// Keys for the not-sure warning and its two buttons, so tests find them in
/// any language.
const cropDoctorNotSureKey = Key('crop-doctor-not-sure');
const cropDoctorRetakeKey = Key('crop-doctor-retake');
const cropDoctorAskKvkKey = Key('crop-doctor-ask-kvk');

/// Crop Doctor: take or choose a photo of a sick leaf and get a diagnosis with
/// what to do. In demo mode every photo gets the same sample result.
class CropDoctorScreen extends ConsumerWidget {
  const CropDoctorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(cropDoctorControllerProvider);
    final controller = ref.read(cropDoctorControllerProvider.notifier);

    final photo = state.photo;
    final diagnosis = state.diagnosis;
    final children = switch (state.stage) {
      CropDoctorStage.prompt || CropDoctorStage.failed when photo == null => [
        const _FramingGuide(),
        if (state.stage == CropDoctorStage.failed) ...[
          const SizedBox(height: AppSpacing.md),
          _ErrorText(l10n.cropDoctorError),
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => controller.pick(PhotoSource.camera),
          icon: const AppIcon(AppIcons.camera),
          label: Text(l10n.cropDoctorTakePhoto),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => controller.pick(PhotoSource.gallery),
          icon: const AppIcon(AppIcons.gallery),
          label: Text(l10n.cropDoctorChooseGallery),
        ),
      ],
      CropDoctorStage.analysing when photo != null => [
        _PhotoView(photo: photo, analysing: true),
      ],
      CropDoctorStage.result when photo != null && diagnosis != null => [
        _PhotoView(photo: photo),
        const SizedBox(height: AppSpacing.md),
        _Result(
          diagnosis: diagnosis,
          onCall: () => _call(context, controller, diagnosis.kvk),
          onAskByVoice: () => context.push(
            AppRoutes.chatWith(_askQuestion(l10n, diagnosis.disease)),
          ),
          onCheckAnother: controller.reset,
        ),
      ],
      _ => [
        // The diagnosis failed: the photo stays so it can be tried again.
        if (photo != null) _PhotoView(photo: photo),
        const SizedBox(height: AppSpacing.md),
        _ErrorText(l10n.cropDoctorError),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: controller.retry, child: Text(l10n.retry)),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: controller.reset,
          child: Text(l10n.cropDoctorCheckAnother),
        ),
      ],
    };

    return Scaffold(
      appBar: const BrandAppBar(),
      bottomNavigationBar: const AppNavBar(current: AppTab.doctor),
      body: BandedList(
        band: TitleBand(
          title: l10n.cropDoctorTitle,
          subtitle: l10n.cropDoctorSubtitle,
        ),
        // The list sets its own padding, so it adds the navigation bar's height
        // itself, or the last button ends up under the bar.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        children: children,
      ),
    );
  }

  /// Opens the dialer; when that is not possible the number is shown, so the
  /// farmer can still dial it by hand.
  Future<void> _call(
    BuildContext context,
    CropDoctorController controller,
    Kvk kvk,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final opened = await controller.callKvk(kvk);
    if (opened) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.cropDoctorCallFailed(kvk.phone))),
    );
  }
}

String _diseaseName(AppLocalizations l10n, Disease disease) =>
    switch (disease) {
      Disease.riceBlast => l10n.cropDoctorDiseaseRiceBlast,
      Disease.brownSpot => l10n.cropDoctorDiseaseBrownSpot,
      Disease.bacterialLeafBlight => l10n.cropDoctorDiseaseLeafBlight,
      Disease.healthy => l10n.cropDoctorHealthy,
      Disease.unknown => l10n.cropDoctorUnknown,
    };

String _productName(AppLocalizations l10n, SprayProduct product) =>
    switch (product) {
      SprayProduct.isoprothiolane40Ec => l10n.cropDoctorProductIsoprothiolane,
    };

/// The question typed into the voice chat for [disease].
String _askQuestion(AppLocalizations l10n, Disease disease) =>
    switch (disease) {
      Disease.riceBlast => l10n.cropDoctorAskRiceBlast,
      Disease.brownSpot => l10n.cropDoctorAskBrownSpot,
      Disease.bacterialLeafBlight => l10n.cropDoctorAskLeafBlight,
      Disease.healthy => l10n.cropDoctorAskHealthy,
      Disease.unknown => l10n.cropDoctorAskUnknown,
    };

/// What the farmer sees before a photo: where to put the leaf.
class _FramingGuide extends StatelessWidget {
  const _FramingGuide();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          image: true,
          label: l10n.cropDoctorGuideSemantics,
          child: ExcludeSemantics(
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                child: const Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(child: AppIcon(AppIcons.cropDoctor, size: 96)),
                    LeafScanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(l10n.cropDoctorGuideTitle, style: text.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.cropDoctorGuideHint, style: text.bodyLarge),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(color: AppColors.alert),
      ),
    );
  }
}

/// The photo being checked or diagnosed, dimmed with "Analysing" while the
/// diagnosis is worked out.
class _PhotoView extends StatelessWidget {
  const _PhotoView({required this.photo, this.analysing = false});

  final Uint8List photo;
  final bool analysing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      image: true,
      label: l10n.cropDoctorPhotoSemantics,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: Image.memory(
                  photo,
                  fit: BoxFit.cover,
                  // Decode at screen size, not the camera's full size.
                  cacheWidth: 1080,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(
                        color: AppColors.disabledSurface,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.disabledInk,
                        ),
                      ),
                ),
              ),
              if (analysing) ...[
                ColoredBox(
                  color: AppColors.ink.withValues(alpha: 0.6),
                  child: Semantics(
                    liveRegion: true,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                            color: AppColors.onPrimary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.cropDoctorAnalysing,
                            style: text.titleMedium?.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const LeafScanner(color: AppColors.accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The diagnosis and what to do about it.
class _Result extends ConsumerWidget {
  const _Result({
    required this.diagnosis,
    required this.onCall,
    required this.onAskByVoice,
    required this.onCheckAnother,
  });

  final Diagnosis diagnosis;
  final VoidCallback onCall;
  final VoidCallback onAskByVoice;
  final VoidCallback onCheckAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final treatment = diagnosis.treatment;
    final kvk = diagnosis.kvk;
    final unknown = diagnosis.disease == Disease.unknown;
    final unsure = diagnosis.needsBetterAnswer;
    final healthy = diagnosis.disease == Disease.healthy && !unsure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.sage,
            borderRadius: BorderRadius.circular(AppRadius.hero),
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.surface,
                    child: AppIcon(AppIcons.cropDoctor, size: 28),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unknown || healthy
                            ? l10n.cropDoctorResultPlainLabel
                            : l10n.cropDoctorResultLabel,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      Semantics(
                        header: true,
                        child: Text(
                          _diseaseName(l10n, diagnosis.disease),
                          style: text.headlineSmall,
                        ),
                      ),
                      if (!unknown) ...[
                        const SizedBox(height: AppSpacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Text(
                              '${_levelName(l10n, diagnosis.level)} · '
                              '${l10n.cropDoctorConfidence(diagnosis.confidencePercent)}',
                              style: text.labelLarge?.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (unsure) ...[
          const SizedBox(height: AppSpacing.md),
          _NotSure(onRetake: onCheckAnother, onAskKvk: onCall),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          ref.watch(apiClientProvider) == null
              ? l10n.cropDoctorDemoNote
              : l10n.cropDoctorAiNote,
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(l10n.cropDoctorWhatToDo, style: text.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (unsure) ...[
          _Step(
            icon: Icons.photo_camera_outlined,
            text: l10n.cropDoctorRetakeStep,
          ),
          _Step(
            icon: Icons.verified_user_outlined,
            text: l10n.cropDoctorStillSickStep,
          ),
        ] else if (healthy)
          _Step(
            icon: Icons.visibility_outlined,
            text: l10n.cropDoctorHealthyStep,
          )
        else if (treatment == null)
          _Step(
            icon: Icons.verified_user_outlined,
            text: l10n.cropDoctorAskKvkStep,
          )
        else ...[
          _Step(
            icon: Icons.water_drop_outlined,
            text: l10n.cropDoctorSprayStep(
              _productName(l10n, treatment.product),
              treatment.mlPerLitre,
            ),
          ),
          _Step(icon: Icons.schedule, text: l10n.cropDoctorSprayTiming),
          _Step(
            icon: Icons.verified_user_outlined,
            text: l10n.cropDoctorConfirmKvk,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _Card(
          children: [
            Text(
              kvk.isHelpline
                  ? l10n.cropDoctorHelplineTitle
                  : l10n.cropDoctorKvkTitle,
              style: text.labelLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(kvk.name(language), style: text.titleMedium),
            if (kvk.distanceKm > 0)
              Text(
                l10n.cropDoctorKvkDistance(kvk.distanceKm),
                style: text.bodyLarge,
              ),
            // Selectable, so the number can be read or copied even when the
            // dialer cannot be opened.
            SelectableText(kvk.phone, style: text.titleMedium),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: onCall,
              icon: const AppIcon(AppIcons.call),
              label: Text(
                kvk.isHelpline
                    ? l10n.cropDoctorCallHelpline
                    : l10n.cropDoctorCallKvk,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: onAskByVoice,
          icon: const AppIcon(AppIcons.voiceChat),
          label: Text(l10n.cropDoctorAskByVoice),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: onCheckAnother,
          style: TextButton.styleFrom(
            minimumSize: const Size(64, AppSizes.primaryControl),
          ),
          child: Text(l10n.cropDoctorCheckAnother),
        ),
      ],
    );
  }
}

String _levelName(AppLocalizations l10n, ConfidenceLevel level) =>
    switch (level) {
      ConfidenceLevel.high => l10n.cropDoctorConfHigh,
      ConfidenceLevel.medium => l10n.cropDoctorConfMedium,
      ConfidenceLevel.low => l10n.cropDoctorConfLow,
    };

/// Shown when the result is too unsure to act on: says not to spray, and
/// offers the two safe next steps.
class _NotSure extends StatelessWidget {
  const _NotSure({required this.onRetake, required this.onAskKvk});

  final VoidCallback onRetake;
  final VoidCallback onAskKvk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        key: cropDoctorNotSureKey,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.alert, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.alert,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.cropDoctorLowTitle,
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.cropDoctorLowBody, style: text.bodyLarge),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: cropDoctorRetakeKey,
                onPressed: onRetake,
                icon: const AppIcon(AppIcons.camera),
                label: Text(l10n.cropDoctorRetakePhoto),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: cropDoctorAskKvkKey,
                onPressed: onAskKvk,
                icon: const AppIcon(AppIcons.call),
                label: Text(l10n.cropDoctorAskKvk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One recommended action: an icon in a white circle beside the advice, on a
/// soft sage tile.
class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.surface,
                  child: Icon(icon, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(text, style: style.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.sage, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
