import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import 'scheme_repository.dart';
import 'scheme_strings.dart';
import 'scheme_widgets.dart';
import 'schemes_controller.dart';

/// The size of the tick before an eligibility line, before text scaling.
const double _tickSize = 20;

/// One scheme: what the farmer gets, who can get it and how to apply. Demo
/// mode: the scheme data is sample data.
class SchemeDetailScreen extends ConsumerWidget {
  /// [schemeId] is null when the link named a scheme the app does not know.
  const SchemeDetailScreen({super.key, required this.schemeId});

  final SchemeId? schemeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = schemeId;
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md + MediaQuery.paddingOf(context).bottom,
    );

    if (id == null) {
      return _Page(
        title: l10n.schemesTitle,
        padding: padding,
        children: [SchemeMessage(l10n.schemeDetailNotFound)],
      );
    }
    final scheme = ref.watch(schemeProvider(id));
    return scheme.when(
      loading: () => _Page(
        title: schemeName(l10n, id),
        padding: padding,
        children: const [SchemeLoading()],
      ),
      error: (_, _) => _Page(
        title: schemeName(l10n, id),
        padding: padding,
        children: [
          SchemeError(onRetry: () => ref.invalidate(schemeCatalogueProvider)),
        ],
      ),
      data: (scheme) => scheme == null
          ? _Page(
              title: l10n.schemesTitle,
              padding: padding,
              children: [SchemeMessage(l10n.schemeDetailNotFound)],
            )
          : _Page(
              title: schemeName(l10n, id),
              padding: padding,
              children: _sections(context, scheme),
            ),
    );
  }

  List<Widget> _sections(BuildContext context, Scheme scheme) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // The tick grows with the text and is centred on the line's first row.
    final scaler = MediaQuery.textScalerOf(context);
    final tickSize = scaler.scale(_tickSize);
    final lineHeight =
        scaler.scale(text.bodyLarge!.fontSize!) * text.bodyLarge!.height!;
    return [
      _Section(
        heading: l10n.schemeDetailBenefit,
        child: Text(
          schemeBenefit(l10n, scheme.id),
          style: text.titleLarge?.copyWith(color: AppColors.primaryDark),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      _Section(
        heading: l10n.schemeDetailAbout,
        child: Text(schemeAbout(l10n, scheme.id), style: text.bodyLarge),
      ),
      const SizedBox(height: AppSpacing.sm),
      _Section(
        heading: l10n.schemeDetailEligibility,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in schemeEligibility(l10n, scheme))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: (lineHeight - tickSize) / 2,
                        ),
                        child: Icon(
                          Icons.check_circle_outline,
                          color: AppColors.primary,
                          size: tickSize,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(line, style: text.bodyLarge)),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      _Section(
        heading: l10n.schemeDetailHowToApply,
        child: Text(schemeHowToApply(l10n, scheme.id), style: text.bodyLarge),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(l10n.schemesResultHint, style: text.bodySmall),
    ];
  }
}

/// The screen frame: app bar, title band and the scrolling content.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.padding,
    required this.children,
  });

  final String title;
  final EdgeInsetsGeometry padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(title: title),
        padding: padding,
        children: children,
      ),
    );
  }
}

/// A titled card on the detail screen.
class _Section extends StatelessWidget {
  const _Section({required this.heading, required this.child});

  final String heading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SchemeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              heading,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.inkSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          child,
        ],
      ),
    );
  }
}
