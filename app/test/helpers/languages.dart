import 'package:bhoomiiq/core/app_language.dart';

/// The languages a native speaker has reviewed. Tests that hold a per-language
/// table of expected text loop over these. The draft languages have their own
/// tests, because most of their text falls back to English.
const reviewedLanguages = [AppLanguage.hindi, AppLanguage.english];
