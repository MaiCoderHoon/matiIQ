import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';

PoolMember _lot(int kg, {bool isYou = false}) =>
    PoolMember(id: 'm$kg', quantityKg: kg, isYou: isYou);

Pool _pool({required List<int> lots, int targetKg = 1000, int? offer = 2000}) =>
    Pool(
      id: 'p',
      crop: Crop.paddy,
      villageNames: const {},
      targetKg: targetKg,
      offerPaisePerKg: offer,
      members: [for (final kg in lots) _lot(kg)],
    );

void main() {
  group('poolTotalKg', () {
    test('adds every lot', () {
      expect(poolTotalKg([_lot(300), _lot(250), _lot(50)]), 600);
    });

    test('is zero for no members', () {
      expect(poolTotalKg(const []), 0);
    });
  });

  group('percentFilledOf', () {
    // Value: protects=the "100%" label means a truck that is really full; fails_when=rounding up shows 100 for 999 of 1000 kg; why_new=no other test covers the pool maths; seam=none; no_claim=none beyond protects
    const cases = <(int total, int target, int percent)>[
      (0, 1000, 0),
      (1, 1000, 0),
      (250, 1000, 25),
      (333, 1000, 33),
      (999, 1000, 99),
      (1000, 1000, 100),
      (1200, 1000, 100),
    ];
    for (final (total, target, percent) in cases) {
      test('$total of $target kg is $percent%', () {
        expect(percentFilledOf(total, target), percent);
      });
    }

    test('a target of zero is 0%, not a crash', () {
      expect(percentFilledOf(500, 0), 0);
    });
  });

  group('memberShareRupees', () {
    // Value: protects=the rupee share a farmer is told they will get; fails_when=paise are dropped, rounded the wrong way or float error creeps in; why_new=first test of the share maths; seam=none; no_claim=what a real buyer would pay
    const cases = <(int kg, int paise, int rupees)>[
      (100, 2000, 2000), // exact: 100 kg at Rs 20 a kg
      (1800, 2150, 38700), // 1800 kg at Rs 21.50 a kg
      (1, 2150, 22), // Rs 21.50 rounds up to 22
      (1, 2149, 21), // Rs 21.49 rounds down to 21
      (3, 50, 2), // Rs 1.50 rounds up to 2
      (0, 2150, 0),
    ];
    for (final (kg, paise, rupees) in cases) {
      test('$kg kg at $paise paise per kg is Rs $rupees', () {
        expect(memberShareRupees(kg, paise), rupees);
      });
    }
  });

  group('Pool', () {
    test('reads its totals from its members', () {
      final pool = _pool(lots: [300, 200], targetKg: 1000);
      expect(pool.totalKg, 500);
      expect(pool.remainingKg, 500);
      expect(pool.percentFilled, 50);
      expect(pool.isFull, isFalse);
    });

    test('is full exactly at the target', () {
      final pool = _pool(lots: [600, 400], targetKg: 1000);
      expect(pool.isFull, isTrue);
      expect(pool.remainingKg, 0);
      expect(pool.percentFilled, 100);
    });

    test('one kilogram short is not full and not 100%', () {
      final pool = _pool(lots: [600, 399], targetKg: 1000);
      expect(pool.isFull, isFalse);
      expect(pool.remainingKg, 1);
      expect(pool.percentFilled, 99);
    });

    test('an empty pool is 0% with the whole truck free', () {
      final pool = _pool(lots: const []);
      expect(pool.totalKg, 0);
      expect(pool.percentFilled, 0);
      expect(pool.remainingKg, 1000);
      expect(pool.isFull, isFalse);
    });

    test('a pool over its target has no negative room', () {
      final pool = _pool(lots: [700, 500], targetKg: 1000);
      expect(pool.remainingKg, 0);
      expect(pool.isFull, isTrue);
    });

    test('a member share uses the pool offer', () {
      final pool = _pool(lots: [300], offer: 2150);
      expect(pool.shareRupees(pool.members.single), 6450);
    });

    test('there is no share while no buyer has bid', () {
      final pool = _pool(lots: [300], offer: null);
      expect(pool.shareRupees(pool.members.single), isNull);
    });

    test('hasJoined is true only when the farmer is a member', () {
      expect(_pool(lots: [300]).hasJoined, isFalse);
      final joined = Pool(
        id: 'p',
        crop: Crop.paddy,
        villageNames: const {},
        targetKg: 1000,
        members: [_lot(300), _lot(100, isYou: true)],
      );
      expect(joined.hasJoined, isTrue);
    });
  });
}
