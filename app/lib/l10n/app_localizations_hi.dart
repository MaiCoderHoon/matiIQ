// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get languageTitle => 'अपनी भाषा चुनें';

  @override
  String get languageContinue => 'आगे बढ़ें';

  @override
  String get demoNotice =>
      'यह एक डेमो है। उत्तर पहले से तय हैं और भाव नमूना डेटा हैं।';

  @override
  String get chatTitle => 'आवाज़ से पूछें';

  @override
  String get chatGreeting =>
      'नमस्ते! भाव, बेचने का सही समय या अपनी फसल के बारे में पूछें। माइक दबाएँ या कोई सवाल चुनें।';

  @override
  String get chatInputHint => 'अपना सवाल लिखें';

  @override
  String get chatSend => 'भेजें';

  @override
  String get chatReplay => 'उत्तर दोबारा सुनें';

  @override
  String get chatStopReplay => 'उत्तर सुनना रोकें';

  @override
  String get chatError => 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String get micIdle => 'पूछने के लिए माइक दबाएँ';

  @override
  String get micListening => 'सुन रहा हूँ';

  @override
  String get micThinking => 'सोच रहा हूँ';

  @override
  String get micSpeaking => 'बोल रहा हूँ';
}
