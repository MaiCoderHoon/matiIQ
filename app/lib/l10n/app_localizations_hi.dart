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

  @override
  String get sellSmartTitle => 'समझदारी से बेचें';

  @override
  String get cropPickerLabel => 'फसल चुनें';

  @override
  String get cropPaddy => 'धान';

  @override
  String get cropWheat => 'गेहूँ';

  @override
  String get cropMaize => 'मक्का';

  @override
  String get verdictSellNow => 'अभी बेचें';

  @override
  String get verdictHold => 'रुकें';

  @override
  String reasonRising(int percent) {
    return 'इस हफ़्ते भाव $percent% बढ़ा है और अभी बढ़ रहा है। कुछ दिन रुकें।';
  }

  @override
  String get reasonSteady => 'इस हफ़्ते भाव स्थिर है। बेचने का अच्छा समय है।';

  @override
  String reasonFalling(int percent) {
    return 'इस हफ़्ते भाव $percent% गिरा है। और गिरने से पहले बेच दें।';
  }

  @override
  String get perQuintal => 'प्रति क्विंटल';

  @override
  String mandiLine(String mandi) {
    return 'मंडी: $mandi';
  }

  @override
  String get seeMandiList => 'मंडी सूची देखें';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict। $crop, $price रुपये प्रति क्विंटल, $mandi मंडी। $reason';
  }

  @override
  String get chartTitle => 'भाव का रुझान';

  @override
  String get chartRange7 => '7 दिन';

  @override
  String get chartRange30 => '30 दिन';

  @override
  String chartCaption(String mandi) {
    return '$mandi मंडी, रुपये प्रति क्विंटल';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'पिछले $days दिनों का भाव: $from रुपये से $to रुपये तक';
  }

  @override
  String chartStart(int days) {
    return '$days दिन पहले';
  }

  @override
  String get chartToday => 'आज';

  @override
  String get mandiListTitle => 'मंडियाँ, भाड़ा काटकर भाव के क्रम में';

  @override
  String get mandiListHint =>
      'शुद्ध भाव यानी मंडी का भाव घटा फसल वहाँ ले जाने का खर्च।';

  @override
  String get mandiBestBadge => 'सबसे अच्छा शुद्ध भाव';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'भाव $price घटा भाड़ा $transport, $km किमी दूर';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'क्रम $rank: $mandi मंडी, शुद्ध भाव $net रुपये, $km किमी दूर';
  }

  @override
  String get sellSmartError => 'भाव लोड करने में कुछ गड़बड़ हो गई।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String noPriceYet(String crop) {
    return '$crop का भाव अभी उपलब्ध नहीं है।';
  }

  @override
  String get pickAnotherCrop => 'ऊपर से कोई और फसल चुनें।';

  @override
  String get trendUnavailable => 'रुझान उपलब्ध नहीं है';

  @override
  String get cropDoctorTitle => 'फसल डॉक्टर';

  @override
  String get cropDoctorGuideTitle => 'पत्ते की साफ़ फ़ोटो लें';

  @override
  String get cropDoctorGuideHint =>
      'कैमरा पास रखें। एक बीमार पत्ता फ्रेम के अंदर रखें, दिन की रोशनी में।';

  @override
  String get cropDoctorGuideSemantics =>
      'फ्रेमिंग गाइड: एक पत्ता फ्रेम के अंदर रखें';

  @override
  String get cropDoctorTakePhoto => 'फ़ोटो लें';

  @override
  String get cropDoctorChooseGallery => 'गैलरी से चुनें';

  @override
  String get cropDoctorPhotoSemantics => 'आपके पत्ते की फ़ोटो';

  @override
  String get cropDoctorAnalysing => 'जाँच हो रही है';

  @override
  String get cropDoctorError =>
      'इस फ़ोटो की जाँच नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get cropDoctorDiseaseRiceBlast => 'धान का ब्लास्ट रोग';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% पक्का';
  }

  @override
  String get cropDoctorWhatToDo => 'क्या करें';

  @override
  String get cropDoctorProductIsoprothiolane => 'आइसोप्रोथियोलेन 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return '$product छिड़कें: हर लीटर पानी में $mlString मिली।';
  }

  @override
  String get cropDoctorSprayTiming =>
      'शाम को या सुबह जल्दी छिड़काव करें, जब हवा या बारिश न हो।';

  @override
  String get cropDoctorConfirmKvk => 'छिड़काव से पहले अपने KVK से पूछ लें।';

  @override
  String get cropDoctorKvkTitle => 'नज़दीकी KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km किमी दूर';
  }

  @override
  String get cropDoctorCallKvk => 'KVK को फ़ोन करें';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'फ़ोन नहीं खुल सका। कृपया $phone मिलाएँ।';
  }

  @override
  String get cropDoctorAskByVoice => 'बोलकर पूछें';

  @override
  String get cropDoctorAskRiceBlast =>
      'मेरी फसल में ब्लास्ट रोग है। कौन सी दवा डालूँ?';

  @override
  String get cropDoctorCheckAnother => 'दूसरी फ़ोटो जाँचें';
}
