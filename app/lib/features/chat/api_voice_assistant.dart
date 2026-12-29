import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../sell_smart/mandi_repository.dart' show Crop;
import 'voice_assistant.dart';

/// Answers from the backend's farm agent, which reads today's prices, weather,
/// soil and schemes before it answers.
class ApiVoiceAssistant implements SpokenAssistant {
  const ApiVoiceAssistant(this._api, {this.place = const {}});

  final ApiClient _api;

  /// The farmer's district and state from their profile, if they gave them.
  final Map<String, String> place;

  @override
  List<String> exampleQuestions(AppLanguage language) =>
      const ScriptedVoiceAssistant().exampleQuestions(language);

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async {
    try {
      final json = await _api.post('/chat/text', {
        'text': question,
        'language': language.code,
        ...place,
      });
      return _answer(json);
    } on DioException catch (error) {
      throw VoiceException(_problem(error));
    }
  }

  @override
  Future<VoiceAnswer> askAloud(Uint8List wav, AppLanguage language) async {
    try {
      final json = await _api.post(
        '/chat/voice',
        FormData.fromMap({
          'audio': MultipartFile.fromBytes(
            wav,
            filename: 'question.wav',
            contentType: DioMediaType('audio', 'wav'),
          ),
          'language': language.code,
          ...place,
        }),
      );
      return _answer(json);
    } on DioException catch (error) {
      throw VoiceException(switch (error.response?.statusCode) {
        422 => VoiceProblem.notHeard,
        503 => VoiceProblem.voiceDown,
        _ => _problem(error),
      });
    }
  }

  static VoiceProblem _problem(DioException error) =>
      error.response == null ? VoiceProblem.offline : VoiceProblem.failed;

  static VoiceAnswer _answer(Map<String, dynamic> json) => VoiceAnswer(
    text: json['reply'] as String,
    heard: json['transcript'] as String?,
    // Not always the language asked in: the server falls back to English.
    readAloudIn: AppLanguage.values.firstWhere(
      (language) => language.code == json['language'],
    ),
    verdictCrop: Crop.tryParse(json['verdictCrop'] as String?),
  );
}
