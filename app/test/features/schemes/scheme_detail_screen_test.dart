import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/schemes/scheme_detail_screen.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Widget _app({
  required Widget home,
  required AppLanguage language,
  required SchemeRepository repository,
  double textScale = 1,
}) => ProviderScope(
  overrides: [schemeRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(
    theme: AppTheme.light,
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
    home: home,
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  SchemeId? id = SchemeId.kalia,
  AppLanguage language = AppLanguage.english,
  SchemeRepository? repository,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    _app(
      home: SchemeDetailScreen(schemeId: id),
      language: language,
      repository:
          repository ?? const ScriptedSchemeRepository(delay: Duration.zero),
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('shows the benefit, who can get it and how to apply', (
        tester,
      ) async {
        await _pump(tester, language: language);

        // The name is in the title band and the app bar's brand mark is not.
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
        expect(find.text(l10n.schemeDetailBenefit), findsOneWidget);
        expect(find.text(l10n.schemeKaliaBenefit), findsOneWidget);
        await _scrollTo(tester, find.text(l10n.schemeDetailHowToApply));
        expect(find.text(l10n.schemeKaliaApply), findsOneWidget);
        await _scrollTo(tester, find.text(l10n.schemeDetailEligibility));
        expect(find.text(l10n.schemeDetailEligibility), findsOneWidget);
      });

      testWidgets('the eligibility lines come from the scheme rule', (
        tester,
      ) async {
        await _pump(tester, language: language);
        await _scrollTo(tester, find.text(l10n.schemeEligLandUpTo('2')));

        // KALIA: one state, any crop, land up to 2 hectares.
        expect(
          find.text(l10n.schemeEligStates(l10n.stateOdisha)),
          findsOneWidget,
        );
        expect(find.text(l10n.schemeEligAllCrops), findsOneWidget);
        expect(find.text(l10n.schemeEligLandUpTo('2')), findsOneWidget);
        expect(find.text(l10n.schemeEligAllStates), findsNothing);
      });

      testWidgets('the eligibility ticks grow with the text', (tester) async {
        double tickSize() => tester
            .widget<Icon>(find.byIcon(Icons.check_circle_outline).first)
            .size!;

        await _pump(tester, language: language);
        await _scrollTo(tester, find.text(l10n.schemeDetailEligibility));
        expect(tickSize(), 20);

        await _pump(tester, language: language, textScale: 2);
        await _scrollTo(tester, find.text(l10n.schemeDetailEligibility));
        expect(tickSize(), 40);
      });

      testWidgets('a crop scheme names its crops', (tester) async {
        await _pump(tester, id: SchemeId.oilseedsMission, language: language);
        await _scrollTo(tester, find.text(l10n.schemeDetailEligibility));

        expect(
          find.text(
            l10n.schemeEligCrops('${l10n.cropGroundnut}, ${l10n.cropMustard}'),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.schemeEligAllStates), findsOneWidget);
        expect(find.text(l10n.schemeEligAnyLand), findsOneWidget);
      });

      testWidgets('a scheme with no limits says it is open to all', (
        tester,
      ) async {
        await _pump(tester, id: SchemeId.pmKisan, language: language);
        await _scrollTo(tester, find.text(l10n.schemeDetailEligibility));

        expect(find.text(l10n.schemeEligAllStates), findsOneWidget);
        expect(find.text(l10n.schemeEligAllCrops), findsOneWidget);
        expect(find.text(l10n.schemeEligAnyLand), findsOneWidget);
      });

      testWidgets('every scheme opens with a benefit and a way to apply', (
        tester,
      ) async {
        for (final id in SchemeId.values) {
          await _pump(tester, id: id, language: language);
          expect(
            find.text(l10n.schemeDetailBenefit),
            findsOneWidget,
            reason: '$id',
          );
          expect(tester.takeException(), isNull, reason: '$id');
        }
      });

      testWidgets('an unknown scheme says it was not found', (tester) async {
        await _pump(tester, id: null, language: language);

        expect(find.text(l10n.schemeDetailNotFound), findsOneWidget);
        expect(find.text(l10n.schemeDetailBenefit), findsNothing);
      });

      testWidgets('a scheme missing from the catalogue says it was not found', (
        tester,
      ) async {
        await _pump(
          tester,
          language: language,
          repository: FakeSchemeRepository([const Scheme(id: SchemeId.kcc)]),
        );

        expect(find.text(l10n.schemeDetailNotFound), findsOneWidget);
      });

      testWidgets('a catalogue that cannot be read offers a retry', (
        tester,
      ) async {
        final repository = FakeSchemeRepository()..fail = true;
        await _pump(tester, language: language, repository: repository);

        expect(find.text(l10n.schemesError), findsOneWidget);

        repository
          ..fail = false
          ..schemes = const [
            Scheme(id: SchemeId.kalia, states: {IndiaState.odisha}),
          ];
        await tester.tap(find.text(l10n.retry));
        await tester.pumpAndSettle();

        expect(find.text(l10n.schemesError), findsNothing);
        expect(find.text(l10n.schemeKaliaBenefit), findsOneWidget);
      });

      testWidgets('it shows loading while the catalogue is read', (
        tester,
      ) async {
        final repository = FakeSchemeRepository([
          const Scheme(id: SchemeId.kalia),
        ])..hold = true;
        await tester.pumpWidget(
          _app(
            home: const SchemeDetailScreen(schemeId: SchemeId.kalia),
            language: language,
            repository: repository,
          ),
        );
        await tester.pump();

        expect(find.text(l10n.schemesLoading), findsOneWidget);

        repository.release();
        await tester.pumpAndSettle();
        expect(find.text(l10n.schemesLoading), findsNothing);
        expect(find.text(l10n.schemeKaliaBenefit), findsOneWidget);
      });

      for (final scale in [1.0, 2.0]) {
        testWidgets('at $scale x text nothing overflows', (tester) async {
          for (final id in [SchemeId.kalia, SchemeId.oilseedsMission]) {
            await _pump(tester, id: id, language: language, textScale: scale);
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -4000),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$id at $scale');
          }
        });
      }
    });
  }

  testWidgets('a language the app has no strings for shows English', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          schemeRepositoryProvider.overrideWithValue(
            const ScriptedSchemeRepository(delay: Duration.zero),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ta'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: resolveAppLocale,
          home: const SchemeDetailScreen(schemeId: SchemeId.kalia),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final en = _l10n(AppLanguage.english);

    expect(find.text(en.schemeKaliaName), findsOneWidget);
    expect(find.text(en.schemeDetailBenefit), findsOneWidget);
  });

  group('AppRoutes.schemeDetail', () {
    test('is a child of the finder, named by the scheme id', () {
      for (final id in SchemeId.values) {
        expect(AppRoutes.schemeDetail(id), '/schemes/${id.name}');
      }
    });

    testWidgets('opens the scheme, and an unknown id opens not found', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final en = _l10n(AppLanguage.english);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
            schemeRepositoryProvider.overrideWithValue(
              const ScriptedSchemeRepository(delay: Duration.zero),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: ref.watch(routerProvider),
              locale: AppLanguage.english.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              localeResolutionCallback: resolveAppLocale,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final router = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(routerProvider);

      router.go(AppRoutes.schemeDetail(SchemeId.kalia));
      await tester.pumpAndSettle();
      expect(find.text(en.schemeKaliaBenefit), findsOneWidget);

      router.go('${AppRoutes.schemes}/nonsense');
      await tester.pumpAndSettle();
      expect(find.text(en.schemeDetailNotFound), findsOneWidget);
    });
  });
}
