import 'dart:async';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';

/// Assistant whose replies the test controls. By default it answers at once
/// with a clip; with [hold] set it waits until [release] is called.
class FakeVoiceAssistant implements VoiceAssistant {
  final asked = <String>[];
  final _held = <(String, Completer<VoiceAnswer>)>[];

  bool hold = false;
  bool fail = false;
  String? clipAsset = 'assets/audio/fake.wav';

  @override
  List<String> exampleQuestions(AppLanguage language) => [
    'question one',
    'question two',
    'question three',
  ];

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) {
    asked.add(question);
    if (fail) return Future.error(StateError('assistant failed'));
    final answer = VoiceAnswer(text: 'answer to $question', clipAsset: clipAsset);
    if (!hold) return Future.value(answer);
    final completer = Completer<VoiceAnswer>();
    _held.add((question, completer));
    return completer.future;
  }

  /// Answers the oldest held question.
  void release() {
    final (question, completer) = _held.removeAt(0);
    completer.complete(
      VoiceAnswer(text: 'answer to $question', clipAsset: clipAsset),
    );
  }
}

/// Player that records what was played. With [hold] set, a clip "plays" until
/// [finish] or [stop].
class FakeAnswerPlayer implements AnswerPlayer {
  final played = <String>[];
  int stops = 0;
  bool hold = false;
  bool playResult = true;
  Completer<bool>? _current;

  /// Like the real player, a new clip cuts off the one still playing.
  @override
  Future<bool> play(String asset) {
    _cut();
    played.add(asset);
    if (!hold) return Future.value(playResult);
    _current = Completer<bool>();
    return _current!.future;
  }

  /// The clip reaches its end.
  void finish() {
    final current = _current;
    _current = null;
    current?.complete(playResult);
  }

  void _cut() {
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete(true);
  }

  @override
  Future<void> stop() async {
    stops++;
    _cut();
  }

  @override
  Future<void> dispose() async {}
}

/// Speaker that reads at once, or reports that the phone has no [hasVoice].
class FakeAnswerSpeaker implements AnswerSpeaker {
  final spoken = <(String, AppLanguage)>[];
  bool hasVoice = true;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    spoken.add((text, language));
    return hasVoice;
  }

  @override
  Future<void> stop() async {}
}
