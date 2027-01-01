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
  String reasonLow(int percent) {
    return 'ధర సాధారణ స్థాయి కంటే $percent% తక్కువగా ఉంది. ఇలాంటి తగ్గుదల తరచుగా వారంలో కోలుకుంటుంది. పంట నిలవగలిగితే కొన్ని రోజులు ఆగండి.';
  }

  @override
  String get reasonNormal =>
      'ధర సాధారణ స్థాయికి దగ్గరగా ఉంది. ఆగితే ఎక్కువ రావడానికి అవకాశం తక్కువ. అమ్మడానికి మంచి సమయం.';

  @override
  String reasonHigh(int percent) {
    return 'ధర సాధారణ స్థాయి కంటే $percent% ఎక్కువగా ఉంది. మళ్లీ తగ్గే ముందు అమ్మండి.';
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
  String get mandiListTitle => 'ఎక్కడ అమ్మాలి, ఎక్కువ చేతికి వచ్చే క్రమంలో';

  @override
  String get mandiListHint =>
      'మీ చేతికి వచ్చేది ధర నుంచి రవాణా, నిల్వ, రుసుములు తీసివేయగా మిగిలేది.';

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
  String get cropDoctorTitle => 'పంట వైద్యుడు';

  @override
  String get cropDoctorGuideTitle => 'ఆకు స్పష్టమైన ఫోటో తీయండి';

  @override
  String get cropDoctorGuideHint =>
      'కెమెరాను దగ్గరగా పట్టుకోండి. పగటి వెలుగులో ఒక జబ్బు ఆకును ఫ్రేమ్ లోపల ఉంచండి.';

  @override
  String get cropDoctorGuideSemantics =>
      'ఫ్రేమ్ మార్గదర్శి: ఒక ఆకును ఫ్రేమ్ లోపల ఉంచండి';

  @override
  String get cropDoctorTakePhoto => 'ఫోటో తీయండి';

  @override
  String get cropDoctorChooseGallery => 'గ్యాలరీ నుండి ఎంచుకోండి';

  @override
  String get cropDoctorPhotoSemantics => 'మీ ఆకు ఫోటో';

  @override
  String get cropDoctorAnalysing => 'పరిశీలిస్తోంది';

  @override
  String get cropDoctorError =>
      'ఈ ఫోటోను తనిఖీ చేయలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get cropDoctorDiseaseRiceBlast => 'వరి అగ్గి తెగులు';

  @override
  String cropDoctorConfidence(int percent) {
    return '$percent% ఖచ్చితం';
  }

  @override
  String get cropDoctorWhatToDo => 'ఏం చేయాలి';

  @override
  String get cropDoctorProductIsoprothiolane => 'ఐసోప్రోథియోలేన్ 40% EC';

  @override
  String cropDoctorSprayStep(String product, double ml) {
    final intl.NumberFormat mlNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String mlString = mlNumberFormat.format(ml);

    return '$product పిచికారీ చేయండి: ప్రతి లీటరు నీటికి $mlString మి.లీ.';
  }

  @override
  String get cropDoctorSprayTiming =>
      'గాలి, వాన లేని సాయంత్రం లేదా ఉదయాన్నే పిచికారీ చేయండి.';

  @override
  String get cropDoctorConfirmKvk => 'పిచికారీ చేసే ముందు మీ KVKని అడగండి.';

  @override
  String get cropDoctorKvkTitle => 'దగ్గరి KVK';

  @override
  String cropDoctorKvkDistance(int km) {
    return '$km కి.మీ దూరంలో';
  }

  @override
  String get cropDoctorCallKvk => 'KVKకి కాల్ చేయండి';

  @override
  String cropDoctorCallFailed(String phone) {
    return 'ఫోన్ తెరవలేకపోయాము. దయచేసి $phone కు డయల్ చేయండి.';
  }

  @override
  String get cropDoctorAskByVoice => 'వాయిస్ ద్వారా అడగండి';

  @override
  String get cropDoctorAskRiceBlast =>
      'నా పంటకు అగ్గి తెగులు వచ్చింది. ఏ మందు పిచికారీ చేయాలి?';

  @override
  String get cropDoctorCheckAnother => 'మరో ఫోటో తనిఖీ చేయండి';

  @override
  String get poolTitle => 'గ్రామ పూల్';

  @override
  String get poolIntro =>
      'ఒక ట్రక్కు నింపి మంచి ధర పొందడానికి మీ గ్రామంలోని రైతులతో చేరండి.';

  @override
  String get poolsEmptyTitle => 'ఇంకా పూల్‌లు లేవు';

  @override
  String get poolsEmptyHint => 'మీ గ్రామంలోని పూల్‌లు ఇక్కడ కనిపిస్తాయి.';

  @override
  String get poolsError => 'పూల్‌లను లోడ్ చేయడంలో ఏదో తప్పు జరిగింది.';

  @override
  String poolCardTitle(String crop, String village) {
    return '$villageలో $crop';
  }

  @override
  String poolProgress(int total, int target) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$targetString కిలోలలో $totalString';
  }

  @override
  String poolPercentFull(int percent) {
    return '$percent% నిండింది';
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

    return '$villageలో $crop పూల్: $percent శాతం నిండింది, $targetString కిలోలలో $totalString';
  }

  @override
  String poolOfferPerKg(String price) {
    return 'కొనుగోలుదారు ఆఫర్: కిలోకు $price';
  }

  @override
  String get poolNoOffer => 'ఇంకా కొనుగోలుదారు ఆఫర్ లేదు';

  @override
  String get poolJoin => 'పూల్‌లో చేరండి';

  @override
  String get poolJoinedLabel => 'చేరారు';

  @override
  String get poolFullLabel => 'పూల్ నిండింది';

  @override
  String poolJoinedSnack(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'మీరు పూల్‌కు $kgString కిలోలు జోడించారు.';
  }

  @override
  String get poolJoinFull => 'ఈ పూల్ నిండిపోయింది. ఇంకెవరూ చేరలేరు.';

  @override
  String get poolJoinAlready => 'మీరు ఇప్పటికే ఈ పూల్‌లో ఉన్నారు.';

  @override
  String get poolJoinFailed =>
      'పూల్‌లో చేరలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get poolDetailTitle => 'పూల్ వివరాలు';

  @override
  String poolRemaining(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return 'ట్రక్కు నిండడానికి ఇంకా $kgString కిలోలు కావాలి';
  }

  @override
  String get poolTruckFull => 'ట్రక్కు నిండింది';

  @override
  String get poolNoOfferHint =>
      'కొనుగోలుదారు ఆఫర్ ఇచ్చాక ప్రతి రైతు వాటా ఇక్కడ కనిపిస్తుంది.';

  @override
  String get poolMembersHeading => 'ఈ పూల్‌లోని రైతులు';

  @override
  String get poolMemberYou => 'మీరు';

  @override
  String poolMemberKg(int kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString కిలోలు';
  }

  @override
  String poolMemberShare(String amount) {
    return 'వాటా: $amount';
  }

  @override
  String get poolNotFound => 'ఈ పూల్ ఇప్పుడు అందుబాటులో లేదు.';

  @override
  String get soilAdvisorTitle => 'నేల & పంట సలహా';

  @override
  String get soilAdvisorDistrictLabel => 'మీ జిల్లా';

  @override
  String get soilAdvisorSeasonLabel => 'సీజన్';

  @override
  String get districtBargarh => 'బర్గఢ్';

  @override
  String get districtSambalpur => 'సంబల్‌పూర్';

  @override
  String get districtKoraput => 'కోరాపుట్';

  @override
  String get seasonKharif => 'ఖరీఫ్ (వర్షాకాలం)';

  @override
  String get seasonRabi => 'రబీ (శీతాకాలం)';

  @override
  String get seasonZaid => 'జైద్ (వేసవి)';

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
      'డెమో కోసం నమూనా నేల విలువలు, ఇది నేల పరీక్ష కాదు.';

  @override
  String get soilAdvisorLoading => 'నేలను చదువుతోంది';

  @override
  String get soilAdvisorBestCrops => 'మీ నేలకు ఉత్తమ పంటలు';

  @override
  String soilAdvisorSuitability(int percent) {
    return '$percent% అనుకూలం';
  }

  @override
  String get soilFactorPh => 'నేల pH';

  @override
  String get soilFactorOrganicCarbon => 'సేంద్రియ కర్బనం';

  @override
  String get soilFactorNitrogen => 'నత్రజని';

  @override
  String get soilFactorPhosphorus => 'భాస్వరం';

  @override
  String get soilFactorPotassium => 'పొటాషియం';

  @override
  String get soilReasonFitsWell => 'మీ నేల విలువలన్నీ దీనికి అనుకూలం.';

  @override
  String soilReasonLow(String factor) {
    return 'దీనికి $factor తక్కువగా ఉంది.';
  }

  @override
  String soilReasonHigh(String factor) {
    return 'దీనికి $factor ఎక్కువగా ఉంది.';
  }

  @override
  String get soilReasonTexture => 'మీ నేల స్వభావం దీనికి అంత మంచిది కాదు.';

  @override
  String get soilAdvisorNoSeason => 'ఈ సీజన్‌కు ఇంకా పంటలు జాబితా చేయలేదు.';

  @override
  String get soilAdvisorNoMatch =>
      'ఈ సీజన్‌లో ఏ పంటా ఈ నేలకు బాగా సరిపోదు. మీ KVKని సలహా అడగండి.';

  @override
  String get soilAdvisorError =>
      'నేలను చదవలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get soilAdvisorAskByVoice => 'వాయిస్ ద్వారా అడగండి';

  @override
  String soilAdvisorAskTopCrop(String crop) {
    return 'నా నేలలో ఏ పంట వేయాలి? నా నేలకు $crop సరిపోతుంది.';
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
  String get alertsTitle => 'హెచ్చరికలు';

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
  String get poolSubtitle =>
      'దగ్గరి రైతులతో పూల్‌లో చేరండి లేదా కొత్తది ప్రారంభించండి';

  @override
  String get cropDoctorSubtitle => 'పంట సమస్యలను గుర్తించి పరిష్కారాలు పొందండి';

  @override
  String get soilAdvisorSubtitle => 'ఈ సీజన్‌లో మీ నేలకు సరిపోయే పంటలు';

  @override
  String get sellBestNetTitle => 'అన్ని ఖర్చుల తర్వాత ఉత్తమ ధర';

  @override
  String sellBestNetCaption(String mandi, int km) {
    return '$mandi మండిలో, $km కి.మీ దూరంలో';
  }

  @override
  String sellBestNetSemantics(String price, String mandi, int km) {
    return 'అన్ని ఖర్చుల తర్వాత ఉత్తమ ధర: $mandi మండిలో క్వింటాల్‌కు $price రూపాయలు, $km కి.మీ దూరంలో.';
  }

  @override
  String get alertsSubtitle => 'మీ పొలానికి వాతావరణం, ధరల వార్తలు';

  @override
  String get alertsFilterAll => 'అన్నీ';

  @override
  String get alertsFilterWeather => 'వాతావరణం';

  @override
  String get alertsFilterPrice => 'ధర';

  @override
  String alertsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count గంటల క్రితం',
      one: '1 గంట క్రితం',
    );
    return '$_temp0';
  }

  @override
  String alertsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల క్రితం',
      one: 'నిన్న',
    );
    return '$_temp0';
  }

  @override
  String get alertsOpenSellSmart => 'ధరలు చూడండి';

  @override
  String get alertRainTitle => 'రేపు భారీ వర్షం వచ్చే అవకాశం';

  @override
  String get alertRainBody =>
      'కోసిన వరిని కప్పి ఉంచండి, పిచికారీని వాయిదా వేయండి.';

  @override
  String get alertPaddyTitle => 'వరి ధర స్థిరంగా ఉంది';

  @override
  String get alertPaddyBody =>
      'అమ్మడానికి మంచి వారం. రవాణా తర్వాత ఏ మండి ఎక్కువ ఇస్తుందో చూడండి.';

  @override
  String get alertHeatTitle => 'ఈ వారం మధ్యాహ్నాలు వేడిగా ఉంటాయి';

  @override
  String get alertHeatBody => 'ఉదయాన్నే లేదా సాయంత్రం మీ పంటలకు నీరు పెట్టండి.';

  @override
  String get alertWheatTitle => 'గోధుమ ధర తగ్గుతోంది';

  @override
  String get alertWheatBody =>
      'నిల్వ చేయగలిగితే, ఆగితే ఎక్కువ రావచ్చు. ముందు ధోరణిని చూడండి.';

  @override
  String alertSemantics(String kind, String time, String title, String body) {
    return '$kind హెచ్చరిక, $time. $title. $body';
  }

  @override
  String get schemesSubtitle =>
      'మీ రాష్ట్రం, పంటను ఎంచుకుని మీకు వచ్చే పథకాలు చూడండి';

  @override
  String get schemesResultTitle => 'మీకు వచ్చే అవకాశం ఉన్న పథకాలు';

  @override
  String get schemesResultHint =>
      'సమీపంలోని కామన్ సర్వీస్ సెంటర్ లేదా వ్యవసాయ కార్యాలయంలో నిర్ధారించుకోండి.';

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
  String get welcomeSpeakTitle => 'మాట్లాడండి చాలు';

  @override
  String get welcomeSpeakBody => 'మీ భాషలో ధరలు, పంటలు, పథకాల గురించి అడగండి.';

  @override
  String get welcomeSellTitle => 'ఉత్తమ ధరకు అమ్మండి';

  @override
  String get welcomeSellBody =>
      'రవాణా తర్వాత ఏ మండి మీకు ఎక్కువ ఇస్తుందో చూడండి.';

  @override
  String get welcomePoolTitle => 'కలిసి ఎదగండి';

  @override
  String get welcomePoolBody =>
      'మంచి ధర కోసం పొరుగువారితో కలిసి మీ పంటను పూల్ చేయండి.';

  @override
  String welcomePage(int page, int total) {
    return '$total లో $pageవ పేజీ';
  }

  @override
  String get welcomeNext => 'తదుపరి';

  @override
  String get welcomeSkip => 'దాటవేయండి';

  @override
  String get welcomeStart => 'ప్రారంభించండి';

  @override
  String get signInTitle => 'సైన్ ఇన్';

  @override
  String get signInSubtitle => 'మీ ఫోన్‌కు కోడ్ పంపుతాము';

  @override
  String get signInPhoneLabel => 'మొబైల్ నంబర్';

  @override
  String get signInPhoneError => '10 అంకెల మొబైల్ నంబర్ ఇవ్వండి';

  @override
  String get signInSendCode => 'కోడ్ పంపండి';

  @override
  String get signInCodeLabel => '4 అంకెల కోడ్';

  @override
  String signInCodeSent(String phone) {
    return '+91 $phone కు కోడ్ పంపాము';
  }

  @override
  String get signInDemoHint => 'డెమో మోడ్: సందేశం పంపము. 1234 ఇవ్వండి.';

  @override
  String get signInVerify => 'ధృవీకరించండి';

  @override
  String get signInCodeError => 'ఆ కోడ్ తప్పు. 1234 ఇవ్వండి.';

  @override
  String get signInChangeNumber => 'నంబర్ మార్చండి';

  @override
  String get signInGuest => 'అతిథిగా కొనసాగండి';

  @override
  String get profileTitle => 'మీ వ్యవసాయం';

  @override
  String get profileSubtitle => 'ఇది మీ పొలానికి సలహా ఇవ్వడానికి సహాయపడుతుంది';

  @override
  String get profileName => 'మీ పేరు';

  @override
  String get profileNameError => 'మీ పేరు ఇవ్వండి';

  @override
  String get profileVillage => 'గ్రామం';

  @override
  String get profileDistrict => 'జిల్లా';

  @override
  String get profileLand => 'భూమి ఎకరాల్లో';

  @override
  String get profileCrops => 'ప్రధాన పంటలు';

  @override
  String get profileSave => 'సేవ్ చేయండి';

  @override
  String get profileSkip => 'ప్రస్తుతానికి దాటవేయండి';

  @override
  String get settingsTitle => 'సెట్టింగ్‌లు';

  @override
  String get settingsSubtitle => 'భాష, ప్రొఫైల్, యాప్ వివరాలు';

  @override
  String get settingsLanguage => 'భాష';

  @override
  String get settingsProfile => 'నా వ్యవసాయ ప్రొఫైల్';

  @override
  String get settingsProfileEmpty => 'ఇంకా నింపలేదు';

  @override
  String get settingsAccount => 'ఖాతా';

  @override
  String get settingsGuest => 'అతిథి';

  @override
  String get settingsSignIn => 'సైన్ ఇన్';

  @override
  String get settingsSignOut => 'సైన్ అవుట్';

  @override
  String get settingsDemoTitle => 'డెమో మోడ్';

  @override
  String get settingsDemoBody =>
      'ఈ డెమోలో ధరలు, సమాధానాలు, వాయిస్ క్లిప్‌లు నమూనా సమాచారం.';

  @override
  String get settingsAboutTitle => 'BhoomiIQ గురించి';

  @override
  String get settingsAboutBody => 'చిన్న రైతుల కోసం వాయిస్ ఆధారిత సహాయకుడు.';

  @override
  String get poolTabMine => 'నా గ్రామం';

  @override
  String get poolTabNearby => 'దగ్గరలో';

  @override
  String get poolMineEmpty =>
      'మీ గ్రామంలో ఇంకా పూల్ లేదు. కింద ఒకటి ప్రారంభించండి.';

  @override
  String get poolNearbyEmpty => 'ప్రస్తుతం దగ్గరలో పూల్‌లు లేవు.';

  @override
  String poolDistance(int km) {
    return '$km కి.మీ దూరంలో';
  }

  @override
  String poolFarmerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రైతులు',
      one: '1 రైతు',
    );
    return '$_temp0';
  }

  @override
  String get poolExpectedSale => 'అంచనా అమ్మకం';

  @override
  String get poolBetterPrice => 'మెరుగైన ధర';

  @override
  String poolBetterPriceValue(String amount) {
    return 'మండి కంటే కిలోకు $amount ఎక్కువ';
  }

  @override
  String get poolBuyers => 'కొనుగోలుదారులు';

  @override
  String poolBuyerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count కొనుగోలుదారులు ఆసక్తిగా ఉన్నారు',
      one: '1 కొనుగోలుదారు ఆసక్తిగా ఉన్నారు',
    );
    return '$_temp0';
  }

  @override
  String get poolViewDetails => 'పూల్ వివరాలు చూడండి';

  @override
  String get poolCreate => 'కొత్త లాట్ సృష్టించండి';

  @override
  String get poolCreateTitle => 'మీ గ్రామంలో పూల్ ప్రారంభించండి';

  @override
  String get poolCreateHint =>
      'ఒక పంటను ఎంచుకుని మీ దగ్గర ఎంత ఉందో చెప్పండి. అది మొదటి లాట్, పొరుగువారు అందులో చేరవచ్చు.';

  @override
  String get poolCreateQuantityLabel => 'మీ లాట్';

  @override
  String poolCreateQuantityError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '1 నుండి $maxString కిలోల మధ్య పూర్ణ సంఖ్య ఇవ్వండి.';
  }

  @override
  String get poolKgUnit => 'కిలోలు';

  @override
  String get poolCreateStart => 'పూల్ ప్రారంభించండి';

  @override
  String poolCreatedSnack(String crop) {
    return 'మీ $crop పూల్ ప్రారంభమైంది.';
  }

  @override
  String get poolCreateFailed =>
      'పూల్ ప్రారంభించలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get poolDemoNote =>
      'డెమో మోడ్: పూల్‌లు, కొనుగోలుదారులు, ధరలు నమూనా సమాచారం.';

  @override
  String get cropDoctorResultLabel => 'ఉండే అవకాశమున్న సమస్య';

  @override
  String get cropDoctorDemoNote =>
      'డెమో మోడ్: ప్రతి ఫోటోకు ఈ నమూనా ఫలితమే వస్తుంది.';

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
  String get schemeKaliaName => 'సీఎం-కిసాన్ (ఒడిశా)';

  @override
  String get schemeKaliaBenefit =>
      'చిన్న, సన్నకారు రైతులకు ఏటా ₹4,000, రెండు విడతల్లో మీ బ్యాంకు ఖాతాకు. పీఎం-కిసాన్‌తో కలిపి ఏటా ₹10,000 వరకు.';

  @override
  String get schemeKaliaAbout =>
      'కాలియా స్థానంలో వచ్చిన ఒడిశా రాష్ట్ర పథకం. ఇది చిన్న, సన్నకారు రైతుల సాగు ఖర్చులకు సహాయం చేస్తుంది.';

  @override
  String get schemeKaliaApply =>
      'కృషక్ ఒడిశా పోర్టల్‌లో నమోదు చేసుకోండి, తర్వాత cmkisan.odisha.gov.in లో లేదా బ్లాక్ వ్యవసాయ కార్యాలయంలో దరఖాస్తు చేయండి. ఆధార్, బ్యాంకు పాస్‌బుక్ సిద్ధంగా ఉంచండి. హెల్ప్‌లైన్: 155333.';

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
  String get cropDoctorDiseaseBrownSpot => 'గోధుమ రంగు మచ్చ తెగులు';

  @override
  String get cropDoctorDiseaseLeafBlight => 'బ్యాక్టీరియా ఆకు ఎండు తెగులు';

  @override
  String get cropDoctorHealthy => 'ఆకు ఆరోగ్యంగా కనిపిస్తోంది';

  @override
  String get cropDoctorUnknown => 'ఈ ఫోటో నుండి స్పష్టంగా తెలియడం లేదు';

  @override
  String get cropDoctorResultPlainLabel => 'ఫలితం';

  @override
  String get cropDoctorAiNote =>
      'వరి ఆకు ఒక ఫోటో చూసి AI దీన్ని పరిశీలించింది. ఇది తప్పు కూడా కావచ్చు.';

  @override
  String get cropDoctorRetakeStep =>
      'పగటి వెలుగులో మరో ఫోటో తీయండి, ఫ్రేమ్‌లో వరి ఆకు ఒక్కటి పూర్తిగా ఉండాలి.';

  @override
  String get cropDoctorStillSickStep =>
      'పంట అనారోగ్యంగా కనిపిస్తే KVKకి ఆకును చూపించండి. ఊహతో పిచికారీ చేయవద్దు.';

  @override
  String get cropDoctorHealthyStep =>
      'పిచికారీ అవసరం లేదు. కొన్ని రోజులకు ఒకసారి ఆకులను చూస్తూ ఉండండి.';

  @override
  String get cropDoctorAskKvkStep =>
      'ఏదైనా పిచికారీ చేసే ముందు ఏ మందు, ఎంత వాడాలో KVKని అడగండి.';

  @override
  String get cropDoctorAskBrownSpot =>
      'నా వరిలో గోధుమ రంగు మచ్చ తెగులు ఉంది. నేను ఏమి చేయాలి?';

  @override
  String get cropDoctorAskLeafBlight =>
      'నా వరిలో బ్యాక్టీరియా ఆకు ఎండు తెగులు ఉంది. నేను ఏమి చేయాలి?';

  @override
  String get cropDoctorAskHealthy => 'నా వరిని తెగుళ్లు లేకుండా ఎలా ఉంచాలి?';

  @override
  String get cropDoctorAskUnknown =>
      'నా వరి ఆకులు అనారోగ్యంగా కనిపిస్తున్నాయి. నేను ఏమి చేయాలి?';

  @override
  String get chatNotHeard =>
      'నాకు వినిపించలేదు. మైక్ నొక్కి ఫోన్ దగ్గర మళ్లీ మాట్లాడండి.';

  @override
  String get chatMicBlocked =>
      'మైక్ అనుమతి లేదు. ఫోన్ సెట్టింగ్స్‌లో అనుమతించండి, లేదా మీ ప్రశ్నను టైప్ చేయండి.';

  @override
  String get chatVoiceDown =>
      'ఇప్పుడు వాయిస్ పని చేయడం లేదు. దయచేసి మీ ప్రశ్నను టైప్ చేయండి.';

  @override
  String chatNoVoice(String language) {
    return 'ఈ ఫోన్‌లో $language స్వరం లేదు, కాబట్టి సమాధానం వచనంగానే ఉంటుంది.';
  }

  @override
  String get chatTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get chatOpenSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get chatCallWhatsApp => 'వాట్సాప్‌లో కాల్ చేయండి';

  @override
  String get chatCallWhatsAppFailed =>
      'వాట్సాప్ తెరవలేకపోయాం. అది ఫోన్‌లో ఉందో లేదో చూడండి.';

  @override
  String get micTapToStop => 'ఆపడానికి నొక్కండి';

  @override
  String get chatOffline =>
      'కనెక్షన్ లేదు. ఇంటర్నెట్ చూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get micRecording => 'వింటున్నాను. చెప్పడం అయ్యాక నొక్కండి.';

  @override
  String get alertsEmpty =>
      'ఇప్పుడు హెచ్చరికలు లేవు. వాతావరణం బాగుంది, ధరలు స్థిరంగా ఉన్నాయి.';

  @override
  String get alertsFilterEmpty => 'ఇప్పుడు ఇక్కడ ఏమీ లేదు.';

  @override
  String get alertsError => 'హెచ్చరికలు లోడ్ కాలేదు.';

  @override
  String get serverSampleNote =>
      'చూపిస్తున్న ధరలు, పూల్స్, నేల విలువలు నమూనా సమాచారం.';

  @override
  String get settingsServerTitle => 'సర్వర్';

  @override
  String get settingsServerLive =>
      'కనెక్ట్ అయింది. ధరలు, పూల్స్, సమాధానాలు సర్వర్ నుండి వస్తున్నాయి.';

  @override
  String get settingsServerSample =>
      'కనెక్ట్ అయింది. సర్వర్ నమూనా సమాచారం చూపిస్తోంది.';

  @override
  String get settingsServerOffline => 'కనెక్ట్ కాలేదు. మళ్లీ ప్రయత్నిస్తోంది.';

  @override
  String get settingsServerChecking => 'కనెక్ట్ అవుతోంది';

  @override
  String get skyClear => 'నిర్మలం';

  @override
  String get skyCloudy => 'మేఘావృతం';

  @override
  String get skyFog => 'పొగమంచు';

  @override
  String get skyRain => 'వర్షం';

  @override
  String get skyStorm => 'ఉరుములతో వర్షం';

  @override
  String homeWeatherNow(int temp, String sky, String place) {
    return '$temp°C, $sky · $place';
  }

  @override
  String get sellPoolCrop => 'ఈ పంటను పొరుగువారితో పూల్ చేయండి';

  @override
  String get schemeDetailDocuments => 'సిద్ధంగా ఉంచుకోవాల్సిన పత్రాలు';

  @override
  String get schemeDocumentsHint =>
      'ప్రతి పత్రం మీ దగ్గర ఉన్నప్పుడు దాన్ని నొక్కండి.';

  @override
  String get schemeDocAadhaar => 'ఆధార్ కార్డు';

  @override
  String get schemeDocBank => 'ఖాతా నంబర్ ఉన్న బ్యాంకు పాస్‌బుక్';

  @override
  String get schemeDocLand => 'భూమి రికార్డు (ఖాతా లేదా పట్టా)';

  @override
  String get schemeDocPhoto => 'పాస్‌పోర్ట్ సైజు ఫోటో';

  @override
  String get schemeDocMobile => 'ఆధార్‌కు లింక్ అయిన మొబైల్ నంబర్';

  @override
  String get schemeDocSowing => 'విత్తిన రుజువు, మీ పంట వివరాలతో';

  @override
  String get schemeShare => 'ఈ పథకాన్ని షేర్ చేయండి';

  @override
  String schemeShareMessage(
    String name,
    String benefit,
    String apply,
    String documents,
  ) {
    return '$name\n\nమీకు లభించేది: $benefit\n\nఎలా దరఖాస్తు చేయాలి: $apply\n\nసిద్ధంగా ఉంచండి: $documents\n\nBhoomiIQ నుండి పంపబడింది. దరఖాస్తు చేసే ముందు ప్రస్తుత నియమాలు సరిచూసుకోండి.';
  }

  @override
  String get schemeShareFailed =>
      'షేరింగ్ తెరవలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get homeTodayTitle => 'ఈ రోజు మీకు';

  @override
  String homeTodayAlert(String title) {
    return 'హెచ్చరిక: $title';
  }

  @override
  String homeTodayScheme(String name) {
    return 'పథకం: $name';
  }

  @override
  String get schemesAskByVoice => 'వాయిస్ ద్వారా అడగండి';

  @override
  String get schemesAskQuestion => 'నాకు ఏ ప్రభుత్వ పథకాలు లభిస్తాయి?';

  @override
  String get schemePmKisanAskQuestion => 'PM-KISAN కోసం ఎలా దరఖాస్తు చేయాలి?';

  @override
  String offlineNotice(String when) {
    return 'ఆఫ్‌లైన్. $when న సేవ్ చేసినది చూపిస్తోంది.';
  }

  @override
  String get offlineSavedPrices => 'ఆఫ్‌లైన్, సేవ్ చేసిన ధరలు';

  @override
  String get settingsOfflineTitle => 'డెమో: ఇంటర్నెట్ లేనట్లు నటించండి';

  @override
  String get settingsOfflineOff => 'ఆఫ్. ధరలు, పథకాలు ఎప్పటిలా లోడ్ అవుతాయి.';

  @override
  String get settingsOfflineOn =>
      'ఆన్. ధరలు, పథకాలు చివరిగా సేవ్ చేసినవి చూపిస్తాయి.';

  @override
  String get settingsTurnOn => 'ఆన్ చేయండి';

  @override
  String get settingsTurnOff => 'ఆఫ్ చేయండి';

  @override
  String get calendarTitle => 'పంట క్యాలెండర్';

  @override
  String get calendarSubtitle => 'మీ పొలంలో నెల వారీగా ఏం చేయాలి';

  @override
  String calendarSow(String crop) {
    return '$crop విత్తండి';
  }

  @override
  String calendarCare(String crop) {
    return '$cropకు నీరు, ఎరువు ఇవ్వండి';
  }

  @override
  String calendarHarvest(String crop) {
    return '$crop కోత కోయండి';
  }

  @override
  String get calendarNow => 'ఈ నెల';

  @override
  String get calendarSoon => 'వచ్చే నెల';

  @override
  String get calendarLater => 'తర్వాత';

  @override
  String calendarMonths(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String calendarEntrySemantics(String title, String status, String months) {
    return '$title. $status. $months';
  }

  @override
  String get calendarDemoNote =>
      'డెమో కోసం నమూనా సీజన్లు. అసలు తేదీలు మీ జిల్లా, వర్షాకాలాన్ని బట్టి మారతాయి.';

  @override
  String get alertsFilterCalendar => 'క్యాలెండర్';

  @override
  String get alertsOpenCalendar => 'పంట క్యాలెండర్ తెరవండి';

  @override
  String homeTodayCalendar(String task) {
    return 'పంట క్యాలెండర్: $task';
  }

  @override
  String get netLotLabel => 'అమ్మే పరిమాణం';

  @override
  String netLotQuintals(int quintals) {
    return '$quintals క్వింటాళ్లు';
  }

  @override
  String netLotTotal(int quintals, String amount) {
    return '$quintals క్వింటాళ్లకు మీ చేతికి సుమారు $amount వస్తుంది';
  }

  @override
  String get netRowPrice => 'ధర';

  @override
  String netRowTransport(int km) {
    return 'రవాణా, $km కి.మీ';
  }

  @override
  String get netRowStorage => 'నిల్వ';

  @override
  String get netRowFees => 'రుసుములు';

  @override
  String get netRowNet => 'మీ చేతికి';

  @override
  String get netPerQuintal => 'క్వింటాలుకు రూపాయలు';

  @override
  String get mspOptionName => 'ప్రభుత్వ కొనుగోలు (ఎంఎస్‌పి)';

  @override
  String get mspNote =>
      'ప్రభుత్వ ధర, MSP కలిపి. ముందుగా కేంద్రంలో నమోదు చేసుకోండి. చెల్లింపుకు కొన్ని రోజులు పట్టవచ్చు.';

  @override
  String mspRowSummary(int rank, String net, int km) {
    return 'ర్యాంక్ $rank: ప్రభుత్వ కొనుగోలు, మీ చేతికి క్వింటాలుకు $net రూపాయలు, $km కి.మీ దూరం';
  }

  @override
  String sellBestMspCaption(int km) {
    return 'ప్రభుత్వ కొనుగోలు కేంద్రంలో, $km కి.మీ దూరం';
  }

  @override
  String sellBestMspSemantics(String price, int km) {
    return 'అన్ని ఖర్చుల తర్వాత ఉత్తమ ధర: ప్రభుత్వ కొనుగోలు కేంద్రంలో క్వింటాలుకు $price రూపాయలు, $km కి.మీ దూరంలో.';
  }

  @override
  String forecastTitle(int days) {
    return 'రాబోయే $days రోజుల్లో ధర';
  }

  @override
  String forecastExpected(String price) {
    return 'అంచనా: $price';
  }

  @override
  String forecastRange(String low, String high) {
    return '$low నుంచి $high మధ్య ఉండే అవకాశం';
  }

  @override
  String get forecastWait =>
      'ఆగండి: పంట నిల్వ ఖర్చు కంటే ఎక్కువగా ధర పెరిగే అవకాశం ఉంది.';

  @override
  String get forecastSellNow =>
      'ఇప్పుడే అమ్మండి: ఆగితే లాభం తక్కువ, లేదా ధర తగ్గవచ్చు.';

  @override
  String get forecastNote =>
      'ఇటీవలి ధరల నుంచి లెక్కించిన సుమారు పరిధి. ఇది హామీ కాదు.';

  @override
  String forecastSemantics(
    int days,
    String price,
    String low,
    String high,
    String advice,
  ) {
    return 'రాబోయే $days రోజుల్లో ధర: అంచనా $price రూపాయలు, $low నుంచి $high రూపాయల మధ్య. $advice';
  }

  @override
  String get poolSavingsTitle => 'రవాణా: ఒంటరిగా లేదా కలిసి';

  @override
  String poolSavingsAlone(String amount) {
    return 'ప్రతి రైతు ఒంటరిగా: మొత్తం $amount';
  }

  @override
  String poolSavingsShared(String amount) {
    return 'ఒక ఉమ్మడి ట్రక్: $amount';
  }

  @override
  String poolSavingsSaved(String amount) {
    return 'కలిసి ఉంటే మీరు $amount ఆదా చేస్తారు';
  }

  @override
  String get poolSavingsEveryone =>
      'ప్రతి రైతుకు ఒంటరిగా వెళ్లడం కంటే ఖర్చు తక్కువ.';

  @override
  String get poolSavingsNotEveryone =>
      'కొందరు రైతులు ఒంటరిగా వెళ్లడం కంటే ఎక్కువ చెల్లించాల్సి వస్తుంది. చేరే ముందు అడగండి.';

  @override
  String get poolSavingsNote =>
      'ట్రక్ ఖర్చు బరువు ప్రకారం పంచుతారు, ట్రక్ నిండినట్టుగా.';

  @override
  String poolMemberTruck(String share, String alone) {
    return 'ట్రక్: $share (ఒంటరిగా $alone)';
  }

  @override
  String get cropDoctorConfHigh => 'నమ్మకం ఎక్కువ';

  @override
  String get cropDoctorConfMedium => 'కొంత నమ్మకం';

  @override
  String get cropDoctorConfLow => 'నమ్మకం తక్కువ';

  @override
  String get cropDoctorLowTitle => 'ఈ ఫోటో గురించి నాకు నమ్మకం లేదు';

  @override
  String get cropDoctorLowBody =>
      'ఇప్పుడే స్ప్రే చేయకండి. స్పష్టమైన ఫోటో తీయండి, లేదా KVK నిపుణుడిని అడగండి.';

  @override
  String get cropDoctorRetakePhoto => 'ఫోటో మళ్లీ తీయండి';

  @override
  String get cropDoctorAskKvk => 'KVK ని అడగండి';

  @override
  String get demoTitle => 'రైతు కథ';

  @override
  String get demoSubtitle => '10 క్వింటాళ్ల వరి, ప్రశ్న నుంచి ఏమి చేయాలో వరకు';

  @override
  String get demoStepAsk => '1. వాయిస్‌తో అడగండి';

  @override
  String get demoQuestion => 'నా దగ్గర 10 క్వింటాళ్ల వరి ఉంది. ఎక్కడ అమ్మాలి?';

  @override
  String get demoAskButton => 'దీన్ని వాయిస్‌తో అడగండి';

  @override
  String get demoStepSell => '2. ఎక్కడ అమ్మాలి';

  @override
  String demoPlaceMsp(int km) {
    return 'ప్రభుత్వ కొనుగోలు కేంద్రం, $km కి.మీ దూరం';
  }

  @override
  String demoPlaceMandi(String name, int km) {
    return '$name మండి, $km కి.మీ దూరం';
  }

  @override
  String demoSellLine(String place, String amount) {
    return 'ఉత్తమం: $place. 10 క్వింటాళ్లకు మీ చేతికి సుమారు $amount వస్తుంది.';
  }

  @override
  String demoSellExtra(String extra) {
    return 'ఇది ఉత్తమ మండి కంటే $extra ఎక్కువ.';
  }

  @override
  String get demoStepOutlook => '3. వచ్చే వారం ధర';

  @override
  String get demoOutlookFixed =>
      'ప్రభుత్వ కొనుగోలు ధర స్థిరం, కాబట్టి ఆగినా అక్కడ లాభం లేదు.';

  @override
  String get demoStepPool => '4. ట్రక్ పంచుకోండి';

  @override
  String demoPoolLine(
    String village,
    String shared,
    String alone,
    String saving,
  ) {
    return '$village లో మీ లాట్‌కు ఉమ్మడి ట్రక్‌లో $shared అవుతుంది, ఒంటరిగా $alone కాదు. మీరు $saving ఆదా చేస్తారు.';
  }

  @override
  String get demoPoolNone => 'ప్రస్తుతం మీ గ్రామంలో వరి పూల్ ఏదీ తెరిచి లేదు.';

  @override
  String get demoOpenPool => 'పూల్ తెరవండి';

  @override
  String get demoOpenSell => 'అన్ని ఎంపికలు చూడండి';

  @override
  String get demoStepFinal => '5. ఏమి చేయాలి';

  @override
  String demoFinalNow(String place, String amount) {
    return '10 క్వింటాళ్లు ఇప్పుడే అమ్మండి: $place. మీ చేతికి సుమారు $amount వస్తుంది.';
  }

  @override
  String demoFinalWait(String place, String expected) {
    return 'సుమారు ఒక వారం ఆగి, తర్వాత 10 క్వింటాళ్లు అమ్మండి: $place. ధర $expected దగ్గర ఉంటుందని అంచనా.';
  }

  @override
  String demoFinalPool(String saving) {
    return 'మీ లాట్‌ను ఉమ్మడి ట్రక్‌లో పంపి రవాణాలో $saving ఆదా చేయండి.';
  }

  @override
  String get demoRetry =>
      'కథను లోడ్ చేయలేకపోయాం. ఇంటర్నెట్ చూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get settingsDemoStoryTitle => 'రైతు కథ';

  @override
  String get settingsDemoStoryBody =>
      '10 క్వింటాళ్ల వరి, ప్రశ్న నుంచి జవాబు వరకు చూడండి';

  @override
  String get livePricesTitle => 'నేటి మండి ధరలు';

  @override
  String get livePricesSubtitle =>
      'ప్రభుత్వ అగ్మార్క్‌నెట్ సమాచారం, క్వింటాలుకు రూపాయలు';

  @override
  String get livePricesAll => 'అన్ని పంటలు';

  @override
  String get livePricesMin => 'అత్యల్ప';

  @override
  String get livePricesMax => 'అత్యధిక';

  @override
  String get livePricesModal => 'సాధారణ';

  @override
  String get livePricesEmpty => 'ఈ పంటకు నేడు ధరలు లేవు.';

  @override
  String get livePricesError => 'ధరలను లోడ్ చేయలేకపోయాం.';

  @override
  String homeLatestPrice(String day, String crop) {
    return 'తాజా ధర ($day) · $crop';
  }

  @override
  String homeLatestPriceSemantics(
    String crop,
    String day,
    String price,
    String mandi,
    String verdict,
  ) {
    return '$crop తాజా ధర, $day: $mandi మండిలో క్వింటాల్‌కు $price రూపాయలు. $verdict. స్మార్ట్ అమ్మకం తెరుస్తుంది.';
  }

  @override
  String pricesFromDay(String day) {
    return '$day నాటి ధరలు, మండి నుంచి వచ్చిన తాజావి.';
  }

  @override
  String get cropTomato => 'టమాట';

  @override
  String get cropOnion => 'ఉల్లిపాయ';

  @override
  String get sellBestMspNearCaption => 'మీ ప్రభుత్వ కొనుగోలు కేంద్రంలో';

  @override
  String sellBestMspNearSemantics(String price) {
    return 'ఉత్తమ ధర: మీ ప్రభుత్వ కొనుగోలు కేంద్రంలో క్వింటాల్‌కు $price రూపాయలు.';
  }

  @override
  String mspNearRowSummary(int rank, String net) {
    return 'ర్యాంక్ $rank: ప్రభుత్వ కొనుగోలు, మీ చేతికి క్వింటాల్‌కు $net రూపాయలు';
  }

  @override
  String homeGovernmentRate(String crop) {
    return 'ప్రభుత్వ ధర · $crop';
  }

  @override
  String get transportEstimateNote => 'దూరాలు, రవాణా ఖర్చులు అంచనాలు.';

  @override
  String get profileState => 'రాష్ట్రం';

  @override
  String get profileDistrictError => 'మీ జిల్లాను కూడా ఎంచుకోండి';

  @override
  String get profileSearch => 'వెతకండి';

  @override
  String get profileSearchEmpty => 'ఏమీ దొరకలేదు. వేరే స్పెల్లింగ్‌తో వెతకండి.';

  @override
  String villageUseTyped(String name) {
    return '“$name” వాడండి';
  }

  @override
  String get villageNotVerified =>
      'ధృవీకరించలేదు: ప్రభుత్వ గ్రామాల జాబితాలో లేదు';

  @override
  String get villageListMissing =>
      'గ్రామాల జాబితా తెరుచుకోలేదు. పైన మీ గ్రామం పేరు రాయండి.';

  @override
  String get homeChangePlace => 'మీ జిల్లాను ఎంచుకోండి';

  @override
  String get cropDoctorHelplineTitle => 'రైతుల ఉచిత హెల్ప్‌లైన్';

  @override
  String get cropDoctorCallHelpline => 'హెల్ప్‌లైన్‌కు కాల్ చేయండి';

  @override
  String get calendarDistrictNote =>
      'ప్రభుత్వ పంట క్యాలెండర్ (2018) ప్రకారం మీ జిల్లా నెలలు. మీ KVKని అడిగి నిర్ధారించుకోండి.';

  @override
  String get calendarStateNote =>
      'ప్రభుత్వ పంట క్యాలెండర్ (2018) ప్రకారం మీ రాష్ట్రంలో సాధారణ నెలలు. మీ KVKని అడిగి నిర్ధారించుకోండి.';

  @override
  String get calendarNone =>
      'మీ రాష్ట్రానికి అధికారిక పంట క్యాలెండర్ ఇంకా ఇక్కడ లేదు. మీ KVKని అడగండి, లేదా కిసాన్ కాల్ సెంటర్ 1800-180-1551కి ఫోన్ చేయండి.';

  @override
  String get calendarError =>
      'క్యాలెండర్‌ను చదవలేకపోయాం. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get soilAdvisorMapNote =>
      'ప్రపంచ నేల పటం (SoilGrids) నుండి అంచనా, మీ పొలం పరీక్ష కాదు. నత్రజని, భాస్వరం, పొటాష్ కోసం నేల పరీక్ష అవసరం. పంటల అవసరాల విలువలు నమూనావి.';

  @override
  String chatOfflineSaved(String when) {
    return 'ఇంటర్నెట్ లేదు. ఈ సమాచారం $when న సేవ్ చేయబడింది.';
  }

  @override
  String chatOfflinePrice(String crop, String price, String mandi, String day) {
    return '$day న $mandi మండిలో $crop ధర క్వింటాల్‌కు $price.';
  }

  @override
  String chatOfflineGovernment(String crop, String price) {
    return 'ప్రభుత్వం $cropను క్వింటాల్‌కు $price చొప్పున కొంటుంది. ముందుగా కొనుగోలు కేంద్రంలో నమోదు చేసుకోండి.';
  }

  @override
  String get chatOfflineOldPrice =>
      'ఈ ధర వారం కంటే పాతది. అమ్మాలని నిర్ణయించే ముందు ఇంటర్నెట్‌కు కనెక్ట్ అవ్వండి.';

  @override
  String chatOfflineNearest(String mandi, int km) {
    return 'దగ్గరి మండి $mandi, $km కి.మీ. దూరంలో ఉంది.';
  }

  @override
  String chatOfflineRain(int low, int high) {
    return 'ఈ రోజు అంచనా: $low నుండి $high°C, వర్షంతో.';
  }

  @override
  String chatOfflineDry(int low, int high) {
    return 'ఈ రోజు అంచనా: $low నుండి $high°C, వర్షం లేదు.';
  }

  @override
  String get chatOfflineCannot =>
      'దీనికి సమాధానం ఇవ్వడానికి ఇంటర్నెట్ కావాలి. ఇంటర్నెట్ లేకుండా ఇవి అడగవచ్చు:';

  @override
  String get chatOfflineVoice =>
      'ఇంటర్నెట్ లేకుండా నేను మాటలను అర్థం చేసుకోలేను. ప్రశ్న టైప్ చేయండి లేదా వీటిలో ఒకటి నొక్కండి:';
}
