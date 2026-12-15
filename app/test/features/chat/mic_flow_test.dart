// Value: protects=the recording timer and its hint, the retry button after "not heard", the settings button on a blocked microphone, and the language code sent to /chat/voice for each of the six languages; fails_when=the timer does not run or stays after the recording ends, a button shows on an older failure or is missing on the newest, the typed field disappears, or /chat/voice is sent a language other than the selected one; why_new=voice_recording_test checks the controller only, and chat_screen_test never records; seam=fake recorder, fake settings opener, FakeBackend for the server; no_claim=a real microphone or the phone's settings page (checked on a device)
import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/api_voice_assistant.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/chat/voice_recorder.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/mic_button.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';
import 'fakes.dart';

class _Recorder implements VoiceRecorder {
  bool allowed = true;

  /// What [stop] returns; null is a recording too short to hold words.
  Uint8List? sound = Uint8List(50);
  final calls = <String>[];

  @override
  Future<bool> start() async {
    calls.add('start');
    return allowed;
  }

  @override
  Future<Uint8List?> stop() async {
    calls.add('stop');
    return sound;
  }

  @override
  Future<void> cancel() async => calls.add('cancel');

  @override
  Future<void> dispose() async {}
}

/// Hears a question and answers it, or fails the way the server would.
class _Assistant implements SpokenAssistant {
  VoiceProblem? problem;

  @override
  List<String> exampleQuestions(AppLanguage language) => ['example'];

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async =>
      const VoiceAnswer(text: 'typed');

  @override
  Future<VoiceAnswer> askAloud(Uint8List wav, AppLanguage language) async {
    if (problem case final problem?) throw VoiceException(problem);
    return const VoiceAnswer(text: 'the answer', heard: 'the question');
  }
}

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<void> _pump(
  WidgetTester tester, {
  required _Recorder recorder,
  VoiceAssistant? assistant,
  AppLanguage language = AppLanguage.english,
  Future<bool> Function()? openSettings,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // A fresh chat, even when a test pumps several languages in turn.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceRecorderProvider.overrideWithValue(recorder),
        voiceAssistantProvider.overrideWithValue(assistant ?? _Assistant()),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
        answerSpeakerProvider.overrideWithValue(FakeAnswerSpeaker()),
        appSettingsOpenerProvider.overrideWithValue(
          openSettings ?? () async => true,
        ),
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
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ChatScreen(),
      ),
    ),
  );
  await tester.pump();
}

/// Lets a new bubble enter and the list scroll down to it. The mic animates
/// for ever while it listens, so `pumpAndSettle` cannot be used.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  // A tall bubble can overshoot the end of the list; it settles back.
  await tester.pump(const Duration(seconds: 1));
}

/// The mic's own button, found by what it is rather than by its label, which
/// changes with its state.
Finder _mic() => find.byType(MicButton);

