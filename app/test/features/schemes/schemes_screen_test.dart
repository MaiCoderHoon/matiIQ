import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/schemes/schemes_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/screen.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [selectedLanguageProvider.overrideWith((ref) => language)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const SchemesScreen(),
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _answer(WidgetTester tester, bool yes) async {
  await tapVisible(tester, find.byKey(Key(yes ? 'scheme-yes' : 'scheme-no')));
  await tester.pumpAndSettle();
}

void main() {
  group('matchSchemes', () {
    test('a landowner growing a crop without a card gets all four', () {
      expect(
        matchSchemes({
          SchemeQuestion.ownsLand: true,
          SchemeQuestion.growsCrop: true,
          SchemeQuestion.hasKcc: false,
        }),
        [Scheme.pmKisan, Scheme.pmfby, Scheme.kcc, Scheme.soilCard],
      );
    });

    test('a tenant with a card and no crop still gets the soil card', () {
      expect(
        matchSchemes({
          SchemeQuestion.ownsLand: false,
          SchemeQuestion.growsCrop: false,
          SchemeQuestion.hasKcc: true,
        }),
        [Scheme.soilCard],
      );
    });
  });

  for (final language in [AppLanguage.hindi, AppLanguage.english]) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('asks three questions, then lists the matching schemes', (
        tester,
      ) async {
        await _pump(tester, language: language);

        expect(find.text(l10n.schemesTitle), findsOneWidget);
        expect(find.text(l10n.schemesStep(1, 3)), findsOneWidget);
        expect(find.text(l10n.schemesQuestionLand), findsOneWidget);
        expect(find.text(l10n.schemesBack), findsNothing);

        await _answer(tester, true);
        expect(find.text(l10n.schemesStep(2, 3)), findsOneWidget);
        expect(find.text(l10n.schemesQuestionCrop), findsOneWidget);

        await _answer(tester, true);
        expect(find.text(l10n.schemesQuestionKcc), findsOneWidget);

        await _answer(tester, true);
        expect(find.text(l10n.schemesResultTitle), findsOneWidget);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);
        expect(find.text(l10n.schemePmfbyName), findsOneWidget);
        expect(find.text(l10n.schemeKccName), findsNothing);
        await tester.scrollUntilVisible(
          find.text(l10n.schemesResultHint),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l10n.schemeSoilCardName), findsOneWidget);
      });

      testWidgets('back undoes the last answer', (tester) async {
        await _pump(tester, language: language);

        await _answer(tester, false);
        await tapVisible(tester, find.text(l10n.schemesBack));
        await tester.pumpAndSettle();

        expect(find.text(l10n.schemesQuestionLand), findsOneWidget);
        expect(find.text(l10n.schemesBack), findsNothing);
      });

      testWidgets('start again goes back to the first question', (
        tester,
      ) async {
        await _pump(tester, language: language);
        for (var i = 0; i < 3; i++) {
          await _answer(tester, false);
        }
        expect(find.text(l10n.schemeKccName), findsOneWidget);

        await tapVisible(tester, find.text(l10n.schemesStartAgain));
        await tester.pumpAndSettle();

        expect(find.text(l10n.schemesQuestionLand), findsOneWidget);
      });

      for (final scale in [1.3, 2.0]) {
        testWidgets('at $scale x text nothing overflows', (tester) async {
          await _pump(tester, language: language, textScale: scale);
          await _answer(tester, true);
          expect(tester.takeException(), isNull);
          await _answer(tester, false);
          await _answer(tester, false);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -4000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('the answer buttons are at least 56 dp tall', (tester) async {
    await _pump(tester);
    await _answer(tester, true);

    for (final finder in [
      find.byKey(const Key('scheme-yes')),
      find.byKey(const Key('scheme-no')),
      inBody(find.byType(TextButton)),
    ]) {
      await tester.ensureVisible(finder);
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(56));
    }
  });
}
