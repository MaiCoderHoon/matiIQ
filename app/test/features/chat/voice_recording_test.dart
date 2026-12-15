import 'dart:async';
import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/chat/voice_recorder.dart';
import 'package:bhoomiiq/shared/widgets/mic_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Recorder implements VoiceRecorder {
  bool allowed = true;
  Uint8List? sound = Uint8List(50);
  Completer<void>? asking;
  final calls = <String>[];

  @override
  Future<bool> start() async {
    calls.add('start');
    await asking?.future;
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

class _Assistant implements SpokenAssistant {
  final sounds = <Uint8List>[];
  VoiceProblem? problem;

  static const _answer = VoiceAnswer(
    text: 'Paddy is ₹2,090.',
    heard: 'price of paddy',
    readAloudIn: AppLanguage.english,
  );

  @override
  List<String> exampleQuestions(AppLanguage language) => ['example'];

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async =>
      const VoiceAnswer(text: 'typed', readAloudIn: AppLanguage.english);

  @override
  Future<VoiceAnswer> askAloud(Uint8List wav, AppLanguage language) async {
    sounds.add(wav);
    if (problem case final problem?) throw VoiceException(problem);
    return _answer;
  }
}

class _Speaker implements AnswerSpeaker {
  final spoken = <(String, AppLanguage)>[];
  bool hasVoice = true;
  int stops = 0;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    spoken.add((text, language));
    return hasVoice;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Recorder recorder;
  late _Assistant assistant;
  late _Speaker speaker;
  late ProviderContainer container;
  late ProviderSubscription<ChatState> open;

  void start({Duration longest = const Duration(hours: 1)}) {
    container = ProviderContainer(
      overrides: [
        voiceRecorderProvider.overrideWithValue(recorder),
        voiceAssistantProvider.overrideWithValue(assistant),
        answerSpeakerProvider.overrideWithValue(speaker),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
        longestQuestionProvider.overrideWithValue(longest),
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
      ],
    );
    addTearDown(container.dispose);
    open = container.listen(chatControllerProvider, (_, _) {});
  }

  ChatState chat() => container.read(chatControllerProvider);
  ChatController controller() =>
      container.read(chatControllerProvider.notifier);

  setUp(() {
    recorder = _Recorder();
    assistant = _Assistant();
    speaker = _Speaker();
  });

  test('a question is recorded, sent, shown and answered aloud', () async {
    start();
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().mic, MicState.listening);
    expect(chat().messages, isEmpty);

    controller().tapMic();
    expect(chat().mic, MicState.thinking);
    await pumpEventQueue();

    expect(recorder.calls, ['start', 'stop']);
    expect(assistant.sounds, [recorder.sound]);
    expect(chat().messages.map((m) => (m.role, m.text)), [
      (ChatRole.user, 'price of paddy'),
      (ChatRole.assistant, 'Paddy is ₹2,090.'),
    ]);
    expect(speaker.spoken, [('Paddy is ₹2,090.', AppLanguage.english)]);
    expect(chat().mic, MicState.idle);

    controller().replay(chat().messages.last.id);
    await pumpEventQueue();
    expect(speaker.spoken, hasLength(2));
  });

  test('a long question is ended by itself', () async {
    start(longest: Duration.zero);
    controller().tapMic();
    await pumpEventQueue();
    expect(recorder.calls, ['start', 'stop']);
    expect(chat().messages, hasLength(2));
  });

  test('a blocked microphone says so and can be tried again', () async {
    recorder.allowed = false;
    start();
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().messages.single.problem, VoiceProblem.micBlocked);
    expect(chat().mic, MicState.idle);
    expect(assistant.sounds, isEmpty);
  });

  test('the timer runs only while sound is really being recorded', () async {
    recorder.asking = Completer();
    start();
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().mic, MicState.listening);
    expect(chat().recording, isFalse, reason: 'still asking for the mic');

    recorder.asking!.complete();
    await pumpEventQueue();
    expect(chat().recording, isTrue);

    controller().tapMic();
    expect(chat().recording, isFalse);
    expect(chat().mic, MicState.thinking);
    await pumpEventQueue();
    expect(chat().recording, isFalse);
  });

  test('a long question is not still timed once it has ended', () async {
    start(longest: Duration.zero);
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().recording, isFalse);
  });

  test('a recording too short to hold words is not sent', () async {
    recorder.sound = null;
    start();
    controller().tapMic();
    await pumpEventQueue();
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().messages.single.problem, VoiceProblem.notHeard);
    expect(assistant.sounds, isEmpty);
  });

  test('the reason a question failed is kept', () async {
    assistant.problem = VoiceProblem.voiceDown;
    start();
    controller().tapMic();
    await pumpEventQueue();
    controller().tapMic();
    await pumpEventQueue();
    expect(chat().messages.single.problem, VoiceProblem.voiceDown);
    expect(chat().mic, MicState.idle);
  });

  test('tapping while the phone still asks for the mic calls it off', () async {
    recorder.asking = Completer();
    start();
    controller().tapMic();
    await pumpEventQueue();
    controller().tapMic();
    expect(chat().mic, MicState.idle);
    recorder.asking!.complete();
    await pumpEventQueue();
    expect(recorder.calls, ['start', 'cancel']);
    expect(chat().mic, MicState.idle);
    expect(chat().messages, isEmpty);
  });

  test('leaving the chat stops the recording and the voice', () async {
    start();
    controller().tapMic();
    await pumpEventQueue();
    open.close();
    await pumpEventQueue();
    expect(recorder.calls, ['start', 'cancel']);
    expect(speaker.stops, greaterThan(0));
    expect(assistant.sounds, isEmpty);
  });

  test('with no voice on the phone the answer stays as text', () async {
    speaker.hasVoice = false;
    start();
    controller().submitText('hello');
    await pumpEventQueue();
    expect(chat().messages.last.text, 'typed');
    expect(chat().messages.last.hasSound, isFalse);
    expect(
      chat().messages.last.noVoiceIn,
      AppLanguage.english,
      reason: 'the screen says which language had no voice',
    );
  });

  test('a voice that works leaves no note and keeps the replay', () async {
    start();
    controller().submitText('hello');
    await pumpEventQueue();
    expect(chat().messages.last.hasSound, isTrue);
    expect(chat().messages.last.noVoiceIn, isNull);
  });

  test('a WAV file says what is in it', () {
    final wav = wavFile(Uint8List.fromList([1, 2, 3, 4]));
    final data = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 16)), 'WAVEfmt ');
    expect(data.getUint32(4, Endian.little), wav.length - 8);
    expect(data.getUint32(24, Endian.little), 16000);
    expect(data.getUint32(40, Endian.little), 4);
    expect(wav.sublist(44), [1, 2, 3, 4]);
  });
}
