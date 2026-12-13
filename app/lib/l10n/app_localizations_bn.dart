// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get languageTitle => 'আপনার ভাষা বেছে নিন';

  @override
  String get languageContinue => 'এগিয়ে যান';

  @override
  String get demoNotice =>
      'এটি একটি ডেমো। উত্তরগুলো আগে থেকে ঠিক করা এবং দামগুলো নমুনা তথ্য।';

  @override
  String get chatTitle => 'ভয়েস চ্যাট';

  @override
  String get chatGreeting =>
      'নমস্কার! দাম, কখন বিক্রি করবেন বা আপনার ফসল সম্পর্কে জিজ্ঞাসা করুন। মাইক চাপুন বা একটি প্রশ্ন বেছে নিন।';

  @override
  String get chatInputHint => 'আপনার প্রশ্ন লিখুন';

  @override
  String get chatSend => 'পাঠান';

  @override
  String get chatReplay => 'উত্তরটি আবার শুনুন';

  @override
  String get chatStopReplay => 'উত্তর বন্ধ করুন';

  @override
  String get chatError => 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get micIdle => 'জিজ্ঞাসা করতে মাইক চাপুন';

  @override
  String get micListening => 'শুনছি';

  @override
  String get micThinking => 'ভাবছি';

  @override
  String get micSpeaking => 'বলছি';

  @override
  String get sellSmartTitle => 'স্মার্ট বিক্রি';

  @override
  String get cropPickerLabel => 'ফসল বেছে নিন';

  @override
  String get cropPaddy => 'ধান';

  @override
  String get cropWheat => 'গম';

  @override
  String get cropMaize => 'ভুট্টা';

  @override
  String get verdictSellNow => 'এখনই বিক্রি করুন';

  @override
  String get verdictHold => 'অপেক্ষা করুন';

  @override
  String reasonRising(int percent) {
    return 'এই সপ্তাহে দাম $percent% বেড়েছে এবং এখনও বাড়ছে। কয়েকদিন অপেক্ষা করুন।';
  }

  @override
  String get reasonSteady => 'এই সপ্তাহে দাম স্থির। বিক্রির জন্য ভালো সময়।';

  @override
  String reasonFalling(int percent) {
    return 'এই সপ্তাহে দাম $percent% কমেছে। আরও কমার আগে বিক্রি করুন।';
  }

  @override
  String get perQuintal => 'প্রতি কুইন্টাল';

  @override
  String mandiLine(String mandi) {
    return 'মান্ডি: $mandi';
  }

  @override
  String get seeMandiList => 'মান্ডির তালিকা দেখুন';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict। $crop, প্রতি কুইন্টাল $price টাকা, $mandi মান্ডি। $reason';
  }

  @override
  String get chartTitle => 'দামের গতি';

  @override
  String get chartRange7 => '7 দিন';

  @override
  String get chartRange30 => '30 দিন';

  @override
  String chartCaption(String mandi) {
    return '$mandi মান্ডি, টাকা প্রতি কুইন্টাল';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'গত $days দিনের দাম: $from টাকা থেকে $to টাকা';
  }

  @override
  String chartStart(int days) {
    return '$days দিন আগে';
  }

  @override
  String get chartToday => 'আজ';

  @override
  String get mandiListTitle => 'নিট দাম অনুযায়ী মান্ডির তালিকা';

  @override
  String get mandiListHint =>
      'নিট দাম মানে মান্ডির দাম থেকে সেখানে ফসল নিয়ে যাওয়ার আপনার খরচ বাদ দেওয়া।';

  @override
  String get mandiBestBadge => 'সেরা নিট দাম';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'দাম $price বাদ পরিবহণ $transport, $km কিমি দূরে';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'ক্রম $rank: $mandi মান্ডি, নিট দাম $net টাকা, $km কিমি দূরে';
  }

  @override
  String get sellSmartError => 'দাম লোড করতে কিছু ভুল হয়েছে।';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String noPriceYet(String crop) {
    return '$crop-এর দাম এখনও পাওয়া যায়নি।';
  }

  @override
  String get pickAnotherCrop => 'উপরে থেকে অন্য ফসল বেছে নিন।';

  @override
  String get trendUnavailable => 'গতি পাওয়া যাচ্ছে না';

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
  String get cropGroundnut => 'চিনাবাদাম';

  @override
  String get cropMustard => 'সরিষা';

  @override
  String get cropChickpea => 'ছোলা';

  @override
  String get cropMoong => 'মুগ';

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
  String get navHome => 'হোম';

  @override
  String get navSell => 'বিক্রি';

  @override
  String get navVillage => 'গ্রাম';

  @override
  String get navDoctor => 'ডাক্তার';

  @override
  String get languageChange => 'ভাষা বদলান';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get schemesTitle => 'প্রকল্প খুঁজুন';

  @override
  String get homeGreeting => 'নমস্কার';

  @override
  String homeGreetingName(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String get homeWeather => '28°C, রোদ · বারগড়';

  @override
  String homeBestPrice(String crop) {
    return 'আজকের দাম · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / কুইন্টাল';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi মান্ডি · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop-এর আজকের দাম: $mandi মান্ডিতে প্রতি কুইন্টাল $price টাকা। $verdict। স্মার্ট বিক্রি খোলে।';
  }

  @override
  String get homeAskTitle => 'যা খুশি কণ্ঠে জিজ্ঞাসা করুন';

  @override
  String get homeAskSubtitle => 'মাইক চাপুন এবং নিজের ভাষায় বলুন';

  @override
  String get homeAskButton => 'কণ্ঠে জিজ্ঞাসা করুন';

  @override
  String get homeServices => 'পরিষেবা';

  @override
  String get tileSellSmart => 'স্মার্ট বিক্রি';

  @override
  String get tileVillagePool => 'গ্রাম পুল';

  @override
  String get tileCropDoctor => 'ফসল ডাক্তার';

  @override
  String get tileSoilAdvisor => 'মাটি পরামর্শদাতা';

  @override
  String get tileSchemes => 'সরকারি প্রকল্প';

  @override
  String get chatSubtitle => 'বলুন বা আপনার প্রশ্ন লিখুন';

  @override
  String get sellSmartSubtitle => 'আপনার ফসলের সেরা দাম পান';

  @override
  String get poolSubtitle => 'Join or create a pool with nearby farmers';

  @override
  String get cropDoctorSubtitle => 'Identify crop problems and get solutions';

  @override
  String get soilAdvisorSubtitle => 'Crops that suit your soil this season';

  @override
  String get sellBestNetTitle => 'পরিবহণের পরে সেরা দাম';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi মান্ডিতে, $km কিমি দূরে';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'পরিবহণের পরে সেরা দাম: $mandi মান্ডিতে প্রতি কুইন্টাল $price টাকা, $km কিমি দূরে।';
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
      'আপনার রাজ্য ও ফসল বেছে নিন, আপনার প্রকল্প দেখুন';

  @override
  String get schemesResultTitle => 'যে প্রকল্পগুলো আপনি পেতে পারেন';

  @override
  String get schemesResultHint =>
      'ডেমো মোড। কাছের কমন সার্ভিস সেন্টার বা কৃষি দপ্তরে নিশ্চিত হয়ে নিন।';

  @override
  String get schemePmKisanName => 'পিএম-কিসান';

  @override
  String get schemePmKisanBenefit =>
      'বছরে ₹6,000, তিন কিস্তিতে আপনার ব্যাংক অ্যাকাউন্টে।';

  @override
  String get schemePmfbyName => 'ফসল বিমা (পিএমএফবিওয়াই)';

  @override
  String get schemePmfbyBenefit =>
      'খরা, বন্যা, পোকা ও রোগে ফসলের ক্ষতির বিমা। কম প্রিমিয়াম।';

  @override
  String get schemeKccName => 'কিসান ক্রেডিট কার্ড';

  @override
  String get schemeKccBenefit => 'কম সুদে কৃষিঋণ। আপনার ব্যাংকে আবেদন করুন।';

  @override
  String get schemeSoilCardName => 'মৃত্তিকা স্বাস্থ্য কার্ড';

  @override
  String get schemeSoilCardBenefit =>
      'বিনামূল্যে মাটি পরীক্ষা এবং আপনার জমির জন্য সারের পরামর্শ।';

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
  String get languageSubtitle => 'যে ভাষায় বলতে ও পড়তে চান সেটি বেছে নিন';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return '$days দিনে $amount ($percent%) বৃদ্ধি';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return '$days দিনে $amount ($percent%) হ্রাস';
  }

  @override
  String chartChangeFlat(int days) {
    return '$days দিনে কোনো পরিবর্তন নেই';
  }

  @override
  String get schemesStateLabel => 'আপনার রাজ্য';

  @override
  String get schemesCropLabel => 'আপনার ফসল';

  @override
  String get stateOdisha => 'ওড়িশা';

  @override
  String get stateWestBengal => 'পশ্চিমবঙ্গ';

  @override
  String get stateTelangana => 'তেলঙ্গানা';

  @override
  String get stateMaharashtra => 'মহারাষ্ট্র';

  @override
  String schemesLandKnown(String acres) {
    return 'আপনার প্রোফাইলের $acres একর জমি দিয়ে প্রকল্প মেলানো হয়েছে।';
  }

  @override
  String get schemesLoading => 'প্রকল্প খোঁজা হচ্ছে';

  @override
  String get schemesError => 'প্রকল্পগুলো লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get schemesEmpty => 'এখন তালিকায় কোনো প্রকল্প নেই।';

  @override
  String get schemesNoMatch =>
      'এই রাজ্য ও ফসলের জন্য তালিকায় কোনো প্রকল্প মেলেনি। কাছের কৃষি দপ্তরে জিজ্ঞাসা করুন।';

  @override
  String get schemesSeeDetails => 'বিস্তারিত দেখুন';

  @override
  String get schemeDetailBenefit => 'আপনি কী পাবেন';

  @override
  String get schemeDetailAbout => 'এই প্রকল্প সম্পর্কে';

  @override
  String get schemeDetailEligibility => 'কারা পেতে পারেন';

  @override
  String get schemeDetailHowToApply => 'কীভাবে আবেদন করবেন';

  @override
  String get schemeDetailNotFound => 'এই প্রকল্পটি পাওয়া যায়নি।';

  @override
  String get schemeEligAllStates => 'সব রাজ্যে উপলব্ধ';

  @override
  String schemeEligStates(String states) {
    return 'শুধু $states-এ';
  }

  @override
  String get schemeEligAllCrops => 'যেকোনো ফসল';

  @override
  String schemeEligCrops(String crops) {
    return 'শুধু $crops-এর জন্য';
  }

  @override
  String get schemeEligAnyLand => 'জমির যেকোনো পরিমাণ';

  @override
  String schemeEligLandUpTo(String hectares) {
    return '$hectares হেক্টর পর্যন্ত জমি';
  }

  @override
  String get schemePmKisanAbout =>
      'যে কৃষক পরিবারের জমি আছে তাদের জন্য আয় সহায়তা।';

  @override
  String get schemePmKisanApply =>
      'কাছের কমন সার্ভিস সেন্টারে বা পিএম-কিসান পোর্টালে নাম নথিভুক্ত করুন। আধার, জমির নথি ও ব্যাংকের পাসবই সঙ্গে রাখুন।';

  @override
  String get schemePmfbyAbout =>
      'আবহাওয়া, পোকা বা রোগে বিজ্ঞাপিত ফসলের ক্ষতি হলে ক্ষতিপূরণ দেয় এমন বিমা।';

  @override
  String get schemePmfbyApply =>
      'আপনার ফসলের শেষ তারিখের আগে ব্যাংক, কমন সার্ভিস সেন্টার বা ফসল বিমা পোর্টালের মাধ্যমে আবেদন করুন। জমির নথি ও ব্যাংকের তথ্য সঙ্গে রাখুন।';

  @override
  String get schemeKccAbout =>
      'কম সুদে কৃষিঋণের ক্রেডিট কার্ড, বীজ, সার ও অন্যান্য চাষের খরচের জন্য।';

  @override
  String get schemeKccApply =>
      'জমির নথি, পরিচয়পত্র ও ছবি নিয়ে আপনার ব্যাংকে বা সমবায় সমিতিতে যান।';

  @override
  String get schemeSoilCardAbout =>
      'আপনার মাটির পুষ্টি উপাদানের বিনামূল্যে প্রতিবেদন, কোন সার ব্যবহার করবেন সেই পরামর্শসহ।';

  @override
  String get schemeSoilCardApply =>
      'কৃষি দপ্তর বা কৃষি বিজ্ঞান কেন্দ্রে মাটির নমুনা দিন। পরীক্ষার পরে কার্ড দেওয়া হয়।';

  @override
  String get schemeKaliaName => 'কালিয়া (ওড়িশা)';

  @override
  String get schemeKaliaBenefit =>
      'বীজ, সার ও অন্যান্য চাষের খরচের জন্য প্রতি বছর নগদ সহায়তা, সরাসরি আপনার ব্যাংক অ্যাকাউন্টে।';

  @override
  String get schemeKaliaAbout =>
      'ওড়িশা সরকারের প্রকল্প, যা ক্ষুদ্র ও প্রান্তিক কৃষকদের চাষের খরচে সাহায্য করে।';

  @override
  String get schemeKaliaApply =>
      'গ্রাম পঞ্চায়েত বা ব্লক কৃষি দপ্তরের মাধ্যমে আবেদন করুন। আধার ও ব্যাংকের পাসবই সঙ্গে রাখুন।';

  @override
  String get schemeOilseedsName => 'তৈলবীজ মিশন';

  @override
  String get schemeOilseedsBenefit =>
      'চিনাবাদাম ও সরিষার জন্য ভালো বীজ ও চাষের উপকরণে সহায়তা।';

  @override
  String get schemeOilseedsAbout =>
      'কেন্দ্রীয় সরকারের প্রকল্প, যা তৈলবীজ চাষি কৃষকদের সহায়তা করে।';

  @override
  String get schemeOilseedsApply =>
      'তৈলবীজের বীজ ও উপকরণ সহায়তা সম্পর্কে ব্লক কৃষি দপ্তর বা কৃষি বিজ্ঞান কেন্দ্রে জিজ্ঞাসা করুন।';

  @override
  String get schemesLandLabel => 'আপনার জমির পরিমাণ';

  @override
  String get schemesLandNotSure => 'নিশ্চিত নই';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return '$hectares হেক্টর পর্যন্ত (প্রায় $acres একর)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return '$hectares হেক্টরের বেশি';
  }

  @override
  String get languageDraftLabel => 'খসড়া অনুবাদ, এখনও যাচাই করা হয়নি';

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
