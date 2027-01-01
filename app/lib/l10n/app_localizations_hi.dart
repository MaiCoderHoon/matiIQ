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
  String reasonLow(int percent) {
    return 'भाव सामान्य से $percent% कम है। ऐसी गिरावट अक्सर हफ़्ते भर में सुधर जाती है। फसल ख़राब न हो तो कुछ दिन रुकें।';
  }

  @override
  String get reasonNormal =>
      'भाव अपने सामान्य स्तर के पास है। रुकने से ज़्यादा मिलने की संभावना कम है। बेचने का अच्छा समय है।';

  @override
  String reasonHigh(int percent) {
    return 'भाव सामान्य से $percent% ऊपर है। वापस गिरने से पहले बेच दें।';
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
  String get mandiListTitle => 'कहाँ बेचें, ज़्यादा हाथ में आने के क्रम में';

  @override
  String get mandiListHint =>
      'आपके हाथ में आने वाला पैसा यानी भाव घटा भाड़ा, भंडारण और शुल्क।';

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

  @override
  String get poolTitle => 'गाँव पूल';

  @override
  String get poolIntro =>
      'अपने गाँव के किसानों के साथ मिलकर एक ट्रक भरें और बेहतर दाम पाएँ।';

  @override
  String get poolsEmptyTitle => 'अभी कोई पूल नहीं';

  @override
  String get poolsEmptyHint => 'आपके गाँव के पूल यहाँ दिखेंगे।';

  @override
  String get poolsError => 'पूल लोड करते समय कुछ गड़बड़ हो गई।';

  @override
  String poolCardTitle(String crop, String village) {
    return '$village में $crop';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$targetString किलो में से $totalString किलो';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% भरा';
  }

  @override
  String poolSummarySemantics(
    String crop,
    String village,
    int percent,
    int total,
    int target,
  ) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$village में $crop का पूल: $percent प्रतिशत भरा, $targetString किलो में से $totalString किलो';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'खरीदार का भाव: $price प्रति किलो';
  }

  @override
  String get poolNoOffer => 'अभी खरीदार का कोई भाव नहीं';

  @override
  String get poolJoin => 'पूल में जुड़ें';

  @override
  String get poolJoinedLabel => 'जुड़ चुके हैं';

  @override
  String get poolFullLabel => 'पूल भर गया';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'आपने पूल में $kgString किलो जोड़ा।';
  }

  @override
  String get poolJoinFull => 'यह पूल भर चुका है। अब इसमें कोई नहीं जुड़ सकता।';

  @override
  String get poolJoinAlready => 'आप इस पूल में पहले से हैं।';

  @override
  String get poolJoinFailed => 'पूल से जुड़ नहीं सके। कृपया फिर कोशिश करें।';

  @override
  String get poolDetailTitle => 'पूल की जानकारी';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ट्रक भरने के लिए $kgString किलो और चाहिए';
  }

  @override
  String get poolTruckFull => 'ट्रक भर गया है';

  @override
  String get poolNoOfferHint =>
      'खरीदार के भाव देने पर हर किसान का हिस्सा यहाँ दिखेगा।';

  @override
  String get poolMembersHeading => 'इस पूल के किसान';

  @override
  String get poolMemberYou => 'आप';

  @override
  String poolMemberKg(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString किलो';
  }

  @override
  String poolMemberShare(String amount) {
    return 'हिस्सा: $amount';
  }

  @override
  String get poolNotFound => 'यह पूल अब उपलब्ध नहीं है।';

  @override
  String get soilAdvisorTitle => 'मिट्टी और फसल सलाहकार';

  @override
  String get soilAdvisorDistrictLabel => 'आपका ज़िला';

  @override
  String get soilAdvisorSeasonLabel => 'मौसम';

  @override
  String get districtBargarh => 'बरगढ़';

  @override
  String get districtSambalpur => 'संबलपुर';

  @override
  String get districtKoraput => 'कोरापुट';

  @override
  String get seasonKharif => 'खरीफ़ (बरसात)';

  @override
  String get seasonRabi => 'रबी (सर्दी)';

  @override
  String get seasonZaid => 'जायद (गर्मी)';

  @override
  String get cropGroundnut => 'मूँगफली';

  @override
  String get cropMustard => 'सरसों';

  @override
  String get cropChickpea => 'चना';

  @override
  String get cropMoong => 'मूँग';

  @override
  String get soilAdvisorDemoNote =>
      'डेमो के लिए नमूना मिट्टी के आँकड़े, मिट्टी की जाँच नहीं।';

  @override
  String get soilAdvisorLoading => 'मिट्टी की जानकारी देख रहे हैं';

  @override
  String get soilAdvisorBestCrops => 'आपकी मिट्टी के लिए सबसे अच्छी फसलें';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% उपयुक्त';
  }

  @override
  String get soilFactorPh => 'मिट्टी का pH';

  @override
  String get soilFactorOrganicCarbon => 'जैविक कार्बन';

  @override
  String get soilFactorNitrogen => 'नाइट्रोजन';

  @override
  String get soilFactorPhosphorus => 'फ़ॉस्फ़ोरस';

  @override
  String get soilFactorPotassium => 'पोटैशियम';

  @override
  String get soilReasonFitsWell => 'आपकी मिट्टी के सभी मान इसके अनुकूल हैं।';

  @override
  String soilReasonLow(String factor) {
    return 'इसके लिए $factor कम है।';
  }

  @override
  String soilReasonHigh(String factor) {
    return 'इसके लिए $factor ज़्यादा है।';
  }

  @override
  String get soilReasonTexture =>
      'आपकी मिट्टी की बनावट इसके लिए सबसे अच्छी नहीं है।';

  @override
  String get soilAdvisorNoSeason =>
      'इस मौसम के लिए अभी कोई फसल सूची में नहीं है।';

  @override
  String get soilAdvisorNoMatch =>
      'इस मौसम की कोई फसल इस मिट्टी में अच्छी नहीं बैठती। अपने KVK से सलाह लें।';

  @override
  String get soilAdvisorError =>
      'मिट्टी की जानकारी नहीं मिल सकी। कृपया फिर कोशिश करें।';

  @override
  String get soilAdvisorAskByVoice => 'बोलकर पूछें';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'मेरी मिट्टी में कौन सी फसल उगाऊँ? मेरी मिट्टी के लिए $crop सही है।';
  }

  @override
  String get navHome => 'होम';

  @override
  String get navSell => 'बेचें';

  @override
  String get navVillage => 'गाँव';

  @override
  String get navDoctor => 'डॉक्टर';

  @override
  String get languageChange => 'भाषा बदलें';

  @override
  String get alertsTitle => 'सूचनाएँ';

  @override
  String get schemesTitle => 'योजना खोजें';

  @override
  String get homeGreeting => 'नमस्ते';

  @override
  String homeGreetingName(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeWeather => '28°C, धूप · बरगढ़';

  @override
  String homeBestPrice(String crop) {
    return 'आज का भाव · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / क्विंटल';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi मंडी · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop का आज का भाव: $mandi मंडी में $price रुपये प्रति क्विंटल। $verdict। सही दाम खोलता है।';
  }

  @override
  String get homeAskTitle => 'बोलकर कुछ भी पूछें';

  @override
  String get homeAskSubtitle => 'माइक दबाएँ और अपनी भाषा में बोलें';

  @override
  String get homeAskButton => 'बोलकर पूछें';

  @override
  String get homeServices => 'सेवाएँ';

  @override
  String get tileSellSmart => 'सही दाम';

  @override
  String get tileVillagePool => 'गाँव पूल';

  @override
  String get tileCropDoctor => 'फ़सल डॉक्टर';

  @override
  String get tileSoilAdvisor => 'मिट्टी सलाह';

  @override
  String get tileSchemes => 'सरकारी योजनाएँ';

  @override
  String get chatSubtitle => 'बोलकर या लिखकर सवाल पूछें';

  @override
  String get sellSmartSubtitle => 'अपनी फ़सल का सबसे अच्छा दाम पाएँ';

  @override
  String get poolSubtitle => 'पास के किसानों के साथ पूल बनाएँ या जुड़ें';

  @override
  String get cropDoctorSubtitle => 'फ़सल की समस्या पहचानें, उपाय पाएँ';

  @override
  String get soilAdvisorSubtitle => 'इस मौसम आपकी मिट्टी के लिए सही फ़सलें';

  @override
  String get sellBestNetTitle => 'सारे खर्च के बाद सबसे अच्छा दाम';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi मंडी में, $km किमी दूर';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'सारे खर्च के बाद सबसे अच्छा दाम: $mandi मंडी में $price रुपये प्रति क्विंटल, $km किमी दूर।';
  }

  @override
  String get alertsSubtitle => 'आपके खेत के लिए मौसम और दाम की खबर';

  @override
  String get alertsFilterAll => 'सभी';

  @override
  String get alertsFilterWeather => 'मौसम';

  @override
  String get alertsFilterPrice => 'दाम';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले',
      one: '1 घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: 'कल',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'दाम देखें';

  @override
  String get alertRainTitle => 'कल भारी बारिश की संभावना';

  @override
  String get alertRainBody => 'कटा हुआ धान ढककर रखें और छिड़काव टाल दें।';

  @override
  String get alertPaddyTitle => 'धान का दाम स्थिर है';

  @override
  String get alertPaddyBody =>
      'बेचने के लिए अच्छा हफ़्ता। देखें ढुलाई के बाद कौन-सी मंडी ज़्यादा देती है।';

  @override
  String get alertHeatTitle => 'इस हफ़्ते दोपहर में तेज़ गर्मी';

  @override
  String get alertHeatBody => 'फ़सल को सुबह जल्दी या शाम को पानी दें।';

  @override
  String get alertWheatTitle => 'गेहूँ का दाम गिर रहा है';

  @override
  String get alertWheatBody =>
      'अगर रख सकते हैं, तो रुकना फ़ायदेमंद हो सकता है। पहले रुझान देखें।';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind सूचना, $time। $title। $body';
  }

  @override
  String get schemesSubtitle => 'अपना राज्य और फ़सल चुनें, अपनी योजनाएँ देखें';

  @override
  String get schemesResultTitle => 'ये योजनाएँ आपको मिल सकती हैं';

  @override
  String get schemesResultHint =>
      'पास के जन सेवा केंद्र या कृषि कार्यालय में पक्का करें।';

  @override
  String get schemePmKisanName => 'पीएम-किसान';

  @override
  String get schemePmKisanBenefit =>
      'साल में ₹6,000, तीन किस्तों में आपके बैंक खाते में।';

  @override
  String get schemePmfbyName => 'फ़सल बीमा (पीएमएफ़बीवाई)';

  @override
  String get schemePmfbyBenefit =>
      'सूखा, बाढ़, कीट और रोग से फ़सल नुकसान पर बीमा। कम प्रीमियम।';

  @override
  String get schemeKccName => 'किसान क्रेडिट कार्ड';

  @override
  String get schemeKccBenefit =>
      'कम ब्याज पर खेती का कर्ज़। अपने बैंक में आवेदन करें।';

  @override
  String get schemeSoilCardName => 'मृदा स्वास्थ्य कार्ड';

  @override
  String get schemeSoilCardBenefit =>
      'मुफ़्त मिट्टी जाँच और आपके खेत के लिए खाद की सलाह।';

  @override
  String get welcomeSpeakTitle => 'बस बोलिए';

  @override
  String get welcomeSpeakBody =>
      'अपनी भाषा में दाम, फ़सल और योजनाओं के बारे में पूछें।';

  @override
  String get welcomeSellTitle => 'सबसे अच्छे दाम पर बेचें';

  @override
  String get welcomeSellBody =>
      'देखें ढुलाई के बाद कौन-सी मंडी आपको ज़्यादा देती है।';

  @override
  String get welcomePoolTitle => 'साथ मिलकर आगे बढ़ें';

  @override
  String get welcomePoolBody =>
      'बेहतर दाम के लिए पड़ोसियों के साथ उपज मिलाकर बेचें।';

  @override
  String welcomePage(int page, int total) {
    return 'पेज $page / $total';
  }

  @override
  String get welcomeNext => 'आगे';

  @override
  String get welcomeSkip => 'छोड़ें';

  @override
  String get welcomeStart => 'शुरू करें';

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get signInSubtitle => 'हम आपके फ़ोन पर कोड भेजेंगे';

  @override
  String get signInPhoneLabel => 'मोबाइल नंबर';

  @override
  String get signInPhoneError => '10 अंकों का मोबाइल नंबर डालें';

  @override
  String get signInSendCode => 'कोड भेजें';

  @override
  String get signInCodeLabel => '4 अंकों का कोड';

  @override
  String signInCodeSent(String phone) {
    return '+91 $phone पर कोड भेजा गया';
  }

  @override
  String get signInDemoHint => 'डेमो मोड: कोई संदेश नहीं जाता। 1234 डालें।';

  @override
  String get signInVerify => 'पुष्टि करें';

  @override
  String get signInCodeError => 'यह कोड गलत है। 1234 डालें।';

  @override
  String get signInChangeNumber => 'नंबर बदलें';

  @override
  String get signInGuest => 'मेहमान के रूप में आगे बढ़ें';

  @override
  String get profileTitle => 'आपका खेत';

  @override
  String get profileSubtitle => 'इससे हम आपके खेत के लिए सलाह दे पाते हैं';

  @override
  String get profileName => 'आपका नाम';

  @override
  String get profileNameError => 'अपना नाम लिखें';

  @override
  String get profileVillage => 'गाँव';

  @override
  String get profileDistrict => 'ज़िला';

  @override
  String get profileLand => 'ज़मीन (एकड़ में)';

  @override
  String get profileCrops => 'मुख्य फ़सलें';

  @override
  String get profileSave => 'सहेजें';

  @override
  String get profileSkip => 'अभी छोड़ें';

  @override
  String get settingsTitle => 'सेटिंग';

  @override
  String get settingsSubtitle => 'भाषा, प्रोफ़ाइल और ऐप की जानकारी';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsProfile => 'मेरे खेत की प्रोफ़ाइल';

  @override
  String get settingsProfileEmpty => 'अभी नहीं भरी';

  @override
  String get settingsAccount => 'खाता';

  @override
  String get settingsGuest => 'मेहमान';

  @override
  String get settingsSignIn => 'साइन इन करें';

  @override
  String get settingsSignOut => 'साइन आउट';

  @override
  String get settingsDemoTitle => 'डेमो मोड';

  @override
  String get settingsDemoBody => 'दाम, जवाब और आवाज़ इस डेमो के लिए नमूना हैं।';

  @override
  String get settingsAboutTitle => 'BhoomiIQ के बारे में';

  @override
  String get settingsAboutBody => 'छोटे किसानों के लिए बोलकर चलने वाला साथी।';

  @override
  String get poolTabMine => 'मेरा गाँव';

  @override
  String get poolTabNearby => 'आस-पास';

  @override
  String get poolMineEmpty =>
      'आपके गाँव में अभी कोई पूल नहीं है। नीचे से एक शुरू करें।';

  @override
  String get poolNearbyEmpty => 'अभी आस-पास कोई पूल नहीं है।';

  @override
  String poolDistance(int km) {
    return '$km किमी दूर';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count किसान',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'अनुमानित बिक्री';

  @override
  String get poolBetterPrice => 'बेहतर दाम';

  @override
  String poolBetterPriceValue(String amount) {
    return 'मंडी से $amount प्रति किलो ज़्यादा';
  }

  @override
  String get poolBuyers => 'खरीदार';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खरीदार इच्छुक',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'पूल का पूरा ब्योरा देखें';

  @override
  String get poolCreate => 'नया लॉट बनाएँ';

  @override
  String get poolCreateTitle => 'अपने गाँव में पूल शुरू करें';

  @override
  String get poolCreateHint =>
      'फ़सल चुनें और बताएँ आपके पास कितनी है। वही पहला लॉट होगा, और पड़ोसी इसमें जुड़ सकते हैं।';

  @override
  String get poolCreateQuantityLabel => 'आपका लॉट';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '1 से $maxString किलो के बीच पूरी संख्या लिखें।';
  }

  @override
  String get poolKgUnit => 'किलो';

  @override
  String get poolCreateStart => 'पूल शुरू करें';

  @override
  String poolCreatedSnack(String crop) {
    return 'आपका $crop पूल शुरू हो गया।';
  }

  @override
  String get poolCreateFailed =>
      'पूल शुरू नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get poolDemoNote => 'डेमो मोड: पूल, खरीदार और दाम नमूना डेटा हैं।';

  @override
  String get cropDoctorResultLabel => 'संभावित समस्या';

  @override
  String get cropDoctorDemoNote =>
      'डेमो मोड: हर फ़ोटो पर यही नमूना नतीजा आता है।';

  @override
  String get languageSubtitle =>
      'वह भाषा चुनें जिसमें आप बोलना और पढ़ना चाहते हैं';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return '$days दिनों में $amount ($percent%) बढ़ा';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return '$days दिनों में $amount ($percent%) घटा';
  }

  @override
  String chartChangeFlat(int days) {
    return '$days दिनों में कोई बदलाव नहीं';
  }

  @override
  String get schemesStateLabel => 'आपका राज्य';

  @override
  String get schemesCropLabel => 'आपकी फ़सल';

  @override
  String get stateOdisha => 'ओडिशा';

  @override
  String get stateWestBengal => 'पश्चिम बंगाल';

  @override
  String get stateTelangana => 'तेलंगाना';

  @override
  String get stateMaharashtra => 'महाराष्ट्र';

  @override
  String schemesLandKnown(String acres) {
    return 'आपकी प्रोफ़ाइल की $acres एकड़ ज़मीन से योजनाएँ मिलाई गईं।';
  }

  @override
  String get schemesLoading => 'योजनाएँ खोज रहे हैं';

  @override
  String get schemesError => 'योजनाएँ नहीं मिल सकीं। कृपया फिर कोशिश करें।';

  @override
  String get schemesEmpty => 'अभी कोई योजना सूची में नहीं है।';

  @override
  String get schemesNoMatch =>
      'इस राज्य और फ़सल के लिए सूची में कोई योजना नहीं मिली। पास के कृषि कार्यालय में पूछें।';

  @override
  String get schemesSeeDetails => 'विवरण देखें';

  @override
  String get schemeDetailBenefit => 'आपको क्या मिलेगा';

  @override
  String get schemeDetailAbout => 'इस योजना के बारे में';

  @override
  String get schemeDetailEligibility => 'कौन पा सकता है';

  @override
  String get schemeDetailHowToApply => 'आवेदन कैसे करें';

  @override
  String get schemeDetailNotFound => 'यह योजना नहीं मिली।';

  @override
  String get schemeEligAllStates => 'हर राज्य में उपलब्ध';

  @override
  String schemeEligStates(String states) {
    return 'केवल $states में';
  }

  @override
  String get schemeEligAllCrops => 'कोई भी फ़सल';

  @override
  String schemeEligCrops(String crops) {
    return 'केवल $crops के लिए';
  }

  @override
  String get schemeEligAnyLand => 'ज़मीन का कोई भी आकार';

  @override
  String schemeEligLandUpTo(String hectares) {
    return '$hectares हेक्टेयर तक की ज़मीन';
  }

  @override
  String get schemePmKisanAbout =>
      'ज़मीन वाले किसान परिवारों के लिए आय सहायता।';

  @override
  String get schemePmKisanApply =>
      'नज़दीकी जन सेवा केंद्र या पीएम-किसान पोर्टल पर पंजीकरण करें। आधार, ज़मीन के कागज़ और बैंक पासबुक साथ रखें।';

  @override
  String get schemePmfbyAbout =>
      'ऐसा बीमा जो मौसम, कीट या रोग से अधिसूचित फ़सल के नुकसान पर भुगतान करता है।';

  @override
  String get schemePmfbyApply =>
      'अपनी फ़सल की अंतिम तिथि से पहले बैंक, जन सेवा केंद्र या फ़सल बीमा पोर्टल पर आवेदन करें। ज़मीन के कागज़ और बैंक की जानकारी साथ रखें।';

  @override
  String get schemeKccAbout =>
      'कम ब्याज पर खेती के कर्ज़ का कार्ड, बीज, खाद और खेती के दूसरे खर्च के लिए।';

  @override
  String get schemeKccApply =>
      'ज़मीन के कागज़, पहचान पत्र और फ़ोटो लेकर अपने बैंक या सहकारी समिति जाएँ।';

  @override
  String get schemeSoilCardAbout =>
      'आपकी मिट्टी के पोषक तत्वों की मुफ़्त रिपोर्ट, साथ में खाद की सलाह।';

  @override
  String get schemeSoilCardApply =>
      'कृषि कार्यालय या कृषि विज्ञान केंद्र में मिट्टी का नमूना दें। जाँच के बाद कार्ड मिलता है।';

  @override
  String get schemeKaliaName => 'सीएम-किसान (ओडिशा)';

  @override
  String get schemeKaliaBenefit =>
      'छोटे और सीमांत किसानों को साल में ₹4,000, दो किस्तों में आपके बैंक खाते में। पीएम-किसान के साथ मिलाकर साल में ₹10,000 तक।';

  @override
  String get schemeKaliaAbout =>
      'ओडिशा सरकार की योजना, जिसने कालिया की जगह ली। यह छोटे और सीमांत किसानों को खेती के खर्च में मदद करती है।';

  @override
  String get schemeKaliaApply =>
      'कृषक ओडिशा पर पंजीकरण करें, फिर cmkisan.odisha.gov.in पर या अपने ब्लॉक कृषि कार्यालय में आवेदन करें। आधार और बैंक पासबुक तैयार रखें। हेल्पलाइन: 155333।';

  @override
  String get schemeOilseedsName => 'तिलहन मिशन';

  @override
  String get schemeOilseedsBenefit =>
      'मूँगफली और सरसों के लिए अच्छे बीज और खेती के सामान में मदद।';

  @override
  String get schemeOilseedsAbout =>
      'केंद्र सरकार की योजना, जो तिलहन उगाने वाले किसानों की मदद करती है।';

  @override
  String get schemeOilseedsApply =>
      'तिलहन के बीज और सामान की मदद के बारे में ब्लॉक कृषि कार्यालय या कृषि विज्ञान केंद्र में पूछें।';

  @override
  String get schemesLandLabel => 'आपकी ज़मीन का आकार';

  @override
  String get schemesLandNotSure => 'पता नहीं';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return '$hectares हेक्टेयर तक (लगभग $acres एकड़)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return '$hectares हेक्टेयर से ज़्यादा';
  }

  @override
  String get languageDraftLabel => 'मसौदा अनुवाद, अभी जाँचा नहीं गया';

  @override
  String get cropDoctorDiseaseBrownSpot => 'भूरा धब्बा रोग';

  @override
  String get cropDoctorDiseaseLeafBlight => 'जीवाणु झुलसा रोग';

  @override
  String get cropDoctorHealthy => 'पत्ता स्वस्थ दिखता है';

  @override
  String get cropDoctorUnknown => 'इस फ़ोटो से साफ़ पता नहीं चला';

  @override
  String get cropDoctorResultPlainLabel => 'नतीजा';

  @override
  String get cropDoctorAiNote =>
      'यह AI ने धान के पत्ते की एक फ़ोटो देखकर बताया है। यह गलत भी हो सकता है।';

  @override
  String get cropDoctorRetakeStep =>
      'दिन की रोशनी में एक और फ़ोटो लें, जिसमें धान का एक ही पत्ता पूरे फ़्रेम में हो।';

  @override
  String get cropDoctorStillSickStep =>
      'फसल बीमार लगे तो KVK को पत्ता दिखाएँ। अंदाज़े से छिड़काव न करें।';

  @override
  String get cropDoctorHealthyStep =>
      'छिड़काव की ज़रूरत नहीं है। हर कुछ दिन में पत्ते देखते रहें।';

  @override
  String get cropDoctorAskKvkStep =>
      'कुछ भी छिड़कने से पहले KVK से पूछें कि कौन सी दवा और कितनी डालनी है।';

  @override
  String get cropDoctorAskBrownSpot =>
      'मेरे धान में भूरा धब्बा रोग है। मैं क्या करूँ?';

  @override
  String get cropDoctorAskLeafBlight =>
      'मेरे धान में झुलसा रोग है। मैं क्या करूँ?';

  @override
  String get cropDoctorAskHealthy => 'धान को रोग से कैसे बचाऊँ?';

  @override
  String get cropDoctorAskUnknown =>
      'मेरे धान के पत्ते बीमार लगते हैं। मैं क्या करूँ?';

  @override
  String get chatNotHeard =>
      'मैं सुन नहीं पाया। माइक दबाकर फ़ोन के पास फिर से बोलें।';

  @override
  String get chatMicBlocked =>
      'माइक की अनुमति नहीं है। फ़ोन की सेटिंग में अनुमति दें, या अपना सवाल लिखें।';

  @override
  String get chatVoiceDown =>
      'अभी आवाज़ काम नहीं कर रही है। कृपया अपना सवाल लिखें।';

  @override
  String chatNoVoice(String language) {
    return 'इस फ़ोन में $language की आवाज़ नहीं है, इसलिए उत्तर सिर्फ़ लिखा हुआ रहेगा।';
  }

  @override
  String get chatTryAgain => 'फिर से कोशिश करें';

  @override
  String get chatOpenSettings => 'सेटिंग खोलें';

  @override
  String get chatCallWhatsApp => 'व्हाट्सऐप पर कॉल करें';

  @override
  String get chatCallWhatsAppFailed =>
      'व्हाट्सऐप नहीं खुल सका। कृपया देखें कि वह फ़ोन में है।';

  @override
  String get micTapToStop => 'रोकने के लिए दबाएँ';

  @override
  String get chatOffline => 'कनेक्शन नहीं है। इंटरनेट देखें और फिर कोशिश करें।';

  @override
  String get micRecording => 'सुन रहा हूँ। बोलने के बाद दबाएँ।';

  @override
  String get alertsEmpty =>
      'अभी कोई सूचना नहीं है। मौसम ठीक है और दाम स्थिर हैं।';

  @override
  String get alertsFilterEmpty => 'अभी यहाँ कुछ नहीं है।';

  @override
  String get alertsError => 'सूचनाएँ नहीं आ सकीं।';

  @override
  String get serverSampleNote =>
      'दिखाए गए दाम, पूल और मिट्टी के आँकड़े नमूना हैं।';

  @override
  String get settingsServerTitle => 'सर्वर';

  @override
  String get settingsServerLive =>
      'जुड़ा हुआ है। दाम, पूल और जवाब सर्वर से आते हैं।';

  @override
  String get settingsServerSample =>
      'जुड़ा हुआ है। सर्वर नमूना डेटा दिखा रहा है।';

  @override
  String get settingsServerOffline => 'जुड़ा नहीं है। फिर कोशिश हो रही है।';

  @override
  String get settingsServerChecking => 'जुड़ रहा है';

  @override
  String get skyClear => 'साफ़';

  @override
  String get skyCloudy => 'बादल';

  @override
  String get skyFog => 'कोहरा';

  @override
  String get skyRain => 'बारिश';

  @override
  String get skyStorm => 'आँधी-तूफ़ान';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C · $sky · $place';
  }

  @override
  String get sellPoolCrop => 'इस फ़सल का पड़ोसियों के साथ पूल बनाएँ';

  @override
  String get schemeDetailDocuments => 'तैयार रखने के कागज़ात';

  @override
  String get schemeDocumentsHint => 'हर कागज़ मिलने पर उसे दबाएँ।';

  @override
  String get schemeDocAadhaar => 'आधार कार्ड';

  @override
  String get schemeDocBank => 'खाता संख्या वाली बैंक पासबुक';

  @override
  String get schemeDocLand => 'ज़मीन का रिकॉर्ड (खाता या पट्टा)';

  @override
  String get schemeDocPhoto => 'पासपोर्ट साइज़ फ़ोटो';

  @override
  String get schemeDocMobile => 'आधार से जुड़ा मोबाइल नंबर';

  @override
  String get schemeDocSowing => 'बुवाई का प्रमाण, फ़सल के ब्योरे के साथ';

  @override
  String get schemeShare => 'यह योजना साझा करें';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nआपको मिलेगा: $benefit\n\nआवेदन कैसे करें: $apply\n\nतैयार रखें: $documents\n\nBhoomiIQ से भेजा गया। आवेदन से पहले मौजूदा नियम जाँच लें।';
  }

  @override
  String get schemeShareFailed =>
      'साझा करना नहीं खुल सका। कृपया फिर से कोशिश करें।';

  @override
  String get homeTodayTitle => 'आज आपके लिए';

  @override
  String homeTodayAlert(String title) {
    return 'अलर्ट: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'योजना: $name';
  }

  @override
  String get schemesAskByVoice => 'आवाज़ से पूछें';

  @override
  String get schemesAskQuestion => 'मुझे कौन सी सरकारी योजनाएँ मिल सकती हैं?';

  @override
  String get schemePmKisanAskQuestion => 'पीएम-किसान के लिए आवेदन कैसे करें?';

  @override
  String offlineNotice(String when) {
    return 'इंटरनेट नहीं है। $when को सहेजी गई जानकारी दिख रही है।';
  }

  @override
  String get offlineSavedPrices => 'इंटरनेट नहीं, सहेजे गए भाव';

  @override
  String get settingsOfflineTitle => 'डेमो: मान लें इंटरनेट नहीं है';

  @override
  String get settingsOfflineOff => 'बंद। भाव और योजनाएँ हमेशा की तरह आती हैं।';

  @override
  String get settingsOfflineOn =>
      'चालू। भाव और योजनाएँ वही दिखती हैं जो आख़िरी बार सहेजी गई थीं।';

  @override
  String get settingsTurnOn => 'चालू करें';

  @override
  String get settingsTurnOff => 'बंद करें';

  @override
  String get calendarTitle => 'फसल कैलेंडर';

  @override
  String get calendarSubtitle => 'आपके खेत में महीने-दर-महीने क्या करना है';

  @override
  String calendarSow(String crop) {
    return '$crop बोएं';
  }

  @override
  String calendarCare(String crop) {
    return '$crop में पानी और खाद दें';
  }

  @override
  String calendarHarvest(String crop) {
    return '$crop की कटाई करें';
  }

  @override
  String get calendarNow => 'इस महीने';

  @override
  String get calendarSoon => 'अगले महीने';

  @override
  String get calendarLater => 'आगे';

  @override
  String calendarMonths(String start, String end) {
    return '$start से $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title। $status। $months';
  }

  @override
  String get calendarDemoNote =>
      'डेमो के लिए नमूना मौसम। असली तारीखें आपके ज़िले और मानसून के हिसाब से बदलती हैं।';

  @override
  String get alertsFilterCalendar => 'कैलेंडर';

  @override
  String get alertsOpenCalendar => 'फसल कैलेंडर खोलें';

  @override
  String homeTodayCalendar(String task) {
    return 'फसल कैलेंडर: $task';
  }

  @override
  String get netLotLabel => 'बेचने की मात्रा';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals क्विंटल';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return '$quintals क्विंटल पर आपके हाथ में करीब $amount आएगा';
  }

  @override
  String get netRowPrice => 'भाव';

  @override
  String netRowTransport(int km) {
    return 'भाड़ा, $km किमी';
  }

  @override
  String get netRowStorage => 'भंडारण';

  @override
  String get netRowFees => 'शुल्क';

  @override
  String get netRowNet => 'आपके हाथ में';

  @override
  String get netPerQuintal => 'रुपये प्रति क्विंटल';

  @override
  String get mspOptionName => 'सरकारी खरीद (एमएसपी)';

  @override
  String get mspNote =>
      'सरकारी भाव, MSP समेत। पहले केंद्र पर पंजीकरण कराएँ। भुगतान में कुछ दिन लग सकते हैं।';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'क्रम $rank: सरकारी खरीद, आपके हाथ में $net रुपये प्रति क्विंटल, $km किमी दूर';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'सरकारी खरीद केंद्र पर, $km किमी दूर';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'सारे खर्च के बाद सबसे अच्छा दाम: सरकारी खरीद केंद्र पर $price रुपये प्रति क्विंटल, $km किमी दूर।';
  }

  @override
  String forecastTitle(int days) {
    return 'अगले $days दिनों में भाव';
  }

  @override
  String forecastExpected(String price) {
    return 'अनुमान: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return '$low से $high के बीच रहने की संभावना';
  }

  @override
  String get forecastWait =>
      'रुकें: भाव उतना बढ़ने की उम्मीद है जितना फसल रखने का खर्च है, उससे ज़्यादा।';

  @override
  String get forecastSellNow =>
      'अभी बेचें: रुकने से फ़ायदा कम है, या भाव गिर सकता है।';

  @override
  String get forecastNote =>
      'हाल के भावों से निकाला गया मोटा अनुमान। यह पक्का वादा नहीं है।';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'अगले $days दिनों में भाव: अनुमान $price रुपये, $low से $high रुपये के बीच। $advice';
  }

  @override
  String get poolSavingsTitle => 'भाड़ा: अकेले या साथ मिलकर';

  @override
  String poolSavingsAlone(String amount) {
    return 'हर किसान अकेले: कुल $amount';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'एक साझा ट्रक: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'साथ मिलकर आप $amount बचाते हैं';
  }

  @override
  String get poolSavingsEveryone => 'हर किसान का खर्च अकेले जाने से कम है।';

  @override
  String get poolSavingsNotEveryone =>
      'कुछ किसानों को अकेले जाने से ज़्यादा देना पड़ेगा। जुड़ने से पहले पूछ लें।';

  @override
  String get poolSavingsNote =>
      'ट्रक का खर्च वज़न के हिसाब से बँटता है, मानो ट्रक भरा हो।';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'ट्रक: $share (अकेले $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'भरोसा ज़्यादा';

  @override
  String get cropDoctorConfMedium => 'काफ़ी भरोसा';

  @override
  String get cropDoctorConfLow => 'भरोसा कम';

  @override
  String get cropDoctorLowTitle => 'मुझे इस फ़ोटो पर पक्का भरोसा नहीं है';

  @override
  String get cropDoctorLowBody =>
      'अभी छिड़काव न करें। साफ़ फ़ोटो लें, या KVK विशेषज्ञ से पूछें।';

  @override
  String get cropDoctorRetakePhoto => 'फ़ोटो दोबारा लें';

  @override
  String get cropDoctorAskKvk => 'KVK से पूछें';

  @override
  String get demoTitle => 'किसान की कहानी';

  @override
  String get demoSubtitle => '10 क्विंटल धान, सवाल से लेकर क्या करना है तक';

  @override
  String get demoStepAsk => '1. आवाज़ से पूछें';

  @override
  String get demoQuestion => 'मेरे पास 10 क्विंटल धान है। कहाँ बेचूँ?';

  @override
  String get demoAskButton => 'यह आवाज़ से पूछें';

  @override
  String get demoStepSell => '2. कहाँ बेचें';

  @override
  String demoPlaceMsp(int km) {
    return 'सरकारी खरीद केंद्र, $km किमी दूर';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name मंडी, $km किमी दूर';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'सबसे अच्छा: $place। 10 क्विंटल पर आपके हाथ में करीब $amount आएगा।';
  }

  @override
  String demoSellExtra(String extra) {
    return 'यह सबसे अच्छी मंडी से $extra ज़्यादा है।';
  }

  @override
  String get demoStepOutlook => '3. अगले हफ़्ते का भाव';

  @override
  String get demoOutlookFixed =>
      'सरकारी खरीद का भाव तय है, इसलिए रुकने से वहाँ कुछ नहीं मिलता।';

  @override
  String get demoStepPool => '4. ट्रक साझा करें';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return '$village में आपके लॉट का ट्रक में $shared लगेगा, अकेले $alone नहीं। आप $saving बचाते हैं।';
  }

  @override
  String get demoPoolNone => 'अभी आपके गाँव में धान का कोई पूल खुला नहीं है।';

  @override
  String get demoOpenPool => 'पूल खोलें';

  @override
  String get demoOpenSell => 'सारे विकल्प देखें';

  @override
  String get demoStepFinal => '5. क्या करें';

  @override
  String demoFinalNow(String place, String amount) {
    return '10 क्विंटल अभी बेचें: $place। आपके हाथ में करीब $amount आएगा।';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'करीब एक हफ़्ता रुकें, फिर 10 क्विंटल बेचें: $place। भाव $expected के आसपास रहने की उम्मीद है।';
  }

  @override
  String demoFinalPool(String saving) {
    return 'अपना लॉट साझा ट्रक में भेजें और भाड़े में $saving बचाएँ।';
  }

  @override
  String get demoRetry =>
      'कहानी लोड नहीं हो सकी। इंटरनेट देखें और दोबारा कोशिश करें।';

  @override
  String get settingsDemoStoryTitle => 'किसान की कहानी';

  @override
  String get settingsDemoStoryBody => '10 क्विंटल धान, सवाल से जवाब तक देखें';

  @override
  String get livePricesTitle => 'आज के मंडी भाव';

  @override
  String get livePricesSubtitle =>
      'सरकारी एगमार्कनेट आँकड़े, रुपये प्रति क्विंटल';

  @override
  String get livePricesAll => 'सभी फसलें';

  @override
  String get livePricesMin => 'सबसे कम';

  @override
  String get livePricesMax => 'सबसे ज़्यादा';

  @override
  String get livePricesModal => 'सामान्य';

  @override
  String get livePricesEmpty => 'आज इस फसल का कोई भाव नहीं मिला।';

  @override
  String get livePricesError => 'भाव लोड नहीं हो सके।';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'ताज़ा भाव ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop का ताज़ा भाव, $day का: $mandi मंडी में $price रुपये प्रति क्विंटल। $verdict। सही दाम खोलता है।';
  }

  @override
  String pricesFromDay(String day) {
    return 'भाव $day के हैं, मंडी से मिले सबसे नए।';
  }

  @override
  String get cropTomato => 'टमाटर';

  @override
  String get cropOnion => 'प्याज';

  @override
  String get sellBestMspNearCaption => 'आपके सरकारी ख़रीद केंद्र पर';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'सबसे अच्छा भाव: आपके सरकारी ख़रीद केंद्र पर $price रुपये प्रति क्विंटल।';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'क्रम $rank: सरकारी ख़रीद, आपके हाथ में $net रुपये प्रति क्विंटल';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'सरकारी भाव · $crop';
  }

  @override
  String get transportEstimateNote => 'दूरी और भाड़ा अनुमानित हैं।';

  @override
  String get profileState => 'राज्य';

  @override
  String get profileDistrictError => 'अपना ज़िला भी चुनें';

  @override
  String get profileSearch => 'खोजें';

  @override
  String get profileSearchEmpty => 'कुछ नहीं मिला। दूसरी वर्तनी से खोजें।';

  @override
  String villageUseTyped(String name) {
    return '“$name” ही रखें';
  }

  @override
  String get villageNotVerified =>
      'सत्यापित नहीं: सरकारी गाँव सूची में नहीं है';

  @override
  String get villageListMissing =>
      'गाँवों की सूची नहीं खुली। ऊपर अपने गाँव का नाम लिखें।';

  @override
  String get homeChangePlace => 'अपना ज़िला चुनें';

  @override
  String get cropDoctorHelplineTitle => 'किसानों की मुफ़्त हेल्पलाइन';

  @override
  String get cropDoctorCallHelpline => 'हेल्पलाइन को फ़ोन करें';

  @override
  String get calendarDistrictNote =>
      'आपके ज़िले के महीने, सरकार के फ़सल कैलेंडर (2018) से। अपने KVK से पूछ लें।';

  @override
  String get calendarStateNote =>
      'आपके राज्य के आम महीने, सरकार के फ़सल कैलेंडर (2018) से। अपने KVK से पूछ लें।';

  @override
  String get calendarNone =>
      'आपके राज्य का सरकारी फ़सल कैलेंडर अभी यहाँ नहीं है। अपने KVK से पूछें, या किसान कॉल सेंटर 1800-180-1551 पर फ़ोन करें।';

  @override
  String get calendarError => 'कैलेंडर नहीं मिल सका। कृपया फिर कोशिश करें।';

  @override
  String get soilAdvisorMapNote =>
      'विश्व मिट्टी नक्शे (SoilGrids) से अनुमान, आपके खेत की जाँच नहीं। नाइट्रोजन, फ़ॉस्फ़ोरस और पोटाश के लिए मिट्टी जाँच ज़रूरी है। फ़सलों की ज़रूरत के आँकड़े नमूना हैं।';

  @override
  String chatOfflineSaved(String when) {
    return 'इंटरनेट नहीं है। यह जानकारी $when को सहेजी गई थी।';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$day को $mandi मंडी में $crop का भाव $price प्रति क्विंटल था।';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'सरकार $crop $price प्रति क्विंटल पर खरीदती है। पहले खरीद केंद्र पर पंजीकरण कराएँ।';
  }

  @override
  String get chatOfflineOldPrice =>
      'यह भाव एक हफ़्ते से ज़्यादा पुराना है। बेचने का फ़ैसला करने से पहले इंटरनेट से जुड़ें।';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'सबसे नज़दीकी मंडी $mandi है, $km किमी दूर।';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'आज का अनुमान: $low से $high°C, बारिश के साथ।';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'आज का अनुमान: $low से $high°C, बारिश नहीं।';
  }

  @override
  String get chatOfflineCannot =>
      'इसका जवाब देने के लिए इंटरनेट चाहिए। बिना इंटरनेट के आप यह पूछ सकते हैं:';

  @override
  String get chatOfflineVoice =>
      'बिना इंटरनेट के मैं बोली हुई बात नहीं समझ सकता। सवाल लिखें या इनमें से कोई चुनें:';
}
