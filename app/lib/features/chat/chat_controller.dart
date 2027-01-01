import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';
import '../../core/places.dart';
import '../../shared/widgets/mic_button.dart' show MicState;
import '../sell_smart/mandi_repository.dart' show Crop;
import 'answer_speaker.dart';
import 'api_voice_assistant.dart';
import 'saved_answers.dart';
import 'voice_assistant.dart';
import 'voice_recorder.dart';

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    this.text = '',
    this.clipAsset,
    this.suggestions = const [],
    this.problem,
    this.verdictCrop,
    this.readAloudIn,
    this.noVoiceIn,
  });

  final int id;
  final ChatRole role;
  final String text;

  /// Clip to replay, or null when there is none or it could not be played.
  final String? clipAsset;
  final List<String> suggestions;

  /// The assistant failed; the screen shows its own localized text for it.
  final VoiceProblem? problem;
  bool get isError => problem != null;

  /// The crop whose verdict card goes under this answer, or null for none.
  final Crop? verdictCrop;

  /// The language the phone reads [text] aloud in, when there is no clip.
  final AppLanguage? readAloudIn;

  /// Set when neither the server nor the phone had a voice to read [text]
  /// aloud in this language, so the screen says the answer is text only.
  final AppLanguage? noVoiceIn;

  /// Whether the answer can be heard again.
  bool get hasSound => clipAsset != null || readAloudIn != null;

  /// The same answer once its sound has turned out not to work. Every field is copied by hand, so a new field must be added here too, or
  /// it is lost when a clip cannot play (see the clip-failure chat test).
  ChatMessage withoutSound({AppLanguage? noVoiceIn}) => ChatMessage(
    id: id,
    role: role,
    text: text,
    suggestions: suggestions,
    problem: problem,
    verdictCrop: verdictCrop,
    noVoiceIn: noVoiceIn,
  );
}

class ChatState {
  const ChatState({
    this.messages = const [],
    this.mic = MicState.idle,
    this.speakingMessageId,
    this.recording = false,
  });

  final List<ChatMessage> messages;
  final MicState mic;

  /// Sound is really being recorded, so the screen can show how long. False
  /// while the phone still asks for the microphone, and in demo mode.
  final bool recording;

  /// The answer whose clip is playing, while [mic] is speaking.
  final int? speakingMessageId;

  ChatState copyWith({
    List<ChatMessage>? messages,
    MicState? mic,
    int? Function()? speakingMessageId,
    bool? recording,
  }) => ChatState(
    messages: messages ?? this.messages,
    mic: mic ?? this.mic,
    recording: recording ?? this.recording,
    speakingMessageId: speakingMessageId != null
        ? speakingMessageId()
        : this.speakingMessageId,
  );
}

/// Plays answer clips. Implementations must never throw: a clip that cannot
/// be played is reported with `false` and the chat carries on as text only.
abstract interface class AnswerPlayer {
  /// Plays [asset] to the end, cutting off any clip that is still playing.
  /// Returns false when it could not be played. Also returns when [stop] cuts
  /// it short.
  Future<bool> play(String asset);
  Future<void> stop();
  Future<void> dispose();
}

class JustAudioAnswerPlayer implements AnswerPlayer {
  AudioPlayer? _player;

  @override
  Future<bool> play(String asset) async {
    try {
      final player = _player ??= AudioPlayer();
      // just_audio keeps `playing` true after a clip ends, and `play()` then
      // returns at once. Stopping first makes every clip play to its end, and
      // cuts a clip that is still playing.
      await player.stop();
      await player.setAsset(asset);
      await player.play();
      return true;
    } catch (error) {
      // Missing asset, or no audio plugin on this platform (Windows desktop).
      debugPrint('AnswerPlayer: could not play $asset: $error');
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}

final voiceAssistantProvider = Provider<VoiceAssistant>((ref) {
  final api = ref.watch(apiClientProvider);
  if (api == null) return const ScriptedVoiceAssistant();
  final place = ref.watch(farmerPlaceProvider);
  return OfflineReadyAssistant(
    ApiVoiceAssistant(api, place: place.query),
    SavedAnswers(ref.watch(lastKnownCacheProvider), place: place),
  );
});

final answerPlayerProvider = Provider<AnswerPlayer>((ref) {
  final player = JustAudioAnswerPlayer();
  ref.onDispose(player.dispose);
  return player;
});

/// How long the mic shows "listening" before the scripted question is heard.
final listeningDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 1600),
);

