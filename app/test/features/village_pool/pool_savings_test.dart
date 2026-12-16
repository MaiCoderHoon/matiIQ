import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';

PoolMember _lot(String id, int kg) => PoolMember(id: id, quantityKg: kg);

Pool _pool({
  required List<int> lots,
  int targetKg = 10000,
  int? truck = 4500,
  int? solo = 90,
}) => Pool(
  id: 'p',
  crop: Crop.paddy,
  villageNames: const {},
  targetKg: targetKg,
  truckCostRupees: truck,
  soloRupeesPerQuintal: solo,
  members: [for (var i = 0; i < lots.length; i++) _lot('m$i', lots[i])],
);

void main() {
  group('poolSavings', () {
    test('is unknown without a truck cost or a solo rate', () {
      expect(poolSavings(_pool(lots: [1000], truck: null)), isNull);
      expect(poolSavings(_pool(lots: [1000], solo: null)), isNull);
    });

    test('the ten quintal farmer pays half in the truck', () {
      // 10 quintals alone at Rs 90 is 900. Truck: Rs 4,500 over 100 quintals.
      final savings = poolSavings(_pool(lots: [1000, 3000, 6000]))!;
      final share = savings.shares.first;
      expect(share.aloneRupees, 900);
      expect(share.sharedRupees, 450);
      expect(share.savingRupees, 450);
      expect(savings.everyoneSaves, isTrue);
    });

    test('a full truck is paid for in full, never short by rounding', () {
      for (final lots in [
        [3333, 3333, 3334],
        [1, 9999],
        [777, 1234, 4321, 3668],
      ]) {
        final savings = poolSavings(_pool(lots: lots, truck: 4501))!;
        expect(savings.sharedRupees, greaterThanOrEqualTo(4501));
        // Rounding up adds under one rupee per farmer.
        expect(savings.sharedRupees, lessThan(4501 + lots.length));
      }
    });

    test('a share does not rise when more farmers join', () {
      final before = poolSavings(_pool(lots: [1000, 2000]))!.shares.first;
      final after = poolSavings(_pool(lots: [1000, 2000, 3000]))!.shares.first;
      expect(after.sharedRupees, before.sharedRupees);
    });

    test('an overfull pool splits the truck over what it holds', () {
      final savings = poolSavings(_pool(lots: [8000, 4000], targetKg: 10000))!;
      expect(savings.sharedRupees, greaterThanOrEqualTo(4500));
    });

    test('flags a farmer who would pay more than going alone', () {
      // Truck at Rs 120 a quintal against Rs 90 alone: nobody saves.
      final savings = poolSavings(_pool(lots: [1000, 2000], truck: 12000))!;
      expect(savings.everyoneSaves, isFalse);
      expect(savings.savingRupees, lessThan(0));
    });

    test('flags a pool where only some farmers would pay more', () {
      final savings = poolSavings(
        _pool(lots: [1000, 2000], truck: 9000, solo: 90),
      )!;
      // Everyone pays Rs 90 a quintal in the truck: equal to alone, no loss.
      expect(savings.everyoneSaves, isTrue);
      final dearer = poolSavings(_pool(lots: [1000], truck: 9100))!;
      expect(dearer.everyoneSaves, isFalse);
    });

    test('shareOf finds a member and misses a stranger', () {
      final pool = _pool(lots: [1000, 2000]);
      final savings = poolSavings(pool)!;
      expect(savings.shareOf(pool.members.first)?.aloneRupees, 900);
      expect(savings.shareOf(_lot('stranger', 500)), isNull);
    });
  });

  group('scripted pools', () {
    test('every farmer in every seeded pool saves by sharing', () async {
      for (final pool in await ScriptedPoolRepository().pools()) {
        final savings = poolSavings(pool)!;
        expect(savings.everyoneSaves, isTrue, reason: pool.id);
        expect(savings.savingRupees, greaterThan(0), reason: pool.id);
      }
    });

    test('a pool the farmer starts also has a truck cost', () async {
      final pool = await ScriptedPoolRepository().create(
        Crop.paddy,
        quantityKg: 1000,
      );
      expect(poolSavings(pool)?.everyoneSaves, isTrue);
    });
  });
}
