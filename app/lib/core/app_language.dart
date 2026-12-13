import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Languages the app can speak and show. Hindi and English are the only
/// reviewed languages. The four draft languages have strings for the demo
/// screens only, translated without a native speaker, so they are marked as
/// drafts. Anything without a string, or without a scripted answer or audio
/// clip, shows in English.
enum AppLanguage {
  hindi('hi', 'हिन्दी', 'Hindi'),
  english('en', 'English', 'English'),
  odia('or', 'ଓଡ଼ିଆ', 'Odia', isDraft: true),
  bengali('bn', 'বাংলা', 'Bengali', isDraft: true),
  telugu('te', 'తెలుగు', 'Telugu', isDraft: true),
  marathi('mr', 'मराठी', 'Marathi', isDraft: true);

  const AppLanguage(
    this.code,
    this.nativeName,
    this.englishName, {
    this.isDraft = false,
  });

  /// True until a native speaker has reviewed the language's strings.
  final bool isDraft;

  /// ISO 639-1 code; also the ARB locale and the audio clip suffix.
  final String code;

  /// The language's name in its own script.
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);

  /// Preselected on first launch (design decision 11A).
  static const AppLanguage defaultLanguage = hindi;
}

/// The locale to show for [locale]: the supported locale with the same
/// language, or English when there is none. Flutter's own default would pick
/// the first supported locale, which is not English once the draft languages
/// are added.
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported) {
  for (final candidate in supported) {
    if (candidate.languageCode == locale?.languageCode) return candidate;
  }
  return const Locale('en');
}

/// The language the user confirmed on the language screen, or null before
/// they have. The router redirects to the language screen while it is null.
final selectedLanguageProvider = StateProvider<AppLanguage?>((ref) => null);
