import 'dart:async';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/village_pool/pool_controller.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer _container({PoolRepository? repository, int lotKg = 200}) {
  final container = ProviderContainer(
    overrides: [
      poolRepositoryProvider.overrideWithValue(
        repository ?? ScriptedPoolRepository(),
      ),
      farmerLotKgProvider.overrideWithValue(lotKg),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Pool _pool(String id, {required List<int> lots, int targetKg = 1000}) => Pool(
  id: id,
  crop: Crop.paddy,
  villageNames: const {AppLanguage.english: 'Testpur'},
  targetKg: targetKg,
  members: [
    for (var i = 0; i < lots.length; i++)
      PoolMember(id: '$id-$i', quantityKg: lots[i]),
  ],
);

/// A repository whose pool is filled by another farmer after the list was
/// read: the first join is refused as full, and the next read shows it full.
class _FilledByAnotherFarmer implements PoolRepository {
  _FilledByAnotherFarmer(this._pool);

  Pool _pool;

  @override
  Future<List<Pool>> pools() async => [_pool];

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) {
    _pool = _pool.copyWith(
      members: [
        ..._pool.members,
        PoolMember(id: 'late', quantityKg: _pool.remainingKg),
      ],
    );
    return Future.error(const PoolJoinException(PoolJoinFailure.full));
  }

  @override
  Future<Pool> create(Crop crop, {required int quantityKg}) =>
      throw UnimplementedError();
}

/// A repository that fails the way a network does, not the way a pool does.
class _OfflineRepository extends ScriptedPoolRepository {
  _OfflineRepository({this.reloadFails = false});

  /// When true, the join is refused as full and the reload then fails too.
  final bool reloadFails;
  bool _joined = false;

  @override
  Future<List<Pool>> pools() => _joined && reloadFails
      ? Future.error(Exception('offline'))
      : super.pools();

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) {
    _joined = true;
    return Future.error(
      reloadFails
          ? const PoolJoinException(PoolJoinFailure.full)
          : Exception('offline'),
    );
  }
}

/// Refuses a join, and then takes its time to read the list again.
class _SlowReload extends ScriptedPoolRepository {
  final slow = Completer<List<Pool>>();
  bool _joined = false;

  @override
  Future<List<Pool>> pools() => _joined ? slow.future : super.pools();

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) {
    _joined = true;
    return Future.error(const PoolJoinException(PoolJoinFailure.full));
  }
}

