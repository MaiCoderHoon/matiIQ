import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Languages the app can speak and show. Hindi and English are the only
/// reviewed languages; the four draft languages come in a later step.
enum AppLanguage {
  hindi('hi', 'हिन्दी', 'Hindi'),
  english('en', 'English', 'English');

  const AppLanguage(this.code, this.nativeName, this.englishName);

  /// ISO 639-1 code; also the ARB locale and the audio clip suffix.
  final String code;

  /// The language's name in its own script.
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);

  /// Preselected on first launch (design decision 11A).
  static const AppLanguage defaultLanguage = hindi;
}

/// The language the user confirmed on the language screen, or null before
/// they have. The router redirects to the language screen while it is null.
final selectedLanguageProvider = StateProvider<AppLanguage?>((ref) => null);
