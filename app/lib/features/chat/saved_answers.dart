import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../core/api/weather_now.dart' show weatherCacheKey;
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';
import '../../core/places.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/verdict_card.dart';
import '../sell_smart/mandi_repository.dart';
import 'voice_assistant.dart';

/// A saved price older than this is still told, but with no advice to sell or
/// hold: the market has moved on.
const savedAdviceLimit = Duration(days: 7);

/// The words for each crop. Written like the keywords of the scripted answers.
const _cropWords = <Crop, List<String>>{
  Crop.paddy: ['paddy', 'rice', 'dhan', 'धान', 'चावल', 'ଧାନ', 'ଚାଉଳ'],
  Crop.wheat: ['wheat', 'gehu', 'gehun', 'गेहू', 'ଗହମ'],
  Crop.maize: ['maize', 'corn', 'makka', 'मक्का', 'मकई', 'ମକା'],
  Crop.tomato: ['tomato', 'tomatoes', 'tamatar', 'टमाटर', 'ଟମାଟ'],
  Crop.onion: ['onion', 'onions', 'pyaz', 'pyaaz', 'प्याज', 'ପିଆଜ'],
};

const _leafWords = [
  'yellow', 'yellowing', 'पीले', 'पीला', 'ହଳଦିଆ', //
];
const _sellWords = [
  'sell', 'selling', 'hold', 'wait', 'बेच', 'बिक्री', 'ବିକି', 'ବିକ୍ରି', //
];
const _nearWords = [
  'nearest', 'near', 'nearby', 'far', 'distance', 'नजदीक', 'पास', 'दूर', //
  'ପାଖ', 'ନିକଟ', 'ଦୂର',
];
const _mandiWords = ['mandi', 'market', 'मंडी', 'मण्डी', 'ମଣ୍ଡି'];
const _priceWords = [
  'price', 'prices', 'rate', 'rates', 'cost', 'bhav', 'bhaav', //
  'भाव', 'कीमत', 'दाम', 'रेट', 'ଦାମ', 'ମୂଲ୍ୟ',
];
const _weatherWords = [
  'weather', 'rain', 'raining', 'forecast', 'मौसम', 'बारिश', 'ପାଣିପାଗ', //
  'ପାଗ', 'ବର୍ଷା',
];
// The saved forecast is only read out for today.
const _otherDayWords = [
  'tomorrow', 'week', 'yesterday', 'कल', 'हफ्ते', 'ଆସନ୍ତାକାଲି', 'ସପ୍ତାହ', //
];

