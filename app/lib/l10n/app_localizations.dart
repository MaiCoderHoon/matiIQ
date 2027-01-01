import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_or.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
    Locale('or'),
    Locale('te'),
  ];

  /// Heading on the language screen.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// Primary button on the language screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languageContinue;

  /// One-time notice on the language screen. No later screen repeats it.
  ///
  /// In en, this message translates to:
  /// **'This is a demo. Answers are scripted and prices are sample data.'**
  String get demoNotice;

  /// App bar title of the voice chat screen.
  ///
  /// In en, this message translates to:
  /// **'Voice Chat'**
  String get chatTitle;

  /// First bubble in the voice chat.
  ///
  /// In en, this message translates to:
  /// **'Namaste! Ask about prices, when to sell, or your crop. Tap the mic or pick a question.'**
  String get chatGreeting;

  /// Hint of the typed-question fallback field.
  ///
  /// In en, this message translates to:
  /// **'Type your question'**
  String get chatInputHint;

  /// Label of the send button next to the typed-question field.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Label of the replay button on an answer.
  ///
  /// In en, this message translates to:
  /// **'Play answer again'**
  String get chatReplay;

  /// Label of the replay button while that answer is playing.
  ///
  /// In en, this message translates to:
  /// **'Stop playing answer'**
  String get chatStopReplay;

  /// Shown in an answer bubble when the assistant fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get chatError;

  /// Mic caption and screen-reader label in the idle state.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to ask'**
  String get micIdle;

  /// Mic caption and screen-reader label while listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get micListening;

  /// Mic caption and screen-reader label while the answer is prepared.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get micThinking;

  /// Mic caption and screen-reader label while the answer clip plays.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get micSpeaking;

  /// App bar title of the Sell Smart screen.
  ///
  /// In en, this message translates to:
  /// **'Sell Smart'**
  String get sellSmartTitle;

  /// Heading above the crop buttons on Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'Choose a crop'**
  String get cropPickerLabel;

  /// Crop name: unhusked rice.
  ///
  /// In en, this message translates to:
  /// **'Paddy'**
  String get cropPaddy;

  /// Crop name.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get cropWheat;

  /// Crop name: corn.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get cropMaize;

  /// Verdict: the farmer should sell today.
  ///
  /// In en, this message translates to:
  /// **'Sell now'**
  String get verdictSellNow;

  /// Verdict: the farmer should keep the crop and wait.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get verdictHold;

  /// One-line reason for Hold: the price is well under its 30-day average.
  ///
  /// In en, this message translates to:
  /// **'Price is {percent}% below its usual level. Such dips often recover within a week. Wait a few days if your crop will keep.'**
  String reasonLow(int percent);

  /// One-line reason for Sell now when the price is near its 30-day average.
  ///
  /// In en, this message translates to:
  /// **'Price is close to its usual level. Waiting is not likely to pay more. A good time to sell.'**
  String get reasonNormal;

  /// One-line reason for Sell now when the price is well over its 30-day average.
  ///
  /// In en, this message translates to:
  /// **'Price is {percent}% above its usual level. Sell before it settles back.'**
  String reasonHigh(int percent);

  /// Unit shown under a price. A quintal is 100 kg.
  ///
  /// In en, this message translates to:
  /// **'per quintal'**
  String get perQuintal;

  /// Which market the price on the verdict card is from.
  ///
  /// In en, this message translates to:
  /// **'Mandi: {mandi}'**
  String mandiLine(String mandi);

  /// Button on the chat verdict card that opens Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'See mandi list'**
  String get seeMandiList;

  /// Screen-reader sentence for the whole verdict card.
  ///
  /// In en, this message translates to:
  /// **'{verdict}. {crop}, {price} rupees per quintal, {mandi} mandi. {reason}'**
  String verdictSummary(
    String verdict,
    String crop,
    String price,
    String mandi,
    String reason,
  );

  /// Heading of the price chart.
  ///
  /// In en, this message translates to:
  /// **'Price trend'**
  String get chartTitle;

  /// Chart range button.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get chartRange7;

  /// Chart range button.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get chartRange30;

  /// Under the chart: whose prices it shows and the unit.
  ///
  /// In en, this message translates to:
  /// **'{mandi} mandi, rupees per quintal'**
  String chartCaption(String mandi);

  /// Screen-reader description of the price chart.
  ///
  /// In en, this message translates to:
  /// **'Price over the last {days} days: from {from} rupees to {to} rupees'**
  String chartSemantics(int days, String from, String to);

  /// Left end label of the chart.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String chartStart(int days);

  /// Right end label of the chart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chartToday;

  /// Heading of the ranked mandi list.
  ///
  /// In en, this message translates to:
  /// **'Where to sell, best take-home first'**
  String get mandiListTitle;

  /// One line explaining net price under the mandi list heading.
  ///
  /// In en, this message translates to:
  /// **'What you take home is the price minus transport, storage and fees.'**
  String get mandiListHint;

  /// Label on the first mandi in the list.
  ///
  /// In en, this message translates to:
  /// **'Best net price'**
  String get mandiBestBadge;

  /// How a mandi's net price was worked out. Price and transport are formatted rupee amounts.
  ///
  /// In en, this message translates to:
  /// **'Price {price} minus transport {transport}, {km} km away'**
  String mandiBreakdown(String price, String transport, int km);

  /// Screen-reader sentence for one mandi row.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}: {mandi} mandi, net price {net} rupees, {km} km away'**
  String mandiRowSummary(int rank, String mandi, String net, int km);

  /// Shown on Sell Smart when the prices could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading prices.'**
  String get sellSmartError;

  /// Button that tries loading again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Shown when a crop has no prices.
  ///
  /// In en, this message translates to:
  /// **'No price yet for {crop}.'**
  String noPriceYet(String crop);

  /// Hint under the no-price message.
  ///
  /// In en, this message translates to:
  /// **'Pick another crop above.'**
  String get pickAnotherCrop;

  /// Shown instead of the verdict and chart when there is too little price history.
  ///
  /// In en, this message translates to:
  /// **'Trend unavailable'**
  String get trendUnavailable;

  /// App bar title of the Crop Doctor screen.
  ///
  /// In en, this message translates to:
  /// **'Crop Doctor'**
  String get cropDoctorTitle;

  /// Heading of the framing guide shown before a photo is taken.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the leaf'**
  String get cropDoctorGuideTitle;

  /// Hint under the framing guide.
  ///
  /// In en, this message translates to:
  /// **'Hold the camera close. Put one sick leaf inside the frame, in daylight.'**
  String get cropDoctorGuideHint;

  /// Screen-reader label of the framing guide picture.
  ///
  /// In en, this message translates to:
  /// **'Framing guide: place one leaf inside the frame'**
  String get cropDoctorGuideSemantics;

  /// Button that opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get cropDoctorTakePhoto;

  /// Button that opens the photo gallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get cropDoctorChooseGallery;

  /// Screen-reader label of the photo being checked or diagnosed.
  ///
  /// In en, this message translates to:
  /// **'Your leaf photo'**
  String get cropDoctorPhotoSemantics;

  /// Shown over the dimmed photo while the diagnosis is worked out.
  ///
  /// In en, this message translates to:
  /// **'Analysing'**
  String get cropDoctorAnalysing;

  /// Shown when the camera, the gallery or the diagnosis fails.
  ///
  /// In en, this message translates to:
  /// **'We could not check this photo. Please try again.'**
  String get cropDoctorError;

  /// Disease name: blast of paddy, a fungus that makes brown diamond-shaped spots.
  ///
  /// In en, this message translates to:
  /// **'Rice blast'**
  String get cropDoctorDiseaseRiceBlast;

  /// How sure the diagnosis is, in whole percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% sure'**
  String cropDoctorConfidence(int percent);

  /// Heading of the advice list on the result.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get cropDoctorWhatToDo;

  /// Name of the spray product, as written on the bottle.
  ///
  /// In en, this message translates to:
  /// **'Isoprothiolane 40% EC'**
  String get cropDoctorProductIsoprothiolane;

  /// Dosage step. ml is millilitres of the product per litre of water.
  ///
  /// In en, this message translates to:
  /// **'Spray {product}: {ml} ml in every litre of water.'**
  String cropDoctorSprayStep(String product, double ml);

  /// Advice step on when to spray.
  ///
  /// In en, this message translates to:
  /// **'Spray in the evening or early morning, when there is no wind or rain.'**
  String get cropDoctorSprayTiming;

  /// Advice step. KVK is Krishi Vigyan Kendra, the district farm advice centre.
  ///
  /// In en, this message translates to:
  /// **'Check with your KVK before you spray.'**
  String get cropDoctorConfirmKvk;

  /// Heading of the card with the nearest farm advice centre.
  ///
  /// In en, this message translates to:
  /// **'Nearest KVK'**
  String get cropDoctorKvkTitle;

  /// Road distance to the KVK.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String cropDoctorKvkDistance(int km);

  /// Button that opens the phone dialer with the KVK number.
  ///
  /// In en, this message translates to:
  /// **'Call KVK'**
  String get cropDoctorCallKvk;

  /// Shown when the dialer cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'The phone could not be opened. Please dial {phone}.'**
  String cropDoctorCallFailed(String phone);

  /// Button that opens the voice chat with the diagnosis as the question.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get cropDoctorAskByVoice;

  /// Question typed into the voice chat from a rice blast result. The scripted assistant matches it on the words medicine and spray, so keep them.
  ///
  /// In en, this message translates to:
  /// **'My crop has rice blast. Which medicine should I spray?'**
  String get cropDoctorAskRiceBlast;

  /// Button that goes back to the framing guide to take or choose a new photo.
  ///
  /// In en, this message translates to:
  /// **'Check another photo'**
  String get cropDoctorCheckAnother;

  /// App bar title of the Village Pool screen.
  ///
  /// In en, this message translates to:
  /// **'Village Pool'**
  String get poolTitle;

  /// Line under the title explaining what a pool is.
  ///
  /// In en, this message translates to:
  /// **'Join farmers in your village to fill one truck and get a better price.'**
  String get poolIntro;

  /// Heading shown when there are no open pools.
  ///
  /// In en, this message translates to:
  /// **'No pools yet'**
  String get poolsEmptyTitle;

  /// Hint under the no-pools heading.
  ///
  /// In en, this message translates to:
  /// **'Pools in your village will show up here.'**
  String get poolsEmptyHint;

  /// Shown when the pools could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading pools.'**
  String get poolsError;

  /// Title of a pool: the crop and the village it is pooled in.
  ///
  /// In en, this message translates to:
  /// **'{crop} in {village}'**
  String poolCardTitle(String crop, String village);

  /// How much is pooled out of a full truckload, in kilograms.
  ///
  /// In en, this message translates to:
  /// **'{total} of {target} kg'**
  String poolProgress(int total, int target);

  /// How full the truck is, in whole percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% full'**
  String poolPercentFull(int percent);

  /// Screen-reader sentence for one pool card.
  ///
  /// In en, this message translates to:
  /// **'{crop} pool in {village}: {percent} percent full, {total} of {target} kilograms'**
  String poolSummarySemantics(
    String crop,
    String village,
    int percent,
    int total,
    int target,
  );

  /// The buyer's offer for the whole truckload. Price is a formatted rupee amount.
  ///
  /// In en, this message translates to:
  /// **'Buyer offer: {price} per kg'**
  String poolOfferPerKg(String price);

  /// Shown while no buyer has made an offer for the pool.
  ///
  /// In en, this message translates to:
  /// **'No buyer offer yet'**
  String get poolNoOffer;

  /// Button that adds the farmer's lot to a pool.
  ///
  /// In en, this message translates to:
  /// **'Join pool'**
  String get poolJoin;

  /// Disabled button label once the farmer is in the pool.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get poolJoinedLabel;

  /// Disabled button label when the truck is full.
  ///
  /// In en, this message translates to:
  /// **'Pool full'**
  String get poolFullLabel;

  /// Message after joining. kg is what was actually added.
  ///
  /// In en, this message translates to:
  /// **'You added {kg} kg to the pool.'**
  String poolJoinedSnack(int kg);

  /// Shown when a join is refused because the truck is full.
  ///
  /// In en, this message translates to:
  /// **'This pool is full. No one else can join.'**
  String get poolJoinFull;

  /// Shown when the farmer tries to join a pool twice.
  ///
  /// In en, this message translates to:
  /// **'You are already in this pool.'**
  String get poolJoinAlready;

  /// Shown when a join fails for any other reason.
  ///
  /// In en, this message translates to:
  /// **'Could not join the pool. Please try again.'**
  String get poolJoinFailed;

  /// App bar title of the pool detail screen.
  ///
  /// In en, this message translates to:
  /// **'Pool details'**
  String get poolDetailTitle;

  /// How much more is needed for a full truckload.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg more to fill the truck'**
  String poolRemaining(int kg);

  /// Shown when the pool has reached a full truckload.
  ///
  /// In en, this message translates to:
  /// **'The truck is full'**
  String get poolTruckFull;

  /// Hint under the no-offer message on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Each farmer\'s share will show here once a buyer makes an offer.'**
  String get poolNoOfferHint;

  /// Heading above the list of pool members.
  ///
  /// In en, this message translates to:
  /// **'Farmers in this pool'**
  String get poolMembersHeading;

  /// Label for the farmer using the app in the members list.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get poolMemberYou;

  /// A member's lot in kilograms.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String poolMemberKg(int kg);

  /// A member's share of the buyer's offer. Amount is a formatted rupee amount.
  ///
  /// In en, this message translates to:
  /// **'Share: {amount}'**
  String poolMemberShare(String amount);

  /// Shown when a pool link points to a pool that does not exist.
  ///
  /// In en, this message translates to:
  /// **'This pool is not available any more.'**
  String get poolNotFound;

  /// App bar title of the Soil and Crop Advisor screen.
  ///
  /// In en, this message translates to:
  /// **'Soil & Crop Advisor'**
  String get soilAdvisorTitle;

  /// Heading above the district buttons.
  ///
  /// In en, this message translates to:
  /// **'Your district'**
  String get soilAdvisorDistrictLabel;

  /// Heading above the season buttons.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get soilAdvisorSeasonLabel;

  /// District name.
  ///
  /// In en, this message translates to:
  /// **'Bargarh'**
  String get districtBargarh;

  /// District name.
  ///
  /// In en, this message translates to:
  /// **'Sambalpur'**
  String get districtSambalpur;

  /// District name.
  ///
  /// In en, this message translates to:
  /// **'Koraput'**
  String get districtKoraput;

  /// Cropping season sown with the monsoon rains, June to July.
  ///
  /// In en, this message translates to:
  /// **'Kharif (monsoon)'**
  String get seasonKharif;

  /// Cropping season sown in the cool months, October to November.
  ///
  /// In en, this message translates to:
  /// **'Rabi (winter)'**
  String get seasonRabi;

  /// Short cropping season between rabi and kharif, March to June.
  ///
  /// In en, this message translates to:
  /// **'Zaid (summer)'**
  String get seasonZaid;

  /// Crop name: peanut.
  ///
  /// In en, this message translates to:
  /// **'Groundnut'**
  String get cropGroundnut;

  /// Crop name: an oilseed.
  ///
  /// In en, this message translates to:
  /// **'Mustard'**
  String get cropMustard;

  /// Crop name: chana, gram.
  ///
  /// In en, this message translates to:
  /// **'Chickpea'**
  String get cropChickpea;

  /// Crop name: green gram, a pulse.
  ///
  /// In en, this message translates to:
  /// **'Moong'**
  String get cropMoong;

  /// Small note on the advisor screen. The soil values and crop needs are demo data.
  ///
  /// In en, this message translates to:
  /// **'Sample soil values for the demo, not a soil test.'**
  String get soilAdvisorDemoNote;

  /// Shown while the district's soil is being read.
  ///
  /// In en, this message translates to:
  /// **'Reading the soil'**
  String get soilAdvisorLoading;

  /// Heading above the ranked crops.
  ///
  /// In en, this message translates to:
  /// **'Best crops for your soil'**
  String get soilAdvisorBestCrops;

  /// How well a crop suits the soil, in whole percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% suitable'**
  String soilAdvisorSuitability(int percent);

  /// Name of the soil acidity value, used in a reason such as 'Soil pH is low for it'.
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get soilFactorPh;

  /// Name of a soil value: the carbon from plant and animal matter.
  ///
  /// In en, this message translates to:
  /// **'Organic carbon'**
  String get soilFactorOrganicCarbon;

  /// Name of a soil nutrient.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen'**
  String get soilFactorNitrogen;

  /// Name of a soil nutrient.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus'**
  String get soilFactorPhosphorus;

  /// Name of a soil nutrient.
  ///
  /// In en, this message translates to:
  /// **'Potassium'**
  String get soilFactorPotassium;

  /// One-line reason under a crop whose soil needs are all met.
  ///
  /// In en, this message translates to:
  /// **'All your soil values suit it.'**
  String get soilReasonFitsWell;

  /// One-line reason under a crop. The factor is a soil value name, such as Nitrogen.
  ///
  /// In en, this message translates to:
  /// **'{factor} is low for it.'**
  String soilReasonLow(String factor);

  /// One-line reason under a crop. The factor is a soil value name, such as Nitrogen.
  ///
  /// In en, this message translates to:
  /// **'{factor} is high for it.'**
  String soilReasonHigh(String factor);

  /// One-line reason under a crop. Texture is how sandy or clayey the soil is.
  ///
  /// In en, this message translates to:
  /// **'Your soil texture is not the best for it.'**
  String get soilReasonTexture;

  /// Shown when the chosen season has no crop in the table.
  ///
  /// In en, this message translates to:
  /// **'No crops are listed for this season yet.'**
  String get soilAdvisorNoSeason;

  /// Shown when no crop of the season suits the soil. KVK is Krishi Vigyan Kendra, the district farm advice centre.
  ///
  /// In en, this message translates to:
  /// **'No crop in this season suits this soil well. Ask your KVK for advice.'**
  String get soilAdvisorNoMatch;

  /// Shown when the soil data cannot be read.
  ///
  /// In en, this message translates to:
  /// **'We could not read the soil. Please try again.'**
  String get soilAdvisorError;

  /// Button that opens the voice chat with the best crop as the question.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get soilAdvisorAskByVoice;

  /// Question typed into the voice chat from the advisor. The scripted assistant matches it on the words soil, crop and grow, so keep them. The crop is the best crop's name.
  ///
  /// In en, this message translates to:
  /// **'Which crop should I grow in my soil? My soil suits {crop}.'**
  String soilAdvisorAskTopCrop(String crop);

  /// Bottom navigation: Home tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation: Sell Smart tab.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get navSell;

  /// Bottom navigation: Village Pool tab.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get navVillage;

  /// Bottom navigation: Crop Doctor tab.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get navDoctor;

  /// Tooltip and screen-reader label of the language button in the app bar.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageChange;

  /// Alerts screen title and the bell button's label.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsTitle;

  /// Govt schemes screen title.
  ///
  /// In en, this message translates to:
  /// **'Scheme Finder'**
  String get schemesTitle;

  /// Home title when no name is known yet.
  ///
  /// In en, this message translates to:
  /// **'Namaste'**
  String get homeGreeting;

  /// Home title with the farmer's name from the profile.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String homeGreetingName(String name);

  /// Home subtitle: today's weather. Sample value in demo mode.
  ///
  /// In en, this message translates to:
  /// **'28°C, sunny · Bargarh'**
  String get homeWeather;

  /// Title of the price banner on Home.
  ///
  /// In en, this message translates to:
  /// **'Today\'s price · {crop}'**
  String homeBestPrice(String crop);

  /// Price per quintal in the Home banner.
  ///
  /// In en, this message translates to:
  /// **'{price} / qtl'**
  String homePriceAmount(String price);

  /// Caption under the Home price: where, and the verdict.
  ///
  /// In en, this message translates to:
  /// **'{mandi} mandi · {verdict}'**
  String homePriceCaption(String mandi, String verdict);

  /// Screen-reader sentence for the Home price banner.
  ///
  /// In en, this message translates to:
  /// **'Today\'s price for {crop}: {price} rupees per quintal at {mandi} mandi. {verdict}. Opens Sell Smart.'**
  String homePriceSemantics(
    String crop,
    String price,
    String mandi,
    String verdict,
  );

  /// Title of the voice card on Home.
  ///
  /// In en, this message translates to:
  /// **'Ask anything by voice'**
  String get homeAskTitle;

  /// Line under the voice card title.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak in your language'**
  String get homeAskSubtitle;

  /// Screen-reader label of the big mic on Home; opens the voice chat.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get homeAskButton;

  /// Heading above the tile grid on Home.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get homeServices;

  /// Home tile: Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'Sell Smart'**
  String get tileSellSmart;

  /// Home tile: Village Pool.
  ///
  /// In en, this message translates to:
  /// **'Village Pool'**
  String get tileVillagePool;

  /// Home tile: Crop Doctor.
  ///
  /// In en, this message translates to:
  /// **'Crop Doctor'**
  String get tileCropDoctor;

  /// Home tile: Soil and Crop Advisor.
  ///
  /// In en, this message translates to:
  /// **'Soil Advisor'**
  String get tileSoilAdvisor;

  /// Home tile: government scheme finder.
  ///
  /// In en, this message translates to:
  /// **'Govt Schemes'**
  String get tileSchemes;

  /// Line under the voice chat title.
  ///
  /// In en, this message translates to:
  /// **'Speak or type your question'**
  String get chatSubtitle;

  /// Line under the Sell Smart title.
  ///
  /// In en, this message translates to:
  /// **'Get the best price for your crop'**
  String get sellSmartSubtitle;

  /// Line under the Village Pool title.
  ///
  /// In en, this message translates to:
  /// **'Join or create a pool with nearby farmers'**
  String get poolSubtitle;

  /// Line under the Crop Doctor title.
  ///
  /// In en, this message translates to:
  /// **'Identify crop problems and get solutions'**
  String get cropDoctorSubtitle;

  /// Line under the Soil and Crop Advisor title.
  ///
  /// In en, this message translates to:
  /// **'Crops that suit your soil this season'**
  String get soilAdvisorSubtitle;

  /// Title of the green banner at the top of Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'Best price after all costs'**
  String get sellBestNetTitle;

  /// Caption under the best net price.
  ///
  /// In en, this message translates to:
  /// **'At {mandi} mandi, {km} km away'**
  String sellBestNetCaption(String mandi, int km);

  /// Screen reader sentence for the Sell Smart banner.
  ///
  /// In en, this message translates to:
  /// **'Best price after all costs: {price} rupees per quintal at {mandi} mandi, {km} km away.'**
  String sellBestNetSemantics(String price, String mandi, int km);

  /// Line under the Alerts title.
  ///
  /// In en, this message translates to:
  /// **'Weather and price news for your farm'**
  String get alertsSubtitle;

  /// Alerts filter: show every alert.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get alertsFilterAll;

  /// Alerts filter and label: weather alerts.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get alertsFilterWeather;

  /// Alerts filter and label: price alerts.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get alertsFilterPrice;

  /// When an alert came, in hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String alertsHoursAgo(int count);

  /// When an alert came, in days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Yesterday} other{{count} days ago}}'**
  String alertsDaysAgo(int count);

  /// Button on a price alert that opens Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'See prices'**
  String get alertsOpenSellSmart;

  /// Demo weather alert title.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain likely tomorrow'**
  String get alertRainTitle;

  /// Demo weather alert text.
  ///
  /// In en, this message translates to:
  /// **'Keep harvested paddy covered and put off spraying.'**
  String get alertRainBody;

  /// Demo price alert title.
  ///
  /// In en, this message translates to:
  /// **'Paddy price is steady'**
  String get alertPaddyTitle;

  /// Demo price alert text.
  ///
  /// In en, this message translates to:
  /// **'A good week to sell. See which mandi pays most after transport.'**
  String get alertPaddyBody;

  /// Demo weather alert title.
  ///
  /// In en, this message translates to:
  /// **'Hot afternoons this week'**
  String get alertHeatTitle;

  /// Demo weather alert text.
  ///
  /// In en, this message translates to:
  /// **'Water your crops early in the morning or in the evening.'**
  String get alertHeatBody;

  /// Demo price alert title.
  ///
  /// In en, this message translates to:
  /// **'Wheat price is falling'**
  String get alertWheatTitle;

  /// Demo price alert text.
  ///
  /// In en, this message translates to:
  /// **'If you can store it, waiting may pay more. Check the trend first.'**
  String get alertWheatBody;

  /// Screen reader sentence for one alert.
  ///
  /// In en, this message translates to:
  /// **'{kind} alert, {time}. {title}. {body}'**
  String alertSemantics(String kind, String time, String title, String body);

  /// Line under the Scheme Finder title.
  ///
  /// In en, this message translates to:
  /// **'Pick your state and crop to see schemes you may get'**
  String get schemesSubtitle;

  /// Heading over the matched schemes.
  ///
  /// In en, this message translates to:
  /// **'Schemes you may get'**
  String get schemesResultTitle;

  /// Note under the results.
  ///
  /// In en, this message translates to:
  /// **'Confirm at your nearest Common Service Centre or agriculture office.'**
  String get schemesResultHint;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'PM-KISAN'**
  String get schemePmKisanName;

  /// PM-KISAN benefit.
  ///
  /// In en, this message translates to:
  /// **'₹6,000 a year, paid in three parts to your bank account.'**
  String get schemePmKisanBenefit;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'Crop insurance (PMFBY)'**
  String get schemePmfbyName;

  /// PMFBY benefit.
  ///
  /// In en, this message translates to:
  /// **'Covers crop loss from drought, flood, pests and disease. Low premium.'**
  String get schemePmfbyBenefit;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'Kisan Credit Card'**
  String get schemeKccName;

  /// KCC benefit.
  ///
  /// In en, this message translates to:
  /// **'Farm loans at low interest. Apply at your bank.'**
  String get schemeKccBenefit;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'Soil Health Card'**
  String get schemeSoilCardName;

  /// Soil Health Card benefit.
  ///
  /// In en, this message translates to:
  /// **'Free soil test with advice on fertiliser for your field.'**
  String get schemeSoilCardBenefit;

  /// Onboarding page 1 title.
  ///
  /// In en, this message translates to:
  /// **'Just speak'**
  String get welcomeSpeakTitle;

  /// Onboarding page 1 text.
  ///
  /// In en, this message translates to:
  /// **'Ask about prices, crops and schemes in your own language.'**
  String get welcomeSpeakBody;

  /// Onboarding page 2 title.
  ///
  /// In en, this message translates to:
  /// **'Sell at the best price'**
  String get welcomeSellTitle;

  /// Onboarding page 2 text.
  ///
  /// In en, this message translates to:
  /// **'See which mandi pays you most after transport.'**
  String get welcomeSellBody;

  /// Onboarding page 3 title.
  ///
  /// In en, this message translates to:
  /// **'Grow together'**
  String get welcomePoolTitle;

  /// Onboarding page 3 text.
  ///
  /// In en, this message translates to:
  /// **'Pool your harvest with neighbours to get a better price.'**
  String get welcomePoolBody;

  /// Screen reader text for the onboarding dots.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String welcomePage(int page, int total);

  /// Onboarding next button.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get welcomeNext;

  /// Onboarding skip button.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// Last onboarding page button.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// Sign in screen title.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// Line under the sign in title.
  ///
  /// In en, this message translates to:
  /// **'We will send a code to your phone'**
  String get signInSubtitle;

  /// Phone number field label.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get signInPhoneLabel;

  /// Shown when the phone number is not 10 digits.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get signInPhoneError;

  /// Button that sends the one-time code.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get signInSendCode;

  /// Code field label.
  ///
  /// In en, this message translates to:
  /// **'4-digit code'**
  String get signInCodeLabel;

  /// Shown after the code is sent.
  ///
  /// In en, this message translates to:
  /// **'Code sent to +91 {phone}'**
  String signInCodeSent(String phone);

  /// Tells the demo user the code.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: no message is sent. Enter 1234.'**
  String get signInDemoHint;

  /// Button that checks the code.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get signInVerify;

  /// Shown when the code is wrong.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong. Enter 1234.'**
  String get signInCodeError;

  /// Button to go back to the phone field.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get signInChangeNumber;

  /// Skips sign in.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get signInGuest;

  /// Profile setup title.
  ///
  /// In en, this message translates to:
  /// **'Your farm'**
  String get profileTitle;

  /// Line under the profile title.
  ///
  /// In en, this message translates to:
  /// **'This helps us give advice for your farm'**
  String get profileSubtitle;

  /// Name field label.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileName;

  /// Shown when the name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get profileNameError;

  /// Village field label.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get profileVillage;

  /// District field label.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrict;

  /// Land size field label.
  ///
  /// In en, this message translates to:
  /// **'Land in acres'**
  String get profileLand;

  /// Heading over the crop choices.
  ///
  /// In en, this message translates to:
  /// **'Main crops'**
  String get profileCrops;

  /// Saves the profile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// Skips the profile.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get profileSkip;

  /// Settings screen title and the Home button's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Line under the Settings title.
  ///
  /// In en, this message translates to:
  /// **'Language, profile and app details'**
  String get settingsSubtitle;

  /// Settings row that changes the language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings row that opens the profile.
  ///
  /// In en, this message translates to:
  /// **'My farm profile'**
  String get settingsProfile;

  /// Shown when there is no profile.
  ///
  /// In en, this message translates to:
  /// **'Not filled in yet'**
  String get settingsProfileEmpty;

  /// Settings row for the sign-in state.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Shown when the user did not sign in.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get settingsGuest;

  /// Settings button that opens sign in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsSignIn;

  /// Settings button that signs out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// Settings row title.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get settingsDemoTitle;

  /// Explains demo mode.
  ///
  /// In en, this message translates to:
  /// **'Prices, answers and voice clips are sample data for this demo.'**
  String get settingsDemoBody;

  /// Settings row title.
  ///
  /// In en, this message translates to:
  /// **'About BhoomiIQ'**
  String get settingsAboutTitle;

  /// One line about the app.
  ///
  /// In en, this message translates to:
  /// **'A voice-first helper for small farmers.'**
  String get settingsAboutBody;

  /// Village Pool tab: pools in the farmer's own village.
  ///
  /// In en, this message translates to:
  /// **'My village'**
  String get poolTabMine;

  /// Village Pool tab: pools in nearby villages.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get poolTabNearby;

  /// Shown on the My village tab when it has no pool.
  ///
  /// In en, this message translates to:
  /// **'No pool in your village yet. Start one below.'**
  String get poolMineEmpty;

  /// Shown on the Nearby tab when it has no pool.
  ///
  /// In en, this message translates to:
  /// **'No pools nearby right now.'**
  String get poolNearbyEmpty;

  /// How far a nearby pool's village is.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String poolDistance(int km);

  /// How many farmers are in a pool.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 farmer} other{{count} farmers}}'**
  String poolFarmerCount(int count);

  /// Label: the whole truck's sale at the buyer's offer.
  ///
  /// In en, this message translates to:
  /// **'Expected sale'**
  String get poolExpectedSale;

  /// Label: how much more the pool pays than the mandi.
  ///
  /// In en, this message translates to:
  /// **'Better price'**
  String get poolBetterPrice;

  /// How much more a kilogram fetches in the pool. amount is like ₹1.40.
  ///
  /// In en, this message translates to:
  /// **'{amount} per kg more than the mandi'**
  String poolBetterPriceValue(String amount);

  /// Label: how many buyers are interested.
  ///
  /// In en, this message translates to:
  /// **'Buyers'**
  String get poolBuyers;

  /// How many buyers have shown interest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 buyer interested} other{{count} buyers interested}}'**
  String poolBuyerCount(int count);

  /// Button: opens the pool detail screen.
  ///
  /// In en, this message translates to:
  /// **'View pool details'**
  String get poolViewDetails;

  /// Button: starts a new pool in the farmer's village.
  ///
  /// In en, this message translates to:
  /// **'Create a new lot'**
  String get poolCreate;

  /// Title of the sheet that starts a new pool.
  ///
  /// In en, this message translates to:
  /// **'Start a pool in your village'**
  String get poolCreateTitle;

  /// Explains what starting a pool does.
  ///
  /// In en, this message translates to:
  /// **'Pick a crop and say how much you have. That is the first lot, and neighbours can join it.'**
  String get poolCreateHint;

  /// Label of the field where the farmer enters how many kilograms they are putting into a new pool.
  ///
  /// In en, this message translates to:
  /// **'Your lot'**
  String get poolCreateQuantityLabel;

  /// Shown when the lot is empty, zero or more than one truck holds.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 1 to {max} kg.'**
  String poolCreateQuantityError(int max);

  /// Unit shown after a weight the farmer types.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get poolKgUnit;

  /// Button: creates the pool.
  ///
  /// In en, this message translates to:
  /// **'Start pool'**
  String get poolCreateStart;

  /// Shown after a pool is created.
  ///
  /// In en, this message translates to:
  /// **'Your {crop} pool has started.'**
  String poolCreatedSnack(String crop);

  /// Shown when creating a pool fails.
  ///
  /// In en, this message translates to:
  /// **'Could not start the pool. Please try again.'**
  String get poolCreateFailed;

  /// Says the Village Pool data is not real.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: the pools, buyers and prices are sample data.'**
  String get poolDemoNote;

  /// Label above the disease name on the Crop Doctor result.
  ///
  /// In en, this message translates to:
  /// **'Likely problem'**
  String get cropDoctorResultLabel;

  /// Says the Crop Doctor result is a scripted sample.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: every photo gets this sample result.'**
  String get cropDoctorDemoNote;

  /// Subtitle under the language screen title.
  ///
  /// In en, this message translates to:
  /// **'Choose the language you want to speak and read in'**
  String get languageSubtitle;

  /// How much the price rose over the chart range. amount is like ₹54, percent like 2.7.
  ///
  /// In en, this message translates to:
  /// **'Up {amount} ({percent}%) in {days} days'**
  String chartChangeUp(String amount, String percent, int days);

  /// How much the price fell over the chart range. amount is like ₹134, percent like 6.7.
  ///
  /// In en, this message translates to:
  /// **'Down {amount} ({percent}%) in {days} days'**
  String chartChangeDown(String amount, String percent, int days);

  /// The price is the same as at the start of the chart range.
  ///
  /// In en, this message translates to:
  /// **'No change in {days} days'**
  String chartChangeFlat(int days);

  /// Label above the state choices on Scheme Finder.
  ///
  /// In en, this message translates to:
  /// **'Your state'**
  String get schemesStateLabel;

  /// Label above the crop choices on Scheme Finder.
  ///
  /// In en, this message translates to:
  /// **'Your crop'**
  String get schemesCropLabel;

  /// State name.
  ///
  /// In en, this message translates to:
  /// **'Odisha'**
  String get stateOdisha;

  /// State name.
  ///
  /// In en, this message translates to:
  /// **'West Bengal'**
  String get stateWestBengal;

  /// State name.
  ///
  /// In en, this message translates to:
  /// **'Telangana'**
  String get stateTelangana;

  /// State name.
  ///
  /// In en, this message translates to:
  /// **'Maharashtra'**
  String get stateMaharashtra;

  /// Says which land size the schemes were matched with. acres is like 2.5.
  ///
  /// In en, this message translates to:
  /// **'Matched using {acres} acres of land from your profile.'**
  String schemesLandKnown(String acres);

  /// Shown while the scheme list is loading.
  ///
  /// In en, this message translates to:
  /// **'Finding schemes'**
  String get schemesLoading;

  /// Shown when the scheme list cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'We could not load the schemes. Please try again.'**
  String get schemesError;

  /// Shown when the scheme list is empty.
  ///
  /// In en, this message translates to:
  /// **'No schemes are listed right now.'**
  String get schemesEmpty;

  /// Shown when no scheme fits the picked state, crop and land.
  ///
  /// In en, this message translates to:
  /// **'No scheme in the list matches this state and crop. Ask at your nearest agriculture office.'**
  String get schemesNoMatch;

  /// Hint at the end of a scheme card that it opens the scheme's details.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get schemesSeeDetails;

  /// Heading over the benefit on a scheme's detail screen.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get schemeDetailBenefit;

  /// Heading over the short description on a scheme's detail screen.
  ///
  /// In en, this message translates to:
  /// **'About this scheme'**
  String get schemeDetailAbout;

  /// Heading over the eligibility lines on a scheme's detail screen.
  ///
  /// In en, this message translates to:
  /// **'Who can get it'**
  String get schemeDetailEligibility;

  /// Heading over the steps to apply on a scheme's detail screen.
  ///
  /// In en, this message translates to:
  /// **'How to apply'**
  String get schemeDetailHowToApply;

  /// Shown when a scheme's detail screen is opened with an unknown scheme.
  ///
  /// In en, this message translates to:
  /// **'This scheme could not be found.'**
  String get schemeDetailNotFound;

  /// Eligibility line: the scheme has no state limit.
  ///
  /// In en, this message translates to:
  /// **'Open in every state'**
  String get schemeEligAllStates;

  /// Eligibility line: the scheme is open only in these states. states is a list of names.
  ///
  /// In en, this message translates to:
  /// **'Only in {states}'**
  String schemeEligStates(String states);

  /// Eligibility line: the scheme has no crop limit.
  ///
  /// In en, this message translates to:
  /// **'Any crop'**
  String get schemeEligAllCrops;

  /// Eligibility line: the scheme covers only these crops. crops is a list of names.
  ///
  /// In en, this message translates to:
  /// **'Only for {crops}'**
  String schemeEligCrops(String crops);

  /// Eligibility line: the scheme has no land limit.
  ///
  /// In en, this message translates to:
  /// **'Any land size'**
  String get schemeEligAnyLand;

  /// Eligibility line: the most land a farmer can hold. hectares is like 2.
  ///
  /// In en, this message translates to:
  /// **'Land up to {hectares} hectares'**
  String schemeEligLandUpTo(String hectares);

  /// What PM-KISAN is, in one line.
  ///
  /// In en, this message translates to:
  /// **'Income support for farmer families who own farmland.'**
  String get schemePmKisanAbout;

  /// How to apply for PM-KISAN.
  ///
  /// In en, this message translates to:
  /// **'Register at your nearest Common Service Centre or on the PM-KISAN portal. Keep your Aadhaar, land record and bank passbook ready.'**
  String get schemePmKisanApply;

  /// What crop insurance (PMFBY) is, in one line.
  ///
  /// In en, this message translates to:
  /// **'Insurance that pays when a notified crop is lost to weather, pests or disease.'**
  String get schemePmfbyAbout;

  /// How to apply for crop insurance (PMFBY).
  ///
  /// In en, this message translates to:
  /// **'Apply through your bank, a Common Service Centre or the crop insurance portal before the last date for your crop. Keep your land record and bank details ready.'**
  String get schemePmfbyApply;

  /// What the Kisan Credit Card is, in one line.
  ///
  /// In en, this message translates to:
  /// **'A credit card for low-interest farm loans, for seed, fertiliser and other farm costs.'**
  String get schemeKccAbout;

  /// How to apply for the Kisan Credit Card.
  ///
  /// In en, this message translates to:
  /// **'Visit your bank or cooperative society with your land record, ID proof and a photo.'**
  String get schemeKccApply;

  /// What the Soil Health Card is, in one line.
  ///
  /// In en, this message translates to:
  /// **'A free report on the nutrients in your soil, with advice on which fertiliser to use.'**
  String get schemeSoilCardAbout;

  /// How to get a Soil Health Card.
  ///
  /// In en, this message translates to:
  /// **'Ask your agriculture office or Krishi Vigyan Kendra to take a soil sample. The card is issued after the test.'**
  String get schemeSoilCardApply;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'CM-KISAN (Odisha)'**
  String get schemeKaliaName;

  /// CM-KISAN benefit (the Odisha scheme that replaced KALIA).
  ///
  /// In en, this message translates to:
  /// **'₹4,000 a year for small and marginal farmers, paid in two parts to your bank account. With PM-KISAN it adds up to ₹10,000 a year.'**
  String get schemeKaliaBenefit;

  /// What CM-KISAN is, in one line.
  ///
  /// In en, this message translates to:
  /// **'An Odisha state scheme that replaced KALIA. It helps small and marginal farmers with the cost of farming.'**
  String get schemeKaliaAbout;

  /// How to apply for CM-KISAN.
  ///
  /// In en, this message translates to:
  /// **'Register on Krushak Odisha, then apply at cmkisan.odisha.gov.in or your block agriculture office. Keep your Aadhaar and bank passbook ready. Helpline: 155333.'**
  String get schemeKaliaApply;

  /// Scheme name.
  ///
  /// In en, this message translates to:
  /// **'Oilseeds Mission'**
  String get schemeOilseedsName;

  /// Oilseeds Mission benefit.
  ///
  /// In en, this message translates to:
  /// **'Help with good seed and farm inputs for groundnut and mustard.'**
  String get schemeOilseedsBenefit;

  /// What the Oilseeds Mission is, in one line.
  ///
  /// In en, this message translates to:
  /// **'A central government scheme that supports farmers who grow oilseed crops.'**
  String get schemeOilseedsAbout;

  /// How to get help under the Oilseeds Mission.
  ///
  /// In en, this message translates to:
  /// **'Ask your block agriculture office or Krishi Vigyan Kendra about seed and input help for oilseeds.'**
  String get schemeOilseedsApply;

  /// Label above the land size choices on Scheme Finder.
  ///
  /// In en, this message translates to:
  /// **'Your land size'**
  String get schemesLandLabel;

  /// Land size choice: the farmer does not know. No scheme is ruled out for land.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get schemesLandNotSure;

  /// Land size choice: small farms. hectares is like 2 and acres like 5.
  ///
  /// In en, this message translates to:
  /// **'Up to {hectares} hectares (about {acres} acres)'**
  String schemesLandSmall(String hectares, String acres);

  /// Land size choice: larger farms. hectares is like 2.
  ///
  /// In en, this message translates to:
  /// **'More than {hectares} hectares'**
  String schemesLandLarge(String hectares);

  /// Small label on a language that a native speaker has not reviewed yet.
  ///
  /// In en, this message translates to:
  /// **'Draft translation, not yet reviewed'**
  String get languageDraftLabel;

  /// Disease name: brown spot of paddy.
  ///
  /// In en, this message translates to:
  /// **'Brown spot'**
  String get cropDoctorDiseaseBrownSpot;

  /// Disease name: bacterial leaf blight of paddy.
  ///
  /// In en, this message translates to:
  /// **'Bacterial leaf blight'**
  String get cropDoctorDiseaseLeafBlight;

  /// Result when no disease is seen.
  ///
  /// In en, this message translates to:
  /// **'The leaf looks healthy'**
  String get cropDoctorHealthy;

  /// Result when the photo cannot be judged, or is not a rice leaf.
  ///
  /// In en, this message translates to:
  /// **'Not clear from this photo'**
  String get cropDoctorUnknown;

  /// Label above a result that is not a disease.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get cropDoctorResultPlainLabel;

  /// Small note under a real diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Checked by AI from one photo of a rice leaf. It can be wrong.'**
  String get cropDoctorAiNote;

  /// Advice step when the photo was not clear.
  ///
  /// In en, this message translates to:
  /// **'Take another photo in daylight, with one rice leaf filling the frame.'**
  String get cropDoctorRetakeStep;

  /// Advice step when the photo was not clear.
  ///
  /// In en, this message translates to:
  /// **'If the crop looks sick, show a leaf to your KVK. Do not spray on a guess.'**
  String get cropDoctorStillSickStep;

  /// Advice step for a healthy leaf.
  ///
  /// In en, this message translates to:
  /// **'No spray is needed. Keep checking the leaves every few days.'**
  String get cropDoctorHealthyStep;

  /// Advice step for a disease the app has no reviewed spray for.
  ///
  /// In en, this message translates to:
  /// **'Ask your KVK which medicine to use and how much, before you spray anything.'**
  String get cropDoctorAskKvkStep;

  /// Question typed into the voice chat from a brown spot result.
  ///
  /// In en, this message translates to:
  /// **'My paddy has brown spot disease. What should I do?'**
  String get cropDoctorAskBrownSpot;

  /// Question typed into the voice chat from a leaf blight result.
  ///
  /// In en, this message translates to:
  /// **'My paddy has bacterial leaf blight. What should I do?'**
  String get cropDoctorAskLeafBlight;

  /// Question typed into the voice chat from a healthy result.
  ///
  /// In en, this message translates to:
  /// **'How do I keep my paddy free of disease?'**
  String get cropDoctorAskHealthy;

  /// Question typed into the voice chat when the photo was not clear.
  ///
  /// In en, this message translates to:
  /// **'My paddy leaves look sick. What should I do?'**
  String get cropDoctorAskUnknown;

  /// Answer bubble when the recording had no words in it.
  ///
  /// In en, this message translates to:
  /// **'I could not hear that. Tap the mic and speak again, close to the phone.'**
  String get chatNotHeard;

  /// Answer bubble when the farmer did not allow the microphone.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not allowed. Allow it in your phone\'s settings, or type your question.'**
  String get chatMicBlocked;

  /// Answer bubble when the server cannot turn speech into text.
  ///
  /// In en, this message translates to:
  /// **'Voice is not working right now. Please type your question.'**
  String get chatVoiceDown;

  /// One-line note under an answer when neither the server nor the phone has a voice for its language, so the answer stays as text. language is the language's name, such as Hindi.
  ///
  /// In en, this message translates to:
  /// **'This phone has no {language} voice, so this answer stays as text.'**
  String chatNoVoice(String language);

  /// Button under the not-heard answer that starts a new recording.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get chatTryAgain;

  /// Button under the microphone-blocked answer that opens the phone's settings for this app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get chatOpenSettings;

  /// Button in the voice chat that opens a WhatsApp call with the business number. Shown only when calling is turned on.
  ///
  /// In en, this message translates to:
  /// **'Call on WhatsApp'**
  String get chatCallWhatsApp;

  /// One-line message when WhatsApp is not installed or could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp. Please check that it is installed.'**
  String get chatCallWhatsAppFailed;

  /// Hint under the recording timer; tapping the mic ends the recording.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get micTapToStop;

  /// Answer bubble when the server cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get chatOffline;

  /// Mic label while a real recording runs.
  ///
  /// In en, this message translates to:
  /// **'Listening. Tap when you finish.'**
  String get micRecording;

  /// Shown when there is nothing to warn about.
  ///
  /// In en, this message translates to:
  /// **'No alerts right now. Your weather looks fine and prices are steady.'**
  String get alertsEmpty;

  /// Shown when the picked filter has no alerts.
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now.'**
  String get alertsFilterEmpty;

  /// Shown when the alerts cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Alerts could not be loaded.'**
  String get alertsError;

  /// Notice when the server says it serves sample data.
  ///
  /// In en, this message translates to:
  /// **'The prices, pools and soil values shown are sample data.'**
  String get serverSampleNote;

  /// Settings row title when the app uses a backend.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get settingsServerTitle;

  /// Settings row when the server has its own data.
  ///
  /// In en, this message translates to:
  /// **'Connected. Prices, pools and answers come from the server.'**
  String get settingsServerLive;

  /// Settings row when the server serves sample data.
  ///
  /// In en, this message translates to:
  /// **'Connected. The server is showing sample data.'**
  String get settingsServerSample;

  /// Settings row when the server cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Not connected. Trying again.'**
  String get settingsServerOffline;

  /// Settings row until the server answers.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get settingsServerChecking;

  /// Sky in the Home weather line.
  ///
  /// In en, this message translates to:
  /// **'clear'**
  String get skyClear;

  /// Sky in the Home weather line.
  ///
  /// In en, this message translates to:
  /// **'cloudy'**
  String get skyCloudy;

  /// Sky in the Home weather line.
  ///
  /// In en, this message translates to:
  /// **'fog'**
  String get skyFog;

  /// Sky in the Home weather line.
  ///
  /// In en, this message translates to:
  /// **'rain'**
  String get skyRain;

  /// Sky in the Home weather line.
  ///
  /// In en, this message translates to:
  /// **'thunderstorm'**
  String get skyStorm;

  /// Home subtitle: the weather now.
  ///
  /// In en, this message translates to:
  /// **'{temp}°C, {sky} · {place}'**
  String homeWeatherNow(int temp, String sky, String place);

  /// Button under the Sell Smart verdict that opens Village Pool for the same crop.
  ///
  /// In en, this message translates to:
  /// **'Pool this crop with neighbours'**
  String get sellPoolCrop;

  /// Heading of the list of papers to collect before applying.
  ///
  /// In en, this message translates to:
  /// **'Documents to keep ready'**
  String get schemeDetailDocuments;

  /// Hint under the documents heading.
  ///
  /// In en, this message translates to:
  /// **'Tap each one when you have it.'**
  String get schemeDocumentsHint;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar card'**
  String get schemeDocAadhaar;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Bank passbook with account number'**
  String get schemeDocBank;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Land record (khata or patta)'**
  String get schemeDocLand;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Passport size photo'**
  String get schemeDocPhoto;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Mobile number linked to Aadhaar'**
  String get schemeDocMobile;

  /// A document to keep ready.
  ///
  /// In en, this message translates to:
  /// **'Proof of sowing, with your crop details'**
  String get schemeDocSowing;

  /// Button that shares the scheme details, for example in WhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share this scheme'**
  String get schemeShare;

  /// The text shared from a scheme. name is the scheme, benefit what it gives, apply how to apply, documents the papers to keep ready.
  ///
  /// In en, this message translates to:
  /// **'{name}\n\nYou get: {benefit}\n\nHow to apply: {apply}\n\nKeep ready: {documents}\n\nShared from BhoomiIQ. Check the current rules before you apply.'**
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  );

  /// Shown when the share sheet cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing. Please try again.'**
  String get schemeShareFailed;

  /// Heading of the Home card with today's alert and a scheme.
  ///
  /// In en, this message translates to:
  /// **'Today for you'**
  String get homeTodayTitle;

  /// Row on the Home card showing the newest alert. title is the alert's title.
  ///
  /// In en, this message translates to:
  /// **'Alert: {title}'**
  String homeTodayAlert(String title);

  /// Row on the Home card suggesting a scheme. name is the scheme's name.
  ///
  /// In en, this message translates to:
  /// **'Scheme: {name}'**
  String homeTodayScheme(String name);

  /// Button that opens the voice chat to ask about schemes.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get schemesAskByVoice;

  /// Question typed into the voice chat from Scheme Finder. The scripted assistant matches it on the words scheme and government, so keep them.
  ///
  /// In en, this message translates to:
  /// **'Which government schemes can I get?'**
  String get schemesAskQuestion;

  /// Question typed into the voice chat from the PM-KISAN page. The scripted assistant matches it on the words PM, kisan and apply, so keep them.
  ///
  /// In en, this message translates to:
  /// **'How do I apply for PM-KISAN?'**
  String get schemePmKisanAskQuestion;

  /// Notice shown when the app has no connection and shows the last saved data. when is a date and time.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing what was saved on {when}.'**
  String offlineNotice(String when);

  /// Short caption on the Home price when it is the last saved price.
  ///
  /// In en, this message translates to:
  /// **'Offline, saved prices'**
  String get offlineSavedPrices;

  /// Settings row that switches the demo's offline mode.
  ///
  /// In en, this message translates to:
  /// **'Demo: pretend there is no internet'**
  String get settingsOfflineTitle;

  /// Value of the offline row when it is off.
  ///
  /// In en, this message translates to:
  /// **'Off. Prices and schemes load as usual.'**
  String get settingsOfflineOff;

  /// Value of the offline row when it is on.
  ///
  /// In en, this message translates to:
  /// **'On. Prices and schemes show what was saved last.'**
  String get settingsOfflineOn;

  /// Action text under a settings row that is off.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get settingsTurnOn;

  /// Action text under a settings row that is on.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get settingsTurnOff;

  /// Title of the crop calendar screen.
  ///
  /// In en, this message translates to:
  /// **'Crop calendar'**
  String get calendarTitle;

  /// Line under the crop calendar title.
  ///
  /// In en, this message translates to:
  /// **'What to do on your farm, month by month'**
  String get calendarSubtitle;

  /// A calendar job: sowing. crop is the crop name.
  ///
  /// In en, this message translates to:
  /// **'Sow {crop}'**
  String calendarSow(String crop);

  /// A calendar job: watering and feeding. crop is the crop name.
  ///
  /// In en, this message translates to:
  /// **'Water and feed {crop}'**
  String calendarCare(String crop);

  /// A calendar job: harvesting. crop is the crop name.
  ///
  /// In en, this message translates to:
  /// **'Harvest {crop}'**
  String calendarHarvest(String crop);

  /// Status of a calendar job that is under way.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get calendarNow;

  /// Status of a calendar job that starts next month.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarSoon;

  /// Status of a calendar job that is more than a month away.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get calendarLater;

  /// The months a job runs, such as November to December.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String calendarMonths(String start, String end);

  /// Screen reader line for a calendar job.
  ///
  /// In en, this message translates to:
  /// **'{title}. {status}. {months}'**
  String calendarEntrySemantics(String title, String status, String months);

  /// Note on the crop calendar that its dates are demo data.
  ///
  /// In en, this message translates to:
  /// **'Sample seasons for the demo. Real dates change with your district and the monsoon.'**
  String get calendarDemoNote;

  /// Alerts filter and label: crop calendar reminders.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get alertsFilterCalendar;

  /// Button on a calendar reminder that opens the crop calendar.
  ///
  /// In en, this message translates to:
  /// **'Open crop calendar'**
  String get alertsOpenCalendar;

  /// Row on the Home card for a calendar job. task is the job, such as Sow wheat.
  ///
  /// In en, this message translates to:
  /// **'Crop calendar: {task}'**
  String homeTodayCalendar(String task);

  /// Label above the quantity choices on Sell Smart.
  ///
  /// In en, this message translates to:
  /// **'Quantity to sell'**
  String get netLotLabel;

  /// One quantity choice, a number of quintals.
  ///
  /// In en, this message translates to:
  /// **'{quintals} quintals'**
  String netLotQuintals(int quintals);

  /// What the whole lot brings home at the best option. Amount is a formatted rupee amount.
  ///
  /// In en, this message translates to:
  /// **'For {quintals} quintals you take home about {amount}'**
  String netLotTotal(int quintals, String amount);

  /// Line in a net-earnings breakdown: the selling price per quintal.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get netRowPrice;

  /// Line in a net-earnings breakdown: cost to carry the crop.
  ///
  /// In en, this message translates to:
  /// **'Transport, {km} km'**
  String netRowTransport(int km);

  /// Line in a net-earnings breakdown: cost to keep the crop until sold.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get netRowStorage;

  /// Line in a net-earnings breakdown: commission and market fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get netRowFees;

  /// Last line of a net-earnings breakdown: what is left per quintal.
  ///
  /// In en, this message translates to:
  /// **'You take home'**
  String get netRowNet;

  /// Unit line above a net-earnings breakdown.
  ///
  /// In en, this message translates to:
  /// **'Rupees per quintal'**
  String get netPerQuintal;

  /// Name of the government procurement option at the minimum support price.
  ///
  /// In en, this message translates to:
  /// **'Government procurement (MSP)'**
  String get mspOptionName;

  /// Caution under the government procurement option.
  ///
  /// In en, this message translates to:
  /// **'The government\'s rate, MSP included. Register at the centre first. Payment can take a few days.'**
  String get mspNote;

  /// Screen-reader sentence for the procurement row. Net is a bare number.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}: government procurement, you take home {net} rupees a quintal, {km} km away'**
  String mspRowSummary(int rank, String net, int km);

  /// Banner caption when the best option is the procurement centre.
  ///
  /// In en, this message translates to:
  /// **'At the government procurement centre, {km} km away'**
  String sellBestMspCaption(int km);

  /// Screen-reader sentence for the banner when the best option is the procurement centre.
  ///
  /// In en, this message translates to:
  /// **'Best price after all costs: {price} rupees per quintal at the government procurement centre, {km} km away.'**
  String sellBestMspSemantics(String price, int km);

  /// Heading of the price forecast card.
  ///
  /// In en, this message translates to:
  /// **'Price in the next {days} days'**
  String forecastTitle(int days);

  /// The expected price a week ahead. Price is a formatted rupee amount per quintal.
  ///
  /// In en, this message translates to:
  /// **'Expected: {price}'**
  String forecastExpected(String price);

  /// Low and high bound of the forecast, formatted rupee amounts.
  ///
  /// In en, this message translates to:
  /// **'Likely between {low} and {high}'**
  String forecastRange(String low, String high);

  /// Advice line under the forecast when waiting is worth it.
  ///
  /// In en, this message translates to:
  /// **'Wait: the price is likely to rise by more than it costs to keep the crop.'**
  String get forecastWait;

  /// Advice line under the forecast when selling now is better.
  ///
  /// In en, this message translates to:
  /// **'Sell now: waiting gains little, or the price could fall.'**
  String get forecastSellNow;

  /// Small caution under the forecast.
  ///
  /// In en, this message translates to:
  /// **'A rough range worked out from recent prices. It is not a promise.'**
  String get forecastNote;

  /// Screen-reader sentence for the forecast card. Price, low and high are bare numbers; advice is the wait or sell-now line.
  ///
  /// In en, this message translates to:
  /// **'Price in the next {days} days: expected {price} rupees, likely between {low} and {high} rupees. {advice}'**
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  );

  /// Heading of the card comparing each farmer carrying alone with sharing one truck.
  ///
  /// In en, this message translates to:
  /// **'Transport: alone or together'**
  String get poolSavingsTitle;

  /// Total transport cost if every member carried alone. Amount is a formatted rupee amount.
  ///
  /// In en, this message translates to:
  /// **'Every farmer alone: {amount} in all'**
  String poolSavingsAlone(String amount);

  /// Total transport cost with one shared truck.
  ///
  /// In en, this message translates to:
  /// **'One shared truck: {amount}'**
  String poolSavingsShared(String amount);

  /// Total saving from sharing the truck.
  ///
  /// In en, this message translates to:
  /// **'Together you save {amount}'**
  String poolSavingsSaved(String amount);

  /// Shown when no farmer is worse off in the shared truck.
  ///
  /// In en, this message translates to:
  /// **'Every farmer pays less than going alone.'**
  String get poolSavingsEveryone;

  /// Shown when at least one farmer would pay more in the shared truck.
  ///
  /// In en, this message translates to:
  /// **'Some farmers would pay more than going alone. Ask before you join.'**
  String get poolSavingsNotEveryone;

  /// Small note under the transport card explaining how the truck cost is split.
  ///
  /// In en, this message translates to:
  /// **'The truck is split by weight, as if it were full.'**
  String get poolSavingsNote;

  /// A member's transport share in the truck and what it would cost alone. Both are formatted rupee amounts.
  ///
  /// In en, this message translates to:
  /// **'Truck: {share} (alone {alone})'**
  String poolMemberTruck(String share, String alone);

  /// Label on the Crop Doctor result when the check is very sure.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get cropDoctorConfHigh;

  /// Label on the Crop Doctor result when the check is fairly sure.
  ///
  /// In en, this message translates to:
  /// **'Fairly sure'**
  String get cropDoctorConfMedium;

  /// Label on the Crop Doctor result when the check is not sure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get cropDoctorConfLow;

  /// Heading of the warning shown when the Crop Doctor result is not trustworthy.
  ///
  /// In en, this message translates to:
  /// **'I am not sure about this photo'**
  String get cropDoctorLowTitle;

  /// Advice under the not-sure warning.
  ///
  /// In en, this message translates to:
  /// **'Do not spray yet. Take a clearer photo, or ask a KVK expert.'**
  String get cropDoctorLowBody;

  /// Button on the not-sure warning that goes back to taking a photo.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get cropDoctorRetakePhoto;

  /// Button on the not-sure warning that calls the nearest Krishi Vigyan Kendra.
  ///
  /// In en, this message translates to:
  /// **'Ask a KVK'**
  String get cropDoctorAskKvk;

  /// Title of the demo screen that walks one farmer from question to answer.
  ///
  /// In en, this message translates to:
  /// **'Farmer story'**
  String get demoTitle;

  /// Subtitle of the demo screen.
  ///
  /// In en, this message translates to:
  /// **'10 quintals of paddy, from the question to what to do'**
  String get demoSubtitle;

  /// Heading of the first step of the farmer story.
  ///
  /// In en, this message translates to:
  /// **'1. Ask by voice'**
  String get demoStepAsk;

  /// The farmer's question in the story, as they would say it.
  ///
  /// In en, this message translates to:
  /// **'I have 10 quintals of paddy. Where should I sell it?'**
  String get demoQuestion;

  /// Button that opens the voice chat with the story's question.
  ///
  /// In en, this message translates to:
  /// **'Ask this by voice'**
  String get demoAskButton;

  /// Heading of the second step of the farmer story.
  ///
  /// In en, this message translates to:
  /// **'2. Where to sell'**
  String get demoStepSell;

  /// Where to sell, when it is the procurement centre. Fits after 'Sell at'.
  ///
  /// In en, this message translates to:
  /// **'the government procurement centre, {km} km away'**
  String demoPlaceMsp(int km);

  /// Where to sell, when it is an ordinary mandi.
  ///
  /// In en, this message translates to:
  /// **'{name} mandi, {km} km away'**
  String demoPlaceMandi(String name, int km);

  /// The best option and what 10 quintals bring home. Place comes from the place strings.
  ///
  /// In en, this message translates to:
  /// **'Best: {place}. You take home about {amount} for 10 quintals.'**
  String demoSellLine(String place, String amount);

  /// How much the procurement centre beats the best mandi, for the whole lot.
  ///
  /// In en, this message translates to:
  /// **'That is {extra} more than the best mandi.'**
  String demoSellExtra(String extra);

  /// Heading of the third step of the farmer story.
  ///
  /// In en, this message translates to:
  /// **'3. Next week\'s price'**
  String get demoStepOutlook;

  /// Line in the outlook step when procurement is best and its price does not move.
  ///
  /// In en, this message translates to:
  /// **'The procurement price is fixed, so waiting gains nothing there.'**
  String get demoOutlookFixed;

  /// Heading of the fourth step of the farmer story.
  ///
  /// In en, this message translates to:
  /// **'4. Share the truck'**
  String get demoStepPool;

  /// What the farmer's lot costs in the pool's truck against alone. Shared, alone and saving are formatted rupee amounts.
  ///
  /// In en, this message translates to:
  /// **'In {village}, your lot costs {shared} in the shared truck, not {alone} alone. You save {saving}.'**
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  );

  /// Shown in the pool step when there is no open paddy pool.
  ///
  /// In en, this message translates to:
  /// **'No paddy pool is open in your village right now.'**
  String get demoPoolNone;

  /// Button that opens the pool's detail screen.
  ///
  /// In en, this message translates to:
  /// **'Open the pool'**
  String get demoOpenPool;

  /// Button that opens Sell Smart on paddy.
  ///
  /// In en, this message translates to:
  /// **'See every option'**
  String get demoOpenSell;

  /// Heading of the last step, the recommendation.
  ///
  /// In en, this message translates to:
  /// **'5. What to do'**
  String get demoStepFinal;

  /// The final recommendation when selling now is best.
  ///
  /// In en, this message translates to:
  /// **'Sell 10 quintals now at {place}. You take home about {amount}.'**
  String demoFinalNow(String place, String amount);

  /// The final recommendation when waiting a week is better. Expected is a formatted rupee amount.
  ///
  /// In en, this message translates to:
  /// **'Wait about a week, then sell 10 quintals at {place}. The price is expected near {expected}.'**
  String demoFinalWait(String place, String expected);

  /// Second line of the final recommendation: use the shared truck.
  ///
  /// In en, this message translates to:
  /// **'Send your lot in the shared truck and save {saving} on transport.'**
  String demoFinalPool(String saving);

  /// Error shown when the story cannot be built.
  ///
  /// In en, this message translates to:
  /// **'The story could not be loaded. Check your connection and try again.'**
  String get demoRetry;

  /// Settings row that opens the farmer story.
  ///
  /// In en, this message translates to:
  /// **'Farmer story'**
  String get settingsDemoStoryTitle;

  /// Value line of the farmer story settings row.
  ///
  /// In en, this message translates to:
  /// **'See 10 quintals of paddy from question to answer'**
  String get settingsDemoStoryBody;

  /// App bar and heading of the live mandi prices screen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mandi prices'**
  String get livePricesTitle;

  /// Subtitle: where the prices come from and the unit.
  ///
  /// In en, this message translates to:
  /// **'Government Agmarknet data, rupees per quintal'**
  String get livePricesSubtitle;

  /// Pill that shows every crop's prices.
  ///
  /// In en, this message translates to:
  /// **'All crops'**
  String get livePricesAll;

  /// Label over the lowest price of the day.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get livePricesMin;

  /// Label over the highest price of the day.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get livePricesMax;

  /// Label over the modal (most common) price of the day.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get livePricesModal;

  /// Shown when there are no prices for the chosen crop.
  ///
  /// In en, this message translates to:
  /// **'No prices today for this crop.'**
  String get livePricesEmpty;

  /// Shown when the live prices could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Prices could not be loaded.'**
  String get livePricesError;

  /// Home banner title when the newest price is from an earlier day.
  ///
  /// In en, this message translates to:
  /// **'Latest price ({day}) · {crop}'**
  String homeLatestPrice(String day, String crop);

  /// Screen reader text for the Home price banner when the price is from an earlier day.
  ///
  /// In en, this message translates to:
  /// **'Latest price for {crop}, from {day}: {price} rupees per quintal at {mandi} mandi. {verdict}. Opens Sell Smart.'**
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  );

  /// Sell Smart: which day the prices are from, when it is not today.
  ///
  /// In en, this message translates to:
  /// **'Prices from {day}, the latest the mandi reported.'**
  String pricesFromDay(String day);

  /// cropTomato
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get cropTomato;

  /// cropOnion
  ///
  /// In en, this message translates to:
  /// **'Onion'**
  String get cropOnion;

  /// sellBestMspNearCaption
  ///
  /// In en, this message translates to:
  /// **'At your government procurement centre'**
  String get sellBestMspNearCaption;

  /// sellBestMspNearSemantics
  ///
  /// In en, this message translates to:
  /// **'Best price: {price} rupees per quintal at your government procurement centre.'**
  String sellBestMspNearSemantics(String price);

  /// mspNearRowSummary
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}: government procurement, you take home {net} rupees a quintal'**
  String mspNearRowSummary(int rank, String net);

  /// homeGovernmentRate
  ///
  /// In en, this message translates to:
  /// **'Government rate · {crop}'**
  String homeGovernmentRate(String crop);

  /// transportEstimateNote
  ///
  /// In en, this message translates to:
  /// **'Distances and transport costs are estimates.'**
  String get transportEstimateNote;

  /// State field label.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get profileState;

  /// Shown when a state is picked without a district.
  ///
  /// In en, this message translates to:
  /// **'Pick your district too'**
  String get profileDistrictError;

  /// Label of the search box over the list of states or districts.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get profileSearch;

  /// Shown when no state or district matches the search.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try another spelling.'**
  String get profileSearchEmpty;

  /// Keeps a village name that is not in the list.
  ///
  /// In en, this message translates to:
  /// **'Use “{name}”'**
  String villageUseTyped(String name);

  /// Under a village name the farmer typed.
  ///
  /// In en, this message translates to:
  /// **'Not verified: not in the government\'s village list'**
  String get villageNotVerified;

  /// Shown when the villages of a district cannot be read or are not loaded.
  ///
  /// In en, this message translates to:
  /// **'The village list could not be loaded. Type your village\'s name above.'**
  String get villageListMissing;

  /// Tap hint on the weather line, which opens the profile; also shown when there is no weather.
  ///
  /// In en, this message translates to:
  /// **'Choose your district'**
  String get homeChangePlace;

  /// Heading over the national Kisan Call Centre number.
  ///
  /// In en, this message translates to:
  /// **'Free farmer helpline'**
  String get cropDoctorHelplineTitle;

  /// Button that calls the Kisan Call Centre.
  ///
  /// In en, this message translates to:
  /// **'Call the helpline'**
  String get cropDoctorCallHelpline;

  /// No description provided for @calendarDistrictNote.
  ///
  /// In en, this message translates to:
  /// **'Months for your district from the government\'s crop calendar (2018). Check with your KVK.'**
  String get calendarDistrictNote;

  /// No description provided for @calendarStateNote.
  ///
  /// In en, this message translates to:
  /// **'Usual months in your state from the government\'s crop calendar (2018). Check with your KVK.'**
  String get calendarStateNote;

  /// No description provided for @calendarNone.
  ///
  /// In en, this message translates to:
  /// **'There is no official crop calendar for your state here yet. Ask your KVK, or call the Kisan Call Centre on 1800-180-1551.'**
  String get calendarNone;

  /// No description provided for @calendarError.
  ///
  /// In en, this message translates to:
  /// **'We could not read the calendar. Please try again.'**
  String get calendarError;

  /// No description provided for @soilAdvisorMapNote.
  ///
  /// In en, this message translates to:
  /// **'Estimated from a world soil map (SoilGrids), not a test of your field. Nitrogen, phosphorus and potassium need a soil test. Crop needs are sample values.'**
  String get soilAdvisorMapNote;

  /// First sentence of an offline answer: when the data in it was saved.
  ///
  /// In en, this message translates to:
  /// **'No internet. This was saved on {when}.'**
  String chatOfflineSaved(String when);

  /// Offline answer about a price.
  ///
  /// In en, this message translates to:
  /// **'{crop} was {price} per quintal at {mandi} mandi on {day}.'**
  String chatOfflinePrice(String crop, String price, String mandi, String day);

  /// Offline answer: the government buying rate.
  ///
  /// In en, this message translates to:
  /// **'The government buys {crop} at {price} per quintal. Register at the procurement centre first.'**
  String chatOfflineGovernment(String crop, String price);

  /// Offline answer to whether to sell, when the saved price is too old for advice.
  ///
  /// In en, this message translates to:
  /// **'This price is more than a week old. Connect to the internet before you decide to sell.'**
  String get chatOfflineOldPrice;

  /// Offline answer about the nearest mandi.
  ///
  /// In en, this message translates to:
  /// **'The nearest mandi is {mandi}, {km} km away.'**
  String chatOfflineNearest(String mandi, int km);

  /// Offline answer: saved forecast for today, with rain.
  ///
  /// In en, this message translates to:
  /// **'Forecast for today: {low} to {high}°C, with rain.'**
  String chatOfflineRain(int low, int high);

  /// Offline answer: saved forecast for today, no rain.
  ///
  /// In en, this message translates to:
  /// **'Forecast for today: {low} to {high}°C, no rain.'**
  String chatOfflineDry(int low, int high);

  /// Offline answer when the question needs the internet. Example questions follow.
  ///
  /// In en, this message translates to:
  /// **'I need the internet to answer that. Without it, you can ask:'**
  String get chatOfflineCannot;

  /// Offline answer to a spoken question. Example questions follow.
  ///
  /// In en, this message translates to:
  /// **'I cannot understand speech without the internet. Type your question or tap one of these:'**
  String get chatOfflineVoice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'hi',
    'mr',
    'or',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
    case 'or':
      return AppLocalizationsOr();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
