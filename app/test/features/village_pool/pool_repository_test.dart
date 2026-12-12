import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/languages.dart';

Future<void> _expectRefused(
  Future<Pool> attempt,
  PoolJoinFailure failure,
) async {
  await expectLater(
    attempt,
    throwsA(
      isA<PoolJoinException>().having((e) => e.failure, 'failure', failure),
    ),
  );
}

void main() {
  group('the seeded pools', () {
    late List<Pool> pools;

    setUp(() async {
      pools = await ScriptedPoolRepository().pools();
    });

    test('are several pools with unique ids', () {
      expect(pools.length, greaterThanOrEqualTo(4));
      expect({for (final p in pools) p.id}.length, pools.length);
    });

    test('have members, a target and no member of ours', () {
      for (final pool in pools) {
        expect(pool.members, isNotEmpty, reason: pool.id);
        expect(pool.targetKg, greaterThan(0), reason: pool.id);
        expect(pool.hasJoined, isFalse, reason: pool.id);
      }
    });

    test('include one that is still filling, one full and one with no bid', () {
      expect(pools.any((p) => !p.isFull), isTrue);
      expect(pools.any((p) => p.isFull), isTrue);
      expect(pools.any((p) => p.offerPaisePerKg == null), isTrue);
    });

    test('name every village and farmer in Hindi and English', () {
      for (final pool in pools) {
        expect(pool.villageNames.keys, containsAll(reviewedLanguages));
        for (final member in pool.members) {
          expect(member.names.keys, containsAll(reviewedLanguages));
        }
      }
    });
  });

  group('join', () {
    late ScriptedPoolRepository repository;

    setUp(() => repository = ScriptedPoolRepository());

    Future<Pool> pool(String id) async =>
        (await repository.pools()).firstWhere((p) => p.id == id);

    test('adds the farmer with their quantity and returns the pool', () async {
      final before = await pool('paddy-bheden');

      final after = await repository.join('paddy-bheden', quantityKg: 200);

      expect(after.totalKg, before.totalKg + 200);
      expect(after.members.length, before.members.length + 1);
      expect(after.members.last.isYou, isTrue);
      expect(after.members.last.quantityKg, 200);
      expect(after.hasJoined, isTrue);
    });

    test('is remembered by the next read', () async {
      await repository.join('paddy-bheden', quantityKg: 200);

      expect((await pool('paddy-bheden')).hasJoined, isTrue);
    });

    test('leaves the other pools alone', () async {
      final other = await pool('maize-sohela');

      await repository.join('paddy-bheden', quantityKg: 200);

      final after = await pool('maize-sohela');
      expect(after.totalKg, other.totalKg);
      expect(after.hasJoined, isFalse);
    });

    test('fills a pool that has exactly that much room', () async {
      final after = await repository.join('paddy-attabira', quantityKg: 200);

      expect(after.isFull, isTrue);
      expect(after.percentFilled, 100);
    });

    test('takes only what fits when the lot is bigger than the room', () async {
      final after = await repository.join('paddy-attabira', quantityKg: 900);

      expect(after.members.last.quantityKg, 200);
      expect(after.totalKg, after.targetKg);
    });

    test('refuses a pool that is already full', () async {
      await _expectRefused(
        repository.join('maize-bhatli', quantityKg: 100),
        PoolJoinFailure.full,
      );
    });

    test('refuses a second join by the same farmer', () async {
      await repository.join('paddy-bheden', quantityKg: 200);
      final total = (await pool('paddy-bheden')).totalKg;

      await _expectRefused(
        repository.join('paddy-bheden', quantityKg: 200),
        PoolJoinFailure.alreadyJoined,
      );
      expect((await pool('paddy-bheden')).totalKg, total);
    });

    test('refuses an unknown pool', () async {
      await _expectRefused(
        repository.join('no-such-pool', quantityKg: 100),
        PoolJoinFailure.notFound,
      );
    });

    test('refuses a quantity of zero or less', () async {
      for (final kg in [0, -50]) {
        await _expectRefused(
          repository.join('paddy-bheden', quantityKg: kg),
          PoolJoinFailure.invalidQuantity,
        );
      }
      expect((await pool('paddy-bheden')).hasJoined, isFalse);
    });

    test('two repositories do not share joins', () async {
      await repository.join('paddy-bheden', quantityKg: 200);

      final fresh = await ScriptedPoolRepository().pools();
      expect(
        fresh.firstWhere((p) => p.id == 'paddy-bheden').hasJoined,
        isFalse,
      );
    });
  });

  group('the demo facts', () {
    test('put one pool in the farmer village and the rest nearby', () async {
      final pools = await ScriptedPoolRepository().pools();
      expect(pools.where((p) => p.isLocal).map((p) => p.id), ['paddy-bheden']);
      expect(
        pools.where((p) => !p.isLocal),
        everyElement(
          isA<Pool>().having((p) => p.distanceKm, 'distanceKm', greaterThan(0)),
        ),
      );
    });

    test('give the sale, the gain over the mandi and the buyers', () async {
      final bheden = (await ScriptedPoolRepository().pools()).first;
      // 6,400 kg at 2,150 paise.
      expect(bheden.expectedSaleRupees, 137600);
      expect(bheden.extraPaisePerKg, 140);
      expect(bheden.buyerCount, 3);
    });

    Pool priced({int? offer, int? mandi}) => Pool(
      id: 'p',
      crop: Crop.paddy,
      villageNames: const {},
      targetKg: 100,
      offerPaisePerKg: offer,
      mandiPaisePerKg: mandi,
      members: const [PoolMember(id: 'a', quantityKg: 10)],
    );

    test('leave out a gain that is not known or not a gain', () {
      expect(priced(offer: 2000).extraPaisePerKg, isNull);
      expect(priced(mandi: 2000).extraPaisePerKg, isNull);
      expect(priced(offer: 2000, mandi: 2000).extraPaisePerKg, isNull);
      expect(priced(offer: 1900, mandi: 2000).extraPaisePerKg, isNull);
      expect(priced().expectedSaleRupees, isNull);
    });

    test('survive a join', () async {
      final repository = ScriptedPoolRepository();
      final joined = await repository.join('maize-sohela', quantityKg: 200);
      expect(joined.distanceKm, 12);
      expect(joined.mandiPaisePerKg, 1820);
      expect(joined.buyerCount, 2);
    });
  });

  group('create', () {
    test('starts a pool in the farmer village with their lot', () async {
      final repository = ScriptedPoolRepository();
      final pool = await repository.create(Crop.wheat, quantityKg: 200);

      expect(pool.crop, Crop.wheat);
      expect(pool.isLocal, isTrue);
      expect(pool.villageName(AppLanguage.hindi), 'भेडेन');
      expect(pool.members.single.isYou, isTrue);
      expect(pool.totalKg, 200);
      expect(pool.offerPaisePerKg, isNull);
      expect(pool.hasJoined, isTrue);
      expect((await repository.pools()).first.id, pool.id);
    });

    test('gives every new pool its own id', () async {
      final repository = ScriptedPoolRepository();
      final a = await repository.create(Crop.wheat, quantityKg: 200);
      final b = await repository.create(Crop.wheat, quantityKg: 200);
      expect(a.id, isNot(b.id));
    });

    test('refuses a quantity of zero or less', () async {
      await _expectRefused(
        ScriptedPoolRepository().create(Crop.maize, quantityKg: 0),
        PoolJoinFailure.invalidQuantity,
      );
    });
  });
}