/// Answers a few common questions from the data saved on the phone, for when
/// there is no connection. Each answer says when its data was saved. It never
/// makes a number up: with nothing saved there is no answer.
class SavedAnswers {
  SavedAnswers(this._cache, {required this.place, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final LastKnownCache _cache;
  final FarmerPlace place;
  final DateTime Function() _now;

  /// Null when the question needs the internet.
  VoiceAnswer? answer(String question, AppLanguage language) {
    final matches = keywordMatcher(question);
    bool any(List<String> words) => words.any(matches);
    final l10n = lookupAppLocalizations(language.locale);
    final crops = [
      for (final MapEntry(:key, :value) in _cropWords.entries)
        if (any(value)) key,
    ];
    final crop = crops.length == 1 ? crops.single : null;

    // General advice that is the same every day. The phone reads it aloud: the
    // bundled clips are silent stand-ins. Only Hindi and English have it.
    if (any(_leafWords) && (crop == null || crop == Crop.paddy)) {
      final spoken = language == AppLanguage.hindi
          ? AppLanguage.hindi
          : AppLanguage.english;
      return VoiceAnswer(
        text: ScriptedVoiceAssistant.answerById('yellow_leaves', spoken).text,
        readAloudIn: spoken,
      );
    }
    if (any(_sellWords)) {
      return crop == null ? null : _price(crop, l10n, language, advise: true);
    }
    if (any(_nearWords) && any(_mandiWords)) {
      return _nearest(crop, l10n, language);
    }
    if (any(_weatherWords)) {
      return any(_otherDayWords) ? null : _weather(l10n, language);
    }
    if (any(_priceWords) && crop != null) return _price(crop, l10n, language);
    return null;
  }

  ({DateTime savedAt, CropMarket value})? _market(Crop crop) => _cache.saved(
    mandiCacheKey(crop, placeCacheSuffix(place.query)),
    cropMarketFromJson,
  );

  VoiceAnswer? _price(
    Crop crop,
    AppLocalizations l10n,
    AppLanguage language, {
    bool advise = false,
  }) {
    final saved = _market(crop);
    if (saved == null) return null;
    final market = saved.value;
    final name = crop.label(l10n);
    final sentences = <String>[];
    var showCard = false;

    if (market.history.isNotEmpty) {
      final day = market.asOf ?? saved.savedAt;
      sentences.add(
        l10n.chatOfflinePrice(
          name,
          formatRupees(l10n, market.history.last),
          market.referenceMandi.name(language),
          formatPriceDay(l10n, day),
        ),
      );
      if (_now().difference(day) > savedAdviceLimit) {
        sentences.add(l10n.chatOfflineOldPrice);
      } else if (sellVerdict(market.history) case final verdict?) {
        showCard = true;
        if (advise) {
          final word = verdict.action == VerdictAction.sellNow
              ? l10n.verdictSellNow
              : l10n.verdictHold;
          sentences.add('$word: ${verdictReasonText(l10n, verdict)}');
        }
      }
    }
    if (market.procurement case final government?) {
      sentences.add(
        l10n.chatOfflineGovernment(name, formatRupees(l10n, government.price)),
      );
    }
    if (sentences.isEmpty) return null;
    return _from(
      saved.savedAt,
      sentences,
      l10n,
      language,
      verdictCrop: showCard ? crop : null,
    );
  }

  VoiceAnswer? _nearest(
    Crop? crop,
    AppLocalizations l10n,
    AppLanguage language,
  ) {
    for (final each in crop == null ? Crop.values : [crop]) {
      final saved = _market(each);
      final mandis = [
        for (final quote in saved?.value.quotes ?? const <MandiQuote>[])
          if (!quote.mandi.isProcurement) quote.mandi,
      ]..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      if (saved == null || mandis.isEmpty) continue;
      return _from(
        saved.savedAt,
        [
          l10n.chatOfflineNearest(
            mandis.first.name(language),
            mandis.first.distanceKm,
          ),
        ],
        l10n,
        language,
      );
    }
    return null;
  }

  VoiceAnswer? _weather(AppLocalizations l10n, AppLanguage language) {
    final today = _now().toIso8601String().substring(0, 10);
    // A saved copy with no forecast for today reads as nothing saved.
    final saved = _cache.saved(weatherCacheKey(place), (json) {
      final daily =
          (json! as Map<String, dynamic>)['daily'] as Map<String, dynamic>;
      final at = (daily['time'] as List<dynamic>).indexOf(today);
      num read(String key) => (daily[key] as List<dynamic>)[at] as num;
      return (
        low: read('temperature_2m_min').round(),
        high: read('temperature_2m_max').round(),
        rainMm: read('precipitation_sum'),
      );
    });
    if (saved == null) return null;
    final (:low, :high, :rainMm) = saved.value;
    return _from(
      saved.savedAt,
      [
        rainMm >= 1
            ? l10n.chatOfflineRain(low, high)
            : l10n.chatOfflineDry(low, high),
      ],
      l10n,
      language,
    );
  }

  VoiceAnswer _from(
    DateTime savedAt,
    List<String> sentences,
    AppLocalizations l10n,
    AppLanguage language, {
    Crop? verdictCrop,
  }) => VoiceAnswer(
    text: [
      l10n.chatOfflineSaved(
        DateFormat.MMMd(l10n.localeName).add_jm().format(savedAt),
      ),
      ...sentences,
    ].join(' '),
    readAloudIn: language,
    verdictCrop: verdictCrop,
  );
}

/// Asks [inner], and answers from [saved] when the server cannot be reached.
class OfflineReadyAssistant implements SpokenAssistant {
  const OfflineReadyAssistant(this.inner, this.saved);

  final SpokenAssistant inner;
  final SavedAnswers saved;

  @override
  List<String> exampleQuestions(AppLanguage language) =>
      inner.exampleQuestions(language);

  @override
  Future<VoiceAnswer> ask(String question, AppLanguage language) async {
    try {
      return await inner.ask(question, language);
    } on VoiceException catch (error) {
      if (error.problem != VoiceProblem.offline) rethrow;
      return saved.answer(question, language) ??
          _suggest(
            lookupAppLocalizations(language.locale).chatOfflineCannot,
            language,
          );
    }
  }

  /// The server turns speech into text, so with no connection the farmer is
  /// offered the questions to tap instead.
  @override
  Future<VoiceAnswer> askAloud(Uint8List wav, AppLanguage language) async {
    try {
      return await inner.askAloud(wav, language);
    } on VoiceException catch (error) {
      if (error.problem != VoiceProblem.offline) rethrow;
      return _suggest(
        lookupAppLocalizations(language.locale).chatOfflineVoice,
        language,
      );
    }
  }

  /// Only the questions that have an answer saved.
  VoiceAnswer _suggest(String text, AppLanguage language) {
    final questions = [
      for (final question in exampleQuestions(language))
        if (saved.answer(question, language) != null) question,
    ];
    return VoiceAnswer(
      text: text,
      suggestions: questions,
      readAloudIn: language,
    );
  }
}
