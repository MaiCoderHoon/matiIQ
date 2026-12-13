import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'app_icon.dart';
import 'art.dart';
import 'language_option.dart';

/// The leaf and the BhoomiIQ wordmark. The wordmark is a logo, so its text
/// scales to at most 1.3x and keeps the app bar one line tall.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Semantics(
        header: true,
        label: 'BhoomiIQ',
        excludeSemantics: true,
        // On a narrow phone with a long language name the mark shrinks
        // rather than overflow the app bar.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLeaf(size: 28),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'BhoomiIQ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The app bar on every screen after the language screen: back arrow when
/// there is somewhere to go back to, the brand mark, the language button and
/// the bell that opens Alerts.
class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    this.showBell = true,
    this.showSettings = false,
  });

  /// False on the Alerts screen itself.
  final bool showBell;

  /// True on Home only, where Settings is reached from.
  final bool showSettings;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      centerTitle: false,
      titleSpacing: ModalRoute.of(context)?.canPop ?? false ? 0 : AppSpacing.md,
      title: const BrandMark(),
      actions: [
        const LanguageButton(),
        if (showBell)
          IconButton(
            icon: const AppIcon(AppIcons.alerts),
            tooltip: l10n.alertsTitle,
            onPressed: () => context.push(AppRoutes.alerts),
          ),
        if (showSettings)
          IconButton(
            key: const Key('settings-button'),
            icon: const AppIcon(AppIcons.settings),
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
          ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

/// Shows the current language's native name; opens the language sheet
/// (design decision 8A). The new language applies at once.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Tooltip(
        message: l10n.languageChange,
        child: Semantics(
          label: l10n.languageChange,
          value: language.nativeName,
          button: true,
          excludeSemantics: true,
          child: OutlinedButton(
            key: const Key('language-button'),
            onPressed: () => showLanguageSheet(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.line),
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(language.nativeName),
                const SizedBox(width: AppSpacing.xs),
                const Icon(Icons.expand_more, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The language list as a bottom sheet.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        children: [
          Text(
            l10n.languageTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final language in AppLanguage.values) ...[
            LanguageOption(
              language: language,
              selected: language == current,
              onTap: () {
                ref.read(selectedLanguageProvider.notifier).state = language;
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
