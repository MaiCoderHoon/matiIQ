import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/fakes.dart';

final _drafts = AppLanguage.values.where((l) => l.isDraft).toList();

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// The whole app in [language], as if it had been chosen on the language
/// screen, on a small phone with [textScale] text.
Future<void> _pumpApp(
  WidgetTester tester, {
  AppLanguage? language,
  double textScale = 1,
  Size size = const Size(360, 720),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (language != null)
          selectedLanguageProvider.overrideWith((ref) => language),
        voiceAssistantProvider.overrideWithValue(
          const ScriptedVoiceAssistant(thinkingDelay: Duration.zero),
        ),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: const BhoomiIqApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(location);
  await tester.pumpAndSettle();
}

void main() {
  final en = _l10n(AppLanguage.english);

  group('the language list', () {
    testWidgets('has six languages and labels only the four drafts', (
      tester,
    ) async {
      await _pumpApp(tester, size: const Size(800, 2400));
      final hindi = _l10n(AppLanguage.hindi);

      for (final language in AppLanguage.values) {
        expect(find.text(language.nativeName), findsOneWidget);
      }
      expect(find.text(hindi.languageDraftLabel), findsNWidgets(4));
    });

    testWidgets('picking a draft language shows its words and its label', (
      tester,
    ) async {
      await _pumpApp(tester, size: const Size(800, 2400));

      await tester.tap(find.text(AppLanguage.odia.nativeName));
      await tester.pumpAndSettle();
      final odia = _l10n(AppLanguage.odia);

      expect(find.text(odia.languageTitle), findsOneWidget);
      expect(find.text(odia.languageDraftLabel), findsNWidgets(4));
      expect(odia.languageTitle, isNot(en.languageTitle));
    });
  });

  group('the strings', () {
    for (final language in _drafts) {
      test('${language.englishName} is translated on the demo screens', () {
        final l10n = _l10n(language);

        for (final (draft, english) in [
          (l10n.languageTitle, en.languageTitle),
          (l10n.tileSellSmart, en.tileSellSmart),
          (l10n.sellSmartTitle, en.sellSmartTitle),
          (l10n.schemesTitle, en.schemesTitle),
          (l10n.chatTitle, en.chatTitle),
          (l10n.schemeKaliaBenefit, en.schemeKaliaBenefit),
        ]) {
          expect(draft, isNot(english));
        }
      });

      test('${language.englishName} has its own words for every screen', () {
        final l10n = _l10n(language);

        for (final (draft, english) in [
          (l10n.soilAdvisorTitle, en.soilAdvisorTitle),
          (l10n.poolTitle, en.poolTitle),
          (l10n.cropDoctorTitle, en.cropDoctorTitle),
          (l10n.alertsTitle, en.alertsTitle),
          (l10n.settingsTitle, en.settingsTitle),
          (l10n.calendarTitle, en.calendarTitle),
        ]) {
          expect(draft, isNot(english));
        }
      });
    }
  });

  group('the screens', () {
    for (final language in _drafts) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '${language.englishName} at $scale x text: Home, Sell Smart, the '
          'finder and chat show its words without overflow',
          (tester) async {
            await _pumpApp(tester, language: language, textScale: scale);
            final l10n = _l10n(language);

            expect(tester.takeException(), isNull, reason: 'Home');
            expect(find.text(l10n.homeGreeting), findsOneWidget);

            await _go(tester, AppRoutes.sellSmart);
            expect(tester.takeException(), isNull, reason: 'Sell Smart');
            expect(find.text(l10n.sellSmartTitle), findsOneWidget);

            await _go(tester, AppRoutes.schemes);
            expect(tester.takeException(), isNull, reason: 'the finder');
            expect(find.text(l10n.schemesTitle), findsOneWidget);
            expect(find.text(l10n.schemesSubtitle), findsOneWidget);

            await _go(tester, AppRoutes.chat);
            expect(tester.takeException(), isNull, reason: 'chat');
            expect(find.text(l10n.chatTitle), findsOneWidget);
          },
        );
      }
    }
  });

  group('the other screens', () {
    for (final language in _drafts) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '${language.englishName} at $scale x text: Village Pool, Crop Doctor, '
          'Soil Advisor, Alerts, the calendar and Settings lay out',
          (tester) async {
            await _pumpApp(tester, language: language, textScale: scale);
            final l10n = _l10n(language);

            for (final (route, title) in [
              (AppRoutes.villagePool, l10n.poolTitle),
              (AppRoutes.cropDoctor, l10n.cropDoctorTitle),
              (AppRoutes.soilAdvisor, l10n.soilAdvisorTitle),
              (AppRoutes.alerts, l10n.alertsTitle),
              (AppRoutes.calendar, l10n.calendarTitle),
              (AppRoutes.settings, l10n.settingsTitle),
            ]) {
              await _go(tester, route);
              expect(tester.takeException(), isNull, reason: route);
              expect(find.text(title), findsWidgets, reason: route);
            }
          },
        );
      }
    }
  });

  test('a language the app does not have falls back to English', () {
    for (final code in ['gu', 'pa', 'ta', 'kn']) {
      expect(
        resolveAppLocale(Locale(code), AppLocalizations.supportedLocales),
        const Locale('en'),
        reason: code,
      );
    }
  });

  group('the scripted voice assistant', () {
    const assistant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);

    for (final language in _drafts) {
      test(
        '${language.englishName} is answered in English with its clip',
        () async {
          final answer = await assistant.ask(
            'What is the price of paddy today?',
            language,
          );

          expect(answer.text, contains('Paddy is'));
          expect(answer.clipAsset, 'assets/audio/paddy_price_en.wav');
        },
      );

      test('${language.englishName} gets its example questions', () {
        if (language == AppLanguage.odia) {
          final questions = assistant.exampleQuestions(language);
          expect(questions, everyElement(matches(RegExp('[\u0b00-\u0b7f]'))));
          expect(
            questions.map(matchScriptedQuestion),
            ['paddy_price', 'sell_or_wait', 'yellow_leaves'],
          );
          return;
        }
        expect(
          assistant.exampleQuestions(language),
          assistant.exampleQuestions(AppLanguage.english),
        );
      });

      test(
        '${language.englishName} gets the English "try one of these"',
        () async {
          final answer = await assistant.ask('zzz qqq', language);

          expect(answer.text, startsWith("Sorry, I didn't understand"));
          expect(answer.clipAsset, isNull);
        },
      );
    }

    test('no clip a draft language is given is missing from the bundle', () {
      final bundled = ScriptedVoiceAssistant.clipAssets;

      expect(bundled.every((path) => !path.contains('_or.')), isTrue);
      expect(bundled.every((path) => !path.contains('_mr.')), isTrue);
      expect(bundled.toSet(), hasLength(bundled.length));
    });
  });
}
