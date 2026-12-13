// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oriya (`or`).
class AppLocalizationsOr extends AppLocalizations {
  AppLocalizationsOr([String locale = 'or']) : super(locale);

  @override
  String get languageTitle => 'ଆପଣଙ୍କ ଭାଷା ବାଛନ୍ତୁ';

  @override
  String get languageContinue => 'ଆଗକୁ ଯାଆନ୍ତୁ';

  @override
  String get demoNotice =>
      'ଏହା ଏକ ଡେମୋ। ଉତ୍ତରଗୁଡ଼ିକ ଆଗରୁ ଠିକ୍ କରାଯାଇଛି ଏବଂ ଦରଗୁଡ଼ିକ ନମୁନା ତଥ୍ୟ।';

  @override
  String get chatTitle => 'ଭଏସ୍ ଚାଟ୍';

  @override
  String get chatGreeting =>
      'ନମସ୍କାର! ଦର, କେବେ ବିକିବେ କିମ୍ବା ଆପଣଙ୍କ ଫସଲ ବିଷୟରେ ପଚାରନ୍ତୁ। ମାଇକ୍ ଦବାନ୍ତୁ କିମ୍ବା ଗୋଟିଏ ପ୍ରଶ୍ନ ବାଛନ୍ତୁ।';

  @override
  String get chatInputHint => 'ଆପଣଙ୍କ ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ';

  @override
  String get chatSend => 'ପଠାନ୍ତୁ';

  @override
  String get chatReplay => 'ଉତ୍ତର ପୁଣି ଶୁଣନ୍ତୁ';

  @override
  String get chatStopReplay => 'ଉତ୍ତର ବନ୍ଦ କରନ୍ତୁ';

  @override
  String get chatError => 'କିଛି ଭୁଲ୍ ହୋଇଛି। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get micIdle => 'ପଚାରିବାକୁ ମାଇକ୍ ଦବାନ୍ତୁ';

  @override
  String get micListening => 'ଶୁଣୁଛି';

  @override
  String get micThinking => 'ଭାବୁଛି';

  @override
  String get micSpeaking => 'କହୁଛି';

  @override
  String get sellSmartTitle => 'ସ୍ମାର୍ଟ ବିକ୍ରି';

  @override
  String get cropPickerLabel => 'ଫସଲ ବାଛନ୍ତୁ';

  @override
  String get cropPaddy => 'ଧାନ';

  @override
  String get cropWheat => 'ଗହମ';

  @override
  String get cropMaize => 'ମକା';

  @override
  String get verdictSellNow => 'ଏବେ ବିକନ୍ତୁ';

  @override
  String get verdictHold => 'ଅପେକ୍ଷା କରନ୍ତୁ';

  @override
  String reasonRising(int percent) {
    return 'ଏହି ସପ୍ତାହରେ ଦର $percent% ବଢ଼ିଛି ଏବଂ ଆହୁରି ବଢ଼ୁଛି। କିଛି ଦିନ ଅପେକ୍ଷା କରନ୍ତୁ।';
  }

  @override
  String get reasonSteady => 'ଏହି ସପ୍ତାହରେ ଦର ସ୍ଥିର ଅଛି। ବିକ୍ରି ପାଇଁ ଭଲ ସମୟ।';

  @override
  String reasonFalling(int percent) {
    return 'ଏହି ସପ୍ତାହରେ ଦର $percent% କମିଛି। ଆହୁରି କମିବା ପୂର୍ବରୁ ବିକନ୍ତୁ।';
  }

  @override
  String get perQuintal => 'କ୍ୱିଣ୍ଟାଲ ପ୍ରତି';

  @override
  String mandiLine(String mandi) {
    return 'ମଣ୍ଡି: $mandi';
  }

  @override
  String get seeMandiList => 'ମଣ୍ଡି ତାଲିକା ଦେଖନ୍ତୁ';

