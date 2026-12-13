import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:bhoomiiq/shared/widgets/offline_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/languages.dart';
import '../chat/fakes.dart' show FakeAnswerPlayer;

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<void> _pumpApp(
  WidgetTester tester, {
  required AppLanguage language,
  bool offlineAtStart = false,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        demoOfflineProvider.overrideWith((ref) => offlineAtStart),
        // The same chain as the app, with no pause in the scripted catalogue.
        schemeRepositoryProvider.overrideWith(
          (ref) => CachingSchemeRepository(
            DemoOfflineSchemeRepository(
              const ScriptedSchemeRepository(delay: Duration.zero),
              isOffline: () => ref.read(demoOfflineProvider),
            ),
            ref.watch(lastKnownCacheProvider),
          ),
        ),
        // The real player needs a platform plugin that tests do not have.
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(routerProvider),
          locale: language.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: resolveAppLocale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester, String route) async {
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(route);
  await tester.pumpAndSettle();
}

/// Taps the settings row that switches the demo's offline mode.
Future<void> _toggleOffline(WidgetTester tester) async {
  await _go(tester, AppRoutes.settings);
  await tester.scrollUntilVisible(
    find.byKey(const Key('settings-offline')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.byKey(const Key('settings-offline')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('settings-offline')));
  await tester.pumpAndSettle();
}

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      // Value: protects=a farmer who loses signal sees the prices and schemes they saw last, marked as saved, and back online the marks go; fails_when=a screen shows an error instead, shows no mark, or keeps the mark after the connection returns; why_new=offline mode is new; seam=the settings switch stands in for a lost connection; no_claim=a real network or a restart
      testWidgets('the saved prices and schemes show, marked, while offline', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        // Read both online, so there is something saved.
        await _go(tester, AppRoutes.sellSmart);
        await _go(tester, AppRoutes.schemes);
        expect(find.byKey(offlineNoticeKey), findsNothing);

        await _toggleOffline(tester);
        expect(find.text(l10n.settingsOfflineOn), findsOneWidget);

        await _go(tester, AppRoutes.sellSmart);
        expect(find.byKey(offlineNoticeKey), findsOneWidget);
        expect(find.text(l10n.sellBestNetTitle), findsOneWidget);

        await _go(tester, AppRoutes.schemes);
        expect(find.byKey(offlineNoticeKey), findsOneWidget);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);

        await _go(tester, AppRoutes.home);
        expect(find.text(l10n.offlineSavedPrices), findsOneWidget);
        // A screen reader is told too, not only shown the caption.
        expect(
          tester.getSemantics(find.byKey(HomeKeys.price)).label,
          contains(l10n.offlineSavedPrices),
        );

        await _toggleOffline(tester);
        expect(find.text(l10n.settingsOfflineOff), findsOneWidget);
        await _go(tester, AppRoutes.sellSmart);
        expect(find.byKey(offlineNoticeKey), findsNothing);
        await _go(tester, AppRoutes.schemes);
        expect(find.byKey(offlineNoticeKey), findsNothing);
        await _go(tester, AppRoutes.home);
        expect(find.text(l10n.offlineSavedPrices), findsNothing);
        expect(find.byKey(HomeKeys.price), findsOneWidget);
      });

      // Value: protects=with nothing saved yet, offline shows the error and Retry, not a made-up page; fails_when=the screen shows prices that were never read or no way to retry; why_new=offline mode is new; seam=the settings switch; no_claim=a real network
      testWidgets('with nothing saved yet, offline shows the error and Retry', (
        tester,
      ) async {
        await _pumpApp(tester, language: language, offlineAtStart: true);

        await _go(tester, AppRoutes.sellSmart);
        expect(find.byKey(offlineNoticeKey), findsNothing);
        expect(find.text(l10n.retry), findsOneWidget);

        await _go(tester, AppRoutes.schemes);
        expect(find.byKey(offlineNoticeKey), findsNothing);
        expect(find.text(l10n.retry), findsOneWidget);
      });
    });
  }

  testWidgets('the offline row is at least 56 dp tall', (tester) async {
    await _pumpApp(tester, language: AppLanguage.english);
    await _go(tester, AppRoutes.settings);

    expect(
      tester.getSize(find.byKey(const Key('settings-offline'))).height,
      greaterThanOrEqualTo(56),
    );
  });

  testWidgets('the notice fits at 200% text on a small phone', (tester) async {
    await _pumpApp(tester, language: AppLanguage.hindi, textScale: 2);
    tester.view.physicalSize = const Size(360, 640);
    await _go(tester, AppRoutes.sellSmart);
    await _toggleOffline(tester);
    await _go(tester, AppRoutes.sellSmart);
    await tester.scrollUntilVisible(
      find.byKey(offlineNoticeKey),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(offlineNoticeKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
