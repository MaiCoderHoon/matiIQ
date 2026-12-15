import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/app_icon.dart';
import 'package:bhoomiiq/shared/widgets/mic_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../helpers/app_icon.dart';
import '../../helpers/languages.dart';

const _instant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// Answers with text the phone is to read aloud, since it has no clip.
class _ReadAloudAssistant implements VoiceAssistant {
  const _ReadAloudAssistant(this.language);

  final AppLanguage language;

  @override
  List<String> exampleQuestions(AppLanguage language) => const ['q'];

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async =>
      VoiceAnswer(text: 'जवाब', readAloudIn: language);
}

Future<void> _pumpChat(
  WidgetTester tester, {
  required AppLanguage language,
  VoiceAssistant assistant = _instant,
  AnswerPlayer? player,
  AnswerSpeaker? speaker,
  double textScale = 1,
  bool reduceMotion = false,
  Duration listening = const Duration(hours: 1),
  Size size = const Size(400, 800),
  String? initialQuestion,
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
        if (speaker != null) answerSpeakerProvider.overrideWithValue(speaker),
        listeningDurationProvider.overrideWithValue(listening),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        home: ChatScreen(initialQuestion: initialQuestion),
      ),
    ),
  );
  await tester.pump();
}

/// Lets the newest bubble enter and the list scroll down to it. The scroll
/// starts after a frame and needs frames of its own; the mic may be animating,
/// so this pumps for fixed durations instead of settling.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _ask(WidgetTester tester, AppLanguage language, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.byTooltip(_l10n(language).chatSend));
  await tester.pump(); // user bubble, thinking
  await tester.pump(); // the instant assistant answers
  await _settle(tester);
}

