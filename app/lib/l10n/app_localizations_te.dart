// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get languageTitle => 'మీ భాషను ఎంచుకోండి';

  @override
  String get languageContinue => 'కొనసాగించండి';

  @override
  String get demoNotice =>
      'ఇది ఒక డెమో. సమాధానాలు ముందే నిర్ణయించినవి, ధరలు నమూనా సమాచారం.';

  @override
  String get chatTitle => 'వాయిస్ చాట్';

  @override
  String get chatGreeting =>
      'నమస్కారం! ధరలు, ఎప్పుడు అమ్మాలి లేదా మీ పంట గురించి అడగండి. మైక్ నొక్కండి లేదా ఒక ప్రశ్నను ఎంచుకోండి.';

  @override
  String get chatInputHint => 'మీ ప్రశ్నను టైప్ చేయండి';

  @override
  String get chatSend => 'పంపండి';

  @override
  String get chatReplay => 'సమాధానం మళ్లీ వినండి';

  @override
  String get chatStopReplay => 'సమాధానం ఆపండి';

  @override
  String get chatError => 'ఏదో తప్పు జరిగింది. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get micIdle => 'అడగడానికి మైక్ నొక్కండి';

  @override
  String get micListening => 'వింటున్నాను';

  @override
  String get micThinking => 'ఆలోచిస్తున్నాను';

  @override
  String get micSpeaking => 'మాట్లాడుతున్నాను';

  @override
  String get sellSmartTitle => 'స్మార్ట్ అమ్మకం';

  @override
  String get cropPickerLabel => 'పంటను ఎంచుకోండి';

  @override
  String get cropPaddy => 'వరి';

  @override
  String get cropWheat => 'గోధుమ';

  @override
  String get cropMaize => 'మొక్కజొన్న';

  @override
  String get verdictSellNow => 'ఇప్పుడే అమ్మండి';

  @override
  String get verdictHold => 'ఆగండి';

  @override
  String reasonRising(int percent) {
    return 'ఈ వారం ధర $percent% పెరిగింది, ఇంకా పెరుగుతోంది. కొన్ని రోజులు ఆగండి.';
  }

  @override
  String get reasonSteady => 'ఈ వారం ధర స్థిరంగా ఉంది. అమ్మడానికి మంచి సమయం.';

  @override
  String reasonFalling(int percent) {
    return 'ఈ వారం ధర $percent% తగ్గింది. ఇంకా తగ్గే ముందు అమ్మండి.';
  }

  @override
  String get perQuintal => 'క్వింటాల్‌కు';

  @override
  String mandiLine(String mandi) {
    return 'మండి: $mandi';
  }

  @override
  String get seeMandiList => 'మండీల జాబితా చూడండి';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict. $crop, క్వింటాల్‌కు $price రూపాయలు, $mandi మండి. $reason';
  }

  @override
  String get chartTitle => 'ధర ధోరణి';

  @override
  String get chartRange7 => '7 రోజులు';

  @override
  String get chartRange30 => '30 రోజులు';

  @override
  String chartCaption(String mandi) {
    return '$mandi మండి, క్వింటాల్‌కు రూపాయలు';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'గత $days రోజుల ధర: $from రూపాయల నుండి $to రూపాయల వరకు';
  }

  @override
  String chartStart(int days) {
    return '$days రోజుల క్రితం';
  }

  @override
  String get chartToday => 'ఈ రోజు';

  @override
  String get mandiListTitle => 'నికర ధర ప్రకారం మండీల వరుస';

  @override
  String get mandiListHint =>
      'నికర ధర అంటే మండి ధర నుండి పంటను అక్కడికి తీసుకెళ్లే మీ ఖర్చును తీసివేయడం.';

  @override
  String get mandiBestBadge => 'ఉత్తమ నికర ధర';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'ధర $price మైనస్ రవాణా $transport, $km కి.మీ దూరంలో';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'ర్యాంక్ $rank: $mandi మండి, నికర ధర $net రూపాయలు, $km కి.మీ దూరంలో';
  }

  @override
  String get sellSmartError => 'ధరలను లోడ్ చేయడంలో ఏదో తప్పు జరిగింది.';

  @override
  String get retry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String noPriceYet(String crop) {
    return '$crop ధర ఇంకా అందుబాటులో లేదు.';
  }

  @override
  String get pickAnotherCrop => 'పైన మరో పంటను ఎంచుకోండి.';

  @override
  String get trendUnavailable => 'ధోరణి అందుబాటులో లేదు';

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
  String get cropGroundnut => 'వేరుశనగ';

  @override
  String get cropMustard => 'ఆవాలు';

  @override
  String get cropChickpea => 'శనగ';

  @override
  String get cropMoong => 'పెసర';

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
  String get navHome => 'హోమ్';

  @override
  String get navSell => 'అమ్మకం';

  @override
  String get navVillage => 'గ్రామం';

  @override
  String get navDoctor => 'డాక్టర్';

  @override
  String get languageChange => 'భాష మార్చండి';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get schemesTitle => 'పథకాల అన్వేషణ';

  @override
  String get homeGreeting => 'నమస్కారం';

  @override
  String homeGreetingName(String name) {
    return 'నమస్కారం, $name';
  }

  @override
  String get homeWeather => '28°C, ఎండ · బర్గఢ్';

  @override
  String homeBestPrice(String crop) {
    return 'నేటి ధర · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / క్విం.';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi మండి · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop నేటి ధర: $mandi మండిలో క్వింటాల్‌కు $price రూపాయలు. $verdict. స్మార్ట్ అమ్మకం తెరుస్తుంది.';
  }

  @override
  String get homeAskTitle => 'ఏదైనా గొంతుతో అడగండి';

  @override
  String get homeAskSubtitle => 'మైక్ నొక్కి మీ భాషలో మాట్లాడండి';

  @override
  String get homeAskButton => 'గొంతుతో అడగండి';

  @override
  String get homeServices => 'సేవలు';

  @override
  String get tileSellSmart => 'స్మార్ట్ అమ్మకం';

  @override
  String get tileVillagePool => 'గ్రామ పూల్';

  @override
  String get tileCropDoctor => 'పంట డాక్టర్';

  @override
  String get tileSoilAdvisor => 'నేల సలహాదారు';

  @override
  String get tileSchemes => 'ప్రభుత్వ పథకాలు';

  @override
  String get chatSubtitle => 'మాట్లాడండి లేదా మీ ప్రశ్నను టైప్ చేయండి';

  @override
  String get sellSmartSubtitle => 'మీ పంటకు ఉత్తమ ధర పొందండి';

  @override
  String get poolSubtitle => 'Join or create a pool with nearby farmers';

  @override
  String get cropDoctorSubtitle => 'Identify crop problems and get solutions';

  @override
  String get soilAdvisorSubtitle => 'Crops that suit your soil this season';

  @override
  String get sellBestNetTitle => 'రవాణా తర్వాత ఉత్తమ ధర';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi మండిలో, $km కి.మీ దూరంలో';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'రవాణా తర్వాత ఉత్తమ ధర: $mandi మండిలో క్వింటాల్‌కు $price రూపాయలు, $km కి.మీ దూరంలో.';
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
      'మీ రాష్ట్రం, పంటను ఎంచుకుని మీకు వచ్చే పథకాలు చూడండి';

  @override
  String get schemesResultTitle => 'మీకు వచ్చే అవకాశం ఉన్న పథకాలు';

  @override
  String get schemesResultHint =>
      'డెమో మోడ్. సమీపంలోని కామన్ సర్వీస్ సెంటర్ లేదా వ్యవసాయ కార్యాలయంలో నిర్ధారించుకోండి.';

  @override
  String get schemePmKisanName => 'పీఎం-కిసాన్';

  @override
  String get schemePmKisanBenefit =>
      'సంవత్సరానికి ₹6,000, మూడు విడతల్లో మీ బ్యాంకు ఖాతాకు.';

  @override
  String get schemePmfbyName => 'పంట బీమా (పీఎంఎఫ్‌బీవై)';

  @override
  String get schemePmfbyBenefit =>
      'కరువు, వరద, చీడపీడలు, తెగుళ్ల వల్ల పంట నష్టానికి బీమా. తక్కువ ప్రీమియం.';

  @override
  String get schemeKccName => 'కిసాన్ క్రెడిట్ కార్డ్';

  @override
  String get schemeKccBenefit =>
      'తక్కువ వడ్డీకి వ్యవసాయ రుణాలు. మీ బ్యాంకులో దరఖాస్తు చేయండి.';

  @override
  String get schemeSoilCardName => 'భూసార కార్డ్';

  @override
  String get schemeSoilCardBenefit =>
      'ఉచిత భూసార పరీక్ష, మీ పొలానికి ఎరువుల సలహా.';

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
      'మీరు మాట్లాడటానికి, చదవడానికి కావలసిన భాషను ఎంచుకోండి';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return '$days రోజుల్లో $amount ($percent%) పెరుగుదల';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return '$days రోజుల్లో $amount ($percent%) తగ్గుదల';
  }

  @override
  String chartChangeFlat(int days) {
    return '$days రోజుల్లో మార్పు లేదు';
  }

  @override
  String get schemesStateLabel => 'మీ రాష్ట్రం';

  @override
  String get schemesCropLabel => 'మీ పంట';

  @override
  String get stateOdisha => 'ఒడిశా';

  @override
  String get stateWestBengal => 'పశ్చిమ బెంగాల్';

  @override
  String get stateTelangana => 'తెలంగాణ';

  @override
  String get stateMaharashtra => 'మహారాష్ట్ర';

  @override
  String schemesLandKnown(String acres) {
    return 'మీ ప్రొఫైల్‌లోని $acres ఎకరాల భూమితో పథకాలను సరిపోల్చాము.';
  }

  @override
  String get schemesLoading => 'పథకాలను వెతుకుతున్నాము';

  @override
  String get schemesError =>
      'పథకాలను లోడ్ చేయలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get schemesEmpty => 'ప్రస్తుతం జాబితాలో ఏ పథకాలూ లేవు.';

  @override
  String get schemesNoMatch =>
      'ఈ రాష్ట్రం, పంటకు జాబితాలో ఏ పథకమూ సరిపోలలేదు. సమీపంలోని వ్యవసాయ కార్యాలయంలో అడగండి.';

  @override
  String get schemesSeeDetails => 'వివరాలు చూడండి';

  @override
  String get schemeDetailBenefit => 'మీకు ఏం లభిస్తుంది';

  @override
  String get schemeDetailAbout => 'ఈ పథకం గురించి';

  @override
  String get schemeDetailEligibility => 'ఎవరు పొందవచ్చు';

  @override
  String get schemeDetailHowToApply => 'ఎలా దరఖాస్తు చేయాలి';

  @override
  String get schemeDetailNotFound => 'ఈ పథకం కనుగొనబడలేదు.';

  @override
  String get schemeEligAllStates => 'అన్ని రాష్ట్రాల్లో అందుబాటులో';

  @override
  String schemeEligStates(String states) {
    return '$statesలో మాత్రమే';
  }

  @override
  String get schemeEligAllCrops => 'ఏ పంటకైనా';

  @override
  String schemeEligCrops(String crops) {
    return '$crops కోసం మాత్రమే';
  }

  @override
  String get schemeEligAnyLand => 'ఎంత భూమి ఉన్నా';

  @override
  String schemeEligLandUpTo(String hectares) {
    return '$hectares హెక్టార్ల వరకు భూమి';
  }

  @override
  String get schemePmKisanAbout => 'భూమి ఉన్న రైతు కుటుంబాలకు ఆదాయ సహాయం.';

  @override
  String get schemePmKisanApply =>
      'సమీపంలోని కామన్ సర్వీస్ సెంటర్‌లో లేదా పీఎం-కిసాన్ పోర్టల్‌లో నమోదు చేసుకోండి. ఆధార్, భూమి రికార్డు, బ్యాంకు పాస్‌బుక్ సిద్ధంగా ఉంచుకోండి.';

  @override
  String get schemePmfbyAbout =>
      'వాతావరణం, చీడపీడలు లేదా తెగుళ్ల వల్ల నోటిఫై చేసిన పంట నష్టపోయినప్పుడు చెల్లించే బీమా.';

  @override
  String get schemePmfbyApply =>
      'మీ పంటకు చివరి తేదీ లోపు బ్యాంకు, కామన్ సర్వీస్ సెంటర్ లేదా పంట బీమా పోర్టల్ ద్వారా దరఖాస్తు చేయండి. భూమి రికార్డు, బ్యాంకు వివరాలు సిద్ధంగా ఉంచుకోండి.';

  @override
  String get schemeKccAbout =>
      'విత్తనాలు, ఎరువులు, ఇతర వ్యవసాయ ఖర్చుల కోసం తక్కువ వడ్డీ రుణాల క్రెడిట్ కార్డ్.';

  @override
  String get schemeKccApply =>
      'భూమి రికార్డు, గుర్తింపు కార్డు, ఫోటోతో మీ బ్యాంకు లేదా సహకార సంఘానికి వెళ్లండి.';

  @override
  String get schemeSoilCardAbout =>
      'మీ నేలలోని పోషకాల గురించి ఉచిత నివేదిక, ఏ ఎరువు వాడాలో సలహాతో.';

  @override
  String get schemeSoilCardApply =>
      'వ్యవసాయ కార్యాలయం లేదా కృషి విజ్ఞాన కేంద్రంలో మట్టి నమూనా ఇవ్వండి. పరీక్ష తర్వాత కార్డు ఇస్తారు.';

  @override
  String get schemeKaliaName => 'కాలియా (ఒడిశా)';

  @override
  String get schemeKaliaBenefit =>
      'విత్తనాలు, ఎరువులు, ఇతర వ్యవసాయ ఖర్చుల కోసం ప్రతి సంవత్సరం నగదు సహాయం, నేరుగా మీ బ్యాంకు ఖాతాకు.';

  @override
  String get schemeKaliaAbout =>
      'చిన్న, సన్నకారు రైతుల సాగు ఖర్చులకు సహాయం చేసే ఒడిశా రాష్ట్ర పథకం.';

  @override
  String get schemeKaliaApply =>
      'గ్రామ పంచాయతీ లేదా బ్లాక్ వ్యవసాయ కార్యాలయం ద్వారా దరఖాస్తు చేయండి. ఆధార్, బ్యాంకు పాస్‌బుక్ సిద్ధంగా ఉంచుకోండి.';

  @override
  String get schemeOilseedsName => 'నూనెగింజల మిషన్';

  @override
  String get schemeOilseedsBenefit =>
      'వేరుశనగ, ఆవాల కోసం మంచి విత్తనాలు, వ్యవసాయ సామగ్రిలో సహాయం.';

  @override
  String get schemeOilseedsAbout =>
      'నూనెగింజల పంటలు పండించే రైతులకు తోడ్పడే కేంద్ర ప్రభుత్వ పథకం.';

  @override
  String get schemeOilseedsApply =>
      'నూనెగింజల విత్తనాలు, సామగ్రి సహాయం గురించి బ్లాక్ వ్యవసాయ కార్యాలయం లేదా కృషి విజ్ఞాన కేంద్రంలో అడగండి.';

  @override
  String get schemesLandLabel => 'మీ భూమి పరిమాణం';

  @override
  String get schemesLandNotSure => 'తెలియదు';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return '$hectares హెక్టార్ల వరకు (సుమారు $acres ఎకరాలు)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return '$hectares హెక్టార్ల కంటే ఎక్కువ';
  }

  @override
  String get languageDraftLabel => 'ముసాయిదా అనువాదం, ఇంకా సమీక్షించలేదు';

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
