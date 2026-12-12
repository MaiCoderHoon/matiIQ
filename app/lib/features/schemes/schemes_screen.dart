import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// The yes or no questions, in the order they are asked.
enum SchemeQuestion { ownsLand, growsCrop, hasKcc }

/// A government scheme the finder can suggest.
enum Scheme { pmKisan, pmfby, kcc, soilCard }

/// The schemes that fit [answers], in the order they are shown. The rules are
/// simplified for the demo; the screen says to confirm at a service centre.
List<Scheme> matchSchemes(Map<SchemeQuestion, bool> answers) => [
  if (answers[SchemeQuestion.ownsLand] ?? false) Scheme.pmKisan,
  if (answers[SchemeQuestion.growsCrop] ?? false) Scheme.pmfby,
  if (!(answers[SchemeQuestion.hasKcc] ?? true)) Scheme.kcc,
  Scheme.soilCard,
];

/// Asks one yes or no question at a time, then lists the schemes that fit.
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final Map<SchemeQuestion, bool> _answers = {};

  int get _step => _answers.length;
  bool get _done => _step == SchemeQuestion.values.length;

  void _answer(bool yes) =>
      setState(() => _answers[SchemeQuestion.values[_step]] = yes);

  void _back() =>
      setState(() => _answers.remove(SchemeQuestion.values[_step - 1]));

  void _restart() => setState(_answers.clear);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(
          title: l10n.schemesTitle,
          subtitle: l10n.schemesSubtitle,
        ),
        children: _done ? _results(l10n) : _question(l10n),
      ),
    );
  }

  List<Widget> _question(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final question = SchemeQuestion.values[_step];
    final total = SchemeQuestion.values.length;
    return [
      Text(
        l10n.schemesStep(_step + 1, total),
        style: text.labelLarge?.copyWith(color: AppColors.inkSecondary),
      ),
      const SizedBox(height: AppSpacing.sm),
      // Progress shown as a bar and in words above it.
      ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: (_step + 1) / total,
            minHeight: 8,
            color: AppColors.primary,
            backgroundColor: AppColors.sage,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(AppRadius.hero),
        ),
        child: Semantics(
          header: true,
          child: Text(_questionText(l10n, question), style: text.titleLarge),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      FilledButton.icon(
        key: const Key('scheme-yes'),
        onPressed: () => _answer(true),
        icon: const Icon(Icons.check),
        label: Text(l10n.schemesYes),
      ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton.icon(
        key: const Key('scheme-no'),
        onPressed: () => _answer(false),
        icon: const Icon(Icons.close),
        label: Text(l10n.schemesNo),
      ),
      if (_step > 0) ...[
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryControl),
          ),
          onPressed: _back,
          icon: const Icon(Icons.arrow_back),
          label: Text(l10n.schemesBack),
        ),
      ],
    ];
  }

  List<Widget> _results(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return [
      Semantics(
        header: true,
        child: Text(l10n.schemesResultTitle, style: text.titleLarge),
      ),
      const SizedBox(height: AppSpacing.md),
      for (final scheme in matchSchemes(_answers))
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: _SchemeCard(scheme: scheme),
        ),
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.schemesResultHint, style: text.bodySmall),
      const SizedBox(height: AppSpacing.lg),
      OutlinedButton.icon(
        onPressed: _restart,
        icon: const Icon(Icons.refresh),
        label: Text(l10n.schemesStartAgain),
      ),
    ];
  }
}

String _questionText(AppLocalizations l10n, SchemeQuestion question) =>
    switch (question) {
      SchemeQuestion.ownsLand => l10n.schemesQuestionLand,
      SchemeQuestion.growsCrop => l10n.schemesQuestionCrop,
      SchemeQuestion.hasKcc => l10n.schemesQuestionKcc,
    };

class _SchemeCard extends StatelessWidget {
  const _SchemeCard({required this.scheme});

  final Scheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (icon, name, benefit) = switch (scheme) {
      Scheme.pmKisan => (
        Icons.account_balance_outlined,
        l10n.schemePmKisanName,
        l10n.schemePmKisanBenefit,
      ),
      Scheme.pmfby => (
        Icons.shield_outlined,
        l10n.schemePmfbyName,
        l10n.schemePmfbyBenefit,
      ),
      Scheme.kcc => (
        Icons.credit_card,
        l10n.schemeKccName,
        l10n.schemeKccBenefit,
      ),
      Scheme.soilCard => (
        Icons.science_outlined,
        l10n.schemeSoilCardName,
        l10n.schemeSoilCardBenefit,
      ),
    };

    return MergeSemantics(
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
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
                child: Icon(icon, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(benefit, style: text.bodyMedium),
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
