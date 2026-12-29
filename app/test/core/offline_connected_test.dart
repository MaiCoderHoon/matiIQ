import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';

/// The app with a backend, the way it runs after the farmer closes it and
/// opens it again: a new container over the same saved copies.
ProviderContainer _app(FakeBackend backend, KeyValueStore store) {
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(backend.client),
      keyValueStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  late FakeBackend backend;
  late KeyValueStore store;

  setUp(() {
    backend = FakeBackend()
      ..fixture('/mandis/prices', 'mandi_paddy')
      ..fixture('/pools', 'pools')
      ..fixture('/schemes', 'schemes');
    store = MemoryKeyValueStore();
  });

  group('with a backend and then no connection', () {
    test('the last prices come back marked as saved, with the same advice', () async {
      final online = await _app(backend, store)
          .read(mandiRepositoryProvider)
          .market(Crop.paddy);
      expect(online.cachedAt, isNull);

      backend.offline = true;
      final saved = await _app(backend, store)
          .read(mandiRepositoryProvider)
          .market(Crop.paddy);

      expect(saved.cachedAt, isNotNull);
      expect(saved.asOf, DateTime(2026, 12, 21));
      expect(saved.history, online.history);
      expect(adviseSale(saved).options.map((q) => q.mandi.id), [
        for (final q in adviseSale(online).options) q.mandi.id,
      ]);
      expect(adviseSale(saved).verdict?.action, adviseSale(online).verdict?.action);
    });

    test('the saved prices keep storage, fees, procurement and forecast', () async {
      backend.json('/mandis/prices', {
        'crop': 'paddy',
        'referenceMandi': _mandi('bargarh', 42),
        'history': [for (var i = 0; i < 31; i++) 2000 + i],
        'quotes': [
          {'mandi': _mandi('bargarh', 42, storage: 5, fee: 1.5), 'price': 2090},
        ],
        'procurement': {
          'mandi': _mandi('msp', 12, kind: 'procurement'),
          'price': 2441,
        },
        'forecast': {'expected': 2050, 'low': 2020, 'high': 2080},
      });
      await _app(backend, store).read(mandiRepositoryProvider).market(Crop.paddy);

      backend.offline = true;
      final saved = await _app(backend, store)
          .read(mandiRepositoryProvider)
          .market(Crop.paddy);

      expect(saved.cachedAt, isNotNull);
      expect(saved.quotes.single.storageCost, 5);
      expect(saved.quotes.single.fees, closeTo(31.35, 0.001));
      expect(saved.procurement?.mandi.isProcurement, isTrue);
      expect(saved.procurement?.price, 2441);
      expect((saved.forecast?.low, saved.forecast?.high), (2020, 2080));
    });

    test('a crop never read has no saved prices to fall back on', () async {
      await _app(backend, store).read(mandiRepositoryProvider).market(Crop.paddy);
      backend.offline = true;
      await expectLater(
        _app(backend, store).read(mandiRepositoryProvider).market(Crop.wheat),
        throwsA(anything),
      );
    });

    test('the last pool list comes back with members, truck cost and when saved', () async {
      final container = _app(backend, store);
      final online = await container.read(poolRepositoryProvider).pools();

      backend.offline = true;
      final restarted = _app(backend, store);
      final saved = await restarted.read(poolRepositoryProvider).pools();

      expect(saved, hasLength(online.length));
      expect(saved.map((p) => p.id), online.map((p) => p.id));
      expect(
        saved.map((p) => p.members.map((m) => m.quantityKg).toList()),
        online.map((p) => p.members.map((m) => m.quantityKg).toList()),
      );
      expect(restarted.read(lastKnownCacheProvider).staleSince(poolsCacheKey), isNotNull);
    });

    test('joining a pool with no connection fails instead of using the saved list', () async {
      await _app(backend, store).read(poolRepositoryProvider).pools();
      backend.offline = true;
      await expectLater(
        _app(backend, store).read(poolRepositoryProvider).join('any', quantityKg: 200),
        throwsA(anything),
      );
    });

    test('the last scheme catalogue comes back', () async {
      final online = await _app(backend, store).read(schemeRepositoryProvider).allSchemes();
      backend.offline = true;
      final saved = await _app(backend, store).read(schemeRepositoryProvider).allSchemes();
      expect(saved.map((s) => s.id), online.map((s) => s.id));
    });
  });

  test('a pool survives being saved and read back', () async {
    final pools = await ScriptedPoolRepository().pools();
    for (final pool in pools) {
      final back = poolFromJson(
        Map<String, dynamic>.from(
          (poolToJson(pool) as Map).map((k, v) => MapEntry(k as String, v)),
        ),
      );
      expect(back.id, pool.id);
      expect(back.truckCostRupees, pool.truckCostRupees);
      expect(back.soloRupeesPerQuintal, pool.soloRupeesPerQuintal);
      expect(back.offerPaisePerKg, pool.offerPaisePerKg);
      expect(back.members.map((m) => m.quantityKg), pool.members.map((m) => m.quantityKg));
    }
  });
}

Map<String, Object?> _mandi(
  String id,
  int km, {
  double storage = 0,
  double fee = 0,
  String kind = 'market',
}) => {
  'id': id,
  'names': {'english': id},
  'distanceKm': km,
  'transportCostPerKm': 1.0,
  'kind': kind,
  'storageCostPerQuintal': storage,
  'feePercent': fee,
};
