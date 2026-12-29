import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _scripted = ScriptedMandiRepository();

void _expectSameMarket(CropMarket actual, CropMarket expected) {
  expect(actual.crop, expected.crop);
  expect(actual.history, expected.history);
  expect(actual.referenceMandi.id, expected.referenceMandi.id);
  expect(actual.referenceMandi.names, expected.referenceMandi.names);
  expect(actual.quotes.length, expected.quotes.length);
  for (var i = 0; i < expected.quotes.length; i++) {
    expect(actual.quotes[i].price, expected.quotes[i].price);
    expect(actual.quotes[i].mandi.id, expected.quotes[i].mandi.id);
    expect(
      actual.quotes[i].mandi.distanceKm,
      expected.quotes[i].mandi.distanceKm,
    );
    expect(
      actual.quotes[i].mandi.transportCostPerKm,
      expected.quotes[i].mandi.transportCostPerKm,
    );
  }
}

void main() {
  test('every crop survives being saved and read back', () async {
    for (final crop in Crop.fieldCrops) {
      final market = await _scripted.market(crop);
      _expectSameMarket(cropMarketFromJson(cropMarketToJson(market)), market);
    }
  });

  group('CachingMandiRepository', () {
    late bool offline;
    late LastKnownCache cache;
    late CachingMandiRepository repository;

    setUp(() {
      offline = false;
      cache = LastKnownCache(
        MemoryKeyValueStore(),
        now: () => DateTime(2026, 12, 13, 9),
      );
      repository = CachingMandiRepository(
        DemoOfflineMandiRepository(_scripted, isOffline: () => offline),
        cache,
      );
    });

    test('fresh prices carry no saved-copy mark', () async {
      final market = await repository.market(Crop.paddy);
      expect(market.cachedAt, isNull);
    });

    // Value: protects=a farmer who loses signal still sees the last prices, marked as saved, with the same verdict and ranking; fails_when=the read throws, the mark is missing or the saved prices differ; why_new=offline mode is new; seam=DemoOfflineMandiRepository stands in for a lost connection; no_claim=a real network failure
    test(
      'with no connection it gives the saved prices, marked with when',
      () async {
        final fresh = await repository.market(Crop.wheat);
        offline = true;

        final saved = await repository.market(Crop.wheat);

        expect(saved.cachedAt, DateTime(2026, 12, 13, 9));
        _expectSameMarket(saved, fresh);
        expect(
          adviseSale(saved).verdict?.action,
          adviseSale(fresh).verdict?.action,
        );
      },
    );

    test('coming back online makes the prices fresh again', () async {
      await repository.market(Crop.maize);
      offline = true;
      expect((await repository.market(Crop.maize)).cachedAt, isNotNull);
      offline = false;
      expect((await repository.market(Crop.maize)).cachedAt, isNull);
    });

    test(
      'a crop never read before has no saved copy to fall back on',
      () async {
        await repository.market(Crop.paddy);
        offline = true;

        await expectLater(
          repository.market(Crop.maize),
          throwsA(isA<OfflineException>()),
        );
      },
    );
  });
}