void main() {
  test('a slow reload never hides a pool started meanwhile', () async {
    final repository = _SlowReload();
    final container = _container(repository: repository);
    final old = await container.read(poolsProvider.future);
    final controller = container.read(poolsProvider.notifier);

    final refused = controller.join('x');
    await pumpEventQueue();
    final started = await controller.create(Crop.wheat, quantityKg: 200);
    repository.slow.complete(old);
    await refused;

    expect(container.read(poolsProvider).requireValue.first.id, started!.id);
  });

  test('loads the pools from the repository', () async {
    final container = _container();

    final pools = await container.read(poolsProvider.future);

    expect(pools.map((p) => p.id), contains('paddy-bheden'));
  });

  test('an empty repository gives an empty list, not an error', () async {
    final container = _container(repository: ScriptedPoolRepository(pools: []));

    final pools = await container.read(poolsProvider.future);

    expect(pools, isEmpty);
    expect(container.read(poolsProvider).hasError, isFalse);
  });

  group('create', () {
    test('starts a pool with the lot it is given, at the top', () async {
      final container = _container();
      await container.read(poolsProvider.future);

      final pool = await container
          .read(poolsProvider.notifier)
          .create(Crop.maize, quantityKg: 640);

      expect(pool?.members.single.quantityKg, 640);
      expect(container.read(poolsProvider).value?.first.id, pool?.id);
    });

    test('a lot of zero is refused and the list is left alone', () async {
      final container = _container();
      final before = await container.read(poolsProvider.future);

      final pool = await container
          .read(poolsProvider.notifier)
          .create(Crop.maize, quantityKg: 0);

      expect(pool, isNull);
      expect(container.read(poolsProvider).value, before);
    });
  });

  group('join', () {
    test('adds the farmer lot and updates only that pool', () async {
      final container = _container();
      final before = await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('paddy-bheden');

      expect(result.joined, isTrue);
      expect(result.addedKg, 200);
      final after = container.read(poolsProvider).requireValue;
      expect(after.map((p) => p.id), before.map((p) => p.id));
      for (var i = 0; i < after.length; i++) {
        if (after[i].id == 'paddy-bheden') {
          expect(after[i].totalKg, before[i].totalKg + 200);
          expect(after[i].hasJoined, isTrue);
        } else {
          expect(after[i].totalKg, before[i].totalKg);
          expect(after[i].hasJoined, isFalse);
        }
      }
    });

    test('uses the farmer lot, whatever its size', () async {
      final container = _container(lotKg: 350);
      await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('maize-sohela');

      expect(result.addedKg, 350);
    });

    test('reports the smaller amount when the pool has less room', () async {
      final container = _container(lotKg: 900);
      await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('paddy-attabira');

      expect(result.addedKg, 200);
      final pool = container
          .read(poolsProvider)
          .requireValue
          .firstWhere((p) => p.id == 'paddy-attabira');
      expect(pool.isFull, isTrue);
    });

    test('a full pool is refused and nothing changes', () async {
      final container = _container();
      final before = await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('maize-bhatli');

      expect(result.joined, isFalse);
      expect(result.failure, PoolJoinFailure.full);
      final after = container.read(poolsProvider).requireValue;
      expect(after.map((p) => p.totalKg), before.map((p) => p.totalKg));
    });

    test('a second join is refused and adds nothing', () async {
      final container = _container();
      await container.read(poolsProvider.future);
      final controller = container.read(poolsProvider.notifier);
      await controller.join('paddy-bheden');
      final total = container
          .read(poolsProvider)
          .requireValue
          .firstWhere((p) => p.id == 'paddy-bheden')
          .totalKg;

      final again = await controller.join('paddy-bheden');

      expect(again.failure, PoolJoinFailure.alreadyJoined);
      final after = container
          .read(poolsProvider)
          .requireValue
          .firstWhere((p) => p.id == 'paddy-bheden');
      expect(after.totalKg, total);
    });

    // Value: protects=a pool another farmer filled shows as full after our join is refused; fails_when=the list is left stale and offers the same join again; why_new=the repository test covers the refusal, not the list repair; seam=none; no_claim=real backend timing
    test('a refused join reloads a list that had gone stale', () async {
      final repository = _FilledByAnotherFarmer(
        _pool('a', lots: [400], targetKg: 1000),
      );
      final container = _container(repository: repository);
      final stale = await container.read(poolsProvider.future);
      expect(stale.single.isFull, isFalse);

      final result = await container.read(poolsProvider.notifier).join('a');

      expect(result.failure, PoolJoinFailure.full);
      expect(container.read(poolsProvider).requireValue.single.isFull, isTrue);
    });

    // Value: protects=a network failure during a join becomes a refusal the screen can show; fails_when=the error escapes the controller and the farmer sees nothing; why_new=the repository tests only cover named refusals; seam=none; no_claim=real network errors (a thrown StateError stands in)
    test('an unexpected failure is reported, not thrown', () async {
      final container = _container(repository: _OfflineRepository());
      final before = await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('paddy-bheden');

      expect(result.failure, PoolJoinFailure.unavailable);
      expect(container.read(poolsProvider).requireValue, before);
    });

    test(
      'a refusal whose reload fails keeps the list and still refuses',
      () async {
        final container = _container(
          repository: _OfflineRepository(reloadFails: true),
        );
        final before = await container.read(poolsProvider.future);

        final result = await container
            .read(poolsProvider.notifier)
            .join('paddy-bheden');

        expect(result.failure, PoolJoinFailure.full);
        expect(container.read(poolsProvider).requireValue, before);
        expect(container.read(poolsProvider).hasError, isFalse);
      },
    );

    test('an unknown pool is refused', () async {
      final container = _container();
      await container.read(poolsProvider.future);

      final result = await container
          .read(poolsProvider.notifier)
          .join('no-such-pool');

      expect(result.failure, PoolJoinFailure.notFound);
    });
  });
}
