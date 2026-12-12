import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/app_language.dart';
import '../../shared/widgets/mic_button.dart' show MicState;
import '../sell_smart/mandi_repository.dart' show Crop;
import 'voice_assistant.dart';

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    this.text = '',
    this.clipAsset,
    this.suggestions = const [],
    this.isError = false,
    this.verdictCrop,
  });

  final int id;
  final ChatRole role;
  final String text;

  /// Clip to replay, or null when there is none or it could not be played.
  final String? clipAsset;
  final List<String> suggestions;

  /// The assistant failed; the screen shows its own localized error text.
  final bool isError;

  /// The crop whose verdict card goes under this answer, or null for none.
  final Crop? verdictCrop;

  /// Every field is copied by hand, so a new field must be added here too, or
  /// it is lost when a clip cannot play (see the clip-failure chat test).
  ChatMessage withoutClip() => ChatMessage(
    id: id,
    role: role,
    text: text,
    suggestions: suggestions,
    isError: isError,
    verdictCrop: verdictCrop,
  );
}

class ChatState {
  const ChatState({
    this.messages = const [],
    this.mic = MicState.idle,
    this.speakingMessageId,
  });

  final List<ChatMessage> messages;
  final MicState mic;

  /// The answer whose clip is playing, while [mic] is speaking.
  final int? speakingMessageId;

  ChatState copyWith({
    List<ChatMessage>? messages,
    MicState? mic,
    int? Function()? speakingMessageId,
  }) => ChatState(
    messages: messages ?? this.messages,
    mic: mic ?? this.mic,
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

final voiceAssistantProvider = Provider<VoiceAssistant>(
  (ref) => const ScriptedVoiceAssistant(),
);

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
    NotifierProvider.autoDispose<ChatController, ChatState>(
      ChatController.new,
    );

class ChatController extends AutoDisposeNotifier<ChatState> {
  late AnswerPlayer _player;

  /// Bumped by every action that starts or cancels work, and on dispose. A
  /// pending answer or clip that finds a newer token drops its result.
  int _token = 0;
  int _nextId = 0;
  int _demoIndex = 0;
  Timer? _listenTimer;

  @override
  ChatState build() {
    _player = ref.read(answerPlayerProvider);
    ref.onDispose(() {
      _token++;
      _listenTimer?.cancel();
      unawaited(_player.stop());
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
    final clip = state.messages[index].clipAsset;
    if (clip == null) return;
    unawaited(_play(state.messages[index], ++_token));
  }

  void _startListening() {
    _haptic();
    state = state.copyWith(mic: MicState.listening);
    _listenTimer = Timer(ref.read(listeningDurationProvider), _finishListening);
  }

  void _finishListening() {
    _listenTimer?.cancel();
    _haptic();
    final questions = ref.read(voiceAssistantProvider).exampleQuestions(
      _language,
    );
    // Nothing is recorded: the demo "hears" the next scripted question.
    final heard = questions[_demoIndex++ % questions.length];
    unawaited(_ask(heard));
  }

  void _stopSpeaking() {
    _token++;
    unawaited(_player.stop());
    state = state.copyWith(mic: MicState.idle, speakingMessageId: () => null);
  }

  void _addMessage(ChatMessage message) {
    state = state.copyWith(messages: [...state.messages, message]);
  }

  Future<void> _ask(String text) async {
    _listenTimer?.cancel();
    final token = ++_token;
    unawaited(_player.stop());
    _addMessage(ChatMessage(id: _nextId++, role: ChatRole.user, text: text));
    state = state.copyWith(mic: MicState.thinking, speakingMessageId: () => null);

    ChatMessage reply;
    try {
      final answer = await ref.read(voiceAssistantProvider).ask(text, _language);
      reply = ChatMessage(
        id: _nextId++,
        role: ChatRole.assistant,
        text: answer.text,
        clipAsset: answer.clipAsset,
        suggestions: answer.suggestions,
        verdictCrop: answer.verdictCrop,
      );
    } catch (_) {
      reply = ChatMessage(
        id: _nextId++,
        role: ChatRole.assistant,
        isError: true,
      );
    }
    if (token != _token) return;

    _addMessage(reply);
    _haptic();
    if (reply.clipAsset == null) {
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
    final played = await _player.play(message.clipAsset!);
    if (token != _token) return;

    state = state.copyWith(
      mic: MicState.idle,
      speakingMessageId: () => null,
      // A clip that could not play loses its replay button; the text stays.
      messages: played
          ? null
          : [
              for (final m in state.messages)
                if (m.id == message.id) m.withoutClip() else m,
            ],
    );
  }
}
