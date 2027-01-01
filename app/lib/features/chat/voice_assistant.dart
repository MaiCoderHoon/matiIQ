import 'dart:async';
import 'dart:typed_data';

import '../../core/app_language.dart';
import '../sell_smart/mandi_repository.dart' show Crop;

/// What the assistant says back.
class VoiceAnswer {
  const VoiceAnswer({
    required this.text,
    this.clipAsset,
    this.suggestions = const [],
    this.verdictCrop,
    this.heard,
    this.readAloudIn,
  });

  final String text;

  /// The words heard in a recorded question, or null for a typed one.
  final String? heard;

  /// Set when the phone should read [text] aloud in this language, because
  /// there is no [clipAsset].
  final AppLanguage? readAloudIn;

  /// Asset path of the pre-recorded clip, or null when the answer is text only.
  final String? clipAsset;

  /// Questions the user can tap next. Set on the "try one of these" reply.
  final List<String> suggestions;

  /// Set when the answer is about selling this crop: the chat shows its
  /// verdict card under the answer, with a button to the mandi list.
  final Crop? verdictCrop;
}

/// Why a question got no answer. The chat has words for each.
enum VoiceProblem {
  failed,

  /// The server cannot be reached.
  offline,

  /// The recording had no words in it.
  notHeard,

  /// The farmer did not allow the microphone.
  micBlocked,

  /// The server cannot turn speech into text at the moment. Typing works.
  voiceDown,
}

class VoiceException implements Exception {
  const VoiceException(this.problem);

  final VoiceProblem problem;

  @override
  String toString() => 'VoiceException(${problem.name})';
}

/// The single source of assistant answers. The demo uses
/// [ScriptedVoiceAssistant]; with a backend it is `ApiVoiceAssistant`.
abstract interface class VoiceAssistant {
  /// Questions the scripted set can answer, in [language]. Shown as chips and
  /// used as the "heard" question when the mic is tapped.
  List<String> exampleQuestions(AppLanguage language);

  Future<VoiceAnswer> ask(String question, AppLanguage language);
}

/// An assistant that can also listen to a recorded question.
abstract interface class SpokenAssistant implements VoiceAssistant {
  /// Answers the question spoken in [wav]. The answer says what was heard.
  /// Throws [VoiceException].
  Future<VoiceAnswer> askAloud(Uint8List wav, AppLanguage language);
}

/// One scripted question with its keywords and its answer in every language.
class _Entry {
  const _Entry({
    required this.id,
    required this.keywords,
    required this.questions,
    required this.answers,
    this.verdictCrop,
    this.mustMatchOneOf = const [],
  });

  /// Also the clip file stem: `assets/audio/<id>_<language code>.wav`.
  final String id;

  /// The crop whose verdict card goes under this answer, if any.
  final Crop? verdictCrop;

  /// Latin keywords match whole words; keywords in other scripts match
  /// anywhere in the text, so Hindi stems like `बेच` cover `बेचूं` and `बेचना`.
  /// Written in normalised form (see [_normalise]).
  final List<String> keywords;

  /// When not empty, the text must contain at least one of these keywords or
  /// the entry is skipped, however many of its other keywords match. Keeps an
  /// answer about one disease from catching a loose question about spraying
  /// another crop.
  final List<String> mustMatchOneOf;

  /// The question shown as a chip and "heard" by the mic. Empty for an answer
  /// that is only reached by hand-off, such as Crop Doctor's "Ask by voice":
  /// the keywords find it, but it is never offered, so the demo's example
  /// questions stay as they are.
  final Map<AppLanguage, String> questions;
  final Map<AppLanguage, String> answers;

  /// The language this entry answers [language] in: [language] itself when it
  /// has a scripted answer, otherwise English. The text and the audio clip
  /// always come from the same language.
  AppLanguage _answeredIn(AppLanguage language) =>
      answers.containsKey(language) ? language : AppLanguage.english;

  String questionFor(AppLanguage language) =>
      questions[language] ?? questions[AppLanguage.english]!;

  String answerFor(AppLanguage language) => answers[_answeredIn(language)]!;

