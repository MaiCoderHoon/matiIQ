import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';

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
        expect(pool.villageNames.keys, containsAll(AppLanguage.values));
        for (final member in pool.members) {
          expect(member.names.keys, containsAll(AppLanguage.values));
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
}
