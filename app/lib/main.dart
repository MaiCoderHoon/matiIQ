import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/api/api_client.dart';
import 'core/api/user_id.dart';
import 'core/app_language.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  ApiClient? api;
  if (apiBaseUrl.isNotEmpty) {
    WidgetsFlutterBinding.ensureInitialized();
    api = ApiClient(baseUrl: apiBaseUrl, userId: await loadUserId());
  }
  final container = ProviderContainer(
    overrides: [apiClientProvider.overrideWithValue(api)],
  );
  // Asked for now, while the farmer picks a language, so a sleeping server is
  // awake by the time Home needs it.
  container.read(dataSourceProvider);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BhoomiIqApp(),
    ),
  );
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
