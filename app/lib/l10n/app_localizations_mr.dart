// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get languageTitle => 'तुमची भाषा निवडा';

  @override
  String get languageContinue => 'पुढे जा';

  @override
  String get demoNotice =>
      'हा एक डेमो आहे. उत्तरे आधीच ठरलेली आहेत आणि भाव नमुना माहिती आहेत.';

  @override
  String get chatTitle => 'व्हॉइस चॅट';

  @override
  String get chatGreeting =>
      'नमस्कार! भाव, केव्हा विकायचे किंवा तुमच्या पिकाबद्दल विचारा. माइक दाबा किंवा एखादा प्रश्न निवडा.';

  @override
  String get chatInputHint => 'तुमचा प्रश्न लिहा';

  @override
  String get chatSend => 'पाठवा';

  @override
  String get chatReplay => 'उत्तर पुन्हा ऐका';

  @override
  String get chatStopReplay => 'उत्तर थांबवा';

  @override
  String get chatError => 'काहीतरी चुकले. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get micIdle => 'विचारण्यासाठी माइक दाबा';

  @override
  String get micListening => 'ऐकत आहे';

  @override
  String get micThinking => 'विचार करत आहे';

  @override
  String get micSpeaking => 'बोलत आहे';

  @override
  String get sellSmartTitle => 'स्मार्ट विक्री';

  @override
  String get cropPickerLabel => 'पीक निवडा';

  @override
  String get cropPaddy => 'भात';

  @override
  String get cropWheat => 'गहू';

  @override
  String get cropMaize => 'मका';

  @override
  String get verdictSellNow => 'आता विका';

  @override
  String get verdictHold => 'थांबा';

  @override
  String reasonLow(int percent) {
    return 'भाव नेहमीच्या पातळीपेक्षा $percent% कमी आहे. अशी घसरण अनेकदा आठवड्याभरात सुधारते. पीक टिकत असेल तर काही दिवस थांबा.';
  }

  @override
  String get reasonNormal =>
      'भाव नेहमीच्या पातळीजवळ आहे. थांबल्याने जास्त मिळण्याची शक्यता कमी आहे. विकण्यासाठी चांगली वेळ.';

  @override
  String reasonHigh(int percent) {
    return 'भाव नेहमीच्या पातळीपेक्षा $percent% जास्त आहे. पुन्हा घसरण्यापूर्वी विका.';
  }

  @override
  String get perQuintal => 'प्रति क्विंटल';

  @override
  String mandiLine(String mandi) {
    return 'बाजार: $mandi';
  }

  @override
  String get seeMandiList => 'बाजारांची यादी पहा';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict. $crop, प्रति क्विंटल $price रुपये, $mandi बाजार. $reason';
  }

  @override
  String get chartTitle => 'भावाचा कल';

  @override
  String get chartRange7 => '7 दिवस';

  @override
  String get chartRange30 => '30 दिवस';

  @override
  String chartCaption(String mandi) {
    return '$mandi बाजार, रुपये प्रति क्विंटल';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'गेल्या $days दिवसांतील भाव: $from रुपयांपासून $to रुपयांपर्यंत';
  }

  @override
  String chartStart(int days) {
    return '$days दिवसांपूर्वी';
  }

  @override
  String get chartToday => 'आज';

  @override
  String get mandiListTitle => 'कुठे विकायचे, जास्त हातात येण्याच्या क्रमाने';

  @override
  String get mandiListHint =>
      'तुमच्या हातात येणारी रक्कम म्हणजे भाव वजा वाहतूक, साठवण आणि शुल्क.';

  @override
  String get mandiBestBadge => 'सर्वोत्तम निव्वळ भाव';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'भाव $price वजा वाहतूक $transport, $km किमी अंतरावर';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'क्रमांक $rank: $mandi बाजार, निव्वळ भाव $net रुपये, $km किमी अंतरावर';
  }

  @override
  String get sellSmartError => 'भाव लोड करताना काहीतरी चुकले.';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String noPriceYet(String crop) {
    return '$crop साठी अजून भाव उपलब्ध नाही.';
  }

  @override
  String get pickAnotherCrop => 'वर दुसरे पीक निवडा.';

  @override
  String get trendUnavailable => 'कल उपलब्ध नाही';

  @override
  String get cropDoctorTitle => 'पीक डॉक्टर';

  @override
  String get cropDoctorGuideTitle => 'पानाचा स्पष्ट फोटो काढा';

  @override
  String get cropDoctorGuideHint =>
      'कॅमेरा जवळ धरा. दिवसाच्या उजेडात एक आजारी पान चौकटीत ठेवा.';

  @override
  String get cropDoctorGuideSemantics => 'चौकट मार्गदर्शक: एक पान चौकटीत ठेवा';

  @override
  String get cropDoctorTakePhoto => 'फोटो काढा';

  @override
  String get cropDoctorChooseGallery => 'गॅलरीतून निवडा';

  @override
  String get cropDoctorPhotoSemantics => 'तुमच्या पानाचा फोटो';

  @override
  String get cropDoctorAnalysing => 'तपासणी सुरू आहे';

  @override
  String get cropDoctorError =>
      'हा फोटो तपासता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get cropDoctorDiseaseRiceBlast => 'भाताचा करपा रोग';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% खात्री';
  }

  @override
  String get cropDoctorWhatToDo => 'काय करावे';

  @override
  String get cropDoctorProductIsoprothiolane => 'आयसोप्रोथिओलेन 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return '$product फवारा: प्रत्येक लिटर पाण्यात $mlString मिली.';
  }

  @override
  String get cropDoctorSprayTiming =>
      'वारा आणि पाऊस नसताना संध्याकाळी किंवा पहाटे फवारणी करा.';

  @override
  String get cropDoctorConfirmKvk => 'फवारणीपूर्वी तुमच्या KVK कडे विचारा.';

  @override
  String get cropDoctorKvkTitle => 'जवळचे KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km किमी अंतरावर';
  }

  @override
  String get cropDoctorCallKvk => 'KVK ला कॉल करा';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'फोन उघडता आला नाही. कृपया $phone वर डायल करा.';
  }

  @override
  String get cropDoctorAskByVoice => 'आवाजाने विचारा';

  @override
  String get cropDoctorAskRiceBlast =>
      'माझ्या पिकाला भाताचा करपा रोग झाला आहे. कोणते औषध फवारू?';

  @override
  String get cropDoctorCheckAnother => 'दुसरा फोटो तपासा';

  @override
  String get poolTitle => 'गाव पूल';

  @override
  String get poolIntro =>
      'एक ट्रक भरून चांगला भाव मिळवण्यासाठी तुमच्या गावातील शेतकऱ्यांसोबत सामील व्हा.';

  @override
  String get poolsEmptyTitle => 'अजून कोणताही पूल नाही';

  @override
  String get poolsEmptyHint => 'तुमच्या गावातील पूल इथे दिसतील.';

  @override
  String get poolsError => 'पूल लोड करताना काहीतरी चूक झाली.';

  @override
  String poolCardTitle(String crop, String village) {
    return '$village मधील $crop';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$targetString किलोपैकी $totalString';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% भरले';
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

    return '$village मधील $crop पूल: $percent टक्के भरला, $targetString किलोग्रॅमपैकी $totalString';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'खरेदीदाराची ऑफर: प्रति किलो $price';
  }

  @override
  String get poolNoOffer => 'अजून खरेदीदाराची ऑफर नाही';

  @override
  String get poolJoin => 'पूलमध्ये सामील व्हा';

  @override
  String get poolJoinedLabel => 'सामील झाला';

  @override
  String get poolFullLabel => 'पूल भरला';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'तुम्ही पूलमध्ये $kgString किलो जोडले.';
  }

  @override
  String get poolJoinFull => 'हा पूल भरला आहे. आता कोणीही सामील होऊ शकत नाही.';

  @override
  String get poolJoinAlready => 'तुम्ही आधीच या पूलमध्ये आहात.';

  @override
  String get poolJoinFailed =>
      'पूलमध्ये सामील होता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get poolDetailTitle => 'पूलचा तपशील';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ट्रक भरण्यासाठी आणखी $kgString किलो हवे';
  }

  @override
  String get poolTruckFull => 'ट्रक भरला आहे';

  @override
  String get poolNoOfferHint =>
      'खरेदीदाराने ऑफर दिल्यावर प्रत्येक शेतकऱ्याचा वाटा इथे दिसेल.';

  @override
  String get poolMembersHeading => 'या पूलमधील शेतकरी';

  @override
  String get poolMemberYou => 'तुम्ही';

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
    return 'वाटा: $amount';
  }

  @override
  String get poolNotFound => 'हा पूल आता उपलब्ध नाही.';

  @override
  String get soilAdvisorTitle => 'माती आणि पीक सल्ला';

  @override
  String get soilAdvisorDistrictLabel => 'तुमचा जिल्हा';

  @override
  String get soilAdvisorSeasonLabel => 'हंगाम';

  @override
  String get districtBargarh => 'बारगढ';

  @override
  String get districtSambalpur => 'संबलपूर';

  @override
  String get districtKoraput => 'कोरापुट';

  @override
  String get seasonKharif => 'खरीप (पावसाळा)';

  @override
  String get seasonRabi => 'रब्बी (हिवाळा)';

  @override
  String get seasonZaid => 'जायद (उन्हाळा)';

  @override
  String get cropGroundnut => 'भुईमूग';

  @override
  String get cropMustard => 'मोहरी';

  @override
  String get cropChickpea => 'हरभरा';

  @override
  String get cropMoong => 'मूग';

  @override
  String get soilAdvisorDemoNote =>
      'डेमोसाठी नमुना मातीची मूल्ये, ही माती तपासणी नाही.';

  @override
  String get soilAdvisorLoading => 'माती वाचली जात आहे';

  @override
  String get soilAdvisorBestCrops => 'तुमच्या मातीसाठी सर्वोत्तम पिके';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% योग्य';
  }

  @override
  String get soilFactorPh => 'मातीचा pH';

  @override
  String get soilFactorOrganicCarbon => 'सेंद्रिय कर्ब';

  @override
  String get soilFactorNitrogen => 'नायट्रोजन';

  @override
  String get soilFactorPhosphorus => 'स्फुरद';

  @override
  String get soilFactorPotassium => 'पालाश';

  @override
  String get soilReasonFitsWell =>
      'तुमच्या मातीची सर्व मूल्ये यासाठी योग्य आहेत.';

  @override
  String soilReasonLow(String factor) {
    return 'यासाठी $factor कमी आहे.';
  }

  @override
  String soilReasonHigh(String factor) {
    return 'यासाठी $factor जास्त आहे.';
  }

  @override
  String get soilReasonTexture => 'तुमच्या मातीचा पोत यासाठी सर्वोत्तम नाही.';

  @override
  String get soilAdvisorNoSeason =>
      'या हंगामासाठी अजून कोणतीही पिके यादीत नाहीत.';

  @override
  String get soilAdvisorNoMatch =>
      'या हंगामातील कोणतेही पीक या मातीला चांगले जुळत नाही. तुमच्या KVK कडून सल्ला घ्या.';

  @override
  String get soilAdvisorError =>
      'माती वाचता आली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get soilAdvisorAskByVoice => 'आवाजाने विचारा';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'माझ्या मातीत कोणते पीक घ्यावे? माझी माती $crop साठी योग्य आहे.';
  }

  @override
  String get navHome => 'मुख्यपृष्ठ';

  @override
  String get navSell => 'विक्री';

  @override
  String get navVillage => 'गाव';

  @override
  String get navDoctor => 'डॉक्टर';

  @override
  String get languageChange => 'भाषा बदला';

  @override
  String get alertsTitle => 'सूचना';

  @override
  String get schemesTitle => 'योजना शोधा';

  @override
  String get homeGreeting => 'नमस्कार';

  @override
  String homeGreetingName(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get homeWeather => '28°C, ऊन · बरगढ';

  @override
  String homeBestPrice(String crop) {
    return 'आजचा भाव · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / क्विं.';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi बाजार · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop चा आजचा भाव: $mandi बाजारात प्रति क्विंटल $price रुपये. $verdict. स्मार्ट विक्री उघडते.';
  }

  @override
  String get homeAskTitle => 'काहीही आवाजाने विचारा';

  @override
  String get homeAskSubtitle => 'माइक दाबा आणि तुमच्या भाषेत बोला';

  @override
  String get homeAskButton => 'आवाजाने विचारा';

  @override
  String get homeServices => 'सेवा';

  @override
  String get tileSellSmart => 'स्मार्ट विक्री';

  @override
  String get tileVillagePool => 'गाव पूल';

  @override
  String get tileCropDoctor => 'पीक डॉक्टर';

  @override
  String get tileSoilAdvisor => 'माती सल्लागार';

  @override
  String get tileSchemes => 'सरकारी योजना';

  @override
  String get chatSubtitle => 'बोला किंवा तुमचा प्रश्न लिहा';

  @override
  String get sellSmartSubtitle => 'तुमच्या पिकाला सर्वोत्तम भाव मिळवा';

  @override
  String get poolSubtitle =>
      'जवळच्या शेतकऱ्यांसोबत पूलमध्ये सामील व्हा किंवा नवा तयार करा';

  @override
  String get cropDoctorSubtitle => 'पिकाच्या समस्या ओळखा आणि उपाय मिळवा';

  @override
  String get soilAdvisorSubtitle => 'या हंगामात तुमच्या मातीला योग्य पिके';

  @override
  String get sellBestNetTitle => 'सर्व खर्चानंतर सर्वोत्तम भाव';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi बाजारात, $km किमी अंतरावर';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'सर्व खर्चानंतरचा सर्वोत्तम भाव: $mandi बाजारात प्रति क्विंटल $price रुपये, $km किमी अंतरावर.';
  }

  @override
  String get alertsSubtitle => 'तुमच्या शेतासाठी हवामान आणि भावाच्या बातम्या';

  @override
  String get alertsFilterAll => 'सर्व';

  @override
  String get alertsFilterWeather => 'हवामान';

  @override
  String get alertsFilterPrice => 'भाव';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count तासांपूर्वी',
      one: '1 तासापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवसांपूर्वी',
      one: 'काल',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'भाव पहा';

  @override
  String get alertRainTitle => 'उद्या जोरदार पावसाची शक्यता';

  @override
  String get alertRainBody => 'कापलेले भात झाकून ठेवा आणि फवारणी पुढे ढकला.';

  @override
  String get alertPaddyTitle => 'भाताचा भाव स्थिर आहे';

  @override
  String get alertPaddyBody =>
      'विक्रीसाठी चांगला आठवडा. वाहतुकीनंतर कोणता बाजार सर्वात जास्त देतो ते पहा.';

  @override
  String get alertHeatTitle => 'या आठवड्यात दुपारी उष्णता राहील';

  @override
  String get alertHeatBody => 'पहाटे किंवा संध्याकाळी पिकांना पाणी द्या.';

  @override
  String get alertWheatTitle => 'गव्हाचा भाव घसरत आहे';

  @override
  String get alertWheatBody =>
      'साठवता आले तर थांबल्यास जास्त मिळू शकते. आधी भावाचा कल पहा.';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind सूचना, $time. $title. $body';
  }

  @override
  String get schemesSubtitle =>
      'तुमचे राज्य आणि पीक निवडा, तुमच्यासाठी योजना पहा';

  @override
  String get schemesResultTitle => 'तुम्हाला मिळू शकणाऱ्या योजना';

  @override
  String get schemesResultHint =>
      'जवळच्या सामायिक सेवा केंद्रात किंवा कृषी कार्यालयात खात्री करा.';

  @override
  String get schemePmKisanName => 'पीएम-किसान';

  @override
  String get schemePmKisanBenefit =>
      'वर्षाला ₹6,000, तीन हप्त्यांत तुमच्या बँक खात्यात.';

  @override
  String get schemePmfbyName => 'पीक विमा (पीएमएफबीवाय)';

  @override
  String get schemePmfbyBenefit =>
      'दुष्काळ, पूर, कीड आणि रोगामुळे होणाऱ्या पीक नुकसानीसाठी विमा. कमी हप्ता.';

  @override
  String get schemeKccName => 'किसान क्रेडिट कार्ड';

  @override
  String get schemeKccBenefit =>
      'कमी व्याजदराने शेतीसाठी कर्ज. तुमच्या बँकेत अर्ज करा.';

  @override
  String get schemeSoilCardName => 'मृदा आरोग्य पत्रिका';

  @override
  String get schemeSoilCardBenefit =>
      'मोफत माती परीक्षण आणि तुमच्या शेतासाठी खताचा सल्ला.';

  @override
  String get welcomeSpeakTitle => 'फक्त बोला';

  @override
  String get welcomeSpeakBody =>
      'तुमच्या स्वतःच्या भाषेत भाव, पिके आणि योजनांबद्दल विचारा.';

  @override
  String get welcomeSellTitle => 'सर्वोत्तम भावाने विका';

  @override
  String get welcomeSellBody =>
      'वाहतुकीनंतर कोणता बाजार तुम्हाला सर्वात जास्त देतो ते पहा.';

  @override
  String get welcomePoolTitle => 'एकत्र पुढे जा';

  @override
  String get welcomePoolBody =>
      'चांगला भाव मिळवण्यासाठी शेजाऱ्यांसोबत तुमचे उत्पादन एकत्र करा.';

  @override
  String welcomePage(int page, int total) {
    return '$total पैकी पान $page';
  }

  @override
  String get welcomeNext => 'पुढे';

  @override
  String get welcomeSkip => 'वगळा';

  @override
  String get welcomeStart => 'सुरू करा';

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get signInSubtitle => 'आम्ही तुमच्या फोनवर एक कोड पाठवू';

  @override
  String get signInPhoneLabel => 'मोबाइल नंबर';

  @override
  String get signInPhoneError => '10 अंकी मोबाइल नंबर टाका';

  @override
  String get signInSendCode => 'कोड पाठवा';

  @override
  String get signInCodeLabel => '4 अंकी कोड';

  @override
  String signInCodeSent(String phone) {
    return '+91 $phone वर कोड पाठवला';
  }

  @override
  String get signInDemoHint =>
      'डेमो मोड: कोणताही संदेश पाठवला जात नाही. 1234 टाका.';

  @override
  String get signInVerify => 'तपासा';

  @override
  String get signInCodeError => 'तो कोड चुकीचा आहे. 1234 टाका.';

  @override
  String get signInChangeNumber => 'नंबर बदला';

  @override
  String get signInGuest => 'पाहुणे म्हणून पुढे जा';

  @override
  String get profileTitle => 'तुमची शेती';

  @override
  String get profileSubtitle =>
      'यामुळे आम्हाला तुमच्या शेतासाठी सल्ला देता येतो';

  @override
  String get profileName => 'तुमचे नाव';

  @override
  String get profileNameError => 'तुमचे नाव टाका';

  @override
  String get profileVillage => 'गाव';

  @override
  String get profileDistrict => 'जिल्हा';

  @override
  String get profileLand => 'जमीन एकरमध्ये';

  @override
  String get profileCrops => 'मुख्य पिके';

  @override
  String get profileSave => 'जतन करा';

  @override
  String get profileSkip => 'आत्ता वगळा';

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get settingsSubtitle => 'भाषा, प्रोफाइल आणि अॅपची माहिती';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsProfile => 'माझे शेती प्रोफाइल';

  @override
  String get settingsProfileEmpty => 'अजून भरलेले नाही';

  @override
  String get settingsAccount => 'खाते';

  @override
  String get settingsGuest => 'पाहुणे';

  @override
  String get settingsSignIn => 'साइन इन';

  @override
  String get settingsSignOut => 'साइन आउट';

  @override
  String get settingsDemoTitle => 'डेमो मोड';

  @override
  String get settingsDemoBody =>
      'या डेमोमधील भाव, उत्तरे आणि आवाजाच्या क्लिप नमुना माहिती आहेत.';

  @override
  String get settingsAboutTitle => 'BhoomiIQ बद्दल';

  @override
  String get settingsAboutBody => 'लहान शेतकऱ्यांसाठी आवाजावर चालणारा सहाय्यक.';

  @override
  String get poolTabMine => 'माझे गाव';

  @override
  String get poolTabNearby => 'जवळपास';

  @override
  String get poolMineEmpty => 'तुमच्या गावात अजून पूल नाही. खाली एक सुरू करा.';

  @override
  String get poolNearbyEmpty => 'सध्या जवळपास कोणताही पूल नाही.';

  @override
  String poolDistance(int km) {
    return '$km किमी अंतरावर';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शेतकरी',
      one: '1 शेतकरी',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'अपेक्षित विक्री';

  @override
  String get poolBetterPrice => 'चांगला भाव';

  @override
  String poolBetterPriceValue(String amount) {
    return 'बाजारापेक्षा प्रति किलो $amount जास्त';
  }

  @override
  String get poolBuyers => 'खरेदीदार';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खरेदीदार इच्छुक',
      one: '1 खरेदीदार इच्छुक',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'पूलचा तपशील पहा';

  @override
  String get poolCreate => 'नवीन लॉट तयार करा';

  @override
  String get poolCreateTitle => 'तुमच्या गावात पूल सुरू करा';

  @override
  String get poolCreateHint =>
      'एक पीक निवडा आणि तुमच्याकडे किती आहे ते सांगा. तोच पहिला लॉट, शेजारी त्यात सामील होऊ शकतात.';

  @override
  String get poolCreateQuantityLabel => 'तुमचा लॉट';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '1 ते $maxString किलोमधील पूर्ण संख्या टाका.';
  }

  @override
  String get poolKgUnit => 'किलो';

  @override
  String get poolCreateStart => 'पूल सुरू करा';

  @override
  String poolCreatedSnack(String crop) {
    return 'तुमचा $crop पूल सुरू झाला.';
  }

  @override
  String get poolCreateFailed =>
      'पूल सुरू करता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get poolDemoNote =>
      'डेमो मोड: पूल, खरेदीदार आणि भाव नमुना माहिती आहे.';

  @override
  String get cropDoctorResultLabel => 'संभाव्य समस्या';

  @override
  String get cropDoctorDemoNote =>
      'डेमो मोड: प्रत्येक फोटोला हा नमुना निकाल मिळतो.';

  @override
  String get languageSubtitle =>
      'तुम्हाला ज्या भाषेत बोलायचे आणि वाचायचे ती भाषा निवडा';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return '$days दिवसांत $amount ($percent%) वाढ';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return '$days दिवसांत $amount ($percent%) घट';
  }

  @override
  String chartChangeFlat(int days) {
    return '$days दिवसांत बदल नाही';
  }

  @override
  String get schemesStateLabel => 'तुमचे राज्य';

  @override
  String get schemesCropLabel => 'तुमचे पीक';

  @override
  String get stateOdisha => 'ओडिशा';

  @override
  String get stateWestBengal => 'पश्चिम बंगाल';

  @override
  String get stateTelangana => 'तेलंगणा';

  @override
  String get stateMaharashtra => 'महाराष्ट्र';

  @override
  String schemesLandKnown(String acres) {
    return 'तुमच्या प्रोफाइलमधील $acres एकर जमिनीनुसार योजना जुळवल्या.';
  }

  @override
  String get schemesLoading => 'योजना शोधत आहे';

  @override
  String get schemesError =>
      'योजना लोड करता आल्या नाहीत. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get schemesEmpty => 'सध्या कोणतीही योजना यादीत नाही.';

  @override
  String get schemesNoMatch =>
      'या राज्य आणि पिकासाठी यादीत कोणतीही योजना जुळत नाही. जवळच्या कृषी कार्यालयात विचारा.';

  @override
  String get schemesSeeDetails => 'तपशील पहा';

  @override
  String get schemeDetailBenefit => 'तुम्हाला काय मिळेल';

  @override
  String get schemeDetailAbout => 'या योजनेबद्दल';

  @override
  String get schemeDetailEligibility => 'कोण घेऊ शकते';

  @override
  String get schemeDetailHowToApply => 'अर्ज कसा करावा';

  @override
  String get schemeDetailNotFound => 'ही योजना सापडली नाही.';

  @override
  String get schemeEligAllStates => 'प्रत्येक राज्यात उपलब्ध';

  @override
  String schemeEligStates(String states) {
    return 'फक्त $states मध्ये';
  }

  @override
  String get schemeEligAllCrops => 'कोणतेही पीक';

  @override
  String schemeEligCrops(String crops) {
    return 'फक्त $crops साठी';
  }

  @override
  String get schemeEligAnyLand => 'जमिनीचे कोणतेही क्षेत्र';

  @override
  String schemeEligLandUpTo(String hectares) {
    return '$hectares हेक्टरपर्यंत जमीन';
  }

  @override
  String get schemePmKisanAbout =>
      'जमीन असलेल्या शेतकरी कुटुंबांसाठी उत्पन्न सहाय्य.';

  @override
  String get schemePmKisanApply =>
      'जवळच्या सामायिक सेवा केंद्रात किंवा पीएम-किसान पोर्टलवर नोंदणी करा. आधार, जमिनीचा उतारा आणि बँक पासबुक सोबत ठेवा.';

  @override
  String get schemePmfbyAbout =>
      'हवामान, कीड किंवा रोगामुळे अधिसूचित पिकाचे नुकसान झाल्यास भरपाई देणारा विमा.';

  @override
  String get schemePmfbyApply =>
      'तुमच्या पिकाच्या अंतिम तारखेपूर्वी बँक, सामायिक सेवा केंद्र किंवा पीक विमा पोर्टलद्वारे अर्ज करा. जमिनीचा उतारा आणि बँक तपशील सोबत ठेवा.';

  @override
  String get schemeKccAbout =>
      'कमी व्याजाच्या शेती कर्जासाठी क्रेडिट कार्ड, बियाणे, खत आणि इतर शेती खर्चासाठी.';

  @override
  String get schemeKccApply =>
      'जमिनीचा उतारा, ओळखपत्र आणि फोटो घेऊन तुमच्या बँकेत किंवा सहकारी संस्थेत जा.';

  @override
  String get schemeSoilCardAbout =>
      'तुमच्या मातीतील पोषक तत्त्वांचा मोफत अहवाल, कोणते खत वापरावे याच्या सल्ल्यासह.';

  @override
  String get schemeSoilCardApply =>
      'कृषी कार्यालय किंवा कृषी विज्ञान केंद्रात मातीचा नमुना द्या. तपासणीनंतर पत्रिका मिळते.';

  @override
  String get schemeKaliaName => 'सीएम-किसान (ओडिशा)';

  @override
  String get schemeKaliaBenefit =>
      'लहान आणि अल्पभूधारक शेतकऱ्यांना वर्षाला ₹4,000, दोन हप्त्यांत तुमच्या बँक खात्यात. पीएम-किसानसह मिळून वर्षाला ₹10,000 पर्यंत.';

  @override
  String get schemeKaliaAbout =>
      'ओडिशा सरकारची योजना, जिने कालियाची जागा घेतली. ती लहान आणि अल्पभूधारक शेतकऱ्यांना शेतीच्या खर्चात मदत करते.';

  @override
  String get schemeKaliaApply =>
      'कृषक ओडिशा पोर्टलवर नोंदणी करा, मग cmkisan.odisha.gov.in वर किंवा तुमच्या तालुका कृषी कार्यालयात अर्ज करा. आधार आणि बँक पासबुक तयार ठेवा. हेल्पलाइन: 155333.';

  @override
  String get schemeOilseedsName => 'तेलबिया अभियान';

  @override
  String get schemeOilseedsBenefit =>
      'भुईमूग आणि मोहरीसाठी चांगले बियाणे आणि शेती साहित्यात मदत.';

  @override
  String get schemeOilseedsAbout =>
      'केंद्र सरकारची योजना, जी तेलबिया पिके घेणाऱ्या शेतकऱ्यांना मदत करते.';

  @override
  String get schemeOilseedsApply =>
      'तेलबियांसाठी बियाणे आणि साहित्य मदतीबद्दल तालुका कृषी कार्यालय किंवा कृषी विज्ञान केंद्रात विचारा.';

  @override
  String get schemesLandLabel => 'तुमच्या जमिनीचे क्षेत्र';

  @override
  String get schemesLandNotSure => 'माहीत नाही';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return '$hectares हेक्टरपर्यंत (सुमारे $acres एकर)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return '$hectares हेक्टरपेक्षा जास्त';
  }

  @override
  String get languageDraftLabel => 'मसुदा भाषांतर, अजून तपासलेले नाही';

  @override
  String get cropDoctorDiseaseBrownSpot => 'तपकिरी ठिपके रोग';

  @override
  String get cropDoctorDiseaseLeafBlight => 'जिवाणूजन्य पानांचा करपा रोग';

  @override
  String get cropDoctorHealthy => 'पान निरोगी दिसते आहे';

  @override
  String get cropDoctorUnknown => 'या फोटोवरून स्पष्ट समजत नाही';

  @override
  String get cropDoctorResultPlainLabel => 'निकाल';

  @override
  String get cropDoctorAiNote =>
      'भाताच्या पानाचा एक फोटो पाहून AI ने हे तपासले आहे. हे चुकीचेही असू शकते.';

  @override
  String get cropDoctorRetakeStep =>
      'दिवसाच्या उजेडात आणखी एक फोटो घ्या, फ्रेममध्ये भाताचे एकच पान पूर्ण असावे.';

  @override
  String get cropDoctorStillSickStep =>
      'पीक आजारी दिसल्यास KVK ला पान दाखवा. अंदाजाने फवारणी करू नका.';

  @override
  String get cropDoctorHealthyStep =>
      'फवारणीची गरज नाही. काही दिवसांनी पाने तपासत राहा.';

  @override
  String get cropDoctorAskKvkStep =>
      'काहीही फवारण्यापूर्वी कोणते औषध आणि किती वापरायचे ते KVK ला विचारा.';

  @override
  String get cropDoctorAskBrownSpot =>
      'माझ्या भाताला तपकिरी ठिपके रोग झाला आहे. मी काय करू?';

  @override
  String get cropDoctorAskLeafBlight =>
      'माझ्या भाताला जिवाणूजन्य करपा रोग झाला आहे. मी काय करू?';

  @override
  String get cropDoctorAskHealthy => 'माझे भात रोगमुक्त कसे ठेवू?';

  @override
  String get cropDoctorAskUnknown =>
      'माझ्या भाताची पाने आजारी दिसत आहेत. मी काय करू?';

  @override
  String get chatNotHeard =>
      'मला ऐकू आले नाही. माइक दाबा आणि फोनजवळ पुन्हा बोला.';

  @override
  String get chatMicBlocked =>
      'माइकची परवानगी नाही. फोनच्या सेटिंगमध्ये परवानगी द्या, किंवा तुमचा प्रश्न लिहा.';

  @override
  String get chatVoiceDown =>
      'सध्या आवाज काम करत नाही. कृपया तुमचा प्रश्न लिहा.';

  @override
  String chatNoVoice(String language) {
    return 'या फोनमध्ये $language भाषेचा आवाज नाही, म्हणून उत्तर फक्त लिखित राहील.';
  }

  @override
  String get chatTryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get chatOpenSettings => 'सेटिंग्ज उघडा';

  @override
  String get chatCallWhatsApp => 'व्हॉट्सॲपवर कॉल करा';

  @override
  String get chatCallWhatsAppFailed =>
      'व्हॉट्सॲप उघडता आले नाही. ते फोनमध्ये आहे का ते तपासा.';

  @override
  String get micTapToStop => 'थांबवण्यासाठी दाबा';

  @override
  String get chatOffline =>
      'कनेक्शन नाही. इंटरनेट तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get micRecording => 'ऐकत आहे. बोलून झाल्यावर दाबा.';

  @override
  String get alertsEmpty =>
      'सध्या कोणतीही सूचना नाही. हवामान ठीक आहे आणि भाव स्थिर आहेत.';

  @override
  String get alertsFilterEmpty => 'सध्या येथे काही नाही.';

  @override
  String get alertsError => 'सूचना लोड करता आल्या नाहीत.';

  @override
  String get serverSampleNote =>
      'दाखवलेले भाव, पूल आणि मातीची मूल्ये नमुना माहिती आहे.';

  @override
  String get settingsServerTitle => 'सर्व्हर';

  @override
  String get settingsServerLive =>
      'जोडले आहे. भाव, पूल आणि उत्तरे सर्व्हरवरून येत आहेत.';

  @override
  String get settingsServerSample =>
      'जोडले आहे. सर्व्हर नमुना माहिती दाखवत आहे.';

  @override
  String get settingsServerOffline => 'जोडलेले नाही. पुन्हा प्रयत्न करत आहे.';

  @override
  String get settingsServerChecking => 'जोडत आहे';

  @override
  String get skyClear => 'निरभ्र';

  @override
  String get skyCloudy => 'ढगाळ';

  @override
  String get skyFog => 'धुके';

  @override
  String get skyRain => 'पाऊस';

  @override
  String get skyStorm => 'विजांसह पाऊस';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C, $sky · $place';
  }

  @override
  String get sellPoolCrop => 'शेजाऱ्यांसोबत हे पीक एकत्र करा';

  @override
  String get schemeDetailDocuments => 'तयार ठेवायची कागदपत्रे';

  @override
  String get schemeDocumentsHint =>
      'प्रत्येक कागद तुमच्याकडे असेल तेव्हा त्यावर टॅप करा.';

  @override
  String get schemeDocAadhaar => 'आधार कार्ड';

  @override
  String get schemeDocBank => 'खाते क्रमांकासह बँक पासबुक';

  @override
  String get schemeDocLand => 'जमिनीची नोंद (सातबारा किंवा पट्टा)';

  @override
  String get schemeDocPhoto => 'पासपोर्ट आकाराचा फोटो';

  @override
  String get schemeDocMobile => 'आधारशी जोडलेला मोबाइल नंबर';

  @override
  String get schemeDocSowing => 'पेरणीचा पुरावा, तुमच्या पिकाच्या तपशिलासह';

  @override
  String get schemeShare => 'ही योजना शेअर करा';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nतुम्हाला मिळेल: $benefit\n\nअर्ज कसा करावा: $apply\n\nतयार ठेवा: $documents\n\nBhoomiIQ वरून पाठवले. अर्ज करण्यापूर्वी सध्याचे नियम तपासा.';
  }

  @override
  String get schemeShareFailed =>
      'शेअरिंग उघडता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get homeTodayTitle => 'आज तुमच्यासाठी';

  @override
  String homeTodayAlert(String title) {
    return 'सूचना: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'योजना: $name';
  }

  @override
  String get schemesAskByVoice => 'आवाजाने विचारा';

  @override
  String get schemesAskQuestion => 'मला कोणत्या सरकारी योजना मिळू शकतात?';

  @override
  String get schemePmKisanAskQuestion => 'PM-KISAN साठी अर्ज कसा करू?';

  @override
  String offlineNotice(String when) {
    return 'ऑफलाइन. $when रोजी जतन केलेली माहिती दाखवत आहे.';
  }

  @override
  String get offlineSavedPrices => 'ऑफलाइन, जतन केलेले भाव';

  @override
  String get settingsOfflineTitle => 'डेमो: इंटरनेट नसल्याचे दाखवा';

  @override
  String get settingsOfflineOff => 'बंद. भाव आणि योजना नेहमीप्रमाणे लोड होतील.';

  @override
  String get settingsOfflineOn =>
      'चालू. भाव आणि योजना शेवटची जतन केलेली माहिती दाखवतील.';

  @override
  String get settingsTurnOn => 'चालू करा';

  @override
  String get settingsTurnOff => 'बंद करा';

  @override
  String get calendarTitle => 'पीक दिनदर्शिका';

  @override
  String get calendarSubtitle => 'तुमच्या शेतात महिन्याप्रमाणे काय करायचे';

  @override
  String calendarSow(String crop) {
    return '$crop पेरा';
  }

  @override
  String calendarCare(String crop) {
    return '$crop ला पाणी आणि खत द्या';
  }

  @override
  String calendarHarvest(String crop) {
    return '$crop कापा';
  }

  @override
  String get calendarNow => 'या महिन्यात';

  @override
  String get calendarSoon => 'पुढच्या महिन्यात';

  @override
  String get calendarLater => 'नंतर';

  @override
  String calendarMonths(String start, String end) {
    return '$start ते $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title. $status. $months';
  }

  @override
  String get calendarDemoNote =>
      'डेमोसाठी नमुना हंगाम. खऱ्या तारखा तुमच्या जिल्ह्यावर आणि पावसावर अवलंबून बदलतात.';

  @override
  String get alertsFilterCalendar => 'दिनदर्शिका';

  @override
  String get alertsOpenCalendar => 'पीक दिनदर्शिका उघडा';

  @override
  String homeTodayCalendar(String task) {
    return 'पीक दिनदर्शिका: $task';
  }

  @override
  String get netLotLabel => 'विकायचे प्रमाण';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals क्विंटल';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return '$quintals क्विंटलवर तुमच्या हातात सुमारे $amount येतील';
  }

  @override
  String get netRowPrice => 'भाव';

  @override
  String netRowTransport(int km) {
    return 'वाहतूक, $km किमी';
  }

  @override
  String get netRowStorage => 'साठवण';

  @override
  String get netRowFees => 'शुल्क';

  @override
  String get netRowNet => 'तुमच्या हातात';

  @override
  String get netPerQuintal => 'रुपये प्रति क्विंटल';

  @override
  String get mspOptionName => 'सरकारी खरेदी (एमएसपी)';

  @override
  String get mspNote =>
      'सरकारी भाव, MSP सह. आधी केंद्रावर नोंदणी करा. पैसे मिळण्यास काही दिवस लागू शकतात.';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'क्रम $rank: सरकारी खरेदी, तुमच्या हातात $net रुपये प्रति क्विंटल, $km किमी दूर';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'सरकारी खरेदी केंद्रावर, $km किमी दूर';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'सर्व खर्चानंतरचा सर्वोत्तम भाव: सरकारी खरेदी केंद्रावर प्रति क्विंटल $price रुपये, $km किमी अंतरावर.';
  }

  @override
  String forecastTitle(int days) {
    return 'पुढील $days दिवसांत भाव';
  }

  @override
  String forecastExpected(String price) {
    return 'अंदाज: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return '$low ते $high दरम्यान राहण्याची शक्यता';
  }

  @override
  String get forecastWait =>
      'थांबा: पीक ठेवण्याच्या खर्चापेक्षा जास्त भाव वाढण्याची शक्यता आहे.';

  @override
  String get forecastSellNow =>
      'आताच विका: थांबल्याने फायदा कमी आहे, किंवा भाव घसरू शकतो.';

  @override
  String get forecastNote =>
      'अलीकडील भावांवरून काढलेला ढोबळ अंदाज. ही पक्की हमी नाही.';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'पुढील $days दिवसांत भाव: अंदाज $price रुपये, $low ते $high रुपयांदरम्यान. $advice';
  }

  @override
  String get poolSavingsTitle => 'वाहतूक: एकट्याने की एकत्र';

  @override
  String poolSavingsAlone(String amount) {
    return 'प्रत्येक शेतकरी एकट्याने: एकूण $amount';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'एक संयुक्त ट्रक: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'एकत्र आल्याने तुम्ही $amount वाचवता';
  }

  @override
  String get poolSavingsEveryone =>
      'प्रत्येक शेतकऱ्याचा खर्च एकट्याने जाण्यापेक्षा कमी आहे.';

  @override
  String get poolSavingsNotEveryone =>
      'काही शेतकऱ्यांना एकट्याने जाण्यापेक्षा जास्त द्यावे लागेल. सामील होण्यापूर्वी विचारा.';

  @override
  String get poolSavingsNote =>
      'ट्रकचा खर्च वजनानुसार वाटला जातो, जणू ट्रक भरलेला आहे.';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'ट्रक: $share (एकट्याने $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'खात्री जास्त';

  @override
  String get cropDoctorConfMedium => 'बऱ्यापैकी खात्री';

  @override
  String get cropDoctorConfLow => 'खात्री कमी';

  @override
  String get cropDoctorLowTitle => 'या फोटोबद्दल मला खात्री नाही';

  @override
  String get cropDoctorLowBody =>
      'आता फवारणी करू नका. अधिक स्पष्ट फोटो घ्या, किंवा KVK तज्ज्ञांना विचारा.';

  @override
  String get cropDoctorRetakePhoto => 'फोटो पुन्हा घ्या';

  @override
  String get cropDoctorAskKvk => 'KVK ला विचारा';

  @override
  String get demoTitle => 'शेतकऱ्याची गोष्ट';

  @override
  String get demoSubtitle =>
      '10 क्विंटल भात, प्रश्नापासून काय करायचे येथपर्यंत';

  @override
  String get demoStepAsk => '1. आवाजाने विचारा';

  @override
  String get demoQuestion => 'माझ्याकडे 10 क्विंटल भात आहे. कुठे विकू?';

  @override
  String get demoAskButton => 'हे आवाजाने विचारा';

  @override
  String get demoStepSell => '2. कुठे विकायचे';

  @override
  String demoPlaceMsp(int km) {
    return 'सरकारी खरेदी केंद्र, $km किमी दूर';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name बाजार, $km किमी दूर';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'सर्वोत्तम: $place. 10 क्विंटलवर तुमच्या हातात सुमारे $amount येतील.';
  }

  @override
  String demoSellExtra(String extra) {
    return 'हे सर्वोत्तम बाजारापेक्षा $extra जास्त आहे.';
  }

  @override
  String get demoStepOutlook => '3. पुढील आठवड्याचा भाव';

  @override
  String get demoOutlookFixed =>
      'सरकारी खरेदीचा भाव ठरलेला आहे, त्यामुळे थांबून तिथे काही मिळत नाही.';

  @override
  String get demoStepPool => '4. ट्रक वाटून घ्या';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return '$village मध्ये तुमच्या लॉटला संयुक्त ट्रकमध्ये $shared लागतील, एकट्याने $alone नाही. तुम्ही $saving वाचवता.';
  }

  @override
  String get demoPoolNone =>
      'सध्या तुमच्या गावात भाताचा कोणताही पूल उघडा नाही.';

  @override
  String get demoOpenPool => 'पूल उघडा';

  @override
  String get demoOpenSell => 'सर्व पर्याय पहा';

  @override
  String get demoStepFinal => '5. काय करायचे';

  @override
  String demoFinalNow(String place, String amount) {
    return '10 क्विंटल आताच विका: $place. तुमच्या हातात सुमारे $amount येतील.';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'सुमारे एक आठवडा थांबा, मग 10 क्विंटल विका: $place. भाव $expected च्या आसपास राहण्याची अपेक्षा.';
  }

  @override
  String demoFinalPool(String saving) {
    return 'तुमचा लॉट संयुक्त ट्रकमध्ये पाठवा आणि वाहतुकीत $saving वाचवा.';
  }

  @override
  String get demoRetry =>
      'गोष्ट लोड करता आली नाही. इंटरनेट तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get settingsDemoStoryTitle => 'शेतकऱ्याची गोष्ट';

  @override
  String get settingsDemoStoryBody =>
      '10 क्विंटल भात, प्रश्नापासून उत्तरापर्यंत पहा';

  @override
  String get livePricesTitle => 'आजचे मंडी भाव';

  @override
  String get livePricesSubtitle =>
      'सरकारी अ‍ॅगमार्कनेट माहिती, रुपये प्रति क्विंटल';

  @override
  String get livePricesAll => 'सर्व पिके';

  @override
  String get livePricesMin => 'सर्वात कमी';

  @override
  String get livePricesMax => 'सर्वात जास्त';

  @override
  String get livePricesModal => 'सामान्य';

  @override
  String get livePricesEmpty => 'आज या पिकाचा भाव मिळाला नाही.';

  @override
  String get livePricesError => 'भाव लोड करता आले नाहीत.';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'ताजा भाव ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop चा ताजा भाव, $day: $mandi बाजारात प्रति क्विंटल $price रुपये. $verdict. स्मार्ट विक्री उघडते.';
  }

  @override
  String pricesFromDay(String day) {
    return 'भाव $day चे आहेत, बाजाराकडून मिळालेले सर्वात नवीन.';
  }

  @override
  String get cropTomato => 'टोमॅटो';

  @override
  String get cropOnion => 'कांदा';

  @override
  String get sellBestMspNearCaption => 'तुमच्या सरकारी खरेदी केंद्रावर';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'सर्वोत्तम भाव: तुमच्या सरकारी खरेदी केंद्रावर प्रति क्विंटल $price रुपये.';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'क्रम $rank: सरकारी खरेदी, तुमच्या हातात प्रति क्विंटल $net रुपये';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'सरकारी भाव · $crop';
  }

  @override
  String get transportEstimateNote => 'अंतर आणि वाहतूक खर्च अंदाजे आहेत.';

  @override
  String get profileState => 'राज्य';

  @override
  String get profileDistrictError => 'तुमचा जिल्हाही निवडा';

  @override
  String get profileSearch => 'शोधा';

  @override
  String get profileSearchEmpty => 'काही सापडले नाही. दुसऱ्या स्पेलिंगने शोधा.';

  @override
  String villageUseTyped(String name) {
    return '“$name” हेच ठेवा';
  }

  @override
  String get villageNotVerified => 'पडताळलेले नाही: सरकारी गाव यादीत नाही';

  @override
  String get villageListMissing =>
      'गावांची यादी उघडली नाही. वर तुमच्या गावाचे नाव लिहा.';

  @override
  String get homeChangePlace => 'तुमचा जिल्हा निवडा';

  @override
  String get cropDoctorHelplineTitle => 'शेतकऱ्यांसाठी मोफत हेल्पलाइन';

  @override
  String get cropDoctorCallHelpline => 'हेल्पलाइनला कॉल करा';

  @override
  String get calendarDistrictNote =>
      'सरकारच्या पीक दिनदर्शिकेतील (2018) तुमच्या जिल्ह्याचे महिने. तुमच्या KVK कडून खात्री करा.';

  @override
  String get calendarStateNote =>
      'सरकारच्या पीक दिनदर्शिकेतील (2018) तुमच्या राज्यातील नेहमीचे महिने. तुमच्या KVK कडून खात्री करा.';

  @override
  String get calendarNone =>
      'तुमच्या राज्याची अधिकृत पीक दिनदर्शिका अजून इथे नाही. तुमच्या KVK ला विचारा, किंवा किसान कॉल सेंटर 1800-180-1551 वर फोन करा.';

  @override
  String get calendarError =>
      'दिनदर्शिका मिळाली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get soilAdvisorMapNote =>
      'जागतिक माती नकाशावरून (SoilGrids) अंदाज, तुमच्या शेताची तपासणी नाही. नत्र, स्फुरद आणि पालाशसाठी माती परीक्षण हवे. पिकांच्या गरजांची मूल्ये नमुना आहेत.';

  @override
  String chatOfflineSaved(String when) {
    return 'इंटरनेट नाही. ही माहिती $when रोजी जतन केली होती.';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$day रोजी $mandi बाजारात $crop चा भाव प्रति क्विंटल $price होता.';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'सरकार $crop प्रति क्विंटल $price दराने खरेदी करते. आधी खरेदी केंद्रावर नोंदणी करा.';
  }

  @override
  String get chatOfflineOldPrice =>
      'हा भाव एका आठवड्यापेक्षा जुना आहे. विकण्याचा निर्णय घेण्यापूर्वी इंटरनेटशी जोडा.';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'सर्वात जवळचा बाजार $mandi आहे, $km किमी दूर.';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'आजचा अंदाज: $low ते $high°C, पावसासह.';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'आजचा अंदाज: $low ते $high°C, पाऊस नाही.';
  }

  @override
  String get chatOfflineCannot =>
      'याचे उत्तर देण्यासाठी इंटरनेट लागते. इंटरनेटशिवाय तुम्ही हे विचारू शकता:';

  @override
  String get chatOfflineVoice =>
      'इंटरनेटशिवाय मला बोललेले समजत नाही. प्रश्न लिहा किंवा यांपैकी एक निवडा:';
}