  @override
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  ) {
    return '$verdict। $crop, କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା, $mandi ମଣ୍ଡି। $reason';
  }

  @override
  String get chartTitle => 'ଦରର ଗତି';

  @override
  String get chartRange7 => '7 ଦିନ';

  @override
  String get chartRange30 => '30 ଦିନ';

  @override
  String chartCaption(String mandi) {
    return '$mandi ମଣ୍ଡି, କ୍ୱିଣ୍ଟାଲ ପ୍ରତି ଟଙ୍କା';
  }

  @override
  String chartSemantics(int days, String from, String to) {
    return 'ଗତ $days ଦିନର ଦର: $from ଟଙ୍କାରୁ $to ଟଙ୍କା';
  }

  @override
  String chartStart(int days) {
    return '$days ଦିନ ପୂର୍ବେ';
  }

  @override
  String get chartToday => 'ଆଜି';

  @override
  String get mandiListTitle => 'ନିଟ୍ ଦର ଅନୁସାରେ ମଣ୍ଡି ତାଲିକା';

  @override
  String get mandiListHint =>
      'ନିଟ୍ ଦର ମାନେ ମଣ୍ଡିର ଦରରୁ ସେଠାକୁ ଫସଲ ନେବାର ଆପଣଙ୍କ ଖର୍ଚ୍ଚ ବାଦ୍ ଦେବା।';

  @override
  String get mandiBestBadge => 'ସର୍ବୋତ୍ତମ ନିଟ୍ ଦର';

  @override
  String mandiBreakdown(String price, String transport, int km) {
    return 'ଦର $price ବିୟୋଗ ପରିବହନ $transport, $km କିମି ଦୂରରେ';
  }

  @override
  String mandiRowSummary(int rank, String mandi, String net, int km) {
    return 'କ୍ରମ $rank: $mandi ମଣ୍ଡି, ନିଟ୍ ଦର $net ଟଙ୍କା, $km କିମି ଦୂରରେ';
  }

  @override
  String get sellSmartError => 'ଦର ଲୋଡ୍ କରିବାରେ କିଛି ଭୁଲ୍ ହୋଇଛି।';

  @override
  String get retry => 'ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ';

  @override
  String noPriceYet(String crop) {
    return '$crop ପାଇଁ ଏପର୍ଯ୍ୟନ୍ତ ଦର ମିଳିନାହିଁ।';
  }

  @override
  String get pickAnotherCrop => 'ଉପରୁ ଅନ୍ୟ ଫସଲ ବାଛନ୍ତୁ।';

  @override
  String get trendUnavailable => 'ଗତି ମିଳୁନାହିଁ';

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
  String get cropGroundnut => 'ଚିନାବାଦାମ';

  @override
  String get cropMustard => 'ସରିଷ';

  @override
  String get cropChickpea => 'ବୁଟ';

  @override
  String get cropMoong => 'ମୁଗ';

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
  String get navHome => 'ହୋମ୍';

  @override
  String get navSell => 'ବିକ୍ରି';

  @override
  String get navVillage => 'ଗାଁ';

  @override
  String get navDoctor => 'ଡାକ୍ତର';

  @override
  String get languageChange => 'ଭାଷା ବଦଳାନ୍ତୁ';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get schemesTitle => 'ଯୋଜନା ଖୋଜନ୍ତୁ';

  @override
  String get homeGreeting => 'ନମସ୍କାର';

  @override
  String homeGreetingName(String name) {
    return 'ନମସ୍କାର, $name';
  }

  @override
  String get homeWeather => '28°C, ଖରା · ବରଗଡ଼';

  @override
  String homeBestPrice(String crop) {
    return 'ଆଜିର ଦର · $crop';
  }

  @override
  String homePriceAmount(String price) {
    return '$price / କ୍ୱିଣ୍ଟାଲ';
  }

  @override
  String homePriceCaption(String mandi, String verdict) {
    return '$mandi ମଣ୍ଡି · $verdict';
  }

  @override
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop ର ଆଜିର ଦର: $mandi ମଣ୍ଡିରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା। $verdict। ସ୍ମାର୍ଟ ବିକ୍ରି ଖୋଲେ।';
  }

  @override
  String get homeAskTitle => 'ଯାହା ଇଚ୍ଛା ସ୍ୱରରେ ପଚାରନ୍ତୁ';

  @override
  String get homeAskSubtitle => 'ମାଇକ୍ ଦବାନ୍ତୁ ଏବଂ ନିଜ ଭାଷାରେ କୁହନ୍ତୁ';

  @override
  String get homeAskButton => 'ସ୍ୱରରେ ପଚାରନ୍ତୁ';

  @override
  String get homeServices => 'ସେବା';

  @override
  String get tileSellSmart => 'ସ୍ମାର୍ଟ ବିକ୍ରି';

  @override
  String get tileVillagePool => 'ଗାଁ ପୁଲ୍';

  @override
  String get tileCropDoctor => 'ଫସଲ ଡାକ୍ତର';

  @override
  String get tileSoilAdvisor => 'ମାଟି ପରାମର୍ଶଦାତା';

  @override
  String get tileSchemes => 'ସରକାରୀ ଯୋଜନା';

  @override
  String get chatSubtitle => 'କୁହନ୍ତୁ କିମ୍ବା ଆପଣଙ୍କ ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ';

  @override
  String get sellSmartSubtitle => 'ଆପଣଙ୍କ ଫସଲର ସର୍ବୋତ୍ତମ ଦର ପାଆନ୍ତୁ';

  @override
  String get poolSubtitle => 'Join or create a pool with nearby farmers';

  @override
  String get cropDoctorSubtitle => 'Identify crop problems and get solutions';

  @override
  String get soilAdvisorSubtitle => 'Crops that suit your soil this season';

  @override
  String get sellBestNetTitle => 'ପରିବହନ ପରେ ସର୍ବୋତ୍ତମ ଦର';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi ମଣ୍ଡିରେ, $km କିମି ଦୂରରେ';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'ପରିବହନ ପରେ ସର୍ବୋତ୍ତମ ଦର: $mandi ମଣ୍ଡିରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା, $km କିମି ଦୂରରେ।';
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
      'ଆପଣଙ୍କ ରାଜ୍ୟ ଓ ଫସଲ ବାଛନ୍ତୁ, ଆପଣଙ୍କ ଯୋଜନା ଦେଖନ୍ତୁ';

  @override
  String get schemesResultTitle => 'ଆପଣ ପାଇପାରୁଥିବା ଯୋଜନା';

  @override
  String get schemesResultHint =>
      'ଡେମୋ ମୋଡ୍। ନିକଟସ୍ଥ କମନ୍ ସର୍ଭିସ୍ ସେଣ୍ଟର୍ କିମ୍ବା କୃଷି କାର୍ଯ୍ୟାଳୟରେ ନିଶ୍ଚିତ କରନ୍ତୁ।';

  @override
  String get schemePmKisanName => 'ପିଏମ୍-କିଷାନ';

  @override
  String get schemePmKisanBenefit =>
      'ବର୍ଷକୁ ₹6,000, ତିନି କିସ୍ତିରେ ଆପଣଙ୍କ ବ୍ୟାଙ୍କ ଖାତାକୁ।';

  @override
  String get schemePmfbyName => 'ଫସଲ ବୀମା (ପିଏମ୍ଏଫ୍ବିୱାଇ)';

  @override
  String get schemePmfbyBenefit =>
      'ମରୁଡ଼ି, ବନ୍ୟା, ପୋକ ଓ ରୋଗରୁ ଫସଲ କ୍ଷତି ପାଇଁ ବୀମା। କମ୍ ପ୍ରିମିୟମ୍।';

  @override
  String get schemeKccName => 'କିଷାନ କ୍ରେଡିଟ୍ କାର୍ଡ';

  @override
  String get schemeKccBenefit =>
      'କମ୍ ସୁଧରେ ଚାଷ ଋଣ। ଆପଣଙ୍କ ବ୍ୟାଙ୍କରେ ଆବେଦନ କରନ୍ତୁ।';

  @override
  String get schemeSoilCardName => 'ମୃତ୍ତିକା ସ୍ୱାସ୍ଥ୍ୟ କାର୍ଡ';

  @override
  String get schemeSoilCardBenefit =>
      'ମାଗଣା ମାଟି ପରୀକ୍ଷା ଏବଂ ଆପଣଙ୍କ ଖେତ ପାଇଁ ସାର ପରାମର୍ଶ।';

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
      'ଆପଣ ଯେଉଁ ଭାଷାରେ କହିବାକୁ ଓ ପଢ଼ିବାକୁ ଚାହାଁନ୍ତି ତାହା ବାଛନ୍ତୁ';

  @override
  String chartChangeUp(String amount, String percent, int days) {
    return '$days ଦିନରେ $amount ($percent%) ବୃଦ୍ଧି';
  }

  @override
  String chartChangeDown(String amount, String percent, int days) {
    return '$days ଦିନରେ $amount ($percent%) ହ୍ରାସ';
  }

  @override
  String chartChangeFlat(int days) {
    return '$days ଦିନରେ କୌଣସି ପରିବର୍ତ୍ତନ ନାହିଁ';
  }

  @override
  String get schemesStateLabel => 'ଆପଣଙ୍କ ରାଜ୍ୟ';

  @override
  String get schemesCropLabel => 'ଆପଣଙ୍କ ଫସଲ';

  @override
  String get stateOdisha => 'ଓଡ଼ିଶା';

  @override
  String get stateWestBengal => 'ପଶ୍ଚିମବଙ୍ଗ';

  @override
  String get stateTelangana => 'ତେଲେଙ୍ଗାନା';

  @override
  String get stateMaharashtra => 'ମହାରାଷ୍ଟ୍ର';

  @override
  String schemesLandKnown(String acres) {
    return 'ଆପଣଙ୍କ ପ୍ରୋଫାଇଲ୍‌ର $acres ଏକର ଜମି ସହ ଯୋଜନା ମିଳାଯାଇଛି।';
  }

  @override
  String get schemesLoading => 'ଯୋଜନା ଖୋଜାଯାଉଛି';

  @override
  String get schemesError =>
      'ଯୋଜନାଗୁଡ଼ିକ ଲୋଡ୍ କରିହେଲା ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get schemesEmpty => 'ଏବେ ତାଲିକାରେ କୌଣସି ଯୋଜନା ନାହିଁ।';

  @override
  String get schemesNoMatch =>
      'ଏହି ରାଜ୍ୟ ଓ ଫସଲ ପାଇଁ ତାଲିକାରେ କୌଣସି ଯୋଜନା ମେଳ ଖାଉନାହିଁ। ନିକଟସ୍ଥ କୃଷି କାର୍ଯ୍ୟାଳୟରେ ପଚାରନ୍ତୁ।';

  @override
  String get schemesSeeDetails => 'ବିବରଣୀ ଦେଖନ୍ତୁ';

  @override
  String get schemeDetailBenefit => 'ଆପଣ କ\'ଣ ପାଇବେ';

  @override
  String get schemeDetailAbout => 'ଏହି ଯୋଜନା ବିଷୟରେ';

  @override
  String get schemeDetailEligibility => 'କିଏ ପାଇପାରିବ';

  @override
  String get schemeDetailHowToApply => 'କିପରି ଆବେଦନ କରିବେ';

  @override
  String get schemeDetailNotFound => 'ଏହି ଯୋଜନା ମିଳିଲା ନାହିଁ।';

  @override
  String get schemeEligAllStates => 'ସମସ୍ତ ରାଜ୍ୟରେ ଉପଲବ୍ଧ';

  @override
  String schemeEligStates(String states) {
    return 'କେବଳ $statesରେ';
  }

  @override
  String get schemeEligAllCrops => 'ଯେକୌଣସି ଫସଲ';

  @override
  String schemeEligCrops(String crops) {
    return 'କେବଳ $crops ପାଇଁ';
  }

  @override
  String get schemeEligAnyLand => 'ଯେକୌଣସି ପରିମାଣର ଜମି';

  @override
  String schemeEligLandUpTo(String hectares) {
    return '$hectares ହେକ୍ଟର ପର୍ଯ୍ୟନ୍ତ ଜମି';
  }

  @override
  String get schemePmKisanAbout => 'ଜମି ଥିବା ଚାଷୀ ପରିବାର ପାଇଁ ଆୟ ସହାୟତା।';

  @override
  String get schemePmKisanApply =>
      'ନିକଟସ୍ଥ କମନ୍ ସର୍ଭିସ୍ ସେଣ୍ଟରରେ କିମ୍ବା ପିଏମ୍-କିଷାନ ପୋର୍ଟାଲରେ ପଞ୍ଜୀକରଣ କରନ୍ତୁ। ଆଧାର, ଜମି ରେକର୍ଡ ଓ ବ୍ୟାଙ୍କ ପାସବୁକ୍ ପ୍ରସ୍ତୁତ ରଖନ୍ତୁ।';

  @override
  String get schemePmfbyAbout =>
      'ପାଣିପାଗ, ପୋକ ବା ରୋଗରୁ ବିଜ୍ଞାପିତ ଫସଲ କ୍ଷତି ହେଲେ କ୍ଷତିପୂରଣ ଦେଉଥିବା ବୀମା।';

  @override
  String get schemePmfbyApply =>
      'ଆପଣଙ୍କ ଫସଲର ଶେଷ ତାରିଖ ପୂର୍ବରୁ ବ୍ୟାଙ୍କ, କମନ୍ ସର୍ଭିସ୍ ସେଣ୍ଟର୍ କିମ୍ବା ଫସଲ ବୀମା ପୋର୍ଟାଲ ମାଧ୍ୟମରେ ଆବେଦନ କରନ୍ତୁ। ଜମି ରେକର୍ଡ ଓ ବ୍ୟାଙ୍କ ବିବରଣୀ ପ୍ରସ୍ତୁତ ରଖନ୍ତୁ।';

  @override
  String get schemeKccAbout =>
      'ବିହନ, ସାର ଓ ଅନ୍ୟ ଚାଷ ଖର୍ଚ୍ଚ ପାଇଁ କମ୍ ସୁଧରେ ଚାଷ ଋଣର କ୍ରେଡିଟ୍ କାର୍ଡ।';

  @override
  String get schemeKccApply =>
      'ଜମି ରେକର୍ଡ, ପରିଚୟ ପତ୍ର ଓ ଫଟୋ ନେଇ ଆପଣଙ୍କ ବ୍ୟାଙ୍କ କିମ୍ବା ସମବାୟ ସମିତିକୁ ଯାଆନ୍ତୁ।';

  @override
  String get schemeSoilCardAbout =>
      'ଆପଣଙ୍କ ମାଟିର ପୋଷକ ତତ୍ତ୍ୱ ଉପରେ ମାଗଣା ରିପୋର୍ଟ, କେଉଁ ସାର ବ୍ୟବହାର କରିବେ ସେ ପରାମର୍ଶ ସହ।';

  @override
  String get schemeSoilCardApply =>
      'କୃଷି କାର୍ଯ୍ୟାଳୟ କିମ୍ବା କୃଷି ବିଜ୍ଞାନ କେନ୍ଦ୍ରରେ ମାଟି ନମୁନା ଦିଅନ୍ତୁ। ପରୀକ୍ଷା ପରେ କାର୍ଡ ମିଳେ।';

  @override
  String get schemeKaliaName => 'କାଳିଆ (ଓଡ଼ିଶା)';

  @override
  String get schemeKaliaBenefit =>
      'ବିହନ, ସାର ଓ ଅନ୍ୟ ଚାଷ ଖର୍ଚ୍ଚ ପାଇଁ ପ୍ରତି ବର୍ଷ ନଗଦ ସହାୟତା, ସିଧା ଆପଣଙ୍କ ବ୍ୟାଙ୍କ ଖାତାକୁ।';

  @override
  String get schemeKaliaAbout =>
      'କ୍ଷୁଦ୍ର ଓ ସୀମାନ୍ତ ଚାଷୀଙ୍କୁ ଚାଷ ଖର୍ଚ୍ଚରେ ସାହାଯ୍ୟ କରୁଥିବା ଓଡ଼ିଶା ସରକାରଙ୍କ ଯୋଜନା।';

  @override
  String get schemeKaliaApply =>
      'ଗ୍ରାମ ପଞ୍ଚାୟତ କିମ୍ବା ବ୍ଲକ୍ କୃଷି କାର୍ଯ୍ୟାଳୟ ମାଧ୍ୟମରେ ଆବେଦନ କରନ୍ତୁ। ଆଧାର ଓ ବ୍ୟାଙ୍କ ପାସବୁକ୍ ପ୍ରସ୍ତୁତ ରଖନ୍ତୁ।';

  @override
  String get schemeOilseedsName => 'ତୈଳବୀଜ ମିଶନ୍';

  @override
  String get schemeOilseedsBenefit =>
      'ଚିନାବାଦାମ ଓ ସରିଷ ପାଇଁ ଭଲ ବିହନ ଓ ଚାଷ ସାମଗ୍ରୀରେ ସହାୟତା।';

  @override
  String get schemeOilseedsAbout =>
      'ତୈଳବୀଜ ଫସଲ ଚାଷ କରୁଥିବା ଚାଷୀଙ୍କୁ ସହାୟତା କରୁଥିବା କେନ୍ଦ୍ର ସରକାରଙ୍କ ଯୋଜନା।';

  @override
  String get schemeOilseedsApply =>
      'ତୈଳବୀଜ ପାଇଁ ବିହନ ଓ ସାମଗ୍ରୀ ସହାୟତା ବିଷୟରେ ବ୍ଲକ୍ କୃଷି କାର୍ଯ୍ୟାଳୟ କିମ୍ବା କୃଷି ବିଜ୍ଞାନ କେନ୍ଦ୍ରରେ ପଚାରନ୍ତୁ।';

  @override
  String get schemesLandLabel => 'ଆପଣଙ୍କ ଜମିର ପରିମାଣ';

  @override
  String get schemesLandNotSure => 'ଜଣା ନାହିଁ';

  @override
  String schemesLandSmall(String hectares, String acres) {
    return '$hectares ହେକ୍ଟର ପର୍ଯ୍ୟନ୍ତ (ପ୍ରାୟ $acres ଏକର)';
  }

  @override
  String schemesLandLarge(String hectares) {
    return '$hectares ହେକ୍ଟରରୁ ଅଧିକ';
  }

  @override
  String get languageDraftLabel => 'ଖସଡ଼ା ଅନୁବାଦ, ଏପର୍ଯ୍ୟନ୍ତ ଯାଞ୍ଚ ହୋଇନାହିଁ';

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
