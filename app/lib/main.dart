import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_language.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: BhoomiIqApp()));
}

class BhoomiIqApp extends ConsumerWidget {
  const BhoomiIqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    return MaterialApp.router(
      title: 'BhoomiIQ',
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
      locale: language.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
    );
  }
}
