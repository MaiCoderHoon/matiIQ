import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/language/language_screen.dart';
import 'package:bhoomiiq/features/welcome/welcome_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/main.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/first_run.dart';
import '../../helpers/home.dart';

import '../chat/fakes.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceAssistantProvider.overrideWithValue(
          const ScriptedVoiceAssistant(thinkingDelay: Duration.zero),
        ),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
      ],
      child: const BhoomiIqApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

void main() {
  group('language screen', () {
    testWidgets(
      'is the first screen, Hindi preselected, with the demo notice',
      (tester) async {
        await _pumpApp(tester);

        expect(find.byType(LanguageScreen), findsOneWidget);
        expect(find.text('अपनी भाषा चुनें'), findsOneWidget);
        expect(
          find.text(
            'यह एक डेमो है। उत्तर पहले से तय हैं और भाव नमूना डेटा हैं।',
          ),
          findsOneWidget,
        );
        expect(find.text('हिन्दी'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);

        // Exactly one row is selected, and it is Hindi.
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.text('हिन्दी'),
              matching: find.byType(InkWell),
            ),
            matching: find.byIcon(Icons.check_circle),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'picking English re-renders the screen and the notice at once',
      (tester) async {
        final container = await _pumpApp(tester);
        final en = _l10n(AppLanguage.english);

        await tester.tap(find.text('English'));
        await tester.pumpAndSettle();

        expect(find.text(en.languageTitle), findsOneWidget);
        expect(find.text(en.demoNotice), findsOneWidget);
        expect(find.text(en.languageContinue), findsOneWidget);
        expect(find.text('अपनी भाषा चुनें'), findsNothing);
        // The choice is only confirmed on Continue.
        expect(container.read(selectedLanguageProvider), isNull);
      },
    );
  });

  group('language gate', () {
    testWidgets('any route leads to the language screen until one is chosen', (
      tester,
    ) async {
      final container = await _pumpApp(tester);
      final router = container.read(routerProvider);

      router.go(AppRoutes.chat);
      await tester.pumpAndSettle();
      expect(find.byType(LanguageScreen), findsOneWidget);
      expect(find.byType(ChatScreen), findsNothing);

      container.read(selectedLanguageProvider.notifier).state =
          AppLanguage.english;
      router.go(AppRoutes.chat);
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsOneWidget);
    });

    testWidgets('Continue confirms the language and opens the welcome pages', (
      tester,
    ) async {
      final container = await _pumpApp(tester);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n(AppLanguage.english).languageContinue));
      await tester.pumpAndSettle();

      expect(container.read(selectedLanguageProvider), AppLanguage.english);
      expect(find.byType(LanguageScreen), findsNothing);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      await skipFirstRun(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('launch flow', () {
    testWidgets(
      'language -> home -> voice chat -> answer, with the notice only on the first screen',
      (tester) async {
        await _pumpApp(tester);
        final hi = _l10n(AppLanguage.hindi);

        // Continue with Hindi preselected.
        await tester.tap(find.text(hi.languageContinue));
        await tester.pumpAndSettle();
        expect(find.text(hi.demoNotice), findsNothing);
        await skipFirstRun(tester);

        // Home -> voice chat, now in Hindi.
        await tapOnHome(tester, HomeKeys.mic);
        expect(find.byType(ChatScreen), findsOneWidget);
        expect(find.text(hi.chatTitle), findsOneWidget);
        expect(find.text(hi.demoNotice), findsNothing);

        // Ask by tapping an example question; the answer arrives in Hindi.
        await tester.tap(find.byType(SuggestionChip).first);
        await tester.pumpAndSettle(); // the fake player returns at once
        expect(find.textContaining('बरगढ़ मंडी में'), findsOneWidget);
        expect(find.byTooltip(hi.chatReplay), findsOneWidget);
      },
    );
  });
}
