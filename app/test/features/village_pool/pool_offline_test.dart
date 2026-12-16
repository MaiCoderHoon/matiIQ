import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:bhoomiiq/features/village_pool/village_pool_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/offline_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pools that stop answering when [offline] is set.
class _Pools extends ScriptedPoolRepository {
  bool offline = false;

  @override
  Future<List<Pool>> pools() => offline
      ? Future.error(const OfflineException())
      : super.pools();
}

void main() {
  testWidgets('with no connection the saved pools show with a saved-copy notice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final inner = _Pools();
    final cache = LastKnownCache(
      MemoryKeyValueStore(),
      now: () => DateTime(2026, 12, 16, 9),
    );
    final repository = CachingPoolRepository(inner, cache);

    Future<void> open() async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            poolRepositoryProvider.overrideWithValue(repository),
            lastKnownCacheProvider.overrideWithValue(cache),
            selectedLanguageProvider.overrideWith(
              (ref) => AppLanguage.english,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VillagePoolScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.byKey(offlineNoticeKey), findsNothing);
    expect(find.textContaining('Bheden'), findsWidgets);

    inner.offline = true;
    await open();

    expect(find.byKey(offlineNoticeKey), findsOneWidget);
    expect(find.textContaining('Bheden'), findsWidgets);
    expect(find.text(AppLocalizations.of(tester.element(find.byType(Scaffold).first)).poolsError), findsNothing);
  });
}