void main() {
  group('first open', () {
    for (final language in reviewedLanguages) {
      testWidgets('${language.englishName}: greeting, input, examples, mic caption',
          (tester) async {
        await _pumpChat(tester, language: language);
        final l10n = _l10n(language);

        expect(find.text(l10n.chatTitle), findsOneWidget);
        expect(find.text(l10n.chatGreeting), findsOneWidget);
        expect(find.text(l10n.chatInputHint), findsOneWidget);
        expect(find.text(l10n.micIdle), findsOneWidget);
        expect(find.byTooltip(l10n.chatSend), findsOneWidget);
        for (final q in _instant.exampleQuestions(language)) {
          expect(find.text(q), findsOneWidget, reason: q);
        }
        expect(find.byType(SuggestionChip), findsNWidgets(3));
        expect(tester.takeException(), isNull);
      });
    }

    for (final language in reviewedLanguages) {
      testWidgets('${language.englishName}: a handed-over question waits in the field',
          (tester) async {
        final question = _instant.exampleQuestions(language).first;
        await _pumpChat(tester, language: language, initialQuestion: question);

        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, question);
        // The chips only show before the first message, so nothing was sent.
        expect(find.byType(SuggestionChip), findsNWidgets(3));

        await tester.tap(find.byTooltip(_l10n(language).chatSend));
        await tester.pump();
        await tester.pump();
        await _settle(tester);
        expect(field.controller!.text, isEmpty, reason: 'sent, so cleared');
      });
    }

    testWidgets('a blank handed-over question leaves the field empty',
        (tester) async {
      await _pumpChat(
        tester,
        language: AppLanguage.english,
        initialQuestion: '   ',
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
    });

    // Regression: ISSUE-001 — example chips were single-line and clipped
    // Found by /qa on 2026-12-12 (screenshots/p004-chat-first-open.png)
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: example chips show the whole question on a 360 dp phone',
        (tester) async {
          await _pumpChat(
            tester,
            language: language,
            size: const Size(360, 640),
          );
          for (final question in _instant.exampleQuestions(language)) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(question),
            );
            final oneLine = TextPainter(
              text: TextSpan(text: question, style: paragraph.text.style),
              textDirection: TextDirection.ltr,
            )..layout();
            final fitsOnOneLine = paragraph.size.width >= oneLine.width - 0.5;
            final wraps = paragraph.size.height > oneLine.height * 1.5;
            expect(
              fitsOnOneLine || wraps,
              isTrue,
              reason: '"$question" is clipped: ${paragraph.size.width} dp of '
                  '${oneLine.width} dp, ${paragraph.size.height} dp tall',
            );
          }
        },
      );
    }

    testWidgets('Hindi shows Devanagari text, not English', (tester) async {
      await _pumpChat(tester, language: AppLanguage.hindi);
      expect(find.text('आवाज़ से पूछें'), findsOneWidget);
      expect(find.textContaining('नमस्ते!'), findsOneWidget);
      expect(find.text('अपना सवाल लिखें'), findsOneWidget);
      expect(find.text('पूछने के लिए माइक दबाएँ'), findsOneWidget);
      expect(find.text('Voice Chat'), findsNothing);
    });
  });

  group('typed questions', () {
    // Value: protects=the newest answer and its price card end up on screen; fails_when=overlapping scrolls or the card arriving late leave the list part-way; why_new=the list stopped short of the end on a phone-sized screen; seam=none; no_claim=real device scrolling physics
    testWidgets('the list ends at the newest answer', (tester) async {
      await _pumpChat(tester, language: AppLanguage.hindi);
      await _ask(tester, AppLanguage.hindi, 'धान का भाव?');

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, greaterThan(0));
      expect(position.pixels, position.maxScrollExtent);
      expect(find.textContaining('बरगढ़ मंडी में'), findsOneWidget);
    });

    testWidgets('English: both bubbles, the answer, then replay when it ends',
        (tester) async {
      final player = FakeAnswerPlayer()..hold = true;
      // Tall enough that the question and its answer are both on screen.
      await _pumpChat(
        tester,
        language: AppLanguage.english,
        player: player,
        size: const Size(400, 1200),
      );
      final l10n = _l10n(AppLanguage.english);

      await _ask(tester, AppLanguage.english, 'What is the price of paddy today?');

      expect(find.text('What is the price of paddy today?'), findsOneWidget);
      expect(find.textContaining('₹2,090 per quintal'), findsOneWidget);
      expect(find.text(l10n.micSpeaking), findsOneWidget);
      expect(player.played, ['assets/audio/paddy_price_en.wav']);
      // The field was emptied and the greeting's chips are gone.
      expect(find.byType(SuggestionChip), findsNothing);
      // While the clip plays the button offers to stop it.
      expect(find.byTooltip(l10n.chatStopReplay), findsOneWidget);

      player.finish();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(l10n.micIdle), findsOneWidget);
      expect(find.byTooltip(l10n.chatReplay), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.chatReplay));
      await tester.pump();
      expect(player.played, hasLength(2), reason: 'replay plays it again');
    });

    testWidgets('Hindi: a Hindi question gets the Hindi answer', (tester) async {
      await _pumpChat(
        tester,
        language: AppLanguage.hindi,
        size: const Size(400, 1200),
      );
      await _ask(tester, AppLanguage.hindi, 'धान का भाव?');

      expect(find.text('धान का भाव?'), findsOneWidget);
      expect(find.textContaining('बरगढ़ मंडी में'), findsOneWidget);
      expect(find.byTooltip(_l10n(AppLanguage.hindi).chatReplay), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an unknown question gets a polite reply with three examples',
        (tester) async {
      await _pumpChat(tester, language: AppLanguage.english);
      await _ask(tester, AppLanguage.english, 'hello there');

      expect(find.textContaining('Try one of these'), findsOneWidget);
      expect(find.byType(SuggestionChip), findsNWidgets(3));
      // An unknown reply has no clip, so no replay button.
      expect(find.byTooltip(_l10n(AppLanguage.english).chatReplay), findsNothing);

      // Tapping an example asks it.
      await tester.tap(find.byType(SuggestionChip).first);
      await tester.pump();
      await tester.pump();
      await _settle(tester);
      expect(find.textContaining('₹2,090 per quintal'), findsOneWidget);
    });

    testWidgets('a blank send adds nothing', (tester) async {
      await _pumpChat(tester, language: AppLanguage.english);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.byTooltip(_l10n(AppLanguage.english).chatSend));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(SuggestionChip), findsNWidgets(3), reason: 'still first open');
      expect(find.textContaining('₹2,090'), findsNothing);
    });

    // Value: protects=a question typed while the assistant is thinking is kept in the field, not lost; fails_when=the field is cleared even though submitText refused the send; why_new=chat_controller_test checks the returned false, not what the screen does with it; seam=none; no_claim=none beyond protects
    testWidgets('a send refused while thinking keeps what the user typed',
        (tester) async {
      final assistant = FakeVoiceAssistant()..hold = true;
      await _pumpChat(tester, language: AppLanguage.english, assistant: assistant);
      final l10n = _l10n(AppLanguage.english);

      await _ask(tester, AppLanguage.english, 'first question');
      expect(find.text(l10n.micThinking), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'second question');
      await tester.tap(find.byTooltip(l10n.chatSend));
      await tester.pump();

      expect(assistant.asked, ['first question'], reason: 'second was refused');
      expect(find.widgetWithText(TextField, 'second question'), findsOneWidget);

      // Once the answer is in, the same text can be sent.
      assistant.release();
      await tester.pump();
      await _settle(tester);
      await tester.tap(find.byTooltip(l10n.chatSend));
      await tester.pump();
      expect(assistant.asked, ['first question', 'second question']);
    });

    testWidgets('a clip that cannot play hides replay but keeps the answer',
        (tester) async {
      final player = FakeAnswerPlayer()..playResult = false;
      await _pumpChat(tester, language: AppLanguage.english, player: player);
      await _ask(tester, AppLanguage.english, 'What is the price of paddy today?');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('₹2,090 per quintal'), findsOneWidget);
      expect(find.byTooltip(_l10n(AppLanguage.english).chatReplay), findsNothing);
      expect(find.byTooltip(_l10n(AppLanguage.english).chatStopReplay), findsNothing);
      expect(find.text(_l10n(AppLanguage.english).micIdle), findsOneWidget);
    });

    for (final hasVoice in [false, true]) {
      testWidgets(
          hasVoice
              ? 'an answer a voice read aloud has no text-only note'
              : 'an answer no voice can read says it is text only',
          (tester) async {
        final l10n = _l10n(AppLanguage.hindi);
        await _pumpChat(
          tester,
          language: AppLanguage.hindi,
          assistant: const _ReadAloudAssistant(AppLanguage.hindi),
          speaker: FakeAnswerSpeaker()..hasVoice = hasVoice,
        );
        await _ask(tester, AppLanguage.hindi, 'कुछ भी');
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('जवाब'), findsOneWidget);
        expect(
          find.text(l10n.chatNoVoice('हिन्दी')),
          hasVoice ? findsNothing : findsOneWidget,
        );
        expect(
          find.byTooltip(l10n.chatReplay),
          hasVoice ? findsOneWidget : findsNothing,
        );
      });
    }

    // The note names the language that had no voice, in a name its reader can
    // read: English in the English app, the language's own script otherwise.
    for (final language in AppLanguage.values) {
      testWidgets('${language.englishName}: the text-only note names it',
          (tester) async {
        await _pumpChat(
          tester,
          language: language,
          assistant: _ReadAloudAssistant(language),
          speaker: FakeAnswerSpeaker()..hasVoice = false,
        );
        await _ask(tester, language, 'q');
        await tester.pump(const Duration(milliseconds: 300));

        final name = language == AppLanguage.english
            ? language.englishName
            : language.nativeName;
        final note = _l10n(language).chatNoVoice(name);
        expect(find.text(note), findsOneWidget);
        expect(note, contains(name));
      });
    }

    testWidgets('an assistant failure shows the localized error text',
        (tester) async {
      final assistant = FakeVoiceAssistant()..fail = true;
      await _pumpChat(tester, language: AppLanguage.hindi, assistant: assistant);
      await _ask(tester, AppLanguage.hindi, 'कुछ भी');

      expect(find.text(_l10n(AppLanguage.hindi).chatError), findsOneWidget);
    });
  });

  group('mic', () {
    testWidgets('its caption and screen-reader label follow every state',
        (tester) async {
      final assistant = FakeVoiceAssistant()..hold = true;
      final player = FakeAnswerPlayer()..hold = true;
      await _pumpChat(
        tester,
        language: AppLanguage.english,
        assistant: assistant,
        player: player,
        reduceMotion: true, // static icons: pumpAndSettle can finish
      );
      final l10n = _l10n(AppLanguage.english);

      Finder micLabel(String label) => find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == label &&
            (w.properties.button ?? false),
      );

      expect(micLabel(l10n.micIdle), findsOneWidget);
      expect(findAppIcon(AppIcons.voiceChat), findsOneWidget);

      await tester.tap(find.byType(MicButton));
      await tester.pumpAndSettle();
      expect(micLabel(l10n.micListening), findsOneWidget);
      expect(find.text(l10n.micListening), findsOneWidget);
      expect(find.byIcon(Icons.graphic_eq), findsOneWidget);

      await tester.tap(find.byType(MicButton)); // stop listening early
      await tester.pumpAndSettle();
      expect(micLabel(l10n.micThinking), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);

      assistant.release();
      await tester.pumpAndSettle();
      expect(micLabel(l10n.micSpeaking), findsOneWidget);
      expect(find.byIcon(Icons.volume_up), findsOneWidget);

      player.finish();
      await tester.pumpAndSettle();
      expect(micLabel(l10n.micIdle), findsOneWidget);
      expect(findAppIcon(AppIcons.voiceChat), findsOneWidget);
    });

    testWidgets('a screen reader can activate it: label plus a tap action',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpChat(tester, language: AppLanguage.english, reduceMotion: true);
      final l10n = _l10n(AppLanguage.english);

      final data = tester.getSemantics(find.byType(MicButton)).getSemanticsData();
      expect(data.label, l10n.micIdle);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      // Activating it through accessibility starts listening, like a touch.
      tester.semantics.performAction(
        // The caption under the mic repeats the label; only the mic taps.
        find.semantics.byPredicate(
          (node) =>
              node.label == l10n.micIdle &&
              node.getSemanticsData().hasAction(SemanticsAction.tap),
        ),
        SemanticsAction.tap,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.micListening), findsOneWidget);
      handle.dispose();
    });

    testWidgets('animates while listening', (tester) async {
      await _pumpChat(tester, language: AppLanguage.english);
      await tester.tap(find.byType(MicButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'ring loops');
    });

    testWidgets('reduce motion: nothing keeps animating while listening',
        (tester) async {
      await _pumpChat(tester, language: AppLanguage.english, reduceMotion: true);
      await tester.tap(find.byType(MicButton));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('large text', () {
    for (final language in reviewedLanguages) {
      testWidgets('${language.englishName} at 200% does not overflow',
          (tester) async {
        await _pumpChat(tester, language: language, textScale: 2.0);
        expect(tester.takeException(), isNull, reason: 'first open');

        await _ask(tester, language, 'hello there'); // reply with three chips
        expect(tester.takeException(), isNull, reason: 'unknown reply');

        // At 200% the reply is taller than the screen: scroll to a chip first,
        // or the tap lands off-screen and the answer is never asked.
        await tester.ensureVisible(find.byType(SuggestionChip).first);
        await tester.pump();
        await tester.tap(find.byType(SuggestionChip).first);
        await tester.pump();
        await tester.pump();
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: 'answer with replay');
        expect(
          find.byTooltip(_l10n(language).chatReplay),
          findsOneWidget,
          reason: 'the tapped example was asked and answered',
        );
      });
    }
  });
}
