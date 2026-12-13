import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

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

final answerSpeakerProvider = Provider<AnswerSpeaker>((ref) {
  final speaker = PhoneAnswerSpeaker();
  ref.onDispose(speaker.stop);
  return speaker;
});
