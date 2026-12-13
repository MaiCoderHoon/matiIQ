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
  String reasonRising(int percent) {
    return 'या आठवड्यात भाव $percent% वाढला आहे आणि अजून वाढत आहे. काही दिवस थांबा.';
  }

  @override
  String get reasonSteady =>
      'या आठवड्यात भाव स्थिर आहे. विकण्यासाठी चांगली वेळ.';

  @override
  String reasonFalling(int percent) {
    return 'या आठवड्यात भाव $percent% घसरला आहे. आणखी घसरण्यापूर्वी विका.';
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
  String get mandiListTitle => 'निव्वळ भावानुसार बाजारांचा क्रम';

  @override
  String get mandiListHint =>
      'निव्वळ भाव म्हणजे बाजारातील भाव वजा पीक तिथे नेण्याचा तुमचा खर्च.';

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
  String get cropDoctorTitle => 'Crop Doctor';

  @override
  String get cropDoctorGuideTitle => 'Take a clear photo of the leaf';

  @override
  String get cropDoctorGuideHint =>
      'Hold the camera close. Put one sick leaf inside the frame, in daylight.';

  @override
  String get cropDoctorGuideSemantics =>
      'Framing guide: place one leaf inside the frame';

  @override
  String get cropDoctorTakePhoto => 'Take photo';

  @override
  String get cropDoctorChooseGallery => 'Choose from gallery';

  @override
  String get cropDoctorPhotoSemantics => 'Your leaf photo';

  @override
  String get cropDoctorAnalysing => 'Analysing';

  @override
  String get cropDoctorError =>
      'We could not check this photo. Please try again.';

  @override
  String get cropDoctorDiseaseRiceBlast => 'Rice blast';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% sure';
  }

  @override
  String get cropDoctorWhatToDo => 'What to do';

  @override
  String get cropDoctorProductIsoprothiolane => 'Isoprothiolane 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return 'Spray $product: $mlString ml in every litre of water.';
  }

  @override
  String get cropDoctorSprayTiming =>
      'Spray in the evening or early morning, when there is no wind or rain.';

  @override
  String get cropDoctorConfirmKvk => 'Check with your KVK before you spray.';

  @override
  String get cropDoctorKvkTitle => 'Nearest KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km km away';
  }

  @override
  String get cropDoctorCallKvk => 'Call KVK';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'The phone could not be opened. Please dial $phone.';
  }

  @override
  String get cropDoctorAskByVoice => 'Ask by voice';

  @override
  String get cropDoctorAskRiceBlast =>
      'My crop has rice blast. Which medicine should I spray?';

  @override
  String get cropDoctorCheckAnother => 'Check another photo';

  @override
  String get poolTitle => 'Village Pool';

  @override
  String get poolIntro =>
      'Join farmers in your village to fill one truck and get a better price.';

  @override
  String get poolsEmptyTitle => 'No pools yet';

  @override
  String get poolsEmptyHint => 'Pools in your village will show up here.';

  @override
  String get poolsError => 'Something went wrong loading pools.';

  @override
  String poolCardTitle(String crop, String village) {
    return '$crop in $village';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$totalString of $targetString kg';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% full';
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

    return '$crop pool in $village: $percent percent full, $totalString of $targetString kilograms';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'Buyer offer: $price per kg';
  }

  @override
  String get poolNoOffer => 'No buyer offer yet';

  @override
  String get poolJoin => 'Join pool';

  @override
  String get poolJoinedLabel => 'Joined';

  @override
  String get poolFullLabel => 'Pool full';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'You added $kgString kg to the pool.';
  }

  @override
  String get poolJoinFull => 'This pool is full. No one else can join.';

  @override
  String get poolJoinAlready => 'You are already in this pool.';

  @override
  String get poolJoinFailed => 'Could not join the pool. Please try again.';

  @override
  String get poolDetailTitle => 'Pool details';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString kg more to fill the truck';
  }

  @override
  String get poolTruckFull => 'The truck is full';

  @override
  String get poolNoOfferHint =>
      'Each farmer\'s share will show here once a buyer makes an offer.';

  @override
  String get poolMembersHeading => 'Farmers in this pool';

  @override
  String get poolMemberYou => 'You';

  @override
  String poolMemberKg(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString kg';
  }

  @override
  String poolMemberShare(String amount) {
    return 'Share: $amount';
  }

  @override
  String get poolNotFound => 'This pool is not available any more.';

  @override
  String get soilAdvisorTitle => 'Soil & Crop Advisor';

  @override
  String get soilAdvisorDistrictLabel => 'Your district';

  @override
  String get soilAdvisorSeasonLabel => 'Season';

  @override
  String get districtBargarh => 'Bargarh';

  @override
  String get districtSambalpur => 'Sambalpur';

  @override
  String get districtKoraput => 'Koraput';

  @override
  String get seasonKharif => 'Kharif (monsoon)';

  @override
  String get seasonRabi => 'Rabi (winter)';

  @override
  String get seasonZaid => 'Zaid (summer)';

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
      'Sample soil values for the demo, not a soil test.';

  @override
  String get soilAdvisorLoading => 'Reading the soil';

  @override
  String get soilAdvisorBestCrops => 'Best crops for your soil';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% suitable';
  }

  @override
  String get soilFactorPh => 'Soil pH';

  @override
  String get soilFactorOrganicCarbon => 'Organic carbon';

  @override
  String get soilFactorNitrogen => 'Nitrogen';

  @override
  String get soilFactorPhosphorus => 'Phosphorus';

  @override
  String get soilFactorPotassium => 'Potassium';

  @override
  String get soilReasonFitsWell => 'All your soil values suit it.';

  @override
  String soilReasonLow(String factor) {
    return '$factor is low for it.';
  }

  @override
  String soilReasonHigh(String factor) {
    return '$factor is high for it.';
  }

  @override
  String get soilReasonTexture => 'Your soil texture is not the best for it.';

  @override
  String get soilAdvisorNoSeason => 'No crops are listed for this season yet.';

  @override
  String get soilAdvisorNoMatch =>
      'No crop in this season suits this soil well. Ask your KVK for advice.';

  @override
  String get soilAdvisorError =>
      'We could not read the soil. Please try again.';

  @override
  String get soilAdvisorAskByVoice => 'Ask by voice';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'Which crop should I grow in my soil? My soil suits $crop.';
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
  String get alertsTitle => 'Alerts';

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
  String get poolSubtitle => 'Join or create a pool with nearby farmers';

  @override
  String get cropDoctorSubtitle => 'Identify crop problems and get solutions';

  @override
  String get soilAdvisorSubtitle => 'Crops that suit your soil this season';

  @override
  String get sellBestNetTitle => 'वाहतुकीनंतरचा सर्वोत्तम भाव';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi बाजारात, $km किमी अंतरावर';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'वाहतुकीनंतरचा सर्वोत्तम भाव: $mandi बाजारात प्रति क्विंटल $price रुपये, $km किमी अंतरावर.';
  }

  @override
  String get alertsSubtitle => 'Weather and price news for your farm';

  @override
  String get alertsFilterAll => 'All';

  @override
  String get alertsFilterWeather => 'Weather';

  @override
  String get alertsFilterPrice => 'Price';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'Yesterday',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'See prices';

  @override
  String get alertRainTitle => 'Heavy rain likely tomorrow';

  @override
  String get alertRainBody =>
      'Keep harvested paddy covered and put off spraying.';

  @override
  String get alertPaddyTitle => 'Paddy price is steady';

  @override
  String get alertPaddyBody =>
      'A good week to sell. See which mandi pays most after transport.';

  @override
  String get alertHeatTitle => 'Hot afternoons this week';

  @override
  String get alertHeatBody =>
      'Water your crops early in the morning or in the evening.';

  @override
  String get alertWheatTitle => 'Wheat price is falling';

  @override
  String get alertWheatBody =>
      'If you can store it, waiting may pay more. Check the trend first.';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind alert, $time. $title. $body';
  }

  @override
  String get schemesSubtitle =>
      'तुमचे राज्य आणि पीक निवडा, तुमच्यासाठी योजना पहा';

  @override
  String get schemesResultTitle => 'तुम्हाला मिळू शकणाऱ्या योजना';

  @override
  String get schemesResultHint =>
      'डेमो मोड. जवळच्या सामायिक सेवा केंद्रात किंवा कृषी कार्यालयात खात्री करा.';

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
  String get welcomeSpeakTitle => 'Just speak';

  @override
  String get welcomeSpeakBody =>
      'Ask about prices, crops and schemes in your own language.';

  @override
  String get welcomeSellTitle => 'Sell at the best price';

  @override
  String get welcomeSellBody =>
      'See which mandi pays you most after transport.';

  @override
  String get welcomePoolTitle => 'Grow together';

  @override
  String get welcomePoolBody =>
      'Pool your harvest with neighbours to get a better price.';

  @override
  String welcomePage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'We will send a code to your phone';

  @override
  String get signInPhoneLabel => 'Mobile number';

  @override
  String get signInPhoneError => 'Enter a 10-digit mobile number';

  @override
  String get signInSendCode => 'Send code';

  @override
  String get signInCodeLabel => '4-digit code';

  @override
  String signInCodeSent(String phone) {
    return 'Code sent to +91 $phone';
  }

  @override
  String get signInDemoHint => 'Demo mode: no message is sent. Enter 1234.';

  @override
  String get signInVerify => 'Verify';

  @override
  String get signInCodeError => 'That code is wrong. Enter 1234.';

  @override
  String get signInChangeNumber => 'Change number';

  @override
  String get signInGuest => 'Continue as guest';

  @override
  String get profileTitle => 'Your farm';

  @override
  String get profileSubtitle => 'This helps us give advice for your farm';

  @override
  String get profileName => 'Your name';

  @override
  String get profileNameError => 'Enter your name';

  @override
  String get profileVillage => 'Village';

  @override
  String get profileDistrict => 'District';

  @override
  String get profileLand => 'Land in acres';

  @override
  String get profileCrops => 'Main crops';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSkip => 'Skip for now';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Language, profile and app details';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsProfile => 'My farm profile';

  @override
  String get settingsProfileEmpty => 'Not filled in yet';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsGuest => 'Guest';

  @override
  String get settingsSignIn => 'Sign in';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsDemoTitle => 'Demo mode';

  @override
  String get settingsDemoBody =>
      'Prices, answers and voice clips are sample data for this demo.';

  @override
  String get settingsAboutTitle => 'About BhoomiIQ';

  @override
  String get settingsAboutBody => 'A voice-first helper for small farmers.';

  @override
  String get poolTabMine => 'My village';

  @override
  String get poolTabNearby => 'Nearby';

  @override
  String get poolMineEmpty => 'No pool in your village yet. Start one below.';

  @override
  String get poolNearbyEmpty => 'No pools nearby right now.';

  @override
  String poolDistance(int km) {
    return '$km km away';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count farmers',
      one: '1 farmer',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'Expected sale';

  @override
  String get poolBetterPrice => 'Better price';

  @override
  String poolBetterPriceValue(String amount) {
    return '$amount per kg more than the mandi';
  }

  @override
  String get poolBuyers => 'Buyers';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buyers interested',
      one: '1 buyer interested',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'View pool details';

  @override
  String get poolCreate => 'Create a new lot';

  @override
  String get poolCreateTitle => 'Start a pool in your village';

  @override
  String get poolCreateHint =>
      'Pick a crop and say how much you have. That is the first lot, and neighbours can join it.';

  @override
  String get poolCreateQuantityLabel => 'Your lot';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Enter a whole number from 1 to $maxString kg.';
  }

  @override
  String get poolKgUnit => 'kg';

  @override
  String get poolCreateStart => 'Start pool';

  @override
  String poolCreatedSnack(String crop) {
    return 'Your $crop pool has started.';
  }

  @override
  String get poolCreateFailed => 'Could not start the pool. Please try again.';

  @override
  String get poolDemoNote =>
      'Demo mode: the pools, buyers and prices are sample data.';

  @override
  String get cropDoctorResultLabel => 'Likely problem';

  @override
  String get cropDoctorDemoNote =>
      'Demo mode: every photo gets this sample result.';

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
  String get schemeKaliaName => 'कालिया (ओडिशा)';

  @override
  String get schemeKaliaBenefit =>
      'बियाणे, खत आणि इतर शेती खर्चासाठी दरवर्षी रोख मदत, थेट तुमच्या बँक खात्यात.';

  @override
  String get schemeKaliaAbout =>
      'ओडिशा सरकारची योजना, जी लहान आणि अल्पभूधारक शेतकऱ्यांना शेतीच्या खर्चात मदत करते.';

  @override
  String get schemeKaliaApply =>
      'ग्रामपंचायत किंवा तालुका कृषी कार्यालयात अर्ज करा. आधार आणि बँक पासबुक सोबत ठेवा.';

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
  String get sellPoolCrop => 'Pool this crop with neighbours';

  @override
  String get schemeDetailDocuments => 'Documents to keep ready';

  @override
  String get schemeDocumentsHint => 'Tap each one when you have it.';

  @override
  String get schemeDocAadhaar => 'Aadhaar card';

  @override
  String get schemeDocBank => 'Bank passbook with account number';

  @override
  String get schemeDocLand => 'Land record (khata or patta)';

  @override
  String get schemeDocPhoto => 'Passport size photo';

  @override
  String get schemeDocMobile => 'Mobile number linked to Aadhaar';

  @override
  String get schemeDocSowing => 'Proof of sowing, with your crop details';

  @override
  String get schemeShare => 'Share this scheme';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nYou get: $benefit\n\nHow to apply: $apply\n\nKeep ready: $documents\n\nSample information from the BhoomiIQ demo, not checked against the current rules.';
  }

  @override
  String get schemeShareFailed => 'Could not open sharing. Please try again.';

  @override
  String get homeTodayTitle => 'Today for you';

  @override
  String homeTodayAlert(String title) {
    return 'Alert: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'Scheme: $name';
  }

  @override
  String get schemesAskByVoice => 'Ask by voice';

  @override
  String get schemesAskQuestion => 'Which government schemes can I get?';

  @override
  String get schemePmKisanAskQuestion => 'How do I apply for PM-KISAN?';

  @override
  String offlineNotice(String when) {
    return 'Offline. Showing what was saved on $when.';
  }

  @override
  String get offlineSavedPrices => 'Offline, saved prices';

  @override
  String get settingsOfflineTitle => 'Demo: pretend there is no internet';

  @override
  String get settingsOfflineOff => 'Off. Prices and schemes load as usual.';

  @override
  String get settingsOfflineOn =>
      'On. Prices and schemes show what was saved last.';

  @override
  String get settingsTurnOn => 'Turn on';

  @override
  String get settingsTurnOff => 'Turn off';

  @override
  String get calendarTitle => 'Crop calendar';

  @override
  String get calendarSubtitle => 'What to do on your farm, month by month';

  @override
  String calendarSow(String crop) {
    return 'Sow $crop';
  }

  @override
  String calendarCare(String crop) {
    return 'Water and feed $crop';
  }

  @override
  String calendarHarvest(String crop) {
    return 'Harvest $crop';
  }

  @override
  String get calendarNow => 'This month';

  @override
  String get calendarSoon => 'Next month';

  @override
  String get calendarLater => 'Later';

  @override
  String calendarMonths(String start, String end) {
    return '$start to $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title. $status. $months';
  }

  @override
  String get calendarDemoNote =>
      'Sample seasons for the demo. Real dates change with your district and the monsoon.';

  @override
  String get alertsFilterCalendar => 'Calendar';

  @override
  String get alertsOpenCalendar => 'Open crop calendar';

  @override
  String homeTodayCalendar(String task) {
    return 'Crop calendar: $task';
  }
}
