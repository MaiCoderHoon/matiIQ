import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _repository = ScriptedMandiRepository();

Mandi _mandi(String id, int km, double rate) => Mandi(
  id: id,
  names: {AppLanguage.english: id},
  distanceKm: km,
  transportCostPerKm: rate,
);

MandiQuote _quote(String id, {required int price, int km = 0, double rate = 1}) =>
    MandiQuote(mandi: _mandi(id, km, rate), price: price);

/// Eight daily prices: [before] seven days ago, [today] now. The rule only
/// looks at those two.
List<int> _week(int before, int today) => [
  before,
  ...List.filled(6, before),
  today,
];

Future<CropMarket> _market(Crop crop) => _repository.market(crop);

void main() {
  group('net price', () {
    // Value: protects=net price is the mandi price minus distance times rate; fails_when=the rate or the distance is ignored or added instead of subtracted; why_new=no maths existed before this feature; seam=none; no_claim=none beyond protects
    test('is the price minus distance times rate', () {
      final cases = <(int price, int km, double rate, double transport, double net)>[
        (2090, 42, 1.0, 42, 2048),
        (2120, 80, 1.25, 100, 2020),
        // Not a whole rupee: nothing rounds it away before ranking.
        (2120, 78, 1.25, 97.5, 2022.5),
        // Selling at the farm gate costs nothing to carry.
        (2090, 0, 1.5, 0, 2090),
        (2090, 96, 0, 0, 2090),
      ];
      for (final (price, km, rate, transport, net) in cases) {
        final quote = _quote('m', price: price, km: km, rate: rate);
        expect(quote.transportCost, transport, reason: '$price, $km km, $rate');
        expect(quote.netPrice, net, reason: '$price, $km km, $rate');
      }
    });
  });

  group('ranking', () {
    // Value: protects=mandis are ordered by net price, not gross; fails_when=the sort uses the mandi price or ignores transport; why_new=ranking is new; seam=none; no_claim=none beyond protects
    test('paddy is ranked by net price, which is not the gross order', () async {
      final market = await _market(Crop.paddy);
      final byGross = ([...market.quotes]..sort((a, b) => b.price.compareTo(a.price)))
          .map((q) => q.mandi.id)
          .toList();
      final byNet = rankByNetPrice(market.quotes).map((q) => q.mandi.id).toList();

      expect(byGross.first, 'sambalpur', reason: 'highest sticker price');
      expect(byNet, ['bargarh', 'attabira', 'sambalpur', 'padampur', 'jharsuguda']);
      expect(byNet, isNot(byGross));
    });

    test('maize: the nearest mandi beats the dearest-looking one', () async {
      final market = await _market(Crop.maize);
      final byNet = rankByNetPrice(market.quotes);
      expect(byNet.map((q) => q.mandi.id), [
        'attabira',
        'bargarh',
        'padampur',
        'sambalpur',
        'jharsuguda',
      ]);
      // Jharsuguda pays the most per quintal and still comes last.
      expect(market.quotes.map((q) => q.price).reduce((a, b) => a > b ? a : b),
          byNet.last.price);
    });

    test('equal net prices go to the nearer mandi, then to the lower id', () {
      final near = _quote('near', price: 1010, km: 10); // net 1000
      final far = _quote('far', price: 1020, km: 20); // net 1000
      final sameA = _quote('a', price: 1010, km: 10); // net 1000, same km
      for (final input in [
        [far, near],
        [near, far],
      ]) {
        expect(rankByNetPrice(input).map((q) => q.mandi.id), ['near', 'far']);
      }
      expect(rankByNetPrice([near, sameA]).map((q) => q.mandi.id), ['a', 'near']);
    });

    test('an empty list ranks to empty and the input is left alone', () {
      expect(rankByNetPrice(const []), isEmpty);
      final input = [_quote('low', price: 10), _quote('high', price: 20)];
      rankByNetPrice(input);
      expect(input.map((q) => q.mandi.id), ['low', 'high']);
    });
  });

  group('verdict rule', () {
    // 29 days at 1000, then today.
    List<int> month(int today) => [...List.filled(29, 1000), today];

    // Value: protects=a price 10% or more under its 30-day average is Hold and anything else is Sell now; fails_when=the threshold moves or the comparison flips at the boundary; why_new=the rule follows the backend's; seam=none; no_claim=none beyond protects
    test('10% under the 30-day average is Hold, otherwise Sell now', () {
      // (today, action, reason, gap against the average)
      final cases = <(int, VerdictAction, VerdictReason, int)>[
        (800, VerdictAction.hold, VerdictReason.low, -19),
        (890, VerdictAction.hold, VerdictReason.low, -11),
        (900, VerdictAction.sellNow, VerdictReason.normal, -10),
        (1000, VerdictAction.sellNow, VerdictReason.normal, 0),
        (1120, VerdictAction.sellNow, VerdictReason.high, 12),
        (1300, VerdictAction.sellNow, VerdictReason.high, 29),
      ];
      for (final (today, action, reason, gap) in cases) {
        final verdict = sellVerdict(month(today));
        expect(verdict, isNotNull, reason: '$today');
        expect(verdict!.action, action, reason: '$today');
        expect(verdict.reason, reason, reason: '$today');
        expect(verdict.averageGapPercent, gap, reason: '$today');
      }
    });

    test('a rise this week alone does not mean Hold', () {
      final verdict = sellVerdict(_week(1000, 1100));
      expect(verdict!.action, VerdictAction.sellNow);
      expect(verdict.weekChangePercent, 10);
    });

    test('only the last 30 prices are averaged', () {
      final verdict = sellVerdict([9999, 1, 5000, ...month(1000)]);
      expect(verdict!.reason, VerdictReason.normal);
    });

    // Value: protects=too little history gives no verdict instead of a wrong one; fails_when=a short list throws a RangeError or is judged on fewer prices; why_new=guard is new; seam=none; no_claim=none beyond protects
    test('fewer than 8 prices gives no verdict', () {
      expect(sellVerdict(const []), isNull);
      expect(sellVerdict([1000, 1100]), isNull);
      expect(sellVerdict(List.filled(7, 1000)), isNull);
      expect(sellVerdict(List.filled(8, 1000)), isNotNull);
    });

    test('a zero price today gives no verdict', () {
      expect(sellVerdict(_week(1000, 0)), isNull);
    });
  });

  group('mandi names', () {
    test('use the language asked for and fall back to English', () {
      final both = Mandi(
        id: 'x',
        names: const {AppLanguage.english: 'Bargarh', AppLanguage.hindi: 'बरगढ़'},
        distanceKm: 1,
        transportCostPerKm: 1,
      );
      expect(both.name(AppLanguage.hindi), 'बरगढ़');
      expect(both.name(AppLanguage.english), 'Bargarh');

      // A language with no entry (a future draft language) shows English.
      final englishOnly = _mandi('Padampur', 1, 1);
      expect(englishOnly.name(AppLanguage.hindi), 'Padampur');
      expect(const Mandi(id: 'id', names: {}, distanceKm: 1, transportCostPerKm: 1)
          .name(AppLanguage.hindi), 'id');
    });
  });

  group('crop from a route value', () {
    test('known names parse; anything else is null', () {
      expect(Crop.tryParse('paddy'), Crop.paddy);
      expect(Crop.tryParse('wheat'), Crop.wheat);
      expect(Crop.tryParse('maize'), Crop.maize);
      for (final bad in [null, '', 'rice', 'Paddy', ' paddy']) {
        expect(Crop.tryParse(bad), isNull, reason: '"$bad"');
      }
    });
  });

  group('seed data', () {
    test('three crops, each with 30 days of history and five mandis', () async {
      expect(Crop.fieldCrops, hasLength(3));
      for (final crop in Crop.fieldCrops) {
        final market = await _market(crop);
        expect(market.crop, crop);
        expect(market.history, hasLength(31), reason: '30 days ago to today');
        expect(market.history.every((p) => p > 0), isTrue);
        expect(market.quotes, hasLength(5), reason: '$crop');
        expect(market.quotes.map((q) => q.mandi.id).toSet(), hasLength(5));
        for (final q in market.quotes) {
          expect(q.price, greaterThan(0));
          expect(q.mandi.distanceKm, greaterThan(0));
          expect(q.mandi.transportCostPerKm, greaterThan(0));
          // The two reviewed languages have their own names. Other languages
          // fall back to English, so they need no entry here.
          expect(
            q.mandi.names.keys,
            containsAll([AppLanguage.english, AppLanguage.hindi]),
          );
        }
        expect(adviseSale(market).ranked, hasLength(5));
      }
    });

    // Value: protects=the history chart and the mandi list describe the same market; fails_when=today's history price drifts from the reference mandi's quote; why_new=two seeded lists must agree; seam=none; no_claim=none beyond protects
    test("today's history price is the reference mandi's quote", () async {
      for (final crop in Crop.fieldCrops) {
        final market = await _market(crop);
        final reference = market.quotes.singleWhere(
          (q) => q.mandi.id == market.referenceMandi.id,
        );
        expect(market.history.last, reference.price, reason: '$crop');
      }
    });

    test('the demo can show Hold, Sell now, and their reasons', () async {
      final verdicts = [
        for (final crop in Crop.fieldCrops) adviseSale(await _market(crop)).verdict!,
      ];
      expect(
        verdicts.map((v) => v.action).toSet(),
        {VerdictAction.hold, VerdictAction.sellNow},
      );
      expect(
        verdicts.map((v) => v.reason).toSet(),
        {VerdictReason.low, VerdictReason.normal},
      );
    });
  });

  group('agrees with the scripted voice answers', () {
    const assistant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);

    // Value: protects=the voice answer (and its recording) and the verdict card never contradict each other; fails_when=a seed price, the Bargarh distance, or the scripted text is edited alone; why_new=the same facts live in voice_assistant.dart and the audio script; seam=none; no_claim=what the recorded audio actually says
    test('paddy: Rs 2,090 at Bargarh, 42 km, steady, so sell now', () async {
      final market = await _market(Crop.paddy);
      final bargarh = market.quotes.singleWhere((q) => q.mandi.id == 'bargarh');
      final verdict = adviseSale(market).verdict!;

      expect(market.referenceMandi.id, 'bargarh');
      expect(bargarh.price, 2090);
      expect(bargarh.mandi.distanceKm, 42);
      expect(verdict.action, VerdictAction.sellNow);
      expect(verdict.reason, VerdictReason.normal);

      final price = await assistant.ask('paddy price', AppLanguage.english);
      expect(price.text, allOf(contains('₹2,090'), contains('Bargarh'), contains('42 km')));
      final sell = await assistant.ask('should I sell now', AppLanguage.english);
      expect(sell.text, startsWith('Sell now.'));
      expect(sell.text, contains('steady at ₹2,090'));

      final hindi = await assistant.ask('धान का भाव', AppLanguage.hindi);
      expect(hindi.text, contains('₹2,090'));
      expect(hindi.text, contains(market.referenceMandi.name(AppLanguage.hindi)));
    });

    test('only the price and sell answers carry a verdict card', () async {
      for (final question in ['paddy price', 'should I sell now']) {
        final answer = await assistant.ask(question, AppLanguage.english);
        expect(answer.verdictCrop, Crop.paddy, reason: question);
      }
      final leaves = await assistant.ask('yellow leaves', AppLanguage.english);
      expect(leaves.verdictCrop, isNull);
      final unknown = await assistant.ask('hello there', AppLanguage.english);
      expect(unknown.verdictCrop, isNull);
    });
  });

  group('providers', () {
    test('the market comes from the repository provider', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final market = await container.read(cropMarketProvider(Crop.wheat).future);
      expect(market.crop, Crop.wheat);
    });
  });
}
