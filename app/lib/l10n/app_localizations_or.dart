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
  String reasonLow(int percent) {
    return 'ଦର ସାଧାରଣ ସ୍ତରଠାରୁ $percent% କମ୍ ଅଛି। ଏପରି ପତନ ପ୍ରାୟତଃ ଏକ ସପ୍ତାହ ମଧ୍ୟରେ ସୁଧୁରିଯାଏ। ଫସଲ ନଷ୍ଟ ନହେଲେ କିଛି ଦିନ ଅପେକ୍ଷା କରନ୍ତୁ।';
  }

  @override
  String get reasonNormal =>
      'ଦର ସାଧାରଣ ସ୍ତରର ନିକଟରେ ଅଛି। ଅପେକ୍ଷା କଲେ ଅଧିକ ମିଳିବାର ସମ୍ଭାବନା କମ୍। ବିକ୍ରି ପାଇଁ ଭଲ ସମୟ।';

  @override
  String reasonHigh(int percent) {
    return 'ଦର ସାଧାରଣ ସ୍ତରଠାରୁ $percent% ଅଧିକ ଅଛି। ପୁଣି କମିବା ପୂର୍ବରୁ ବିକନ୍ତୁ।';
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
  String get mandiListTitle => 'କେଉଁଠି ବିକିବେ, ଅଧିକ ହାତକୁ ଆସୁଥିବା କ୍ରମରେ';

  @override
  String get mandiListHint =>
      'ଆପଣଙ୍କ ହାତକୁ ଆସୁଥିବା ଟଙ୍କା ହେଉଛି ଦର ବିୟୋଗ ପରିବହନ, ଗଚ୍ଛିତ ଓ ଶୁଳ୍କ।';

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
  String get cropDoctorTitle => 'ଫସଲ ଡାକ୍ତର';

  @override
  String get cropDoctorGuideTitle => 'ପତ୍ରର ଏକ ସ୍ପଷ୍ଟ ଫଟୋ ଉଠାନ୍ତୁ';

  @override
  String get cropDoctorGuideHint =>
      'କ୍ୟାମେରାକୁ ପାଖରେ ଧରନ୍ତୁ। ଦିନ ଆଲୋକରେ ଗୋଟିଏ ରୋଗୀ ପତ୍ରକୁ ଫ୍ରେମ ଭିତରେ ରଖନ୍ତୁ।';

  @override
  String get cropDoctorGuideSemantics =>
      'ଫ୍ରେମ ମାର୍ଗଦର୍ଶିକା: ଗୋଟିଏ ପତ୍ରକୁ ଫ୍ରେମ ଭିତରେ ରଖନ୍ତୁ';

  @override
  String get cropDoctorTakePhoto => 'ଫଟୋ ଉଠାନ୍ତୁ';

  @override
  String get cropDoctorChooseGallery => 'ଗ୍ୟାଲେରୀରୁ ବାଛନ୍ତୁ';

  @override
  String get cropDoctorPhotoSemantics => 'ଆପଣଙ୍କ ପତ୍ରର ଫଟୋ';

  @override
  String get cropDoctorAnalysing => 'ଯାଞ୍ଚ କରାଯାଉଛି';

  @override
  String get cropDoctorError =>
      'ଆମେ ଏହି ଫଟୋ ଯାଞ୍ଚ କରିପାରିଲୁ ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get cropDoctorDiseaseRiceBlast => 'ଧାନର ବ୍ଲାଷ୍ଟ ରୋଗ';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% ନିଶ୍ଚିତ';
  }

  @override
  String get cropDoctorWhatToDo => 'କଣ କରିବେ';

  @override
  String get cropDoctorProductIsoprothiolane => 'ଆଇସୋପ୍ରୋଥିଓଲେନ୍ 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return '$product ସ୍ପ୍ରେ କରନ୍ତୁ: ପ୍ରତି ଲିଟର ପାଣିରେ $mlString ମି.ଲି.';
  }

  @override
  String get cropDoctorSprayTiming =>
      'ପବନ ଓ ବର୍ଷା ନଥିବା ସନ୍ଧ୍ୟା ବା ଖୁବ୍ ସକାଳେ ସ୍ପ୍ରେ କରନ୍ତୁ।';

  @override
  String get cropDoctorConfirmKvk =>
      'ସ୍ପ୍ରେ କରିବା ପୂର୍ବରୁ ଆପଣଙ୍କ KVK ସହ ପରାମର୍ଶ କରନ୍ତୁ।';

  @override
  String get cropDoctorKvkTitle => 'ନିକଟତମ KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km କିମି ଦୂରରେ';
  }

  @override
  String get cropDoctorCallKvk => 'KVK କୁ କଲ୍ କରନ୍ତୁ';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'ଫୋନ୍ ଖୋଲିପାରିଲୁ ନାହିଁ। ଦୟାକରି $phone ଡାଏଲ୍ କରନ୍ତୁ।';
  }

  @override
  String get cropDoctorAskByVoice => 'ସ୍ୱରରେ ପଚାରନ୍ତୁ';

  @override
  String get cropDoctorAskRiceBlast =>
      'ମୋ ଫସଲରେ ଧାନର ବ୍ଲାଷ୍ଟ ରୋଗ ହୋଇଛି। କେଉଁ ଔଷଧ ସ୍ପ୍ରେ କରିବି?';

  @override
  String get cropDoctorCheckAnother => 'ଆଉ ଗୋଟିଏ ଫଟୋ ଯାଞ୍ଚ କରନ୍ତୁ';

  @override
  String get poolTitle => 'ଗାଁ ପୁଲ୍';

  @override
  String get poolIntro =>
      'ଗୋଟିଏ ଟ୍ରକ୍ ଭରିବାକୁ ଓ ଭଲ ଦର ପାଇବାକୁ ଆପଣଙ୍କ ଗାଁର ଚାଷୀମାନଙ୍କ ସହ ଯୋଗ ଦିଅନ୍ତୁ।';

  @override
  String get poolsEmptyTitle => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ପୁଲ୍ ନାହିଁ';

  @override
  String get poolsEmptyHint => 'ଆପଣଙ୍କ ଗାଁର ପୁଲ୍ ଏଠାରେ ଦେଖାଯିବ।';

  @override
  String get poolsError => 'ପୁଲ୍ ଲୋଡ୍ କରିବାରେ କିଛି ଭୁଲ ହେଲା।';

  @override
  String poolCardTitle(String crop, String village) {
    return '$villageରେ $crop';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$targetString କିଲୋରୁ $totalString';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% ପୂର୍ଣ୍ଣ';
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

    return '$villageରେ $crop ପୁଲ୍: $percent ପ୍ରତିଶତ ପୂର୍ଣ୍ଣ, $targetString କିଲୋଗ୍ରାମରୁ $totalString';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'କ୍ରେତାଙ୍କ ପ୍ରସ୍ତାବ: କିଲୋ ପ୍ରତି $price';
  }

  @override
  String get poolNoOffer => 'ଏପର୍ଯ୍ୟନ୍ତ କ୍ରେତାଙ୍କ ପ୍ରସ୍ତାବ ନାହିଁ';

  @override
  String get poolJoin => 'ପୁଲ୍‌ରେ ଯୋଗ ଦିଅନ୍ତୁ';

  @override
  String get poolJoinedLabel => 'ଯୋଗ ଦେଇଛନ୍ତି';

  @override
  String get poolFullLabel => 'ପୁଲ୍ ପୂର୍ଣ୍ଣ';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ଆପଣ ପୁଲ୍‌ରେ $kgString କିଲୋ ଯୋଡ଼ିଲେ।';
  }

  @override
  String get poolJoinFull =>
      'ଏହି ପୁଲ୍ ପୂର୍ଣ୍ଣ ହୋଇଯାଇଛି। ଆଉ କେହି ଯୋଗ ଦେଇପାରିବେ ନାହିଁ।';

  @override
  String get poolJoinAlready => 'ଆପଣ ପୂର୍ବରୁ ଏହି ପୁଲ୍‌ରେ ଅଛନ୍ତି।';

  @override
  String get poolJoinFailed =>
      'ପୁଲ୍‌ରେ ଯୋଗ ଦେଇପାରିଲୁ ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get poolDetailTitle => 'ପୁଲ୍ ବିବରଣୀ';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ଟ୍ରକ୍ ଭରିବାକୁ ଆଉ $kgString କିଲୋ ଦରକାର';
  }

  @override
  String get poolTruckFull => 'ଟ୍ରକ୍ ଭରି ଯାଇଛି';

  @override
  String get poolNoOfferHint =>
      'କ୍ରେତା ପ୍ରସ୍ତାବ ଦେଲେ ପ୍ରତ୍ୟେକ ଚାଷୀଙ୍କ ଅଂଶ ଏଠାରେ ଦେଖାଯିବ।';

  @override
  String get poolMembersHeading => 'ଏହି ପୁଲ୍‌ର ଚାଷୀ';

  @override
  String get poolMemberYou => 'ଆପଣ';

  @override
  String poolMemberKg(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString କିଲୋ';
  }

  @override
  String poolMemberShare(String amount) {
    return 'ଅଂଶ: $amount';
  }

  @override
  String get poolNotFound => 'ଏହି ପୁଲ୍ ଆଉ ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get soilAdvisorTitle => 'ମାଟି ଓ ଫସଲ ପରାମର୍ଶ';

  @override
  String get soilAdvisorDistrictLabel => 'ଆପଣଙ୍କ ଜିଲ୍ଲା';

  @override
  String get soilAdvisorSeasonLabel => 'ଋତୁ';

  @override
  String get districtBargarh => 'ବରଗଡ଼';

  @override
  String get districtSambalpur => 'ସମ୍ବଲପୁର';

  @override
  String get districtKoraput => 'କୋରାପୁଟ';

  @override
  String get seasonKharif => 'ଖରିଫ୍ (ବର୍ଷା ଋତୁ)';

  @override
  String get seasonRabi => 'ରବି (ଶୀତ ଋତୁ)';

  @override
  String get seasonZaid => 'ଜାଇଦ୍ (ଗ୍ରୀଷ୍ମ ଋତୁ)';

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
      'ଡେମୋ ପାଇଁ ନମୁନା ମାଟି ମୂଲ୍ୟ, ଏହା ମାଟି ପରୀକ୍ଷା ନୁହେଁ।';

  @override
  String get soilAdvisorLoading => 'ମାଟି ପଢ଼ାଯାଉଛି';

  @override
  String get soilAdvisorBestCrops => 'ଆପଣଙ୍କ ମାଟି ପାଇଁ ସର୍ବୋତ୍ତମ ଫସଲ';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% ଉପଯୁକ୍ତ';
  }

  @override
  String get soilFactorPh => 'ମାଟିର pH';

  @override
  String get soilFactorOrganicCarbon => 'ଜୈବ ଅଙ୍ଗାର';

  @override
  String get soilFactorNitrogen => 'ନାଇଟ୍ରୋଜେନ୍';

  @override
  String get soilFactorPhosphorus => 'ଫସଫରସ୍';

  @override
  String get soilFactorPotassium => 'ପୋଟାସିୟମ୍';

  @override
  String get soilReasonFitsWell => 'ଆପଣଙ୍କ ମାଟିର ସବୁ ମୂଲ୍ୟ ଏହା ପାଇଁ ଠିକ୍ ଅଛି।';

  @override
  String soilReasonLow(String factor) {
    return 'ଏହା ପାଇଁ $factor କମ୍ ଅଛି।';
  }

  @override
  String soilReasonHigh(String factor) {
    return 'ଏହା ପାଇଁ $factor ବେଶି ଅଛି।';
  }

  @override
  String get soilReasonTexture =>
      'ଆପଣଙ୍କ ମାଟିର ପ୍ରକୃତି ଏହା ପାଇଁ ସର୍ବୋତ୍ତମ ନୁହେଁ।';

  @override
  String get soilAdvisorNoSeason =>
      'ଏହି ଋତୁ ପାଇଁ ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ଫସଲ ତାଲିକାଭୁକ୍ତ ନାହିଁ।';

  @override
  String get soilAdvisorNoMatch =>
      'ଏହି ଋତୁରେ କୌଣସି ଫସଲ ଏହି ମାଟି ପାଇଁ ଭଲ ଉପଯୁକ୍ତ ନୁହେଁ। ଆପଣଙ୍କ KVK ଠାରୁ ପରାମର୍ଶ ନିଅନ୍ତୁ।';

  @override
  String get soilAdvisorError =>
      'ଆମେ ମାଟି ପଢ଼ିପାରିଲୁ ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get soilAdvisorAskByVoice => 'ସ୍ୱରରେ ପଚାରନ୍ତୁ';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'ମୋ ମାଟିରେ କେଉଁ ଫସଲ ଲଗାଇବି? ମୋ ମାଟି $crop ପାଇଁ ଉପଯୁକ୍ତ।';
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
  String get alertsTitle => 'ସୂଚନା';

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
  String get poolSubtitle =>
      'ପାଖ ଚାଷୀଙ୍କ ସହ ପୁଲ୍‌ରେ ଯୋଗ ଦିଅନ୍ତୁ ବା ନୂଆ ଗଠନ କରନ୍ତୁ';

  @override
  String get cropDoctorSubtitle => 'ଫସଲ ସମସ୍ୟା ଚିହ୍ନଟ କରି ସମାଧାନ ପାଆନ୍ତୁ';

  @override
  String get soilAdvisorSubtitle => 'ଏହି ଋତୁରେ ଆପଣଙ୍କ ମାଟି ପାଇଁ ଉପଯୁକ୍ତ ଫସଲ';

  @override
  String get sellBestNetTitle => 'ସମସ୍ତ ଖର୍ଚ୍ଚ ପରେ ସର୍ବୋତ୍ତମ ଦର';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi ମଣ୍ଡିରେ, $km କିମି ଦୂରରେ';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'ସମସ୍ତ ଖର୍ଚ୍ଚ ପରେ ସର୍ବୋତ୍ତମ ଦର: $mandi ମଣ୍ଡିରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା, $km କିମି ଦୂରରେ।';
  }

  @override
  String get alertsSubtitle => 'ଆପଣଙ୍କ ଖେତ ପାଇଁ ପାଣିପାଗ ଓ ଦର ଖବର';

  @override
  String get alertsFilterAll => 'ସବୁ';

  @override
  String get alertsFilterWeather => 'ପାଣିପାଗ';

  @override
  String get alertsFilterPrice => 'ଦର';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ଘଣ୍ଟା ପୂର୍ବେ',
      one: '1 ଘଣ୍ଟା ପୂର୍ବେ',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ଦିନ ପୂର୍ବେ',
      one: 'ଗତକାଲି',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'ଦର ଦେଖନ୍ତୁ';

  @override
  String get alertRainTitle => 'ଆସନ୍ତାକାଲି ପ୍ରବଳ ବର୍ଷା ହେବାର ସମ୍ଭାବନା';

  @override
  String get alertRainBody => 'କଟା ଧାନକୁ ଘୋଡ଼ାଇ ରଖନ୍ତୁ ଓ ସ୍ପ୍ରେ ପରେ କରନ୍ତୁ।';

  @override
  String get alertPaddyTitle => 'ଧାନର ଦର ସ୍ଥିର ଅଛି';

  @override
  String get alertPaddyBody =>
      'ବିକିବା ପାଇଁ ଭଲ ସପ୍ତାହ। ପରିବହନ ପରେ କେଉଁ ମଣ୍ଡି ସବୁଠାରୁ ଅଧିକ ଦେଉଛି ଦେଖନ୍ତୁ।';

  @override
  String get alertHeatTitle => 'ଏହି ସପ୍ତାହ ଅପରାହ୍ନ ଗରମ ରହିବ';

  @override
  String get alertHeatBody =>
      'ସକାଳୁ ସକାଳୁ ବା ସନ୍ଧ୍ୟାରେ ଆପଣଙ୍କ ଫସଲକୁ ପାଣି ଦିଅନ୍ତୁ।';

  @override
  String get alertWheatTitle => 'ଗହମର ଦର କମୁଛି';

  @override
  String get alertWheatBody =>
      'ଯଦି ଗଚ୍ଛିତ ରଖିପାରିବେ, ଅପେକ୍ଷା କଲେ ଅଧିକ ମିଳିପାରେ। ପ୍ରଥମେ ଦରର ଗତି ଦେଖନ୍ତୁ।';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind ସୂଚନା, $time। $title। $body';
  }

  @override
  String get schemesSubtitle =>
      'ଆପଣଙ୍କ ରାଜ୍ୟ ଓ ଫସଲ ବାଛନ୍ତୁ, ଆପଣଙ୍କ ଯୋଜନା ଦେଖନ୍ତୁ';

  @override
  String get schemesResultTitle => 'ଆପଣ ପାଇପାରୁଥିବା ଯୋଜନା';

  @override
  String get schemesResultHint =>
      'ନିକଟସ୍ଥ କମନ୍ ସର୍ଭିସ୍ ସେଣ୍ଟର୍ କିମ୍ବା କୃଷି କାର୍ଯ୍ୟାଳୟରେ ନିଶ୍ଚିତ କରନ୍ତୁ।';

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
  String get welcomeSpeakTitle => 'କେବଳ କୁହନ୍ତୁ';

  @override
  String get welcomeSpeakBody =>
      'ଆପଣଙ୍କ ନିଜ ଭାଷାରେ ଦର, ଫସଲ ଓ ଯୋଜନା ବିଷୟରେ ପଚାରନ୍ତୁ।';

  @override
  String get welcomeSellTitle => 'ସର୍ବୋତ୍ତମ ଦରରେ ବିକନ୍ତୁ';

  @override
  String get welcomeSellBody =>
      'ପରିବହନ ପରେ କେଉଁ ମଣ୍ଡି ଆପଣଙ୍କୁ ସବୁଠାରୁ ଅଧିକ ଦେଉଛି ଦେଖନ୍ତୁ।';

  @override
  String get welcomePoolTitle => 'ମିଶି ଆଗକୁ ବଢ଼ନ୍ତୁ';

  @override
  String get welcomePoolBody =>
      'ଭଲ ଦର ପାଇଁ ପଡ଼ୋଶୀମାନଙ୍କ ସହ ଆପଣଙ୍କ ଅମଳକୁ ପୁଲ୍ କରନ୍ତୁ।';

  @override
  String welcomePage(int page, int total) {
    return '$total ରୁ ପୃଷ୍ଠା $page';
  }

  @override
  String get welcomeNext => 'ପରବର୍ତ୍ତୀ';

  @override
  String get welcomeSkip => 'ଛାଡ଼ିଦିଅନ୍ତୁ';

  @override
  String get welcomeStart => 'ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get signInTitle => 'ସାଇନ୍ ଇନ୍';

  @override
  String get signInSubtitle => 'ଆମେ ଆପଣଙ୍କ ଫୋନ୍‌କୁ ଏକ କୋଡ୍ ପଠାଇବୁ';

  @override
  String get signInPhoneLabel => 'ମୋବାଇଲ୍ ନମ୍ବର';

  @override
  String get signInPhoneError => '10 ଅଙ୍କର ମୋବାଇଲ୍ ନମ୍ବର ଦିଅନ୍ତୁ';

  @override
  String get signInSendCode => 'କୋଡ୍ ପଠାନ୍ତୁ';

  @override
  String get signInCodeLabel => '4 ଅଙ୍କର କୋଡ୍';

  @override
  String signInCodeSent(String phone) {
    return '+91 $phone କୁ କୋଡ୍ ପଠାଗଲା';
  }

  @override
  String get signInDemoHint =>
      'ଡେମୋ ମୋଡ୍: କୌଣସି ବାର୍ତ୍ତା ପଠାଯାଏ ନାହିଁ। 1234 ଦିଅନ୍ତୁ।';

  @override
  String get signInVerify => 'ଯାଞ୍ଚ କରନ୍ତୁ';

  @override
  String get signInCodeError => 'ସେହି କୋଡ୍ ଭୁଲ। 1234 ଦିଅନ୍ତୁ।';

  @override
  String get signInChangeNumber => 'ନମ୍ବର ବଦଳାନ୍ତୁ';

  @override
  String get signInGuest => 'ଅତିଥି ଭାବରେ ଚାଲିବା';

  @override
  String get profileTitle => 'ଆପଣଙ୍କ ଚାଷ';

  @override
  String get profileSubtitle =>
      'ଏହା ଆପଣଙ୍କ ଚାଷ ପାଇଁ ପରାମର୍ଶ ଦେବାରେ ସାହାଯ୍ୟ କରେ';

  @override
  String get profileName => 'ଆପଣଙ୍କ ନାମ';

  @override
  String get profileNameError => 'ଆପଣଙ୍କ ନାମ ଦିଅନ୍ତୁ';

  @override
  String get profileVillage => 'ଗାଁ';

  @override
  String get profileDistrict => 'ଜିଲ୍ଲା';

  @override
  String get profileLand => 'ଜମି ଏକରରେ';

  @override
  String get profileCrops => 'ମୁଖ୍ୟ ଫସଲ';

  @override
  String get profileSave => 'ସେଭ୍ କରନ୍ତୁ';

  @override
  String get profileSkip => 'ଏବେ ଛାଡ଼ିଦିଅନ୍ତୁ';

  @override
  String get settingsTitle => 'ସେଟିଂସ୍';

  @override
  String get settingsSubtitle => 'ଭାଷା, ପ୍ରୋଫାଇଲ୍ ଓ ଆପ୍ ବିବରଣୀ';

  @override
  String get settingsLanguage => 'ଭାଷା';

  @override
  String get settingsProfile => 'ମୋ ଚାଷ ପ୍ରୋଫାଇଲ୍';

  @override
  String get settingsProfileEmpty => 'ଏପର୍ଯ୍ୟନ୍ତ ପୂରଣ କରାଯାଇ ନାହିଁ';

  @override
  String get settingsAccount => 'ଆକାଉଣ୍ଟ';

  @override
  String get settingsGuest => 'ଅତିଥି';

  @override
  String get settingsSignIn => 'ସାଇନ୍ ଇନ୍';

  @override
  String get settingsSignOut => 'ସାଇନ୍ ଆଉଟ୍';

  @override
  String get settingsDemoTitle => 'ଡେମୋ ମୋଡ୍';

  @override
  String get settingsDemoBody =>
      'ଏହି ଡେମୋରେ ଦର, ଉତ୍ତର ଓ ସ୍ୱର କ୍ଲିପ୍ ନମୁନା ତଥ୍ୟ।';

  @override
  String get settingsAboutTitle => 'BhoomiIQ ବିଷୟରେ';

  @override
  String get settingsAboutBody => 'ଛୋଟ ଚାଷୀଙ୍କ ପାଇଁ ସ୍ୱର-ପ୍ରଥମ ସହାୟକ।';

  @override
  String get poolTabMine => 'ମୋ ଗାଁ';

  @override
  String get poolTabNearby => 'ପାଖରେ';

  @override
  String get poolMineEmpty =>
      'ଆପଣଙ୍କ ଗାଁରେ ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ପୁଲ୍ ନାହିଁ। ତଳେ ଗୋଟିଏ ଆରମ୍ଭ କରନ୍ତୁ।';

  @override
  String get poolNearbyEmpty => 'ଏବେ ପାଖରେ କୌଣସି ପୁଲ୍ ନାହିଁ।';

  @override
  String poolDistance(int km) {
    return '$km କିମି ଦୂରରେ';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ଜଣ ଚାଷୀ',
      one: '1 ଜଣ ଚାଷୀ',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'ଆଶା କରାଯାଉଥିବା ବିକ୍ରି';

  @override
  String get poolBetterPrice => 'ଭଲ ଦର';

  @override
  String poolBetterPriceValue(String amount) {
    return 'ମଣ୍ଡିଠାରୁ କିଲୋ ପ୍ରତି $amount ଅଧିକ';
  }

  @override
  String get poolBuyers => 'କ୍ରେତା';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ଜଣ କ୍ରେତା ଆଗ୍ରହୀ',
      one: '1 ଜଣ କ୍ରେତା ଆଗ୍ରହୀ',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'ପୁଲ୍ ବିବରଣୀ ଦେଖନ୍ତୁ';

  @override
  String get poolCreate => 'ନୂଆ ଲଟ୍ ସୃଷ୍ଟି କରନ୍ତୁ';

  @override
  String get poolCreateTitle => 'ଆପଣଙ୍କ ଗାଁରେ ଏକ ପୁଲ୍ ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get poolCreateHint =>
      'ଗୋଟିଏ ଫସଲ ବାଛନ୍ତୁ ଓ ଆପଣଙ୍କ ପାଖରେ କେତେ ଅଛି କୁହନ୍ତୁ। ସେହିଟି ପ୍ରଥମ ଲଟ୍, ପଡ଼ୋଶୀମାନେ ଏଥିରେ ଯୋଗ ଦେଇପାରିବେ।';

  @override
  String get poolCreateQuantityLabel => 'ଆପଣଙ୍କ ଲଟ୍';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '1 ରୁ $maxString କିଲୋ ମଧ୍ୟରେ ଏକ ପୂର୍ଣ୍ଣ ସଂଖ୍ୟା ଦିଅନ୍ତୁ।';
  }

  @override
  String get poolKgUnit => 'କିଲୋ';

  @override
  String get poolCreateStart => 'ପୁଲ୍ ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String poolCreatedSnack(String crop) {
    return 'ଆପଣଙ୍କ $crop ପୁଲ୍ ଆରମ୍ଭ ହେଲା।';
  }

  @override
  String get poolCreateFailed =>
      'ପୁଲ୍ ଆରମ୍ଭ କରିପାରିଲୁ ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get poolDemoNote => 'ଡେମୋ ମୋଡ୍: ପୁଲ୍, କ୍ରେତା ଓ ଦର ନମୁନା ତଥ୍ୟ।';

  @override
  String get cropDoctorResultLabel => 'ସମ୍ଭାବ୍ୟ ସମସ୍ୟା';

  @override
  String get cropDoctorDemoNote =>
      'ଡେମୋ ମୋଡ୍: ପ୍ରତ୍ୟେକ ଫଟୋ ଏହି ନମୁନା ଫଳାଫଳ ପାଏ।';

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
  String get schemeDetailBenefit => 'ଆପଣ କଣ ପାଇବେ';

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
  String get schemeKaliaName => 'ସିଏମ-କିଷାନ (ଓଡ଼ିଶା)';

  @override
  String get schemeKaliaBenefit =>
      'କ୍ଷୁଦ୍ର ଓ ସୀମାନ୍ତ ଚାଷୀଙ୍କୁ ବର୍ଷକୁ ₹4,000, ଦୁଇ କିସ୍ତିରେ ଆପଣଙ୍କ ବ୍ୟାଙ୍କ ଖାତାକୁ। ପିଏମ-କିଷାନ ସହ ମିଶି ବର୍ଷକୁ ₹10,000 ପର୍ଯ୍ୟନ୍ତ।';

  @override
  String get schemeKaliaAbout =>
      'ଓଡ଼ିଶା ସରକାରଙ୍କ ଯୋଜନା, ଯାହା କାଳିଆର ସ୍ଥାନ ନେଇଛି। ଏହା କ୍ଷୁଦ୍ର ଓ ସୀମାନ୍ତ ଚାଷୀଙ୍କୁ ଚାଷ ଖର୍ଚ୍ଚରେ ସାହାଯ୍ୟ କରେ।';

  @override
  String get schemeKaliaApply =>
      'କୃଷକ ଓଡ଼ିଶା ପୋର୍ଟାଲରେ ପଞ୍ଜୀକରଣ କରନ୍ତୁ, ତା\'ପରେ cmkisan.odisha.gov.in ରେ କିମ୍ବା ବ୍ଲକ୍ କୃଷି କାର୍ଯ୍ୟାଳୟରେ ଆବେଦନ କରନ୍ତୁ। ଆଧାର ଓ ବ୍ୟାଙ୍କ ପାସବୁକ୍ ପ୍ରସ୍ତୁତ ରଖନ୍ତୁ। ହେଲ୍ପଲାଇନ୍: 155333।';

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
  String get cropDoctorDiseaseBrownSpot => 'ବାଦାମୀ ଦାଗ ରୋଗ';

  @override
  String get cropDoctorDiseaseLeafBlight => 'ଜୀବାଣୁ ପତ୍ର ଝୁଲସା ରୋଗ';

  @override
  String get cropDoctorHealthy => 'ପତ୍ର ସୁସ୍ଥ ଦେଖାଯାଉଛି';

  @override
  String get cropDoctorUnknown => 'ଏହି ଫଟୋରୁ ସ୍ପଷ୍ଟ ଜଣାପଡୁନାହିଁ';

  @override
  String get cropDoctorResultPlainLabel => 'ଫଳାଫଳ';

  @override
  String get cropDoctorAiNote =>
      'ଏହା ଧାନ ପତ୍ରର ଗୋଟିଏ ଫଟୋ ଦେଖି AI ଦ୍ୱାରା ଯାଞ୍ଚ ହୋଇଛି। ଏହା ଭୁଲ ହୋଇପାରେ।';

  @override
  String get cropDoctorRetakeStep =>
      'ଦିନ ଆଲୋକରେ ଆଉ ଏକ ଫଟୋ ନିଅନ୍ତୁ, ଫ୍ରେମ୍‌ରେ ଧାନର ଗୋଟିଏ ପତ୍ର ପୂରା ଆସୁ।';

  @override
  String get cropDoctorStillSickStep =>
      'ଫସଲ ରୋଗୀ ଦେଖାଗଲେ KVK ରେ ପତ୍ର ଦେଖାନ୍ତୁ। ଅନୁମାନରେ ସ୍ପ୍ରେ କରନ୍ତୁ ନାହିଁ।';

  @override
  String get cropDoctorHealthyStep =>
      'ସ୍ପ୍ରେ ଦରକାର ନାହିଁ। କିଛି ଦିନ ଅନ୍ତରରେ ପତ୍ର ଦେଖୁଥାଆନ୍ତୁ।';

  @override
  String get cropDoctorAskKvkStep =>
      'କିଛି ସ୍ପ୍ରେ କରିବା ପୂର୍ବରୁ କେଉଁ ଔଷଧ ଓ କେତେ ପରିମାଣ ଦରକାର ତାହା KVK କୁ ପଚାରନ୍ତୁ।';

  @override
  String get cropDoctorAskBrownSpot =>
      'ମୋ ଧାନରେ ବାଦାମୀ ଦାଗ ରୋଗ ହୋଇଛି। ମୁଁ କଣ କରିବି?';

  @override
  String get cropDoctorAskLeafBlight =>
      'ମୋ ଧାନରେ ଜୀବାଣୁ ପତ୍ର ଝୁଲସା ରୋଗ ହୋଇଛି। ମୁଁ କଣ କରିବି?';

  @override
  String get cropDoctorAskHealthy => 'ମୋ ଧାନକୁ ରୋଗମୁକ୍ତ କିପରି ରଖିବି?';

  @override
  String get cropDoctorAskUnknown =>
      'ମୋ ଧାନ ପତ୍ର ରୋଗୀ ଦେଖାଯାଉଛି। ମୁଁ କଣ କରିବି?';

  @override
  String get chatNotHeard =>
      'ମୁଁ ଶୁଣି ପାରିଲି ନାହିଁ। ମାଇକ୍ ଦାବନ୍ତୁ ଏବଂ ଫୋନ୍ ପାଖରେ ପୁଣି କୁହନ୍ତୁ।';

  @override
  String get chatMicBlocked =>
      'ମାଇକ୍ ଅନୁମତି ନାହିଁ। ଫୋନ୍ ସେଟିଂସରେ ଅନୁମତି ଦିଅନ୍ତୁ, କିମ୍ବା ଆପଣଙ୍କ ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ।';

  @override
  String get chatVoiceDown =>
      'ଏବେ ଭଏସ୍ କାମ କରୁନାହିଁ। ଦୟାକରି ଆପଣଙ୍କ ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ।';

  @override
  String chatNoVoice(String language) {
    return 'ଏହି ଫୋନରେ $language ଭାଷାର ସ୍ୱର ନାହିଁ, ତେଣୁ ଉତ୍ତର କେବଳ ଲିଖିତ ରହିବ।';
  }

  @override
  String get chatTryAgain => 'ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ';

  @override
  String get chatOpenSettings => 'ସେଟିଂସ୍ ଖୋଲନ୍ତୁ';

  @override
  String get chatCallWhatsApp => 'ହ୍ୱାଟସଆପରେ କଲ୍ କରନ୍ତୁ';

  @override
  String get chatCallWhatsAppFailed =>
      'ହ୍ୱାଟସଆପ ଖୋଲିପାରିଲା ନାହିଁ। ଦୟାକରି ଏହା ଇନଷ୍ଟଲ ହୋଇଛି କି ଦେଖନ୍ତୁ।';

  @override
  String get micTapToStop => 'ବନ୍ଦ କରିବାକୁ ଦବାନ୍ତୁ';

  @override
  String get chatOffline =>
      'ସଂଯୋଗ ନାହିଁ। ଇଣ୍ଟରନେଟ୍ ଯାଞ୍ଚ କରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get micRecording => 'ଶୁଣୁଛି। କହିସାରିଲେ ଦାବନ୍ତୁ।';

  @override
  String get alertsEmpty =>
      'ଏବେ କୌଣସି ଆଲର୍ଟ ନାହିଁ। ପାଣିପାଗ ଠିକ୍ ଅଛି ଓ ଦର ସ୍ଥିର।';

  @override
  String get alertsFilterEmpty => 'ଏବେ ଏଠାରେ କିଛି ନାହିଁ।';

  @override
  String get alertsError => 'ଆଲର୍ଟ ଲୋଡ୍ ହୋଇପାରିଲା ନାହିଁ।';

  @override
  String get serverSampleNote =>
      'ଦେଖାଯାଇଥିବା ଦର, ପୁଲ୍ ଓ ମାଟି ମୂଲ୍ୟ ନମୁନା ତଥ୍ୟ।';

  @override
  String get settingsServerTitle => 'ସର୍ଭର୍';

  @override
  String get settingsServerLive => 'ସଂଯୁକ୍ତ। ଦର, ପୁଲ୍ ଓ ଉତ୍ତର ସର୍ଭରରୁ ଆସୁଛି।';

  @override
  String get settingsServerSample => 'ସଂଯୁକ୍ତ। ସର୍ଭର୍ ନମୁନା ତଥ୍ୟ ଦେଖାଉଛି।';

  @override
  String get settingsServerOffline => 'ସଂଯୁକ୍ତ ନୁହେଁ। ପୁଣି ଚେଷ୍ଟା କରୁଛି।';

  @override
  String get settingsServerChecking => 'ସଂଯୋଗ ହେଉଛି';

  @override
  String get skyClear => 'ସଫା';

  @override
  String get skyCloudy => 'ମେଘୁଆ';

  @override
  String get skyFog => 'କୁହୁଡ଼ି';

  @override
  String get skyRain => 'ବର୍ଷା';

  @override
  String get skyStorm => 'ବଜ୍ରପାତ';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C, $sky · $place';
  }

  @override
  String get sellPoolCrop => 'ପଡ଼ୋଶୀମାନଙ୍କ ସହ ଏହି ଫସଲ ପୁଲ୍ କରନ୍ତୁ';

  @override
  String get schemeDetailDocuments => 'ପ୍ରସ୍ତୁତ ରଖିବାକୁ ଥିବା କାଗଜପତ୍ର';

  @override
  String get schemeDocumentsHint =>
      'ପ୍ରତ୍ୟେକଟି ଆପଣଙ୍କ ପାଖରେ ଥିଲେ ତାହାକୁ ଟାପ୍ କରନ୍ତୁ।';

  @override
  String get schemeDocAadhaar => 'ଆଧାର କାର୍ଡ';

  @override
  String get schemeDocBank => 'ଆକାଉଣ୍ଟ ନମ୍ବର ଥିବା ବ୍ୟାଙ୍କ ପାସବୁକ୍';

  @override
  String get schemeDocLand => 'ଜମି ରେକର୍ଡ (ଖତିଆନ ବା ପଟ୍ଟା)';

  @override
  String get schemeDocPhoto => 'ପାସପୋର୍ଟ ଆକାରର ଫଟୋ';

  @override
  String get schemeDocMobile => 'ଆଧାର ସହ ଲିଙ୍କ୍ ଥିବା ମୋବାଇଲ୍ ନମ୍ବର';

  @override
  String get schemeDocSowing => 'ବୁଣିବାର ପ୍ରମାଣ, ଆପଣଙ୍କ ଫସଲ ବିବରଣୀ ସହ';

  @override
  String get schemeShare => 'ଏହି ଯୋଜନା ସେୟାର୍ କରନ୍ତୁ';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nଆପଣ ପାଇବେ: $benefit\n\nକିପରି ଆବେଦନ କରିବେ: $apply\n\nପ୍ରସ୍ତୁତ ରଖନ୍ତୁ: $documents\n\nBhoomiIQ ରୁ ପଠାଯାଇଛି। ଆବେଦନ ପୂର୍ବରୁ ବର୍ତ୍ତମାନର ନିୟମ ଯାଞ୍ଚ କରନ୍ତୁ।';
  }

  @override
  String get schemeShareFailed =>
      'ସେୟାରିଂ ଖୋଲିପାରିଲୁ ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get homeTodayTitle => 'ଆଜି ଆପଣଙ୍କ ପାଇଁ';

  @override
  String homeTodayAlert(String title) {
    return 'ସୂଚନା: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'ଯୋଜନା: $name';
  }

  @override
  String get schemesAskByVoice => 'ସ୍ୱରରେ ପଚାରନ୍ତୁ';

  @override
  String get schemesAskQuestion => 'ମୁଁ କେଉଁ ସରକାରୀ ଯୋଜନା ପାଇପାରିବି?';

  @override
  String get schemePmKisanAskQuestion => 'PM-KISAN ପାଇଁ କିପରି ଆବେଦନ କରିବି?';

  @override
  String offlineNotice(String when) {
    return 'ଅଫଲାଇନ୍। $when ରେ ସେଭ୍ ହୋଇଥିବା ତଥ୍ୟ ଦେଖାଯାଉଛି।';
  }

  @override
  String get offlineSavedPrices => 'ଅଫଲାଇନ୍, ସେଭ୍ ହୋଇଥିବା ଦର';

  @override
  String get settingsOfflineTitle => 'ଡେମୋ: ଇଣ୍ଟରନେଟ୍ ନାହିଁ ବୋଲି ଦେଖାନ୍ତୁ';

  @override
  String get settingsOfflineOff => 'ବନ୍ଦ। ଦର ଓ ଯୋଜନା ସାଧାରଣ ଭାବେ ଲୋଡ୍ ହେବ।';

  @override
  String get settingsOfflineOn =>
      'ଚାଲୁ। ଦର ଓ ଯୋଜନା ଶେଷ ସେଭ୍ ହୋଇଥିବା ତଥ୍ୟ ଦେଖାଇବ।';

  @override
  String get settingsTurnOn => 'ଚାଲୁ କରନ୍ତୁ';

  @override
  String get settingsTurnOff => 'ବନ୍ଦ କରନ୍ତୁ';

  @override
  String get calendarTitle => 'ଫସଲ କ୍ୟାଲେଣ୍ଡର';

  @override
  String get calendarSubtitle => 'ଆପଣଙ୍କ ଖେତରେ ମାସ ମାସ କଣ କରିବେ';

  @override
  String calendarSow(String crop) {
    return '$crop ବୁଣନ୍ତୁ';
  }

  @override
  String calendarCare(String crop) {
    return '$cropକୁ ପାଣି ଓ ସାର ଦିଅନ୍ତୁ';
  }

  @override
  String calendarHarvest(String crop) {
    return '$crop କାଟନ୍ତୁ';
  }

  @override
  String get calendarNow => 'ଏହି ମାସ';

  @override
  String get calendarSoon => 'ଆସନ୍ତା ମାସ';

  @override
  String get calendarLater => 'ପରେ';

  @override
  String calendarMonths(String start, String end) {
    return '$start ରୁ $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title। $status। $months';
  }

  @override
  String get calendarDemoNote =>
      'ଡେମୋ ପାଇଁ ନମୁନା ଋତୁ। ପ୍ରକୃତ ତାରିଖ ଆପଣଙ୍କ ଜିଲ୍ଲା ଓ ମୌସୁମୀ ଅନୁସାରେ ବଦଳେ।';

  @override
  String get alertsFilterCalendar => 'କ୍ୟାଲେଣ୍ଡର';

  @override
  String get alertsOpenCalendar => 'ଫସଲ କ୍ୟାଲେଣ୍ଡର ଖୋଲନ୍ତୁ';

  @override
  String homeTodayCalendar(String task) {
    return 'ଫସଲ କ୍ୟାଲେଣ୍ଡର: $task';
  }

  @override
  String get netLotLabel => 'ବିକ୍ରି ପରିମାଣ';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals କ୍ୱିଣ୍ଟାଲ';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return '$quintals କ୍ୱିଣ୍ଟାଲରେ ଆପଣଙ୍କ ହାତକୁ ପ୍ରାୟ $amount ଆସିବ';
  }

  @override
  String get netRowPrice => 'ଦର';

  @override
  String netRowTransport(int km) {
    return 'ପରିବହନ, $km କିମି';
  }

  @override
  String get netRowStorage => 'ଗଚ୍ଛିତ';

  @override
  String get netRowFees => 'ଶୁଳ୍କ';

  @override
  String get netRowNet => 'ଆପଣଙ୍କ ହାତକୁ';

  @override
  String get netPerQuintal => 'ଟଙ୍କା ପ୍ରତି କ୍ୱିଣ୍ଟାଲ';

  @override
  String get mspOptionName => 'ସରକାରୀ କ୍ରୟ (ଏମଏସପି)';

  @override
  String get mspNote =>
      'ସରକାରୀ ଦର, MSP ସହିତ। ପ୍ରଥମେ କେନ୍ଦ୍ରରେ ପଞ୍ଜୀକରଣ କରନ୍ତୁ। ଦେୟ ମିଳିବାକୁ କିଛି ଦିନ ଲାଗିପାରେ।';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'କ୍ରମ $rank: ସରକାରୀ କ୍ରୟ, ଆପଣଙ୍କ ହାତକୁ $net ଟଙ୍କା ପ୍ରତି କ୍ୱିଣ୍ଟାଲ, $km କିମି ଦୂରରେ';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'ସରକାରୀ କ୍ରୟ କେନ୍ଦ୍ରରେ, $km କିମି ଦୂରରେ';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'ସମସ୍ତ ଖର୍ଚ୍ଚ ପରେ ସର୍ବୋତ୍ତମ ଦର: ସରକାରୀ କ୍ରୟ କେନ୍ଦ୍ରରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା, $km କିମି ଦୂରରେ।';
  }

  @override
  String forecastTitle(int days) {
    return 'ଆଗାମୀ $days ଦିନରେ ଦର';
  }

  @override
  String forecastExpected(String price) {
    return 'ଅନୁମାନ: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return '$low ରୁ $high ମଧ୍ୟରେ ରହିବାର ସମ୍ଭାବନା';
  }

  @override
  String get forecastWait =>
      'ଅପେକ୍ଷା କରନ୍ତୁ: ଫସଲ ରଖିବା ଖର୍ଚ୍ଚଠାରୁ ଅଧିକ ଦର ବଢ଼ିବାର ସମ୍ଭାବନା।';

  @override
  String get forecastSellNow =>
      'ବର୍ତ୍ତମାନ ବିକନ୍ତୁ: ଅପେକ୍ଷାରେ ଲାଭ କମ୍, କିମ୍ବା ଦର ଖସିପାରେ।';

  @override
  String get forecastNote =>
      'ହାଲ ଦରରୁ ବାହାର କରାଯାଇଥିବା ମୋଟାମୋଟି ପରିସର। ଏହା ପକ୍କା ପ୍ରତିଶ୍ରୁତି ନୁହେଁ।';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'ଆଗାମୀ $days ଦିନରେ ଦର: ଅନୁମାନ $price ଟଙ୍କା, $low ରୁ $high ଟଙ୍କା ମଧ୍ୟରେ। $advice';
  }

  @override
  String get poolSavingsTitle => 'ପରିବହନ: ଏକୁଟିଆ କିମ୍ବା ଏକାଠି';

  @override
  String poolSavingsAlone(String amount) {
    return 'ପ୍ରତ୍ୟେକ ଚାଷୀ ଏକୁଟିଆ: ମୋଟ $amount';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'ଗୋଟିଏ ମିଳିତ ଟ୍ରକ: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'ଏକାଠି ହେଲେ ଆପଣ $amount ବଞ୍ଚାଇବେ';
  }

  @override
  String get poolSavingsEveryone => 'ପ୍ରତ୍ୟେକ ଚାଷୀ ଏକୁଟିଆ ଯିବାଠାରୁ କମ୍ ଦେବେ।';

  @override
  String get poolSavingsNotEveryone =>
      'କିଛି ଚାଷୀ ଏକୁଟିଆ ଯିବାଠାରୁ ଅଧିକ ଦେବେ। ଯୋଗ ଦେବା ପୂର୍ବରୁ ପଚାରନ୍ତୁ।';

  @override
  String get poolSavingsNote =>
      'ଟ୍ରକ ଖର୍ଚ୍ଚ ଓଜନ ଅନୁସାରେ ବଣ୍ଟାଯାଏ, ଯେପରି ଟ୍ରକ ପୂର୍ଣ୍ଣ।';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'ଟ୍ରକ: $share (ଏକୁଟିଆ $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'ଭରସା ଅଧିକ';

  @override
  String get cropDoctorConfMedium => 'ବେଶ୍ ଭରସା';

  @override
  String get cropDoctorConfLow => 'ଭରସା କମ୍';

  @override
  String get cropDoctorLowTitle => 'ଏହି ଫଟୋ ବିଷୟରେ ମୋତେ ଭରସା ନାହିଁ';

  @override
  String get cropDoctorLowBody =>
      'ଏବେ ସ୍ପ୍ରେ କରନ୍ତୁ ନାହିଁ। ଅଧିକ ସ୍ପଷ୍ଟ ଫଟୋ ନିଅନ୍ତୁ, କିମ୍ବା KVK ବିଶେଷଜ୍ଞଙ୍କୁ ପଚାରନ୍ତୁ।';

  @override
  String get cropDoctorRetakePhoto => 'ଫଟୋ ପୁଣି ନିଅନ୍ତୁ';

  @override
  String get cropDoctorAskKvk => 'KVK କୁ ପଚାରନ୍ତୁ';

  @override
  String get demoTitle => 'ଚାଷୀଙ୍କ କାହାଣୀ';

  @override
  String get demoSubtitle => '10 କ୍ୱିଣ୍ଟାଲ ଧାନ, ପ୍ରଶ୍ନରୁ କଣ କରିବେ ପର୍ଯ୍ୟନ୍ତ';

  @override
  String get demoStepAsk => '1. ଭଏସରେ ପଚାରନ୍ତୁ';

  @override
  String get demoQuestion => 'ମୋ ପାଖରେ 10 କ୍ୱିଣ୍ଟାଲ ଧାନ ଅଛି। କେଉଁଠି ବିକିବି?';

  @override
  String get demoAskButton => 'ଏହାକୁ ଭଏସରେ ପଚାରନ୍ତୁ';

  @override
  String get demoStepSell => '2. କେଉଁଠି ବିକିବେ';

  @override
  String demoPlaceMsp(int km) {
    return 'ସରକାରୀ କ୍ରୟ କେନ୍ଦ୍ର, $km କିମି ଦୂରରେ';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name ମଣ୍ଡି, $km କିମି ଦୂରରେ';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'ସର୍ବୋତ୍ତମ: $place। 10 କ୍ୱିଣ୍ଟାଲରେ ଆପଣଙ୍କ ହାତକୁ ପ୍ରାୟ $amount ଆସିବ।';
  }

  @override
  String demoSellExtra(String extra) {
    return 'ଏହା ସର୍ବୋତ୍ତମ ମଣ୍ଡିଠାରୁ $extra ଅଧିକ।';
  }

  @override
  String get demoStepOutlook => '3. ଆସନ୍ତା ସପ୍ତାହର ଦର';

  @override
  String get demoOutlookFixed =>
      'ସରକାରୀ କ୍ରୟ ଦର ସ୍ଥିର, ତେଣୁ ଅପେକ୍ଷାରେ ସେଠାରେ କିଛି ମିଳେ ନାହିଁ।';

  @override
  String get demoStepPool => '4. ଟ୍ରକ ମିଳିତ ଭାବେ ବ୍ୟବହାର କରନ୍ତୁ';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return '$village ରେ ଆପଣଙ୍କ ଲଟ୍ ମିଳିତ ଟ୍ରକରେ $shared ପଡ଼ିବ, ଏକୁଟିଆ $alone ନୁହେଁ। ଆପଣ $saving ବଞ୍ଚାଇବେ।';
  }

  @override
  String get demoPoolNone =>
      'ବର୍ତ୍ତମାନ ଆପଣଙ୍କ ଗାଁରେ ଧାନର କୌଣସି ପୁଲ୍ ଖୋଲା ନାହିଁ।';

  @override
  String get demoOpenPool => 'ପୁଲ୍ ଖୋଲନ୍ତୁ';

  @override
  String get demoOpenSell => 'ସମସ୍ତ ବିକଳ୍ପ ଦେଖନ୍ତୁ';

  @override
  String get demoStepFinal => '5. କଣ କରିବେ';

  @override
  String demoFinalNow(String place, String amount) {
    return '10 କ୍ୱିଣ୍ଟାଲ ବର୍ତ୍ତମାନ ବିକନ୍ତୁ: $place। ଆପଣଙ୍କ ହାତକୁ ପ୍ରାୟ $amount ଆସିବ।';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'ପ୍ରାୟ ଏକ ସପ୍ତାହ ଅପେକ୍ଷା କରନ୍ତୁ, ତା\'ପରେ 10 କ୍ୱିଣ୍ଟାଲ ବିକନ୍ତୁ: $place। ଦର $expected ପାଖାପାଖି ରହିବାର ଆଶା।';
  }

  @override
  String demoFinalPool(String saving) {
    return 'ଆପଣଙ୍କ ଲଟ୍ ମିଳିତ ଟ୍ରକରେ ପଠାନ୍ତୁ ଏବଂ ପରିବହନରେ $saving ବଞ୍ଚାନ୍ତୁ।';
  }

  @override
  String get demoRetry =>
      'କାହାଣୀ ଲୋଡ୍ ହୋଇପାରିଲା ନାହିଁ। ଇଣ୍ଟରନେଟ ଦେଖନ୍ତୁ ଏବଂ ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get settingsDemoStoryTitle => 'ଚାଷୀଙ୍କ କାହାଣୀ';

  @override
  String get settingsDemoStoryBody =>
      '10 କ୍ୱିଣ୍ଟାଲ ଧାନ, ପ୍ରଶ୍ନରୁ ଉତ୍ତର ପର୍ଯ୍ୟନ୍ତ ଦେଖନ୍ତୁ';

  @override
  String get livePricesTitle => 'ଆଜିର ମଣ୍ଡି ଦର';

  @override
  String get livePricesSubtitle =>
      'ସରକାରୀ ଆଗମାର୍କନେଟ ତଥ୍ୟ, କ୍ୱିଣ୍ଟାଲ ପ୍ରତି ଟଙ୍କା';

  @override
  String get livePricesAll => 'ସବୁ ଫସଲ';

  @override
  String get livePricesMin => 'ସର୍ବନିମ୍ନ';

  @override
  String get livePricesMax => 'ସର୍ବାଧିକ';

  @override
  String get livePricesModal => 'ସାଧାରଣ';

  @override
  String get livePricesEmpty => 'ଆଜି ଏହି ଫସଲର ଦର ମିଳିଲା ନାହିଁ।';

  @override
  String get livePricesError => 'ଦର ଲୋଡ ହୋଇପାରିଲା ନାହିଁ।';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'ସଦ୍ୟତମ ଦର ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop ର ସଦ୍ୟତମ ଦର, $day: $mandi ମଣ୍ଡିରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା। $verdict। ସ୍ମାର୍ଟ ବିକ୍ରି ଖୋଲେ।';
  }

  @override
  String pricesFromDay(String day) {
    return '$day ର ଦର, ମଣ୍ଡିରୁ ମିଳିଥିବା ସଦ୍ୟତମ।';
  }

  @override
  String get cropTomato => 'ଟମାଟ';

  @override
  String get cropOnion => 'ପିଆଜ';

  @override
  String get sellBestMspNearCaption => 'ଆପଣଙ୍କ ସରକାରୀ କ୍ରୟ କେନ୍ଦ୍ରରେ';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'ସର୍ବୋତ୍ତମ ଦର: ଆପଣଙ୍କ ସରକାରୀ କ୍ରୟ କେନ୍ଦ୍ରରେ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଟଙ୍କା।';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'କ୍ରମ $rank: ସରକାରୀ କ୍ରୟ, ଆପଣଙ୍କ ହାତକୁ କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $net ଟଙ୍କା';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'ସରକାରୀ ଦର · $crop';
  }

  @override
  String get transportEstimateNote => 'ଦୂରତା ଓ ପରିବହନ ଖର୍ଚ୍ଚ ଆନୁମାନିକ।';

  @override
  String get profileState => 'ରାଜ୍ୟ';

  @override
  String get profileDistrictError => 'ନିଜ ଜିଲ୍ଲା ମଧ୍ୟ ବାଛନ୍ତୁ';

  @override
  String get profileSearch => 'ଖୋଜନ୍ତୁ';

  @override
  String get profileSearchEmpty => 'କିଛି ମିଳିଲା ନାହିଁ। ଅନ୍ୟ ବନାନରେ ଖୋଜନ୍ତୁ।';

  @override
  String villageUseTyped(String name) {
    return '“$name” ରଖନ୍ତୁ';
  }

  @override
  String get villageNotVerified => 'ଯାଞ୍ଚ ହୋଇନାହିଁ: ସରକାରୀ ଗାଁ ତାଲିକାରେ ନାହିଁ';

  @override
  String get villageListMissing =>
      'ଗାଁ ତାଲିକା ଖୋଲିଲା ନାହିଁ। ଉପରେ ନିଜ ଗାଁର ନାମ ଲେଖନ୍ତୁ।';

  @override
  String get homeChangePlace => 'ନିଜ ଜିଲ୍ଲା ବାଛନ୍ତୁ';

  @override
  String get cropDoctorHelplineTitle => 'କୃଷକଙ୍କ ପାଇଁ ମାଗଣା ହେଲ୍ପଲାଇନ';

  @override
  String get cropDoctorCallHelpline => 'ହେଲ୍ପଲାଇନକୁ କଲ୍ କରନ୍ତୁ';

  @override
  String get calendarDistrictNote =>
      'ସରକାରଙ୍କ ଫସଲ କ୍ୟାଲେଣ୍ଡର (2018)ରୁ ଆପଣଙ୍କ ଜିଲ୍ଲାର ମାସ। ଆପଣଙ୍କ KVK ସହ ପରାମର୍ଶ କରନ୍ତୁ।';

  @override
  String get calendarStateNote =>
      'ସରକାରଙ୍କ ଫସଲ କ୍ୟାଲେଣ୍ଡର (2018)ରୁ ଆପଣଙ୍କ ରାଜ୍ୟର ସାଧାରଣ ମାସ। ଆପଣଙ୍କ KVK ସହ ପରାମର୍ଶ କରନ୍ତୁ।';

  @override
  String get calendarNone =>
      'ଆପଣଙ୍କ ରାଜ୍ୟର ସରକାରୀ ଫସଲ କ୍ୟାଲେଣ୍ଡର ଏପର୍ଯ୍ୟନ୍ତ ଏଠାରେ ନାହିଁ। ଆପଣଙ୍କ KVKକୁ ପଚାରନ୍ତୁ, କିମ୍ବା କିସାନ କଲ୍ ସେଣ୍ଟର 1800-180-1551କୁ ଫୋନ୍ କରନ୍ତୁ।';

  @override
  String get calendarError =>
      'କ୍ୟାଲେଣ୍ଡର ମିଳିପାରିଲା ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get soilAdvisorMapNote =>
      'ବିଶ୍ୱ ମାଟି ମାନଚିତ୍ର (SoilGrids)ରୁ ଆକଳନ, ଆପଣଙ୍କ ଜମିର ପରୀକ୍ଷା ନୁହେଁ। ନାଇଟ୍ରୋଜେନ୍, ଫସଫରସ୍ ଓ ପଟାସ୍ ପାଇଁ ମାଟି ପରୀକ୍ଷା ଦରକାର। ଫସଲର ଆବଶ୍ୟକତା ନମୁନା ମୂଲ୍ୟ।';

  @override
  String chatOfflineSaved(String when) {
    return 'ଇଣ୍ଟରନେଟ୍ ନାହିଁ। ଏହି ତଥ୍ୟ $when ରେ ସେଭ୍ ହୋଇଥିଲା।';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$day ରେ $mandi ମଣ୍ଡିରେ $crop ର ଦର କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ଥିଲା।';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'ସରକାର $crop କ୍ୱିଣ୍ଟାଲ ପ୍ରତି $price ରେ କିଣନ୍ତି। ପ୍ରଥମେ କ୍ରୟ କେନ୍ଦ୍ରରେ ପଞ୍ଜିକରଣ କରନ୍ତୁ।';
  }

  @override
  String get chatOfflineOldPrice =>
      'ଏହି ଦର ଏକ ସପ୍ତାହରୁ ଅଧିକ ପୁରୁଣା। ବିକିବା ନିଷ୍ପତ୍ତି ପୂର୍ବରୁ ଇଣ୍ଟରନେଟ୍ ସହ ସଂଯୋଗ କରନ୍ତୁ।';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'ସବୁଠାରୁ ନିକଟ ମଣ୍ଡି $mandi, $km କିମି ଦୂର।';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'ଆଜିର ପୂର୍ବାନୁମାନ: $low ରୁ $high°C, ବର୍ଷା ସହିତ।';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'ଆଜିର ପୂର୍ବାନୁମାନ: $low ରୁ $high°C, ବର୍ଷା ନାହିଁ।';
  }

  @override
  String get chatOfflineCannot =>
      'ଏହାର ଉତ୍ତର ପାଇଁ ଇଣ୍ଟରନେଟ୍ ଦରକାର। ଇଣ୍ଟରନେଟ୍ ବିନା ଆପଣ ଏହା ପଚାରିପାରିବେ:';

  @override
  String get chatOfflineVoice =>
      'ଇଣ୍ଟରନେଟ୍ ବିନା ମୁଁ କଥା ବୁଝିପାରିବି ନାହିଁ। ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ କିମ୍ବା ଏଥିରୁ ଗୋଟିଏ ବାଛନ୍ତୁ:';
}
