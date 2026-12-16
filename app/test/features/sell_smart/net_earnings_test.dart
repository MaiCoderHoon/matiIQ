import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _scripted = ScriptedMandiRepository();

Mandi _mandi({
  int km = 10,
  double rate = 1,
  double storage = 0,
  double fee = 0,
  MandiKind kind = MandiKind.market,
}) => Mandi(
  id: 'm',
  names: const {AppLanguage.english: 'M'},
  distanceKm: km,
  transportCostPerKm: rate,
  storageCostPerQuintal: storage,
  feePercent: fee,
  kind: kind,
);

void main() {
  group('net price', () {
    test('takes off transport, storage and fees', () {
      final quote = MandiQuote(
        mandi: _mandi(km: 40, rate: 1.25, storage: 8, fee: 1.5),
        price: 2000,
      );
      expect(quote.transportCost, 50);
      expect(quote.storageCost, 8);
      expect(quote.fees, 30);
      expect(quote.netPrice, 1912);
    });

    test('a lot of quintals is rounded once, not per quintal', () {
      final quote = MandiQuote(
        mandi: _mandi(km: 1, rate: 0.5, fee: 1.5),
        price: 2101,
      );
      // 2101 - 0.5 - 31.515 = 2068.985 a quintal.
      expect(quote.netForQuintals(10), 20690);
    });

    test('costs left out by an older server count as none', () {
      final saved = cropMarketToJson(
        const CropMarket(
          crop: Crop.paddy,
          referenceMandi: Mandi(
            id: 'a',
            names: {},
            distanceKm: 1,
            transportCostPerKm: 1,
          ),
          history: [1],
          quotes: [],
        ),
      );
      final json = saved! as Map<String, dynamic>;
      final mandi = json['referenceMandi'] as Map<String, dynamic>
        ..remove('feePercent')
        ..remove('storageCostPerQuintal')
        ..remove('kind');
      expect(mandi.containsKey('feePercent'), isFalse);
      final back = cropMarketFromJson(json).referenceMandi;
      expect(back.feePercent, 0);
      expect(back.storageCostPerQuintal, 0);
      expect(back.kind, MandiKind.market);
    });
  });

  group('government procurement', () {
    test('paddy has a procurement option and the other crops do not', () async {
      expect((await _scripted.market(Crop.paddy)).procurement, isNotNull);
      expect((await _scripted.market(Crop.wheat)).procurement, isNull);
      expect((await _scripted.market(Crop.maize)).procurement, isNull);
    });

    test('is a different kind of sale with no market fee', () async {
      final msp = (await _scripted.market(Crop.paddy)).procurement!;
      expect(msp.mandi.isProcurement, isTrue);
      expect(msp.price, 2441, reason: '2026-27 MSP for common paddy');
      expect(msp.fees, 0);
    });

    test('is ranked with the mandis by net price', () async {
      final advice = adviseSale(await _scripted.market(Crop.paddy));
      expect(advice.options, hasLength(6));
      expect(advice.options.first.mandi.isProcurement, isTrue);
      expect(advice.ranked.any((q) => q.mandi.isProcurement), isFalse);
    });

    test('survives being saved and read back', () async {
      final market = await _scripted.market(Crop.paddy);
      final back = cropMarketFromJson(cropMarketToJson(market));
      expect(back.procurement?.price, market.procurement?.price);
      expect(back.procurement?.mandi.isProcurement, isTrue);
    });
  });
}