  String clipAsset(AppLanguage language) =>
      'assets/audio/${id}_${_answeredIn(language).code}.wav';
}

// Sample answers for the demo. The prices are not real market data.
const _entries = <_Entry>[
  _Entry(
    id: 'paddy_price',
    verdictCrop: Crop.paddy,
    keywords: [
      'price', 'prices', 'rate', 'rates', 'cost', 'paddy', 'rice', 'mandi',
      'bhav', 'bhaav', 'dhan', //
      'भाव', 'कीमत', 'दाम', 'रेट', 'धान', 'मंडी', 'मण्डी', //
      'ଦାମ', 'ଧାନ', 'ମଣ୍ଡି',
    ],
    questions: {
      AppLanguage.english: 'What is the price of paddy today?',
      AppLanguage.hindi: 'आज धान का भाव क्या है?',
      AppLanguage.odia: 'ଆଜି ଧାନର ଦାମ କେତେ?',
    },
    answers: {
      AppLanguage.english:
          'Paddy is ₹2,090 per quintal today at Bargarh mandi, 42 km away. '
          'That is the best price near you this week.',
      AppLanguage.hindi:
          'आपके क्षेत्र में आज धान का सबसे अच्छा भाव ₹2,090 प्रति क्विंटल है, '
          'बरगढ़ मंडी में।',
    },
  ),
  _Entry(
    id: 'sell_or_wait',
    verdictCrop: Crop.paddy,
    keywords: [
      'sell', 'selling', 'wait', 'waiting', 'hold', 'now', 'later', //
      'बेच', 'बिक्री', 'रुक', 'रोक', 'कब', 'अभी', 'इंतजार', //
      'ବିକି', 'ବିକ୍ରି', 'ଅପେକ୍ଷା', 'ଏବେ',
    ],
    questions: {
      AppLanguage.english: 'Should I sell my paddy now?',
      AppLanguage.hindi: 'क्या मुझे अभी धान बेचना चाहिए?',
      AppLanguage.odia: 'ମୁଁ ଏବେ ମୋ ଧାନ ବିକିବା ଉଚିତ କି?',
    },
    answers: {
      AppLanguage.english:
          'Sell now. The price is steady at ₹2,090 and rain is likely this '
          'weekend, so waiting puts your harvest at risk.',
      AppLanguage.hindi:
          'अभी बेचें। भाव ₹2,090 पर स्थिर है और इस सप्ताहांत बारिश की संभावना '
          'है, इसलिए रुकने से आपकी फसल को खतरा है।',
    },
  ),
  _Entry(
    id: 'yellow_leaves',
    keywords: [
      'yellow', 'yellowing', 'leaf', 'leaves', 'disease', 'diseases', 'spot',
      'spots', 'pest', 'pests', 'sick', 'blast', 'dying', //
      'पीले', 'पीला', 'पत्ते', 'पत्ती', 'बीमारी', 'रोग', 'कीट', 'धब्बे', 'सूख', //
      'ପତ୍ର', 'ହଳଦିଆ', 'ରୋଗ',
    ],
    questions: {
      AppLanguage.english: 'Why are my paddy leaves turning yellow?',
      AppLanguage.hindi: 'धान के पत्ते पीले क्यों हो रहे हैं?',
      AppLanguage.odia: 'ମୋ ଧାନ ପତ୍ର କାହିଁକି ହଳଦିଆ ପଡ଼ୁଛି?',
    },
    answers: {
      AppLanguage.english:
          'Yellow leaves in paddy are often a sign of nitrogen shortage or '
          'blast disease. Look for brown, diamond-shaped spots. If you see '
          'them, call your nearest KVK before spraying.',
      AppLanguage.hindi:
          'धान के पत्ते पीले होना अक्सर नाइट्रोजन की कमी या ब्लास्ट रोग का '
          'संकेत है। भूरे, हीरे जैसे धब्बे देखें। धब्बे दिखें तो छिड़काव से पहले '
          'अपने नज़दीकी कृषि विज्ञान केंद्र (KVK) से बात करें।',
    },
  ),
  // The answer to the question Crop Doctor types for a rice blast result. Its
  // dosage is the one on the Crop Doctor result; a test keeps them equal.
  _Entry(
    id: 'blast_spray',
    mustMatchOneOf: ['blast', 'ब्लास्ट'],
    keywords: [
      'spray', 'sprays', 'spraying', 'medicine', 'medicines', 'fungicide',
      'dose', 'dosage', 'blast', //
      'ब्लास्ट', 'दवा', 'स्प्रे', 'छिडक', 'खुराक',
    ],
    questions: {},
    answers: {
      AppLanguage.english:
          'For rice blast, spray Isoprothiolane 40% EC, 1.5 ml in every litre '
          'of water. Spray in the evening or early morning, and not before '
          'rain. Check with your nearest KVK before you spray.',
      AppLanguage.hindi:
          'ब्लास्ट रोग के लिए आइसोप्रोथियोलेन 40% EC दवा हर लीटर पानी में 1.5 '
          'मिली मिलाकर छिड़कें। शाम को या सुबह जल्दी छिड़काव करें, बारिश से '
          'पहले नहीं। छिड़काव से पहले अपने नज़दीकी KVK से पूछ लें।',
    },
  ),
  // The answer to the question Soil Advisor types. It does not name a crop, so
  // one answer serves every result. Needs the word soil, so a loose question
  // about a crop stays with the other entries.
  _Entry(
    id: 'soil_crop',
    mustMatchOneOf: ['soil', 'मिट्टी', 'मिटटी'],
    keywords: [
      'soil', 'crop', 'crops', 'grow', 'sow', 'sowing', 'suit', 'suits', //
      'suitable', 'मिट्टी', 'मिटटी', 'फसल', 'उगा', 'बुवाई',
    ],
    questions: {},
    answers: {
      AppLanguage.english:
          'Pick a crop that suits your soil and the season. Soil Advisor shows '
          'the three best fits for your district. Before you sow, get your '
          'soil tested at your nearest KVK.',
      AppLanguage.hindi:
          'अपनी मिट्टी और मौसम के हिसाब से फसल चुनें। मिट्टी और फसल सलाहकार आपके '
          'ज़िले की तीन सबसे अच्छी फसलें दिखाता है। बोने से पहले अपने नज़दीकी KVK '
          'में मिट्टी की जाँच करा लें।',
    },
  ),
  // Scheme Finder's two voice answers. Scheme Finder's "Ask by voice" buttons
  // type the questions in, so neither is offered as an example chip. The facts
  // come from the scripted schemes (demo data); a test keeps the PM-KISAN
  // answer in step with them.
  _Entry(
    id: 'schemes_list',
    mustMatchOneOf: ['scheme', 'schemes', 'yojana', 'योजना'],
    keywords: [
      'scheme', 'schemes', 'government', 'govt', 'subsidy', 'subsidies',
      'benefit', 'benefits', 'yojana', //
      'योजना', 'सरकारी', 'सब्सिडी', 'लाभ',
    ],
    questions: {},
    answers: {
      AppLanguage.english:
          'You may be able to get PM-KISAN, crop insurance, a Kisan Credit '
          'Card and a Soil Health Card, and in Odisha, KALIA. Open Govt '
          'Schemes to see which ones fit your crop and land.',
      AppLanguage.hindi:
          'आप पीएम-किसान, फसल बीमा, किसान क्रेडिट कार्ड और मृदा स्वास्थ्य कार्ड '
          'पा सकते हैं, और ओडिशा में कालिया। आपकी फसल और ज़मीन पर कौन सी लागू '
          'होती हैं, यह देखने के लिए सरकारी योजनाएँ खोलें।',
    },
  ),
  _Entry(
    id: 'pm_kisan_apply',
    mustMatchOneOf: ['kisan', 'pm', 'किसान', 'पीएम'],
    keywords: [
      'pm', 'kisan', 'apply', 'application', 'register', 'registration', //
      'पीएम', 'किसान', 'आवेदन', 'पंजीकरण', 'रजिस्टर',
    ],
    questions: {},
    answers: {
      AppLanguage.english:
          'For PM-KISAN, register at your nearest Common Service Centre or on '
          'the PM-KISAN portal. Keep your Aadhaar, land record and bank '
          'passbook ready. You get ₹6,000 a year, in three parts.',
      AppLanguage.hindi:
          'पीएम-किसान के लिए नज़दीकी जन सेवा केंद्र या पीएम-किसान पोर्टल पर '
          'पंजीकरण करें। आधार, ज़मीन के कागज़ और बैंक पासबुक साथ रखें। आपको '
          'साल में ₹6,000 मिलेंगे, तीन किस्तों में।',
    },
  ),
];

