import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart' show BrandMark;
import '../../shared/widgets/language_option.dart';
import '../../shared/widgets/title_band.dart';

/// First screen of every launch. Hindi is preselected (design decision 11A)
/// and picking a language re-renders this screen at once. It also carries the
/// demo notice; no later screen repeats it (design decision 3B).
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  AppLanguage _selected = AppLanguage.defaultLanguage;

  void _continue() {
    ref.read(selectedLanguageProvider.notifier).state = _selected;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    // The choice is only confirmed on Continue, but the screen speaks the
    // highlighted language straight away.
    return Localizations.override(
      context: context,
      locale: _selected.locale,
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: BrandMark(),
                    ),
                  ),
                  Expanded(
                    child: BandedList(
                      band: TitleBand(
                        title: l10n.languageTitle,
                        subtitle: l10n.languageSubtitle,
                      ),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: [
                        for (final language in AppLanguage.values) ...[
                          LanguageOption(
                            language: language,
                            selected: language == _selected,
                            onTap: () => setState(() => _selected = language),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        if (switch (ref.watch(dataSourceProvider).valueOrNull) {
                          DataSource.scripted => l10n.demoNotice,
                          DataSource.sampleServer => l10n.serverSampleNote,
                          _ => null,
                        }
                            case final notice?)
                          _DemoNotice(text: notice),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _continue,
                        icon: const AppIcon(AppIcons.forward),
                        iconAlignment: IconAlignment.end,
                        label: Text(l10n.languageContinue),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sageSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.sage),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
