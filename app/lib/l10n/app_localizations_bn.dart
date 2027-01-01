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
  String reasonLow(int percent) {
    return 'দাম স্বাভাবিকের চেয়ে $percent% কম। এমন পতন প্রায়ই এক সপ্তাহের মধ্যে সেরে ওঠে। ফসল নষ্ট না হলে কয়েকদিন অপেক্ষা করুন।';
  }

  @override
  String get reasonNormal =>
      'দাম স্বাভাবিক স্তরের কাছাকাছি। অপেক্ষা করলে বেশি পাওয়ার সম্ভাবনা কম। বিক্রির জন্য ভালো সময়।';

  @override
  String reasonHigh(int percent) {
    return 'দাম স্বাভাবিকের চেয়ে $percent% বেশি। আবার নামার আগে বিক্রি করুন।';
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
  String get mandiListTitle => 'কোথায় বিক্রি করবেন, বেশি হাতে আসার ক্রমে';

  @override
  String get mandiListHint =>
      'আপনার হাতে আসা টাকা হলো দাম বাদ পরিবহন, গুদামজাত ও ফি।';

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
  String get cropDoctorTitle => 'ফসল ডাক্তার';

  @override
  String get cropDoctorGuideTitle => 'পাতার একটি পরিষ্কার ছবি তুলুন';

  @override
  String get cropDoctorGuideHint =>
      'ক্যামেরা কাছে ধরুন। দিনের আলোয় একটি অসুস্থ পাতা ফ্রেমের ভেতরে রাখুন।';

  @override
  String get cropDoctorGuideSemantics =>
      'ফ্রেম নির্দেশিকা: একটি পাতা ফ্রেমের ভেতরে রাখুন';

  @override
  String get cropDoctorTakePhoto => 'ছবি তুলুন';

  @override
  String get cropDoctorChooseGallery => 'গ্যালারি থেকে বেছে নিন';

  @override
  String get cropDoctorPhotoSemantics => 'আপনার পাতার ছবি';

  @override
  String get cropDoctorAnalysing => 'পরীক্ষা করা হচ্ছে';

  @override
  String get cropDoctorError =>
      'আমরা এই ছবিটি পরীক্ষা করতে পারিনি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get cropDoctorDiseaseRiceBlast => 'ধানের ব্লাস্ট রোগ';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% নিশ্চিত';
  }

  @override
  String get cropDoctorWhatToDo => 'কী করবেন';

  @override
  String get cropDoctorProductIsoprothiolane => 'আইসোপ্রোথিওলেন 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return '$product স্প্রে করুন: প্রতি লিটার জলে $mlString মিলি।';
  }

  @override
  String get cropDoctorSprayTiming =>
      'বাতাস ও বৃষ্টি নেই এমন সন্ধ্যায় বা খুব সকালে স্প্রে করুন।';

  @override
  String get cropDoctorConfirmKvk =>
      'স্প্রে করার আগে আপনার KVK-র সঙ্গে কথা বলুন।';

  @override
  String get cropDoctorKvkTitle => 'নিকটতম KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km কিমি দূরে';
  }

  @override
  String get cropDoctorCallKvk => 'KVK-কে কল করুন';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'ফোন খোলা গেল না। অনুগ্রহ করে $phone ডায়াল করুন।';
  }

  @override
  String get cropDoctorAskByVoice => 'কণ্ঠে জিজ্ঞাসা করুন';

  @override
  String get cropDoctorAskRiceBlast =>
      'আমার ফসলে ধানের ব্লাস্ট রোগ হয়েছে। কোন ওষুধ স্প্রে করব?';

  @override
  String get cropDoctorCheckAnother => 'আরেকটি ছবি পরীক্ষা করুন';

  @override
  String get poolTitle => 'গ্রাম পুল';

  @override
  String get poolIntro =>
      'একটি ট্রাক ভরতে ও ভালো দাম পেতে আপনার গ্রামের চাষিদের সঙ্গে যোগ দিন।';

  @override
  String get poolsEmptyTitle => 'এখনও কোনো পুল নেই';

  @override
  String get poolsEmptyHint => 'আপনার গ্রামের পুল এখানে দেখা যাবে।';

  @override
  String get poolsError => 'পুল লোড করতে গিয়ে কিছু ভুল হয়েছে।';

  @override
  String poolCardTitle(String crop, String village) {
    return '$village-এ $crop';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$targetString কেজির মধ্যে $totalString';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% ভরা';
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

    return '$village-এ $crop পুল: $percent শতাংশ ভরা, $targetString কিলোগ্রামের মধ্যে $totalString';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'ক্রেতার প্রস্তাব: প্রতি কেজি $price';
  }

  @override
  String get poolNoOffer => 'এখনও ক্রেতার প্রস্তাব নেই';

  @override
  String get poolJoin => 'পুলে যোগ দিন';

  @override
  String get poolJoinedLabel => 'যোগ দিয়েছেন';

  @override
  String get poolFullLabel => 'পুল ভরে গেছে';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'আপনি পুলে $kgString কেজি যোগ করেছেন।';
  }

  @override
  String get poolJoinFull => 'এই পুল ভরে গেছে। আর কেউ যোগ দিতে পারবে না।';

  @override
  String get poolJoinAlready => 'আপনি আগেই এই পুলে আছেন।';

  @override
  String get poolJoinFailed =>
      'পুলে যোগ দেওয়া গেল না। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get poolDetailTitle => 'পুলের বিবরণ';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ট্রাক ভরতে আরও $kgString কেজি লাগবে';
  }

  @override
  String get poolTruckFull => 'ট্রাক ভরে গেছে';

  @override
  String get poolNoOfferHint =>
      'ক্রেতা প্রস্তাব দিলে প্রতিটি চাষির অংশ এখানে দেখা যাবে।';

  @override
  String get poolMembersHeading => 'এই পুলের চাষিরা';

  @override
  String get poolMemberYou => 'আপনি';

  @override
  String poolMemberKg(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString কেজি';
  }

  @override
  String poolMemberShare(String amount) {
    return 'অংশ: $amount';
  }

  @override
  String get poolNotFound => 'এই পুল আর পাওয়া যাচ্ছে না।';

  @override
  String get soilAdvisorTitle => 'মাটি ও ফসল পরামর্শ';

  @override
  String get soilAdvisorDistrictLabel => 'আপনার জেলা';

  @override
  String get soilAdvisorSeasonLabel => 'মরসুম';

  @override
  String get districtBargarh => 'বারগড়';

  @override
  String get districtSambalpur => 'সম্বলপুর';

  @override
  String get districtKoraput => 'কোরাপুট';

  @override
  String get seasonKharif => 'খরিফ (বর্ষা)';

  @override
  String get seasonRabi => 'রবি (শীত)';

  @override
  String get seasonZaid => 'জায়েদ (গ্রীষ্ম)';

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
      'ডেমোর জন্য নমুনা মাটির মান, এটি মাটি পরীক্ষা নয়।';

  @override
  String get soilAdvisorLoading => 'মাটি পড়া হচ্ছে';

  @override
  String get soilAdvisorBestCrops => 'আপনার মাটির জন্য সেরা ফসল';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% উপযুক্ত';
  }

  @override
  String get soilFactorPh => 'মাটির pH';

  @override
  String get soilFactorOrganicCarbon => 'জৈব কার্বন';

  @override
  String get soilFactorNitrogen => 'নাইট্রোজেন';

  @override
  String get soilFactorPhosphorus => 'ফসফরাস';

  @override
  String get soilFactorPotassium => 'পটাশিয়াম';

  @override
  String get soilReasonFitsWell => 'আপনার মাটির সব মান এর জন্য ঠিক আছে।';

  @override
  String soilReasonLow(String factor) {
    return 'এর জন্য $factor কম আছে।';
  }

  @override
  String soilReasonHigh(String factor) {
    return 'এর জন্য $factor বেশি আছে।';
  }

  @override
  String get soilReasonTexture => 'আপনার মাটির গঠন এর জন্য সবচেয়ে ভালো নয়।';

  @override
  String get soilAdvisorNoSeason =>
      'এই মরসুমের জন্য এখনও কোনো ফসল তালিকাভুক্ত নেই।';

  @override
  String get soilAdvisorNoMatch =>
      'এই মরসুমে কোনো ফসলই এই মাটির জন্য ভালো মানায় না। আপনার KVK-র পরামর্শ নিন।';

  @override
  String get soilAdvisorError =>
      'আমরা মাটি পড়তে পারিনি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get soilAdvisorAskByVoice => 'কণ্ঠে জিজ্ঞাসা করুন';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'আমার মাটিতে কোন ফসল চাষ করব? আমার মাটি $crop-এর জন্য উপযুক্ত।';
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
  String get alertsTitle => 'সতর্কতা';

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
  String get poolSubtitle =>
      'কাছের চাষিদের সঙ্গে পুলে যোগ দিন বা নতুন পুল গড়ুন';

  @override
  String get cropDoctorSubtitle => 'ফসলের সমস্যা চিনুন ও সমাধান পান';

  @override
  String get soilAdvisorSubtitle => 'এই মরসুমে আপনার মাটির জন্য উপযুক্ত ফসল';

  @override
  String get sellBestNetTitle => 'সব খরচের পরে সেরা দাম';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi মান্ডিতে, $km কিমি দূরে';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'সব খরচের পরে সেরা দাম: $mandi মান্ডিতে প্রতি কুইন্টাল $price টাকা, $km কিমি দূরে।';
  }

  @override
  String get alertsSubtitle => 'আপনার খামারের আবহাওয়া ও দামের খবর';

  @override
  String get alertsFilterAll => 'সব';

  @override
  String get alertsFilterWeather => 'আবহাওয়া';

  @override
  String get alertsFilterPrice => 'দাম';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা আগে',
      one: '1 ঘণ্টা আগে',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: 'গতকাল',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'দাম দেখুন';

  @override
  String get alertRainTitle => 'আগামীকাল ভারী বৃষ্টির সম্ভাবনা';

  @override
  String get alertRainBody => 'কাটা ধান ঢেকে রাখুন এবং স্প্রে পিছিয়ে দিন।';

  @override
  String get alertPaddyTitle => 'ধানের দাম স্থির আছে';

  @override
  String get alertPaddyBody =>
      'বিক্রির জন্য ভালো সপ্তাহ। পরিবহনের পর কোন মান্ডি সবচেয়ে বেশি দেয় দেখুন।';

  @override
  String get alertHeatTitle => 'এই সপ্তাহে দুপুর গরম থাকবে';

  @override
  String get alertHeatBody => 'খুব সকালে বা সন্ধ্যায় আপনার ফসলে জল দিন।';

  @override
  String get alertWheatTitle => 'গমের দাম কমছে';

  @override
  String get alertWheatBody =>
      'মজুত রাখতে পারলে অপেক্ষা করলে বেশি পেতে পারেন। আগে দামের গতি দেখুন।';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind সতর্কতা, $time। $title। $body';
  }

  @override
  String get schemesSubtitle =>
      'আপনার রাজ্য ও ফসল বেছে নিন, আপনার প্রকল্প দেখুন';

  @override
  String get schemesResultTitle => 'যে প্রকল্পগুলো আপনি পেতে পারেন';

  @override
  String get schemesResultHint =>
      'কাছের কমন সার্ভিস সেন্টার বা কৃষি দপ্তরে নিশ্চিত হয়ে নিন।';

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
  String get welcomeSpeakTitle => 'শুধু বলুন';

  @override
  String get welcomeSpeakBody =>
      'আপনার নিজের ভাষায় দাম, ফসল ও প্রকল্প সম্পর্কে জিজ্ঞাসা করুন।';

  @override
  String get welcomeSellTitle => 'সেরা দামে বিক্রি করুন';

  @override
  String get welcomeSellBody =>
      'পরিবহনের পর কোন মান্ডি আপনাকে সবচেয়ে বেশি দেয় দেখুন।';

  @override
  String get welcomePoolTitle => 'একসঙ্গে এগিয়ে চলুন';

  @override
  String get welcomePoolBody =>
      'ভালো দাম পেতে প্রতিবেশীদের সঙ্গে ফসল পুল করুন।';

  @override
  String welcomePage(int page, int total) {
    return '$total-এর মধ্যে পৃষ্ঠা $page';
  }

  @override
  String get welcomeNext => 'পরবর্তী';

  @override
  String get welcomeSkip => 'এড়িয়ে যান';

  @override
  String get welcomeStart => 'শুরু করুন';

  @override
  String get signInTitle => 'সাইন ইন';

  @override
  String get signInSubtitle => 'আমরা আপনার ফোনে একটি কোড পাঠাব';

  @override
  String get signInPhoneLabel => 'মোবাইল নম্বর';

  @override
  String get signInPhoneError => '10 অঙ্কের মোবাইল নম্বর দিন';

  @override
  String get signInSendCode => 'কোড পাঠান';

  @override
  String get signInCodeLabel => '4 অঙ্কের কোড';

  @override
  String signInCodeSent(String phone) {
    return '+91 $phone নম্বরে কোড পাঠানো হয়েছে';
  }

  @override
  String get signInDemoHint => 'ডেমো মোড: কোনো বার্তা পাঠানো হয় না। 1234 দিন।';

  @override
  String get signInVerify => 'যাচাই করুন';

  @override
  String get signInCodeError => 'কোডটি ভুল। 1234 দিন।';

  @override
  String get signInChangeNumber => 'নম্বর বদলান';

  @override
  String get signInGuest => 'অতিথি হিসেবে চালিয়ে যান';

  @override
  String get profileTitle => 'আপনার খামার';

  @override
  String get profileSubtitle =>
      'এটি আপনার খামারের জন্য পরামর্শ দিতে সাহায্য করে';

  @override
  String get profileName => 'আপনার নাম';

  @override
  String get profileNameError => 'আপনার নাম দিন';

  @override
  String get profileVillage => 'গ্রাম';

  @override
  String get profileDistrict => 'জেলা';

  @override
  String get profileLand => 'জমি একরে';

  @override
  String get profileCrops => 'প্রধান ফসল';

  @override
  String get profileSave => 'সংরক্ষণ করুন';

  @override
  String get profileSkip => 'এখন এড়িয়ে যান';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsSubtitle => 'ভাষা, প্রোফাইল ও অ্যাপের তথ্য';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsProfile => 'আমার খামার প্রোফাইল';

  @override
  String get settingsProfileEmpty => 'এখনও পূরণ করা হয়নি';

  @override
  String get settingsAccount => 'অ্যাকাউন্ট';

  @override
  String get settingsGuest => 'অতিথি';

  @override
  String get settingsSignIn => 'সাইন ইন';

  @override
  String get settingsSignOut => 'সাইন আউট';

  @override
  String get settingsDemoTitle => 'ডেমো মোড';

  @override
  String get settingsDemoBody =>
      'এই ডেমোতে দাম, উত্তর ও ভয়েস ক্লিপ নমুনা তথ্য।';

  @override
  String get settingsAboutTitle => 'BhoomiIQ সম্পর্কে';

  @override
  String get settingsAboutBody => 'ছোট চাষিদের জন্য কণ্ঠ-প্রথম সহায়ক।';

  @override
  String get poolTabMine => 'আমার গ্রাম';

  @override
  String get poolTabNearby => 'কাছাকাছি';

  @override
  String get poolMineEmpty =>
      'আপনার গ্রামে এখনও কোনো পুল নেই। নিচে একটি শুরু করুন।';

  @override
  String get poolNearbyEmpty => 'এখন কাছাকাছি কোনো পুল নেই।';

  @override
  String poolDistance(int km) {
    return '$km কিমি দূরে';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন চাষি',
      one: '1 জন চাষি',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'প্রত্যাশিত বিক্রি';

  @override
  String get poolBetterPrice => 'ভালো দাম';

  @override
  String poolBetterPriceValue(String amount) {
    return 'মান্ডির চেয়ে প্রতি কেজিতে $amount বেশি';
  }

  @override
  String get poolBuyers => 'ক্রেতা';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন ক্রেতা আগ্রহী',
      one: '1 জন ক্রেতা আগ্রহী',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'পুলের বিবরণ দেখুন';

  @override
  String get poolCreate => 'নতুন লট তৈরি করুন';

  @override
  String get poolCreateTitle => 'আপনার গ্রামে একটি পুল শুরু করুন';

  @override
  String get poolCreateHint =>
      'একটি ফসল বেছে নিন এবং আপনার কাছে কত আছে বলুন। সেটাই প্রথম লট, প্রতিবেশীরা তাতে যোগ দিতে পারবেন।';

  @override
  String get poolCreateQuantityLabel => 'আপনার লট';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '1 থেকে $maxString কেজির মধ্যে একটি পূর্ণ সংখ্যা দিন।';
  }

  @override
  String get poolKgUnit => 'কেজি';

  @override
  String get poolCreateStart => 'পুল শুরু করুন';

  @override
  String poolCreatedSnack(String crop) {
    return 'আপনার $crop পুল শুরু হয়েছে।';
  }

  @override
  String get poolCreateFailed =>
      'পুল শুরু করা গেল না। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get poolDemoNote => 'ডেমো মোড: পুল, ক্রেতা ও দাম নমুনা তথ্য।';

  @override
  String get cropDoctorResultLabel => 'সম্ভাব্য সমস্যা';

  @override
  String get cropDoctorDemoNote => 'ডেমো মোড: প্রতিটি ছবি এই নমুনা ফলাফল পায়।';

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
  String get schemeKaliaName => 'সিএম-কিষাণ (ওড়িশা)';

  @override
  String get schemeKaliaBenefit =>
      'ক্ষুদ্র ও প্রান্তিক কৃষকদের বছরে ₹4,000, দুই কিস্তিতে আপনার ব্যাংক অ্যাকাউন্টে। পিএম-কিষাণের সঙ্গে মিলিয়ে বছরে ₹10,000 পর্যন্ত।';

  @override
  String get schemeKaliaAbout =>
      'ওড়িশা সরকারের প্রকল্প, যা কালিয়ার জায়গা নিয়েছে। এটি ক্ষুদ্র ও প্রান্তিক কৃষকদের চাষের খরচে সাহায্য করে।';

  @override
  String get schemeKaliaApply =>
      'কৃষক ওড়িশা পোর্টালে নিবন্ধন করুন, তারপর cmkisan.odisha.gov.in-এ বা ব্লক কৃষি দপ্তরে আবেদন করুন। আধার ও ব্যাংক পাসবই তৈরি রাখুন। হেল্পলাইন: 155333।';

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
  String get cropDoctorDiseaseBrownSpot => 'বাদামি দাগ রোগ';

  @override
  String get cropDoctorDiseaseLeafBlight => 'ব্যাকটেরিয়াজনিত পাতা ঝলসানো রোগ';

  @override
  String get cropDoctorHealthy => 'পাতা সুস্থ দেখাচ্ছে';

  @override
  String get cropDoctorUnknown => 'এই ছবি থেকে পরিষ্কার বোঝা যাচ্ছে না';

  @override
  String get cropDoctorResultPlainLabel => 'ফলাফল';

  @override
  String get cropDoctorAiNote =>
      'ধানের পাতার একটি ছবি দেখে AI এটি যাচাই করেছে। এটি ভুল হতে পারে।';

  @override
  String get cropDoctorRetakeStep =>
      'দিনের আলোয় আরেকটি ছবি তুলুন, ফ্রেমে ধানের একটি পাতা পুরোটা রাখুন।';

  @override
  String get cropDoctorStillSickStep =>
      'ফসল অসুস্থ মনে হলে KVK-কে পাতা দেখান। আন্দাজে স্প্রে করবেন না।';

  @override
  String get cropDoctorHealthyStep =>
      'স্প্রে করার দরকার নেই। কয়েক দিন পরপর পাতা দেখতে থাকুন।';

  @override
  String get cropDoctorAskKvkStep =>
      'কিছু স্প্রে করার আগে কোন ওষুধ কতটা লাগবে তা KVK-কে জিজ্ঞাসা করুন।';

  @override
  String get cropDoctorAskBrownSpot =>
      'আমার ধানে বাদামি দাগ রোগ হয়েছে। আমি কী করব?';

  @override
  String get cropDoctorAskLeafBlight =>
      'আমার ধানে ব্যাকটেরিয়াজনিত পাতা ঝলসানো রোগ হয়েছে। আমি কী করব?';

  @override
  String get cropDoctorAskHealthy => 'আমার ধান রোগমুক্ত রাখব কীভাবে?';

  @override
  String get cropDoctorAskUnknown =>
      'আমার ধানের পাতা অসুস্থ মনে হচ্ছে। আমি কী করব?';

  @override
  String get chatNotHeard => 'আমি শুনতে পাইনি। মাইক চেপে ফোনের কাছে আবার বলুন।';

  @override
  String get chatMicBlocked =>
      'মাইকের অনুমতি নেই। ফোনের সেটিংসে অনুমতি দিন, অথবা আপনার প্রশ্ন লিখুন।';

  @override
  String get chatVoiceDown =>
      'এখন ভয়েস কাজ করছে না। অনুগ্রহ করে আপনার প্রশ্ন লিখুন।';

  @override
  String chatNoVoice(String language) {
    return 'এই ফোনে $language ভাষার কণ্ঠস্বর নেই, তাই উত্তরটি শুধু লেখা থাকবে।';
  }

  @override
  String get chatTryAgain => 'আবার চেষ্টা করুন';

  @override
  String get chatOpenSettings => 'সেটিংস খুলুন';

  @override
  String get chatCallWhatsApp => 'হোয়াটসঅ্যাপে কল করুন';

  @override
  String get chatCallWhatsAppFailed =>
      'হোয়াটসঅ্যাপ খোলা গেল না। অনুগ্রহ করে দেখুন সেটি ফোনে আছে কিনা।';

  @override
  String get micTapToStop => 'থামাতে ট্যাপ করুন';

  @override
  String get chatOffline => 'সংযোগ নেই। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get micRecording => 'শুনছি। বলা শেষ হলে চাপুন।';

  @override
  String get alertsEmpty =>
      'এখন কোনো সতর্কতা নেই। আবহাওয়া ঠিক আছে এবং দাম স্থির।';

  @override
  String get alertsFilterEmpty => 'এখন এখানে কিছু নেই।';

  @override
  String get alertsError => 'সতর্কতা লোড করা যায়নি।';

  @override
  String get serverSampleNote => 'দেখানো দাম, পুল ও মাটির মান নমুনা তথ্য।';

  @override
  String get settingsServerTitle => 'সার্ভার';

  @override
  String get settingsServerLive =>
      'সংযুক্ত। দাম, পুল ও উত্তর সার্ভার থেকে আসছে।';

  @override
  String get settingsServerSample => 'সংযুক্ত। সার্ভার নমুনা তথ্য দেখাচ্ছে।';

  @override
  String get settingsServerOffline => 'সংযুক্ত নয়। আবার চেষ্টা করছি।';

  @override
  String get settingsServerChecking => 'সংযোগ হচ্ছে';

  @override
  String get skyClear => 'পরিষ্কার';

  @override
  String get skyCloudy => 'মেঘলা';

  @override
  String get skyFog => 'কুয়াশা';

  @override
  String get skyRain => 'বৃষ্টি';

  @override
  String get skyStorm => 'বজ্রসহ বৃষ্টি';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C, $sky · $place';
  }

  @override
  String get sellPoolCrop => 'প্রতিবেশীদের সঙ্গে এই ফসল পুল করুন';

  @override
  String get schemeDetailDocuments => 'তৈরি রাখার কাগজপত্র';

  @override
  String get schemeDocumentsHint => 'প্রতিটি আপনার কাছে থাকলে সেটি ট্যাপ করুন।';

  @override
  String get schemeDocAadhaar => 'আধার কার্ড';

  @override
  String get schemeDocBank => 'অ্যাকাউন্ট নম্বর সহ ব্যাংকের পাসবই';

  @override
  String get schemeDocLand => 'জমির নথি (খতিয়ান বা পাট্টা)';

  @override
  String get schemeDocPhoto => 'পাসপোর্ট সাইজের ছবি';

  @override
  String get schemeDocMobile => 'আধারের সঙ্গে যুক্ত মোবাইল নম্বর';

  @override
  String get schemeDocSowing => 'বপনের প্রমাণ, আপনার ফসলের তথ্য সহ';

  @override
  String get schemeShare => 'এই প্রকল্প শেয়ার করুন';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nআপনি পাবেন: $benefit\n\nকীভাবে আবেদন করবেন: $apply\n\nতৈরি রাখুন: $documents\n\nBhoomiIQ থেকে পাঠানো। আবেদনের আগে বর্তমান নিয়ম যাচাই করুন।';
  }

  @override
  String get schemeShareFailed =>
      'শেয়ারিং খোলা গেল না। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get homeTodayTitle => 'আজ আপনার জন্য';

  @override
  String homeTodayAlert(String title) {
    return 'সতর্কতা: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'প্রকল্প: $name';
  }

  @override
  String get schemesAskByVoice => 'কণ্ঠে জিজ্ঞাসা করুন';

  @override
  String get schemesAskQuestion => 'আমি কোন সরকারি প্রকল্প পেতে পারি?';

  @override
  String get schemePmKisanAskQuestion => 'PM-KISAN-এর জন্য কীভাবে আবেদন করব?';

  @override
  String offlineNotice(String when) {
    return 'অফলাইন। $when তারিখে সংরক্ষিত তথ্য দেখানো হচ্ছে।';
  }

  @override
  String get offlineSavedPrices => 'অফলাইন, সংরক্ষিত দাম';

  @override
  String get settingsOfflineTitle => 'ডেমো: ইন্টারনেট নেই এমন ভান করুন';

  @override
  String get settingsOfflineOff => 'বন্ধ। দাম ও প্রকল্প স্বাভাবিকভাবে লোড হবে।';

  @override
  String get settingsOfflineOn =>
      'চালু। দাম ও প্রকল্প শেষবার সংরক্ষিত তথ্য দেখাবে।';

  @override
  String get settingsTurnOn => 'চালু করুন';

  @override
  String get settingsTurnOff => 'বন্ধ করুন';

  @override
  String get calendarTitle => 'ফসল ক্যালেন্ডার';

  @override
  String get calendarSubtitle => 'আপনার খামারে মাসে মাসে কী করবেন';

  @override
  String calendarSow(String crop) {
    return '$crop বুনুন';
  }

  @override
  String calendarCare(String crop) {
    return '$crop-এ জল ও সার দিন';
  }

  @override
  String calendarHarvest(String crop) {
    return '$crop কাটুন';
  }

  @override
  String get calendarNow => 'এই মাস';

  @override
  String get calendarSoon => 'আগামী মাস';

  @override
  String get calendarLater => 'পরে';

  @override
  String calendarMonths(String start, String end) {
    return '$start থেকে $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title। $status। $months';
  }

  @override
  String get calendarDemoNote =>
      'ডেমোর জন্য নমুনা মরসুম। আসল তারিখ আপনার জেলা ও বর্ষা অনুযায়ী বদলায়।';

  @override
  String get alertsFilterCalendar => 'ক্যালেন্ডার';

  @override
  String get alertsOpenCalendar => 'ফসল ক্যালেন্ডার খুলুন';

  @override
  String homeTodayCalendar(String task) {
    return 'ফসল ক্যালেন্ডার: $task';
  }

  @override
  String get netLotLabel => 'বিক্রির পরিমাণ';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals কুইন্টাল';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return '$quintals কুইন্টালে আপনার হাতে প্রায় $amount আসবে';
  }

  @override
  String get netRowPrice => 'দাম';

  @override
  String netRowTransport(int km) {
    return 'পরিবহন, $km কিমি';
  }

  @override
  String get netRowStorage => 'গুদামজাত';

  @override
  String get netRowFees => 'ফি';

  @override
  String get netRowNet => 'আপনার হাতে';

  @override
  String get netPerQuintal => 'টাকা প্রতি কুইন্টাল';

  @override
  String get mspOptionName => 'সরকারি ক্রয় (এমএসপি)';

  @override
  String get mspNote =>
      'সরকারি দাম, MSP সহ। আগে কেন্দ্রে নিবন্ধন করুন। টাকা পেতে কয়েক দিন লাগতে পারে।';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'ক্রম $rank: সরকারি ক্রয়, আপনার হাতে $net টাকা প্রতি কুইন্টাল, $km কিমি দূরে';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'সরকারি ক্রয়কেন্দ্রে, $km কিমি দূরে';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'সব খরচের পরে সেরা দাম: সরকারি ক্রয়কেন্দ্রে প্রতি কুইন্টাল $price টাকা, $km কিমি দূরে।';
  }

  @override
  String forecastTitle(int days) {
    return 'আগামী $days দিনে দাম';
  }

  @override
  String forecastExpected(String price) {
    return 'অনুমান: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return '$low থেকে $high এর মধ্যে থাকার সম্ভাবনা';
  }

  @override
  String get forecastWait =>
      'অপেক্ষা করুন: ফসল রাখার খরচের চেয়ে বেশি দাম বাড়ার সম্ভাবনা আছে।';

  @override
  String get forecastSellNow =>
      'এখনই বেচুন: অপেক্ষায় লাভ কম, বা দাম পড়তে পারে।';

  @override
  String get forecastNote =>
      'সাম্প্রতিক দাম থেকে হিসাব করা মোটামুটি পরিসর। এটি পাকা প্রতিশ্রুতি নয়।';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'আগামী $days দিনে দাম: অনুমান $price টাকা, $low থেকে $high টাকার মধ্যে। $advice';
  }

  @override
  String get poolSavingsTitle => 'পরিবহন: একা না একসাথে';

  @override
  String poolSavingsAlone(String amount) {
    return 'প্রত্যেক চাষি একা: মোট $amount';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'একটি যৌথ ট্রাক: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'একসাথে হলে আপনারা $amount বাঁচান';
  }

  @override
  String get poolSavingsEveryone => 'প্রত্যেক চাষির খরচ একা যাওয়ার চেয়ে কম।';

  @override
  String get poolSavingsNotEveryone =>
      'কিছু চাষির একা যাওয়ার চেয়ে বেশি খরচ হবে। যোগ দেওয়ার আগে জিজ্ঞাসা করুন।';

  @override
  String get poolSavingsNote =>
      'ট্রাকের খরচ ওজন অনুযায়ী ভাগ হয়, যেন ট্রাক ভরা।';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'ট্রাক: $share (একা $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'ভরসা বেশি';

  @override
  String get cropDoctorConfMedium => 'মোটামুটি ভরসা';

  @override
  String get cropDoctorConfLow => 'ভরসা কম';

  @override
  String get cropDoctorLowTitle => 'এই ছবি নিয়ে আমি নিশ্চিত নই';

  @override
  String get cropDoctorLowBody =>
      'এখনই স্প্রে করবেন না। আরও পরিষ্কার ছবি তুলুন, বা KVK বিশেষজ্ঞকে জিজ্ঞাসা করুন।';

  @override
  String get cropDoctorRetakePhoto => 'ছবি আবার তুলুন';

  @override
  String get cropDoctorAskKvk => 'KVK কে জিজ্ঞাসা করুন';

  @override
  String get demoTitle => 'চাষির গল্প';

  @override
  String get demoSubtitle => '10 কুইন্টাল ধান, প্রশ্ন থেকে কী করতে হবে পর্যন্ত';

  @override
  String get demoStepAsk => '1. ভয়েসে জিজ্ঞাসা করুন';

  @override
  String get demoQuestion =>
      'আমার কাছে 10 কুইন্টাল ধান আছে। কোথায় বিক্রি করব?';

  @override
  String get demoAskButton => 'এটি ভয়েসে জিজ্ঞাসা করুন';

  @override
  String get demoStepSell => '2. কোথায় বিক্রি করবেন';

  @override
  String demoPlaceMsp(int km) {
    return 'সরকারি ক্রয়কেন্দ্র, $km কিমি দূরে';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name মান্ডি, $km কিমি দূরে';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'সেরা: $place। 10 কুইন্টালে আপনার হাতে প্রায় $amount আসবে।';
  }

  @override
  String demoSellExtra(String extra) {
    return 'এটি সেরা মান্ডির চেয়ে $extra বেশি।';
  }

  @override
  String get demoStepOutlook => '3. আগামী সপ্তাহের দাম';

  @override
  String get demoOutlookFixed =>
      'সরকারি ক্রয়ের দাম নির্দিষ্ট, তাই অপেক্ষায় সেখানে কিছু পাওয়া যায় না।';

  @override
  String get demoStepPool => '4. ট্রাক ভাগ করুন';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return '$village এ আপনার লটের যৌথ ট্রাকে খরচ $shared, একা $alone নয়। আপনি $saving বাঁচান।';
  }

  @override
  String get demoPoolNone => 'এখন আপনার গ্রামে ধানের কোনো পুল খোলা নেই।';

  @override
  String get demoOpenPool => 'পুল খুলুন';

  @override
  String get demoOpenSell => 'সব বিকল্প দেখুন';

  @override
  String get demoStepFinal => '5. কী করবেন';

  @override
  String demoFinalNow(String place, String amount) {
    return '10 কুইন্টাল এখনই বেচুন: $place। আপনার হাতে প্রায় $amount আসবে।';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'প্রায় এক সপ্তাহ অপেক্ষা করুন, তারপর 10 কুইন্টাল বেচুন: $place। দাম $expected এর কাছাকাছি থাকার আশা।';
  }

  @override
  String demoFinalPool(String saving) {
    return 'আপনার লট যৌথ ট্রাকে পাঠান এবং পরিবহনে $saving বাঁচান।';
  }

  @override
  String get demoRetry =>
      'গল্পটি লোড করা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get settingsDemoStoryTitle => 'চাষির গল্প';

  @override
  String get settingsDemoStoryBody =>
      '10 কুইন্টাল ধান, প্রশ্ন থেকে উত্তর পর্যন্ত দেখুন';

  @override
  String get livePricesTitle => 'আজকের মণ্ডির দাম';

  @override
  String get livePricesSubtitle =>
      'সরকারি এগমার্কনেট তথ্য, প্রতি কুইন্টালে টাকা';

  @override
  String get livePricesAll => 'সব ফসল';

  @override
  String get livePricesMin => 'সর্বনিম্ন';

  @override
  String get livePricesMax => 'সর্বোচ্চ';

  @override
  String get livePricesModal => 'সাধারণ';

  @override
  String get livePricesEmpty => 'আজ এই ফসলের কোনো দাম পাওয়া যায়নি।';

  @override
  String get livePricesError => 'দাম লোড করা যায়নি।';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'সর্বশেষ দাম ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop-এর সর্বশেষ দাম, $day: $mandi মান্ডিতে প্রতি কুইন্টাল $price টাকা। $verdict। স্মার্ট বিক্রি খোলে।';
  }

  @override
  String pricesFromDay(String day) {
    return '$day-এর দাম, মান্ডি থেকে পাওয়া সর্বশেষ।';
  }

  @override
  String get cropTomato => 'টমেটো';

  @override
  String get cropOnion => 'পেঁয়াজ';

  @override
  String get sellBestMspNearCaption => 'আপনার সরকারি সংগ্রহ কেন্দ্রে';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'সেরা দাম: আপনার সরকারি সংগ্রহ কেন্দ্রে প্রতি কুইন্টাল $price টাকা।';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'ক্রম $rank: সরকারি সংগ্রহ, আপনার হাতে প্রতি কুইন্টাল $net টাকা';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'সরকারি দাম · $crop';
  }

  @override
  String get transportEstimateNote => 'দূরত্ব ও পরিবহন খরচ আনুমানিক।';

  @override
  String get profileState => 'রাজ্য';

  @override
  String get profileDistrictError => 'আপনার জেলাও বেছে নিন';

  @override
  String get profileSearch => 'খুঁজুন';

  @override
  String get profileSearchEmpty => 'কিছু পাওয়া যায়নি। অন্য বানানে খুঁজুন।';

  @override
  String villageUseTyped(String name) {
    return '“$name” রাখুন';
  }

  @override
  String get villageNotVerified => 'যাচাই করা নয়: সরকারি গ্রাম তালিকায় নেই';

  @override
  String get villageListMissing =>
      'গ্রামের তালিকা খোলা যায়নি। উপরে আপনার গ্রামের নাম লিখুন।';

  @override
  String get homeChangePlace => 'আপনার জেলা বেছে নিন';

  @override
  String get cropDoctorHelplineTitle => 'কৃষকদের বিনামূল্যের হেল্পলাইন';

  @override
  String get cropDoctorCallHelpline => 'হেল্পলাইনে কল করুন';

  @override
  String get calendarDistrictNote =>
      'সরকারের ফসল ক্যালেন্ডার (2018) থেকে আপনার জেলার মাস। আপনার KVK-র কাছে জেনে নিন।';

  @override
  String get calendarStateNote =>
      'সরকারের ফসল ক্যালেন্ডার (2018) থেকে আপনার রাজ্যের সাধারণ মাস। আপনার KVK-র কাছে জেনে নিন।';

  @override
  String get calendarNone =>
      'আপনার রাজ্যের সরকারি ফসল ক্যালেন্ডার এখনও এখানে নেই। আপনার KVK-কে জিজ্ঞাসা করুন, বা কিষাণ কল সেন্টার 1800-180-1551 নম্বরে ফোন করুন।';

  @override
  String get calendarError =>
      'ক্যালেন্ডার পাওয়া যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get soilAdvisorMapNote =>
      'বিশ্ব মাটি মানচিত্র (SoilGrids) থেকে অনুমান, আপনার জমির পরীক্ষা নয়। নাইট্রোজেন, ফসফরাস ও পটাশের জন্য মাটি পরীক্ষা দরকার। ফসলের চাহিদার মানগুলি নমুনা।';

  @override
  String chatOfflineSaved(String when) {
    return 'ইন্টারনেট নেই। এই তথ্য $when তারিখে সংরক্ষিত।';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$day তারিখে $mandi মান্ডিতে $crop-এর দাম ছিল প্রতি কুইন্টাল $price।';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'সরকার প্রতি কুইন্টাল $price দরে $crop কেনে। আগে সংগ্রহ কেন্দ্রে নাম নথিভুক্ত করুন।';
  }

  @override
  String get chatOfflineOldPrice =>
      'এই দাম এক সপ্তাহের বেশি পুরোনো। বিক্রির সিদ্ধান্তের আগে ইন্টারনেটে যুক্ত হন।';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'সবচেয়ে কাছের মান্ডি $mandi, $km কিমি দূরে।';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'আজকের পূর্বাভাস: $low থেকে $high°C, বৃষ্টি সহ।';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'আজকের পূর্বাভাস: $low থেকে $high°C, বৃষ্টি নেই।';
  }

  @override
  String get chatOfflineCannot =>
      'এর উত্তর দিতে ইন্টারনেট লাগবে। ইন্টারনেট ছাড়া আপনি এগুলো জিজ্ঞাসা করতে পারেন:';

  @override
  String get chatOfflineVoice =>
      'ইন্টারনেট ছাড়া আমি কথা বুঝতে পারি না। প্রশ্ন লিখুন বা এগুলোর একটি বেছে নিন:';
}
