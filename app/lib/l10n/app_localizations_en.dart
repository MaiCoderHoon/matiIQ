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

  @override
  String get sellSmartTitle => 'Sell Smart';

  @override
  String get cropPickerLabel => 'Choose a crop';

  @override
  String get cropPaddy => 'Paddy';

  @override
  String get cropWheat => 'Wheat';

  @override
  String get cropMaize => 'Maize';

  @override
  String get verdictSellNow => 'Sell now';

  @override
  String get verdictHold => 'Hold';

  @override
  String reasonLow(int percent) {
    return 'Price is $percent% below its usual level. Such dips often recover within a week. Wait a few days if your crop will keep.';
  }

  @override
  String get reasonNormal =>
      'Price is close to its usual level. Waiting is not likely to pay more. A good time to sell.';

  @override
  String reasonHigh(int percent) {
    return 'Price is $percent% above its usual level. Sell before it settles back.';
  }

  @override
  String get perQuintal => 'per quintal';

  @override
  String mandiLine(String mandi) {
    return 'Mandi: $mandi';
  }

  @override
  String get seeMandiList => 'See mandi list';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict. $crop, $price rupees per quintal, $mandi mandi. $reason';
  }

  @override
  String get chartTitle => 'Price trend';

  @override
  String get chartRange7 => '7 days';

  @override
  String get chartRange30 => '30 days';

  @override
  String chartCaption(String mandi) {
    return '$mandi mandi, rupees per quintal';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'Price over the last $days days: from $from rupees to $to rupees';
  }

  @override
  String chartStart(int days) {
    return '$days days ago';
  }

  @override
  String get chartToday => 'Today';

  @override
  String get mandiListTitle => 'Where to sell, best take-home first';

  @override
  String get mandiListHint =>
      'What you take home is the price minus transport, storage and fees.';

  @override
  String get mandiBestBadge => 'Best net price';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'Price $price minus transport $transport, $km km away';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'Rank $rank: $mandi mandi, net price $net rupees, $km km away';
  }

  @override
  String get sellSmartError => 'Something went wrong loading prices.';

  @override
  String get retry => 'Retry';

  @override
  String noPriceYet(String crop) {
    return 'No price yet for $crop.';
  }

  @override
  String get pickAnotherCrop => 'Pick another crop above.';

  @override
  String get trendUnavailable => 'Trend unavailable';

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
  String get cropGroundnut => 'Groundnut';

  @override
  String get cropMustard => 'Mustard';

  @override
  String get cropChickpea => 'Chickpea';

  @override
  String get cropMoong => 'Moong';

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
  String get navHome => 'Home';

  @override
  String get navSell => 'Sell';

  @override
  String get navVillage => 'Village';

  @override
  String get navDoctor => 'Doctor';

  @override
  String get languageChange => 'Change language';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get schemesTitle => 'Scheme Finder';

  @override
  String get homeGreeting => 'Namaste';

  @override
  String homeGreetingName(String name) {
    return 'Namaste, $name';
  }

  @override
  String get homeWeather => '28°C, sunny · Bargarh';

  @override
  String homeBestPrice(String crop) {
    return 'Today\'s price · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / qtl';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi mandi · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return 'Today\'s price for $crop: $price rupees per quintal at $mandi mandi. $verdict. Opens Sell Smart.';
  }

  @override
  String get homeAskTitle => 'Ask anything by voice';

  @override
  String get homeAskSubtitle => 'Tap the mic and speak in your language';

  @override
  String get homeAskButton => 'Ask by voice';

  @override
  String get homeServices => 'Services';

  @override
  String get tileSellSmart => 'Sell Smart';

  @override
  String get tileVillagePool => 'Village Pool';

  @override
  String get tileCropDoctor => 'Crop Doctor';

  @override
  String get tileSoilAdvisor => 'Soil Advisor';

  @override
  String get tileSchemes => 'Govt Schemes';

  @override
  String get chatSubtitle => 'Speak or type your question';

  @override
  String get sellSmartSubtitle => 'Get the best price for your crop';

  @override
  String get poolSubtitle => 'Join or create a pool with nearby farmers';

  @override
  String get cropDoctorSubtitle => 'Identify crop problems and get solutions';

  @override
  String get soilAdvisorSubtitle => 'Crops that suit your soil this season';

  @override
  String get sellBestNetTitle => 'Best price after all costs';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return 'At $mandi mandi, $km km away';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'Best price after all costs: $price rupees per quintal at $mandi mandi, $km km away.';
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
      'Pick your state and crop to see schemes you may get';

  @override
  String get schemesResultTitle => 'Schemes you may get';

  @override
  String get schemesResultHint =>
      'Confirm at your nearest Common Service Centre or agriculture office.';

  @override
  String get schemePmKisanName => 'PM-KISAN';

  @override
  String get schemePmKisanBenefit =>
      '₹6,000 a year, paid in three parts to your bank account.';

  @override
  String get schemePmfbyName => 'Crop insurance (PMFBY)';

  @override
  String get schemePmfbyBenefit =>
      'Covers crop loss from drought, flood, pests and disease. Low premium.';

  @override
  String get schemeKccName => 'Kisan Credit Card';

  @override
  String get schemeKccBenefit =>
      'Farm loans at low interest. Apply at your bank.';

  @override
  String get schemeSoilCardName => 'Soil Health Card';

  @override
  String get schemeSoilCardBenefit =>
      'Free soil test with advice on fertiliser for your field.';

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
      'Choose the language you want to speak and read in';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return 'Up $amount ($percent%) in $days days';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return 'Down $amount ($percent%) in $days days';
  }

  @override
  String chartChangeFlat(int days) {
    return 'No change in $days days';
  }

  @override
  String get schemesStateLabel => 'Your state';

  @override
  String get schemesCropLabel => 'Your crop';

  @override
  String get stateOdisha => 'Odisha';

  @override
  String get stateWestBengal => 'West Bengal';

  @override
  String get stateTelangana => 'Telangana';

  @override
  String get stateMaharashtra => 'Maharashtra';

  @override
  String schemesLandKnown(String acres) {
    return 'Matched using $acres acres of land from your profile.';
  }

  @override
  String get schemesLoading => 'Finding schemes';

  @override
  String get schemesError => 'We could not load the schemes. Please try again.';

  @override
  String get schemesEmpty => 'No schemes are listed right now.';

  @override
  String get schemesNoMatch =>
      'No scheme in the list matches this state and crop. Ask at your nearest agriculture office.';

  @override
  String get schemesSeeDetails => 'See details';

  @override
  String get schemeDetailBenefit => 'What you get';

  @override
  String get schemeDetailAbout => 'About this scheme';

  @override
  String get schemeDetailEligibility => 'Who can get it';

  @override
  String get schemeDetailHowToApply => 'How to apply';

  @override
  String get schemeDetailNotFound => 'This scheme could not be found.';

  @override
  String get schemeEligAllStates => 'Open in every state';

  @override
  String schemeEligStates(String states) {
    return 'Only in $states';
  }

  @override
  String get schemeEligAllCrops => 'Any crop';

  @override
  String schemeEligCrops(String crops) {
    return 'Only for $crops';
  }

  @override
  String get schemeEligAnyLand => 'Any land size';

  @override
  String schemeEligLandUpTo(String hectares) {
    return 'Land up to $hectares hectares';
  }

  @override
  String get schemePmKisanAbout =>
      'Income support for farmer families who own farmland.';

  @override
  String get schemePmKisanApply =>
      'Register at your nearest Common Service Centre or on the PM-KISAN portal. Keep your Aadhaar, land record and bank passbook ready.';

  @override
  String get schemePmfbyAbout =>
      'Insurance that pays when a notified crop is lost to weather, pests or disease.';

  @override
  String get schemePmfbyApply =>
      'Apply through your bank, a Common Service Centre or the crop insurance portal before the last date for your crop. Keep your land record and bank details ready.';

  @override
  String get schemeKccAbout =>
      'A credit card for low-interest farm loans, for seed, fertiliser and other farm costs.';

  @override
  String get schemeKccApply =>
      'Visit your bank or cooperative society with your land record, ID proof and a photo.';

  @override
  String get schemeSoilCardAbout =>
      'A free report on the nutrients in your soil, with advice on which fertiliser to use.';

  @override
  String get schemeSoilCardApply =>
      'Ask your agriculture office or Krishi Vigyan Kendra to take a soil sample. The card is issued after the test.';

  @override
  String get schemeKaliaName => 'CM-KISAN (Odisha)';

  @override
  String get schemeKaliaBenefit =>
      '₹4,000 a year for small and marginal farmers, paid in two parts to your bank account. With PM-KISAN it adds up to ₹10,000 a year.';

  @override
  String get schemeKaliaAbout =>
      'An Odisha state scheme that replaced KALIA. It helps small and marginal farmers with the cost of farming.';

  @override
  String get schemeKaliaApply =>
      'Register on Krushak Odisha, then apply at cmkisan.odisha.gov.in or your block agriculture office. Keep your Aadhaar and bank passbook ready. Helpline: 155333.';

  @override
  String get schemeOilseedsName => 'Oilseeds Mission';

  @override
  String get schemeOilseedsBenefit =>
      'Help with good seed and farm inputs for groundnut and mustard.';

  @override
  String get schemeOilseedsAbout =>
      'A central government scheme that supports farmers who grow oilseed crops.';

  @override
  String get schemeOilseedsApply =>
      'Ask your block agriculture office or Krishi Vigyan Kendra about seed and input help for oilseeds.';

  @override
  String get schemesLandLabel => 'Your land size';

  @override
  String get schemesLandNotSure => 'Not sure';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return 'Up to $hectares hectares (about $acres acres)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return 'More than $hectares hectares';
  }

  @override
  String get languageDraftLabel => 'Draft translation, not yet reviewed';

  @override
  String get cropDoctorDiseaseBrownSpot => 'Brown spot';

  @override
  String get cropDoctorDiseaseLeafBlight => 'Bacterial leaf blight';

  @override
  String get cropDoctorHealthy => 'The leaf looks healthy';

  @override
  String get cropDoctorUnknown => 'Not clear from this photo';

  @override
  String get cropDoctorResultPlainLabel => 'Result';

  @override
  String get cropDoctorAiNote =>
      'Checked by AI from one photo of a rice leaf. It can be wrong.';

  @override
  String get cropDoctorRetakeStep =>
      'Take another photo in daylight, with one rice leaf filling the frame.';

  @override
  String get cropDoctorStillSickStep =>
      'If the crop looks sick, show a leaf to your KVK. Do not spray on a guess.';

  @override
  String get cropDoctorHealthyStep =>
      'No spray is needed. Keep checking the leaves every few days.';

  @override
  String get cropDoctorAskKvkStep =>
      'Ask your KVK which medicine to use and how much, before you spray anything.';

  @override
  String get cropDoctorAskBrownSpot =>
      'My paddy has brown spot disease. What should I do?';

  @override
  String get cropDoctorAskLeafBlight =>
      'My paddy has bacterial leaf blight. What should I do?';

  @override
  String get cropDoctorAskHealthy => 'How do I keep my paddy free of disease?';

  @override
  String get cropDoctorAskUnknown =>
      'My paddy leaves look sick. What should I do?';

  @override
  String get chatNotHeard =>
      'I could not hear that. Tap the mic and speak again, close to the phone.';

  @override
  String get chatMicBlocked =>
      'The microphone is not allowed. Allow it in your phone\'s settings, or type your question.';

  @override
  String get chatVoiceDown =>
      'Voice is not working right now. Please type your question.';

  @override
  String chatNoVoice(String language) {
    return 'This phone has no $language voice, so this answer stays as text.';
  }

  @override
  String get chatTryAgain => 'Try again';

  @override
  String get chatOpenSettings => 'Open settings';

  @override
  String get chatCallWhatsApp => 'Call on WhatsApp';

  @override
  String get chatCallWhatsAppFailed =>
      'Could not open WhatsApp. Please check that it is installed.';

  @override
  String get micTapToStop => 'Tap to stop';

  @override
  String get chatOffline => 'No connection. Check your internet and try again.';

  @override
  String get micRecording => 'Listening. Tap when you finish.';

  @override
  String get alertsEmpty =>
      'No alerts right now. Your weather looks fine and prices are steady.';

  @override
  String get alertsFilterEmpty => 'Nothing here right now.';

  @override
  String get alertsError => 'Alerts could not be loaded.';

  @override
  String get serverSampleNote =>
      'The prices, pools and soil values shown are sample data.';

  @override
  String get settingsServerTitle => 'Server';

  @override
  String get settingsServerLive =>
      'Connected. Prices, pools and answers come from the server.';

  @override
  String get settingsServerSample =>
      'Connected. The server is showing sample data.';

  @override
  String get settingsServerOffline => 'Not connected. Trying again.';

  @override
  String get settingsServerChecking => 'Connecting';

  @override
  String get skyClear => 'clear';

  @override
  String get skyCloudy => 'cloudy';

  @override
  String get skyFog => 'fog';

  @override
  String get skyRain => 'rain';

  @override
  String get skyStorm => 'thunderstorm';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C, $sky · $place';
  }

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
    return '$name\n\nYou get: $benefit\n\nHow to apply: $apply\n\nKeep ready: $documents\n\nShared from BhoomiIQ. Check the current rules before you apply.';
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

  @override
  String get netLotLabel => 'Quantity to sell';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals quintals';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return 'For $quintals quintals you take home about $amount';
  }

  @override
  String get netRowPrice => 'Price';

  @override
  String netRowTransport(int km) {
    return 'Transport, $km km';
  }

  @override
  String get netRowStorage => 'Storage';

  @override
  String get netRowFees => 'Fees';

  @override
  String get netRowNet => 'You take home';

  @override
  String get netPerQuintal => 'Rupees per quintal';

  @override
  String get mspOptionName => 'Government procurement (MSP)';

  @override
  String get mspNote =>
      'The government\'s rate, MSP included. Register at the centre first. Payment can take a few days.';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'Rank $rank: government procurement, you take home $net rupees a quintal, $km km away';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'At the government procurement centre, $km km away';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'Best price after all costs: $price rupees per quintal at the government procurement centre, $km km away.';
  }

  @override
  String forecastTitle(int days) {
    return 'Price in the next $days days';
  }

  @override
  String forecastExpected(String price) {
    return 'Expected: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return 'Likely between $low and $high';
  }

  @override
  String get forecastWait =>
      'Wait: the price is likely to rise by more than it costs to keep the crop.';

  @override
  String get forecastSellNow =>
      'Sell now: waiting gains little, or the price could fall.';

  @override
  String get forecastNote =>
      'A rough range worked out from recent prices. It is not a promise.';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'Price in the next $days days: expected $price rupees, likely between $low and $high rupees. $advice';
  }

  @override
  String get poolSavingsTitle => 'Transport: alone or together';

  @override
  String poolSavingsAlone(String amount) {
    return 'Every farmer alone: $amount in all';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'One shared truck: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'Together you save $amount';
  }

  @override
  String get poolSavingsEveryone => 'Every farmer pays less than going alone.';

  @override
  String get poolSavingsNotEveryone =>
      'Some farmers would pay more than going alone. Ask before you join.';

  @override
  String get poolSavingsNote =>
      'The truck is split by weight, as if it were full.';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'Truck: $share (alone $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'Confident';

  @override
  String get cropDoctorConfMedium => 'Fairly sure';

  @override
  String get cropDoctorConfLow => 'Not sure';

  @override
  String get cropDoctorLowTitle => 'I am not sure about this photo';

  @override
  String get cropDoctorLowBody =>
      'Do not spray yet. Take a clearer photo, or ask a KVK expert.';

  @override
  String get cropDoctorRetakePhoto => 'Retake photo';

  @override
  String get cropDoctorAskKvk => 'Ask a KVK';

  @override
  String get demoTitle => 'Farmer story';

  @override
  String get demoSubtitle =>
      '10 quintals of paddy, from the question to what to do';

  @override
  String get demoStepAsk => '1. Ask by voice';

  @override
  String get demoQuestion =>
      'I have 10 quintals of paddy. Where should I sell it?';

  @override
  String get demoAskButton => 'Ask this by voice';

  @override
  String get demoStepSell => '2. Where to sell';

  @override
  String demoPlaceMsp(int km) {
    return 'the government procurement centre, $km km away';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name mandi, $km km away';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'Best: $place. You take home about $amount for 10 quintals.';
  }

  @override
  String demoSellExtra(String extra) {
    return 'That is $extra more than the best mandi.';
  }

  @override
  String get demoStepOutlook => '3. Next week\'s price';

  @override
  String get demoOutlookFixed =>
      'The procurement price is fixed, so waiting gains nothing there.';

  @override
  String get demoStepPool => '4. Share the truck';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return 'In $village, your lot costs $shared in the shared truck, not $alone alone. You save $saving.';
  }

  @override
  String get demoPoolNone => 'No paddy pool is open in your village right now.';

  @override
  String get demoOpenPool => 'Open the pool';

  @override
  String get demoOpenSell => 'See every option';

  @override
  String get demoStepFinal => '5. What to do';

  @override
  String demoFinalNow(String place, String amount) {
    return 'Sell 10 quintals now at $place. You take home about $amount.';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'Wait about a week, then sell 10 quintals at $place. The price is expected near $expected.';
  }

  @override
  String demoFinalPool(String saving) {
    return 'Send your lot in the shared truck and save $saving on transport.';
  }

  @override
  String get demoRetry =>
      'The story could not be loaded. Check your connection and try again.';

  @override
  String get settingsDemoStoryTitle => 'Farmer story';

  @override
  String get settingsDemoStoryBody =>
      'See 10 quintals of paddy from question to answer';

  @override
  String get livePricesTitle => 'Today\'s mandi prices';

  @override
  String get livePricesSubtitle =>
      'Government Agmarknet data, rupees per quintal';

  @override
  String get livePricesAll => 'All crops';

  @override
  String get livePricesMin => 'Lowest';

  @override
  String get livePricesMax => 'Highest';

  @override
  String get livePricesModal => 'Usual';

  @override
  String get livePricesEmpty => 'No prices today for this crop.';

  @override
  String get livePricesError => 'Prices could not be loaded.';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'Latest price ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return 'Latest price for $crop, from $day: $price rupees per quintal at $mandi mandi. $verdict. Opens Sell Smart.';
  }

  @override
  String pricesFromDay(String day) {
    return 'Prices from $day, the latest the mandi reported.';
  }

  @override
  String get cropTomato => 'Tomato';

  @override
  String get cropOnion => 'Onion';

  @override
  String get sellBestMspNearCaption => 'At your government procurement centre';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'Best price: $price rupees per quintal at your government procurement centre.';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'Rank $rank: government procurement, you take home $net rupees a quintal';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'Government rate · $crop';
  }

  @override
  String get transportEstimateNote =>
      'Distances and transport costs are estimates.';

  @override
  String get profileState => 'State';

  @override
  String get profileDistrictError => 'Pick your district too';

  @override
  String get profileSearch => 'Search';

  @override
  String get profileSearchEmpty => 'Nothing found. Try another spelling.';

  @override
  String villageUseTyped(String name) {
    return 'Use “$name”';
  }

  @override
  String get villageNotVerified =>
      'Not verified: not in the government\'s village list';

  @override
  String get villageListMissing =>
      'The village list could not be loaded. Type your village\'s name above.';

  @override
  String get homeChangePlace => 'Choose your district';

  @override
  String get cropDoctorHelplineTitle => 'Free farmer helpline';

  @override
  String get cropDoctorCallHelpline => 'Call the helpline';

  @override
  String get calendarDistrictNote =>
      'Months for your district from the government\'s crop calendar (2018). Check with your KVK.';

  @override
  String get calendarStateNote =>
      'Usual months in your state from the government\'s crop calendar (2018). Check with your KVK.';

  @override
  String get calendarNone =>
      'There is no official crop calendar for your state here yet. Ask your KVK, or call the Kisan Call Centre on 1800-180-1551.';

  @override
  String get calendarError =>
      'We could not read the calendar. Please try again.';

  @override
  String get soilAdvisorMapNote =>
      'Estimated from a world soil map (SoilGrids), not a test of your field. Nitrogen, phosphorus and potassium need a soil test. Crop needs are sample values.';

  @override
  String chatOfflineSaved(String when) {
    return 'No internet. This was saved on $when.';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$crop was $price per quintal at $mandi mandi on $day.';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'The government buys $crop at $price per quintal. Register at the procurement centre first.';
  }

  @override
  String get chatOfflineOldPrice =>
      'This price is more than a week old. Connect to the internet before you decide to sell.';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'The nearest mandi is $mandi, $km km away.';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'Forecast for today: $low to $high°C, with rain.';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'Forecast for today: $low to $high°C, no rain.';
  }

  @override
  String get chatOfflineCannot =>
      'I need the internet to answer that. Without it, you can ask:';

  @override
  String get chatOfflineVoice =>
      'I cannot understand speech without the internet. Type your question or tap one of these:';
}