const _tryOneOfThese = <AppLanguage, String>{
  AppLanguage.english: "Sorry, I didn't understand that. Try one of these:",
  AppLanguage.hindi:
      'माफ़ कीजिए, मैं यह समझ नहीं पाया। इनमें से कोई एक पूछकर देखें:',
};

/// Lower-cases and folds the Devanagari spellings that differ only in
/// chandrabindu/anusvara and nukta, so `बेचूँ` and `बेचूं` match one keyword.
String _normalise(String text) => text
    .toLowerCase()
    .replaceAll('ँ', 'ं') // ँ -> ं
    .replaceAll('़', ''); // drop nukta

final _wordSeparators = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

bool _isLatin(String keyword) => keyword.codeUnits.every((c) => c < 128);

/// Tells whether a keyword, in normalised form, is in [text]: a whole word for
/// Latin letters, anywhere in the text for other scripts.
bool Function(String keyword) keywordMatcher(String text) {
  final normal = _normalise(text).trim();
  final words = normal
      .split(_wordSeparators)
      .where((w) => w.isNotEmpty)
      .toSet();
  return (keyword) =>
      _isLatin(keyword) ? words.contains(keyword) : normal.contains(keyword);
}

/// Returns the id of the scripted question that best matches [text], or null
/// when nothing matches. Works for both languages whatever the selected
/// language is, because a Hindi-speaking user may type English. The entry with
/// the most keyword hits wins; a tie goes to the first entry.
String? matchScriptedQuestion(String text) {
  if (text.trim().isEmpty) return null;
  final matches = keywordMatcher(text);

  String? bestId;
  var bestScore = 0;

  for (final entry in _entries) {
    if (entry.mustMatchOneOf.isNotEmpty && !entry.mustMatchOneOf.any(matches)) {
      continue;
    }
    var score = 0;
    for (final keyword in entry.keywords) {
      if (matches(keyword)) score++;
    }
    if (score > bestScore) {
      bestScore = score;
      bestId = entry.id;
    }
  }
  return bestId;
}