void main() {
  late _Recorder recorder;

  setUp(() => recorder = _Recorder());

  group('recording timer', () {
    testWidgets('runs while recording, with a hint that a tap stops it', (
      tester,
    ) async {
      await _pump(tester, recorder: recorder);
      final l10n = _l10n(AppLanguage.english);
      expect(find.text(l10n.micTapToStop), findsNothing);

      await tester.tap(_mic());
      await tester.pump();
      expect(find.text('0:00 / 0:20'), findsOneWidget);
      expect(find.text(l10n.micTapToStop), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('0:03 / 0:20'), findsOneWidget);
      await tester.pump(const Duration(seconds: 16));
      expect(find.text('0:19 / 0:20'), findsOneWidget);

      // At the longest question the recording ends by itself.
      await tester.pump(const Duration(seconds: 1));
      await _settle(tester);
      expect(find.textContaining(' / 0:20'), findsNothing);
      expect(recorder.calls, ['start', 'stop']);
    });

    testWidgets('is gone once the recording ends', (tester) async {
      await _pump(tester, recorder: recorder);
      await tester.tap(_mic());
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('0:02 / 0:20'), findsOneWidget);

      await tester.tap(_mic());
      await _settle(tester);
      expect(find.textContaining(' / 0:20'), findsNothing);
      expect(find.text(_l10n(AppLanguage.english).micTapToStop), findsNothing);
    });

    testWidgets('fits at 200% text in every language', (tester) async {
      for (final language in AppLanguage.values) {
        await _pump(
          tester,
          recorder: _Recorder(),
          language: language,
          textScale: 2,
        );
        await tester.tap(_mic());
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('0:01 / 0:20'), findsOneWidget);
        expect(find.text(_l10n(language).micTapToStop), findsOneWidget);
        expect(tester.takeException(), isNull, reason: language.englishName);
      }
    });

    testWidgets('starts again from zero in the next recording', (tester) async {
      await _pump(tester, recorder: recorder);
      await tester.tap(_mic());
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(_mic());
      await _settle(tester);

      await tester.tap(_mic());
      await tester.pump();
      expect(find.text('0:00 / 0:20'), findsOneWidget);
    });
  });

  group('not heard', () {
    testWidgets('offers to record again and keeps typing available', (
      tester,
    ) async {
      recorder.sound = null;
      await _pump(tester, recorder: recorder);
      final l10n = _l10n(AppLanguage.english);

      await tester.tap(_mic());
      await tester.pump();
      await tester.tap(_mic());
      await _settle(tester);

      expect(find.text(l10n.chatNotHeard), findsOneWidget);
      expect(find.text(l10n.chatTryAgain), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byTooltip(l10n.chatSend), findsOneWidget);

      await tester.tap(find.text(l10n.chatTryAgain));
      await tester.pump();
      expect(recorder.calls, [
        'start',
        'stop',
        'start',
      ], reason: 'a new recording began');
      expect(find.text('0:00 / 0:20'), findsOneWidget);
      expect(
        find.text(l10n.chatTryAgain),
        findsNothing,
        reason: 'not while it is recording',
      );
    });

    testWidgets('only the newest failure has the button', (tester) async {
      recorder.sound = null;
      await _pump(tester, recorder: recorder);
      final l10n = _l10n(AppLanguage.english);

      for (var i = 0; i < 2; i++) {
        await tester.tap(i == 0 ? _mic() : find.text(l10n.chatTryAgain));
        await tester.pump();
        await tester.tap(_mic());
        await _settle(tester);
      }

      // Both failures are in the list, though the older has scrolled away.
      expect(
        find.text(l10n.chatNotHeard, skipOffstage: false),
        findsNWidgets(2),
      );
      expect(find.text(l10n.chatTryAgain, skipOffstage: false), findsOneWidget);
    });

    testWidgets('the button fits at 200% text in every language', (
      tester,
    ) async {
      for (final language in AppLanguage.values) {
        recorder.sound = null;
        await _pump(
          tester,
          recorder: recorder,
          language: language,
          textScale: 2,
        );
        await tester.tap(_mic());
        await tester.pump();
        await tester.tap(_mic());
        await _settle(tester);

        expect(find.text(_l10n(language).chatTryAgain), findsOneWidget);
        expect(tester.takeException(), isNull, reason: language.englishName);
        final size = tester.getSize(
          find.ancestor(
            of: find.text(_l10n(language).chatTryAgain),
            matching: find.byType(FilledButton),
          ),
        );
        expect(
          size.height,
          greaterThanOrEqualTo(56),
          reason: '${language.englishName}: a 56dp touch target',
        );
      }
    });
  });

  group('blocked microphone', () {
    testWidgets('has a button that opens the phone settings', (tester) async {
      recorder.allowed = false;
      var opened = 0;
      await _pump(
        tester,
        recorder: recorder,
        openSettings: () async {
          opened++;
          return true;
        },
      );
      final l10n = _l10n(AppLanguage.english);

      await tester.tap(_mic());
      await _settle(tester);

      expect(find.text(l10n.chatMicBlocked), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(l10n.chatTryAgain), findsNothing);

      await tester.tap(find.text(l10n.chatOpenSettings));
      await tester.pump();
      expect(opened, 1);
    });

    testWidgets('a phone that cannot open settings does not break the chat', (
      tester,
    ) async {
      recorder.allowed = false;
      await _pump(
        tester,
        recorder: recorder,
        openSettings: () async => throw StateError('no settings page'),
      );
      await tester.tap(_mic());
      await _settle(tester);

      await tester.tap(find.text(_l10n(AppLanguage.english).chatOpenSettings));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('other failures have no settings button', (tester) async {
      await _pump(
        tester,
        recorder: recorder,
        assistant: _Assistant()..problem = VoiceProblem.voiceDown,
      );
      await tester.tap(_mic());
      await tester.pump();
      await tester.tap(_mic());
      await _settle(tester);

      final l10n = _l10n(AppLanguage.english);
      expect(find.text(l10n.chatVoiceDown), findsOneWidget);
      expect(find.text(l10n.chatOpenSettings), findsNothing);
      expect(find.text(l10n.chatTryAgain), findsNothing);
    });
  });

  group('language sent to /chat/voice', () {
    for (final language in AppLanguage.values) {
      test('${language.englishName}: the selected language is sent', () async {
        final backend = FakeBackend()..fixture('/chat/voice', 'chat_voice');
        final speaker = FakeAnswerSpeaker();
        final container = ProviderContainer(
          overrides: [
            voiceRecorderProvider.overrideWithValue(recorder),
            voiceAssistantProvider.overrideWithValue(
              ApiVoiceAssistant(backend.client),
            ),
            answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
            answerSpeakerProvider.overrideWithValue(speaker),
            selectedLanguageProvider.overrideWith((ref) => language),
          ],
        );
        addTearDown(container.dispose);
        container.listen(chatControllerProvider, (_, _) {});
        final controller = container.read(chatControllerProvider.notifier);

        controller.tapMic();
        await pumpEventQueue();
        controller.tapMic();
        await pumpEventQueue();

        final request = backend.requests.singleWhere(
          (r) => r.path == '/chat/voice',
        );
        final form = request.data as FormData;
        final fields = {for (final f in form.fields) f.key: f.value};
        expect(fields['language'], language.code);
        expect(form.files.single.key, 'audio');
        expect(container.read(chatControllerProvider).messages, hasLength(2));
      });
    }

    test('the six languages each have their own code', () {
      expect(AppLanguage.values.map((l) => l.code).toSet(), hasLength(6));
      expect(AppLanguage.values.map((l) => l.code).toSet(), {
        'en',
        'hi',
        'or',
        'bn',
        'te',
        'mr',
      });
    });
  });

  group('across a whole visit', () {
    testWidgets('a mic that is allowed later works, and the old button goes', (
      tester,
    ) async {
      final recorder = _Recorder()..allowed = false;
      await _pump(tester, recorder: recorder);
      final l10n = _l10n(AppLanguage.english);
      await tester.tap(_mic());
      await _settle(tester);
      expect(find.text(l10n.chatOpenSettings), findsOneWidget);

      recorder.allowed = true;
      await tester.tap(_mic());
      await tester.pump();
      expect(find.text('0:00 / 0:20'), findsOneWidget);
      await tester.tap(_mic());
      await _settle(tester);

      expect(find.text('the answer'), findsOneWidget);
      expect(
        find.text(l10n.chatOpenSettings, skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('leaving the chat mid-recording cancels it', (tester) async {
      await _pump(tester, recorder: recorder);
      await tester.tap(_mic());
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('0:02 / 0:20'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
      expect(recorder.calls, ['start', 'cancel']);
    });
  });
}
