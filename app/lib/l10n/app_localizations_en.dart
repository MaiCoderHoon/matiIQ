// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageContinue => 'Continue';

  @override
  String get demoNotice =>
      'This is a demo. Answers are scripted and prices are sample data.';

  @override
  String get chatTitle => 'Voice Chat';

  @override
  String get chatGreeting =>
      'Namaste! Ask about prices, when to sell, or your crop. Tap the mic or pick a question.';

  @override
  String get chatInputHint => 'Type your question';

  @override
  String get chatSend => 'Send';

  @override
  String get chatReplay => 'Play answer again';

  @override
  String get chatStopReplay => 'Stop playing answer';

  @override
  String get chatError => 'Something went wrong. Please try again.';

  @override
  String get micIdle => 'Tap the mic to ask';

  @override
  String get micListening => 'Listening';

  @override
  String get micThinking => 'Thinking';

  @override
  String get micSpeaking => 'Speaking';
}