/// Fixed answers for the demo questions, after a short "thinking" pause.
class ScriptedVoiceAssistant implements VoiceAssistant {
  const ScriptedVoiceAssistant({
    this.thinkingDelay = const Duration(milliseconds: 1200),
  });

  /// How long the mic stays in the thinking state. Tests pass [Duration.zero].
  final Duration thinkingDelay;

  /// Every clip a scripted answer can play. The clip test checks that each of
  /// these is bundled, so a renamed id cannot silently lose its audio.
  static List<String> get clipAssets => {
    for (final entry in _entries)
      for (final language in AppLanguage.values) entry.clipAsset(language),
  }.toList();

  @override
  List<String> exampleQuestions(AppLanguage language) => [
    for (final entry in _entries)
      if (entry.questions.isNotEmpty) entry.questionFor(language),
  ];

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async {
    await Future<void>.delayed(thinkingDelay);
    final id = matchScriptedQuestion(question);
    if (id == null) {
      return VoiceAnswer(
        text: _tryOneOfThese[language] ?? _tryOneOfThese[AppLanguage.english]!,
        suggestions: exampleQuestions(language),
      );
    }
    return answerById(id, language);
  }

  /// The scripted answer called [id].
  static VoiceAnswer answerById(String id, AppLanguage language) {
    final entry = _entries.firstWhere((e) => e.id == id);
    return VoiceAnswer(
      text: entry.answerFor(language),
      clipAsset: entry.clipAsset(language),
      verdictCrop: entry.verdictCrop,
    );
  }
}