final chatControllerProvider =
    NotifierProvider.autoDispose<ChatController, ChatState>(ChatController.new);

class ChatController extends AutoDisposeNotifier<ChatState> {
  late AnswerPlayer _player;
  late AnswerSpeaker _speaker;

  /// Null in demo mode, where the mic only pretends to listen.
  VoiceRecorder? _recorder;

  /// True from the moment sound is really being recorded.
  bool _recording = false;

  /// Bumped by every action that starts or cancels work, and on dispose. A
  /// pending answer or clip that finds a newer token drops its result.
  int _token = 0;
  int _nextId = 0;
  int _demoIndex = 0;
  Timer? _listenTimer;

  @override
  ChatState build() {
    _player = ref.read(answerPlayerProvider);
    _speaker = ref.read(answerSpeakerProvider);
    _recorder = ref.read(voiceRecorderProvider);
    ref.onDispose(() {
      _token++;
      _listenTimer?.cancel();
      _silence();
      _recorder?.cancel().ignore();
    });
    return const ChatState();
  }

  AppLanguage get _language =>
      ref.read(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;

  void _haptic() => HapticFeedback.lightImpact().ignore();

  /// Mic tap: idle starts listening, listening stops early, thinking is
  /// ignored, speaking cuts the clip.
  void tapMic() {
    switch (state.mic) {
      case MicState.idle:
        _startListening();
      case MicState.listening:
        _finishListening();
      case MicState.thinking:
        return;
      case MicState.speaking:
        _stopSpeaking();
    }
  }

  /// Sends a typed question or a tapped example. Returns false when it was
  /// ignored (blank, or the assistant is listening or thinking), so the
  /// screen keeps what the user typed.
  bool submitText(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return false;
    if (state.mic == MicState.listening || state.mic == MicState.thinking) {
      return false;
    }
    unawaited(_ask(text));
    return true;
  }

  /// Plays the clip of [messageId] again; while that clip is playing, stops it.
  void replay(int messageId) {
    if (state.mic == MicState.listening || state.mic == MicState.thinking) {
      return;
    }
    if (state.mic == MicState.speaking &&
        state.speakingMessageId == messageId) {
      _stopSpeaking();
      return;
    }
    final index = state.messages.indexWhere((m) => m.id == messageId);
    if (index < 0) return;
    if (!state.messages[index].hasSound) return;
    unawaited(_play(state.messages[index], ++_token));
  }

  void _startListening() {
    _haptic();
    state = state.copyWith(mic: MicState.listening);
    final recorder = _recorder;
    if (recorder != null) {
      unawaited(_startRecording(recorder));
      return;
    }
    _listenTimer = Timer(ref.read(listeningDurationProvider), _finishListening);
  }

  Future<void> _startRecording(VoiceRecorder recorder) async {
    final token = ++_token;
    VoiceProblem? problem;
    try {
      if (!await recorder.start()) problem = VoiceProblem.micBlocked;
    } catch (error) {
      debugPrint('ChatController: could not record: $error');
      problem = VoiceProblem.micBlocked;
    }
    if (token != _token) {
      // Tapped again, or left, while the phone was still asking for the mic.
      recorder.cancel().ignore();
      return;
    }
    if (problem != null) {
      _addProblem(problem);
      state = state.copyWith(mic: MicState.idle);
      return;
    }
    _recording = true;
    state = state.copyWith(recording: true);
    _listenTimer = Timer(ref.read(longestQuestionProvider), _finishListening);
  }

  Future<void> _finishRecording(VoiceRecorder recorder) async {
    final token = ++_token;
    if (!_recording) {
      state = state.copyWith(mic: MicState.idle);
      return;
    }
    _recording = false;
    state = state.copyWith(mic: MicState.thinking, recording: false);
    Uint8List? wav;
    try {
      wav = await recorder.stop();
    } catch (error) {
      debugPrint('ChatController: the recording was lost: $error');
    }
    if (token != _token) return;

    final assistant = ref.read(voiceAssistantProvider);
    await _receive(
      wav == null || assistant is! SpokenAssistant
          ? Future.error(const VoiceException(VoiceProblem.notHeard))
          : assistant.askAloud(wav, _language),
      token,
    );
  }

  void _finishListening() {
    _listenTimer?.cancel();
    _haptic();
    final recorder = _recorder;
    if (recorder != null) {
      unawaited(_finishRecording(recorder));
      return;
    }
    final questions = ref
        .read(voiceAssistantProvider)
        .exampleQuestions(_language);
    // Demo mode records nothing: it "hears" the next scripted question.
    final heard = questions[_demoIndex++ % questions.length];
    unawaited(_ask(heard));
  }

  void _stopSpeaking() {
    _token++;
    _silence();
    state = state.copyWith(mic: MicState.idle, speakingMessageId: () => null);
  }

  void _silence() {
    unawaited(_player.stop());
    unawaited(_speaker.stop());
  }

  void _addMessage(ChatMessage message) {
    state = state.copyWith(messages: [...state.messages, message]);
  }

  void _addProblem(VoiceProblem problem) => _addMessage(
    ChatMessage(id: _nextId++, role: ChatRole.assistant, problem: problem),
  );

  Future<void> _ask(String text) async {
    _listenTimer?.cancel();
    final token = ++_token;
    _silence();
    _addMessage(ChatMessage(id: _nextId++, role: ChatRole.user, text: text));
    state = state.copyWith(
      mic: MicState.thinking,
      speakingMessageId: () => null,
    );
    await _receive(
      ref.read(voiceAssistantProvider).ask(text, _language),
      token,
    );
  }

  /// Shows the [pending] answer when it comes, and plays it.
  Future<void> _receive(Future<VoiceAnswer> pending, int token) async {
    final VoiceAnswer answer;
    try {
      answer = await pending;
    } catch (error) {
      debugPrint('ChatController: no answer: $error');
      if (token != _token) return;
      _addProblem(
        error is VoiceException ? error.problem : VoiceProblem.failed,
      );
      _haptic();
      state = state.copyWith(mic: MicState.idle);
      return;
    }
    if (token != _token) return;

    final heard = answer.heard;
    if (heard != null) {
      _addMessage(ChatMessage(id: _nextId++, role: ChatRole.user, text: heard));
    }
    final reply = ChatMessage(
      id: _nextId++,
      role: ChatRole.assistant,
      text: answer.text,
      clipAsset: answer.clipAsset,
      suggestions: answer.suggestions,
      verdictCrop: answer.verdictCrop,
      readAloudIn: answer.readAloudIn,
    );
    _addMessage(reply);
    _haptic();
    if (!reply.hasSound) {
      state = state.copyWith(mic: MicState.idle);
      return;
    }
    await _play(reply, token);
  }

  Future<void> _play(ChatMessage message, int token) async {
    state = state.copyWith(
      mic: MicState.speaking,
      speakingMessageId: () => message.id,
    );
    final clip = message.clipAsset;
    final played = clip != null
        ? await _player.play(clip)
        : await _speaker.speak(message.text, message.readAloudIn!);
    if (token != _token) return;

    state = state.copyWith(
      mic: MicState.idle,
      speakingMessageId: () => null,
      // An answer that could not be heard loses its replay button; the text
      // stays.
      messages: played
          ? null
          : [
              for (final m in state.messages)
                // Only an answer with no clip was left to a voice.
                if (m.id == message.id)
                  m.withoutSound(
                    noVoiceIn: clip == null ? message.readAloudIn : null,
                  )
                else
                  m,
            ],
    );
  }
}
