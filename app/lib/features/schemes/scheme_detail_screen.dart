import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import 'scheme_repository.dart';
import 'scheme_share.dart';
import 'scheme_strings.dart';
import 'scheme_widgets.dart';
import 'schemes_controller.dart';

/// The size of the tick before an eligibility line, before text scaling.
const double _tickSize = 20;

/// One scheme: what the farmer gets, who can get it and how to apply.
class SchemeDetailScreen extends ConsumerWidget {
  /// [schemeId] is null when the link named no scheme.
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
    // A scheme only the server knows has no name until it is read.
    final waiting = SchemeId.values.contains(id)
        ? schemeName(l10n, id)
        : l10n.schemesTitle;
    return scheme.when(
      loading: () => _Page(
        title: waiting,
        padding: padding,
        children: const [SchemeLoading()],
      ),
      error: (_, _) => _Page(
        title: waiting,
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
              title: schemeName(l10n, id, scheme),
              padding: padding,
              children: _sections(context, ref, scheme),
            ),
    );
  }

  List<Widget> _sections(BuildContext context, WidgetRef ref, Scheme scheme) {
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
          schemeBenefit(l10n, scheme.id, scheme),
          style: text.titleLarge?.copyWith(color: AppColors.primaryDark),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      _Section(
        heading: l10n.schemeDetailAbout,
        child: Text(
          schemeAbout(l10n, scheme.id, scheme),
          style: text.bodyLarge,
        ),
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
        child: Text(
          schemeHowToApply(l10n, scheme.id, scheme),
          style: text.bodyLarge,
        ),
      ),
      if (scheme.documents.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        _DocumentChecklist(documents: scheme.documents),
      ],
      if (schemeVoiceQuestion(l10n, scheme.id) case final question?) ...[
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          key: SchemeDetailKeys.askByVoice,
          onPressed: () => context.push(AppRoutes.chatWith(question)),
          icon: const AppIcon(AppIcons.voiceChat),
          label: Text(l10n.schemesAskByVoice),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      FilledButton.icon(
        key: SchemeDetailKeys.share,
        onPressed: () => _share(context, ref, scheme),
        icon: const AppIcon(AppIcons.share),
        label: Text(l10n.schemeShare),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(l10n.schemesResultHint, style: text.bodySmall),
    ];
  }
}

/// Keys for the scheme detail controls that tests tap.
abstract final class SchemeDetailKeys {
  static const share = Key('scheme-share');
  static const askByVoice = Key('scheme-ask-by-voice');
  static Key document(SchemeDocument document) =>
      Key('scheme-doc-${document.name}');
}

Future<void> _share(BuildContext context, WidgetRef ref, Scheme scheme) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final message = schemeShareText(l10n, scheme);
  try {
    await ref.read(schemeSharerProvider)(message);
  } on Exception catch (error) {
    debugPrint('SchemeDetailScreen: share failed: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.schemeShareFailed)));
  }
}

/// The papers to keep ready. Each row ticks when tapped, so a farmer can keep
/// track of what they have collected. The ticks are not saved.
class _DocumentChecklist extends StatefulWidget {
  const _DocumentChecklist({required this.documents});

  final List<SchemeDocument> documents;

  @override
  State<_DocumentChecklist> createState() => _DocumentChecklistState();
}

class _DocumentChecklistState extends State<_DocumentChecklist> {
  final Set<SchemeDocument> _ready = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return _Section(
      heading: l10n.schemeDetailDocuments,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.schemeDocumentsHint, style: text.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          for (final document in widget.documents)
            _DocumentRow(
              key: SchemeDetailKeys.document(document),
              label: schemeDocumentName(l10n, document),
              ready: _ready.contains(document),
              onTap: () => setState(
                () => _ready.contains(document)
                    ? _ready.remove(document)
                    : _ready.add(document),
              ),
            ),
        ],
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    super.key,
    required this.label,
    required this.ready,
    required this.onTap,
  });

  final String label;
  final bool ready;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      checked: ready,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.primaryControl),
          child: Row(
            children: [
              Icon(
                ready ? Icons.check_box : Icons.check_box_outline_blank,
                color: ready ? AppColors.primary : AppColors.inkSecondary,
                size: MediaQuery.textScalerOf(context).scale(24),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: text.bodyLarge)),
            ],
          ),
        ),
      ),
    );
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
