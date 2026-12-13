import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/app_language.dart';
import 'core/last_known_cache.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [keyValueStoreProvider.overrideWithValue(await _openStore())],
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
