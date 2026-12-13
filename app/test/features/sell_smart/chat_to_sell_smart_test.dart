import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/sell_smart/sell_smart_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/home.dart';
import 'package:go_router/go_router.dart';

import '../chat/fakes.dart';
import '../../helpers/languages.dart';

const _instant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// The real app router, starting on Home, with the scripted assistant.
Future<void> _pumpApp(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  VoiceAssistant assistant = _instant,
  AnswerPlayer? player,
  double textScale = 1,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceAssistantProvider.overrideWithValue(assistant),
        answerPlayerProvider.overrideWithValue(player ?? FakeAnswerPlayer()),
        listeningDurationProvider.overrideWithValue(const Duration(hours: 1)),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(routerProvider),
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
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openChat(WidgetTester tester) async {
  await tapOnHome(tester, HomeKeys.mic);
}

/// Types a question and lets the answer, its card and the scroll finish.
Future<void> _ask(WidgetTester tester, AppLanguage language, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.byTooltip(_l10n(language).chatSend));
  await tester.pump(); // user bubble, thinking
  await tester.pump(); // the instant assistant answers
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

GoRouter _router(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(MaterialApp)),
).read(routerProvider);

const _paddyQuestion = {
  AppLanguage.english: 'What is the price of paddy today?',
  AppLanguage.hindi: 'आज धान का भाव क्या है?',
};
const _sellQuestion = {
  AppLanguage.english: 'Should I sell my paddy now?',
  AppLanguage.hindi: 'क्या मुझे अभी धान बेचना चाहिए?',
};

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);
      final paddyQuestion = _paddyQuestion[language]!;

      // Value: protects=the demo path from a voice answer to the mandi list and back to the same message; fails_when=the button is missing, opens the wrong crop, or Back loses the chat; why_new=neither the card nor the link existed; seam=none; no_claim=real mic and audio (scripted), real-device back gesture
      testWidgets('Home, chat, "See mandi list", Sell Smart, Back to the same message',
          (tester) async {
        // Tall, so the whole lazy list is built and the question can be found.
        await _pumpApp(tester, language: language, size: const Size(400, 1600));
        await _openChat(tester);
        await _ask(tester, language, paddyQuestion);

        // The answer, and under it the card with its button.
        expect(find.text(paddyQuestion), findsOneWidget);
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.verdictSellNow), findsOneWidget);
        expect(find.text(l10n.reasonSteady), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsOneWidget);
        if (language == AppLanguage.english) {
          // The existing chat tests count on this appearing once: the card
          // must not repeat the sentence.
          expect(find.textContaining('₹2,090 per quintal'), findsOneWidget);
        }

        await tester.ensureVisible(find.text(l10n.seeMandiList));
        await tester.pump();
        final buttonBefore = tester.getRect(find.text(l10n.seeMandiList));
        await tester.tap(find.text(l10n.seeMandiList));
        await tester.pumpAndSettle();

        // Sell Smart, on paddy. Its own card has no such button.
        expect(find.byType(SellSmartScreen), findsOneWidget);
        expect(find.text(l10n.sellSmartTitle), findsOneWidget);
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.reasonSteady), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsNothing);
        expect(find.text(l10n.mandiBestBadge), findsOneWidget);

        // Back: the chat is as it was, same question, same answer, same card.
        // Not tester.pageBack(): it looks the button up by the English tooltip.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(SellSmartScreen), findsNothing);
        expect(find.text(paddyQuestion), findsOneWidget);
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsOneWidget);
        expect(find.byTooltip(l10n.chatReplay), findsOneWidget);
        expect(
          tester.getRect(find.text(l10n.seeMandiList)),
          buttonBefore,
          reason: 'the chat is scrolled to the same place',
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('the sell-or-wait answer carries the card too', (tester) async {
        await _pumpApp(tester, language: language);
        await _openChat(tester);
        await _ask(tester, language, _sellQuestion[language]!);

        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.verdictSellNow), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsOneWidget);
      });

      // Value: protects=the card shows only under the two selling answers; fails_when=the card leaks onto other answers, the greeting, or an error bubble; why_new=the card is new; seam=none; no_claim=none beyond protects
      testWidgets('no card on a crop-health answer, an unknown question or an error',
          (tester) async {
        await _pumpApp(tester, language: language);
        await _openChat(tester);
        await _ask(
          tester,
          language,
          language == AppLanguage.english
              ? 'Why are my paddy leaves turning yellow?'
              : 'धान के पत्ते पीले क्यों हो रहे हैं?',
        );
        expect(find.byType(VerdictCard), findsNothing);
        expect(find.byTooltip(l10n.chatReplay), findsOneWidget, reason: 'answered');

        await _ask(tester, language, language == AppLanguage.english ? 'hello there' : 'नमस्ते जी');
        expect(find.byType(VerdictCard), findsNothing);
        expect(find.text(l10n.seeMandiList), findsNothing);
      });

      testWidgets('an assistant error shows no card', (tester) async {
        final assistant = FakeVoiceAssistant()..fail = true;
        await _pumpApp(tester, language: language, assistant: assistant);
        await _openChat(tester);
        await _ask(tester, language, 'anything');

        expect(find.text(l10n.chatError), findsOneWidget);
        expect(find.byType(VerdictCard), findsNothing);
      });

      // Value: protects=the card survives a clip that cannot play; fails_when=ChatMessage.withoutSound forgets the verdict field; why_new=withoutSound copies every field by hand; seam=none; no_claim=real audio playback
      testWidgets('a clip that cannot play keeps the card but hides replay',
          (tester) async {
        final player = FakeAnswerPlayer()..playResult = false;
        await _pumpApp(tester, language: language, player: player);
        await _openChat(tester);
        await _ask(tester, language, paddyQuestion);

        expect(player.played, isNotEmpty, reason: 'the clip was tried');
        expect(find.byTooltip(l10n.chatReplay), findsNothing);
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsOneWidget);
      });

      // Value: protects=the button is on screen right after the answer on a small phone; fails_when=the card arrives after the scroll and the button is left below the fold; why_new=the card loads a frame after the answer; seam=none; no_claim=real device keyboard and insets
      testWidgets('on a 360 x 640 phone the button is visible after the answer',
          (tester) async {
        await _pumpApp(tester, language: language, size: const Size(360, 640));
        await _openChat(tester);
        await _ask(tester, language, paddyQuestion);

        final button = tester.getRect(find.byType(FilledButton));
        final field = tester.getRect(find.byType(TextField));
        expect(button.bottom, lessThanOrEqualTo(field.top),
            reason: 'above the typed-question field, not hidden under it');
        expect(button.top, greaterThanOrEqualTo(kToolbarHeight),
            reason: 'below the app bar');
        expect(button.height, greaterThanOrEqualTo(56));
      });

      // The chat is pumped on its own: Home's tiles do not yet reflow at 200%
      // (design task T7), which is not part of this change.
      testWidgets('at 200% text the chat card does not overflow', (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              voiceAssistantProvider.overrideWithValue(_instant),
              answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
              listeningDurationProvider.overrideWithValue(const Duration(hours: 1)),
              selectedLanguageProvider.overrideWith((ref) => language),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: language.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
              home: const ChatScreen(),
            ),
          ),
        );
        await tester.pump();
        await _ask(tester, language, paddyQuestion);

        expect(find.byType(VerdictCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('links into Sell Smart', () {
    final l10n = _l10n(AppLanguage.english);

    testWidgets('the home tile opens paddy', (tester) async {
      await _pumpApp(tester);
      await tapOnHome(tester, HomeKeys.sellSmart);

      expect(find.byType(SellSmartScreen), findsOneWidget);
      expect(find.text(l10n.reasonSteady), findsOneWidget);
    });

    // Value: protects=?crop= picks the crop and a bad value never breaks the screen; fails_when=the parse throws, or an unknown crop opens a blank screen; why_new=the route had no parameters; seam=none; no_claim=none beyond protects
    testWidgets('?crop= opens that crop; unknown or missing opens paddy',
        (tester) async {
      await _pumpApp(tester);
      final router = _router(tester);

      router.go(AppRoutes.sellSmartFor(Crop.wheat));
      await tester.pumpAndSettle();
      expect(find.text(l10n.verdictHold), findsOneWidget);

      router.go('/sell-smart?crop=rice');
      await tester.pumpAndSettle();
      expect(find.text(l10n.verdictSellNow), findsOneWidget);
      expect(find.text(l10n.reasonSteady), findsOneWidget);

      router.go('/sell-smart?crop=');
      await tester.pumpAndSettle();
      expect(find.text(l10n.reasonSteady), findsOneWidget);

      router.go(AppRoutes.sellSmartFor(Crop.maize));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reasonFalling(4)), findsOneWidget);

      router.go(AppRoutes.sellSmart);
      await tester.pumpAndSettle();
      expect(find.text(l10n.reasonSteady), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
