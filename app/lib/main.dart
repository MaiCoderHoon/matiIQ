import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/api/api_client.dart';
import 'core/api/user_id.dart';
import 'core/app_language.dart';
import 'core/last_known_cache.dart';
import 'core/offline_copies.dart';
import 'core/router/app_router.dart';
import 'core/saved_farmer.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiClient? api;
  if (apiBaseUrl.isNotEmpty) {
    api = ApiClient(baseUrl: apiBaseUrl, userId: await loadUserId());
  }
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(api),
      keyValueStoreProvider.overrideWithValue(await _openStore()),
    ],
  );
  keepFarmer(container);
  // Asked for now, while the farmer picks a language, so a sleeping server is
  // awake by the time Home needs it.
  container.read(dataSourceProvider);
  if (api != null) keepOfflineCopies(container);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BhoomiIqApp(),
    ),
  );
}

/// The saved copies of prices and schemes live in a Hive box, so they are
/// there after a restart. When the box cannot be opened the app still runs,
/// keeping them for this run only.
Future<KeyValueStore> _openStore() async {
  try {
    await Hive.initFlutter();
    return HiveKeyValueStore(await Hive.openBox<String>('last_known'));
  } on Exception catch (error) {
    debugPrint('Could not open the saved-copy store: $error');
    return MemoryKeyValueStore();
  }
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
