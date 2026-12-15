// Value: protects=the recording timer and its tap-to-stop hint show while sound is recorded, count the seconds, and go when the recording ends; fails_when=the timer does not run, stays after the recording ends, or does not start again from zero; why_new=voice_recording_test checks the controller only, and chat_screen_test never records; seam=fake recorder; no_claim=a real microphone (checked on a device)
import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/chat/voice_recorder.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/mic_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceRecorderProvider.overrideWithValue(recorder),
        voiceAssistantProvider.overrideWithValue(assistant ?? _Assistant()),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
        answerSpeakerProvider.overrideWithValue(FakeAnswerSpeaker()),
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
}
