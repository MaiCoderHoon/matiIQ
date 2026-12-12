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
  String reasonRising(int percent) {
    return 'Price is up $percent% this week and still climbing. Wait a few days.';
  }

  @override
  String get reasonSteady => 'Price is steady this week. A good time to sell.';

  @override
  String reasonFalling(int percent) {
    return 'Price fell $percent% this week. Sell before it drops more.';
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
  String get mandiListTitle => 'Mandis ranked by net price';

  @override
  String get mandiListHint =>
      'Net price is the mandi price minus your cost to carry the crop there.';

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
}
