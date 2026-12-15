import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart' show DioException;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';

/// Reads an answer aloud with the phone's own voice, for answers that have no
/// recorded clip. Like `AnswerPlayer`, implementations must never throw.
abstract interface class AnswerSpeaker {
  /// Reads [text] to the end. Returns false when the phone has no voice for
  /// [language]. Also returns when [stop] cuts it short.
  Future<bool> speak(String text, AppLanguage language);
  Future<void> stop();
}

class PhoneAnswerSpeaker implements AnswerSpeaker {
  FlutterTts? _tts;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    try {
      final tts = _tts ??= FlutterTts();
      final voice = '${language.code}-IN';
      // A phone with no speech engine never answers this.
      final available = await tts
          .isLanguageAvailable(voice)
          .timeout(const Duration(seconds: 5));
      if (available != true) return false;
      await tts.setLanguage(voice);
      await tts.awaitSpeakCompletion(true);
      await tts.speak(text);
      return true;
    } catch (error) {
      debugPrint('AnswerSpeaker: could not speak: $error');
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// Plays spoken audio that the server made. Like [AnswerSpeaker],
/// implementations must never throw.
abstract interface class SpeechPlayer {
  /// Plays [audio] to the end. Returns false when it could not be played.
  /// Also returns when [stop] cuts it short.
  Future<bool> play(Uint8List audio, String? contentType);
  Future<void> stop();
  Future<void> dispose();
}

class JustAudioSpeechPlayer implements SpeechPlayer {
  AudioPlayer? _player;
  int _count = 0;

  @override
  Future<bool> play(Uint8List audio, String? contentType) async {
    // Each play has its own file, so a play that is cut cannot delete the
    // file of the one that cut it.
    File? file;
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      final mime = _mime(contentType);
      if (kIsWeb) {
        await player.setAudioSource(
          AudioSource.uri(Uri.dataFromBytes(audio, mimeType: mime)),
        );
      } else {
        // A file in the app's own cache folder, because just_audio's in-memory
        // source needs a cleartext local server, which Android blocks.
        file = File(
          '${Directory.systemTemp.path}/bhoomiiq_answer_${_count++}'
          '.${_extension(mime)}',
        );
        await file.writeAsBytes(audio, flush: true);
        await player.setFilePath(file.path);
      }
      // Returns when the audio ends, or when stop cuts it.
      await player.play();
      return true;
    } catch (error) {
      debugPrint('SpeechPlayer: could not play: $error');
      return false;
    } finally {
      try {
        await file?.delete();
      } catch (_) {}
    }
  }

  static String _mime(String? contentType) {
    final type = contentType?.split(';').first.trim().toLowerCase();
    return type == null || !type.startsWith('audio/') ? 'audio/wav' : type;
  }

  static String _extension(String mime) => switch (mime) {
    'audio/mpeg' || 'audio/mp3' => 'mp3',
    'audio/ogg' || 'audio/opus' => 'ogg',
    'audio/aac' || 'audio/mp4' || 'audio/x-m4a' => 'm4a',
    _ => 'wav',
  };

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

/// Reads an answer aloud with audio the server made (`POST /chat/speak`).
/// Returns false, and never throws, when the server has no audio to give: it
/// is switched off (404, 501), failing (503), unreachable, or sent something
/// that is not audio.
class ServerAnswerSpeaker implements AnswerSpeaker {
  ServerAnswerSpeaker(
    this._api,
    this._player, {
    this.timeout = const Duration(seconds: 20),
  });

  final ApiClient _api;
  final SpeechPlayer _player;

  /// How long to wait for the audio. Short, because the phone's own voice is
  /// the fallback and the farmer is waiting.
  final Duration timeout;

  /// Bumped by every [speak] and [stop], so an older call that finds a newer
  /// number knows it was cut and plays nothing.
  int _call = 0;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    final call = ++_call;
    try {
      await _player.stop();
      final audio = await _api.postForBytes('/chat/speak', {
        'text': text,
        'language': language.code,
      }, timeout: timeout);
      // Cut while the server was still making the audio: stay silent, and
      // say it was heard so no other voice takes over.
      if (call != _call) return true;
      if (!_isAudio(audio.bytes, audio.contentType)) return false;
      final played = await _player.play(audio.bytes, audio.contentType);
      return played || call != _call;
    } catch (error) {
      debugPrint(
        'AnswerSpeaker: no server audio: '
        '${error is DioException ? (error.response?.statusCode ?? error.type) : error}',
      );
      return call != _call;
    }
  }

  static bool _isAudio(Uint8List bytes, String? contentType) {
    if (bytes.isEmpty) return false;
    final type = contentType?.toLowerCase() ?? '';
    return !type.contains('json') && !type.startsWith('text/');
  }

  @override
  Future<void> stop() async {
    _call++;
    try {
      await _player.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    _call++;
    try {
      await _player.dispose();
    } catch (_) {}
  }
}

/// Tries each speaker in turn and stops at the first that can read the
/// answer, so the server's voice comes first and the phone's is the fallback.
class CompositeAnswerSpeaker implements AnswerSpeaker {
  CompositeAnswerSpeaker(this._speakers);

  final List<AnswerSpeaker> _speakers;

  /// Bumped by every [speak] and [stop]. A call that was cut must not go on
  /// to the next speaker.
  int _call = 0;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    final call = ++_call;
    for (final speaker in _speakers) {
      bool spoken;
      try {
        spoken = await speaker.speak(text, language);
      } catch (error) {
        debugPrint('AnswerSpeaker: $speaker failed: $error');
        spoken = false;
      }
      if (spoken || call != _call) return true;
    }
    return false;
  }

  @override
  Future<void> stop() async {
    _call++;
    for (final speaker in _speakers) {
      try {
        await speaker.stop();
      } catch (_) {}
    }
  }
}

/// In demo mode the phone's own voice only: nothing is sent anywhere. With a
/// server, its audio first and the phone's voice when it has none.
final answerSpeakerProvider = Provider<AnswerSpeaker>((ref) {
  final phone = PhoneAnswerSpeaker();
  final api = ref.watch(apiClientProvider);
  if (api == null) {
    ref.onDispose(phone.stop);
    return phone;
  }
  final server = ServerAnswerSpeaker(api, JustAudioSpeechPlayer());
  final speaker = CompositeAnswerSpeaker([server, phone]);
  ref.onDispose(() {
    speaker.stop();
    server.dispose();
  });
  return speaker;
});
