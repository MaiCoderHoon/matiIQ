import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/last_known_cache.dart';
import '../sell_smart/mandi_repository.dart' show Crop;
import 'pool_repository.dart';

/// The farmer's own lot, in kilograms: what "Join pool" adds, and what the
/// create sheet starts with. A fixed demo value; a real app would read it
/// from the farmer's profile.
final farmerLotKgProvider = Provider<int>((ref) => 200);

/// What a join did: either [addedKg] went into the pool, or it was refused
/// for [failure]. [addedKg] can be less than the farmer's lot when the pool
/// had less room.
class JoinResult {
  const JoinResult.joined(int kg) : addedKg = kg, failure = null;
  const JoinResult.refused(PoolJoinFailure reason)
    : addedKg = null,
      failure = reason;

  final int? addedKg;
  final PoolJoinFailure? failure;

  bool get joined => failure == null;
}

/// How often the pools of a real backend are read again.
const poolRefresh = Duration(minutes: 1);

/// The pools on screen. The repository owns the pools; this keeps what it
/// last returned so the list and the detail view read the same thing.
class PoolsController extends AsyncNotifier<List<Pool>> {
  /// Counts the changes made to the list, so a slow reload never puts an
  /// older list over a newer one.
  int _version = 0;

  @override
  Future<List<Pool>> build() {
    final repository = ref.watch(poolRepositoryProvider);
    ref.onDispose(() => _version++);
    // Neighbours join from their own phones. In the demo nobody else can.
    if (ref.watch(apiClientProvider) != null) {
      final timer = Timer.periodic(poolRefresh, (_) => _reload(repository));
      ref.onDispose(timer.cancel);
    }
    return repository.pools();
  }

  /// Joins the farmer, with their lot, to the pool [poolId].
  ///
  /// A refusal reloads the list: the screen was showing something the
  /// repository no longer agrees with (a pool that filled up meanwhile), and
  /// it should now show the truth rather than offer the same join again.
  Future<JoinResult> join(String poolId) async {
    final repository = ref.read(poolRepositoryProvider);
    try {
      final updated = await repository.join(
        poolId,
        quantityKg: ref.read(farmerLotKgProvider),
      );
      final current = state.valueOrNull ?? const <Pool>[];
      _version++;
      state = AsyncData([
        for (final pool in current) pool.id == updated.id ? updated : pool,
      ]);
      return JoinResult.joined(
        updated.members.lastWhere((m) => m.isYou).quantityKg,
      );
    } on PoolJoinException catch (error) {
      await _reload(repository);
      return JoinResult.refused(error.failure);
    } on Exception catch (error) {
      // A real backend can fail in ways the interface does not name. The
      // farmer gets a message and the list stays as it was.
      debugPrint('PoolsController: join failed: $error');
      return const JoinResult.refused(PoolJoinFailure.unavailable);
    }
  }

  /// Starts a pool of [crop] in the farmer's village with [quantityKg] as
  /// their lot, and returns it, or null when the repository could not create
  /// it. The new pool goes to the top of the list.
  Future<Pool?> create(Crop crop, {required int quantityKg}) async {
    try {
      final pool = await ref
          .read(poolRepositoryProvider)
          .create(crop, quantityKg: quantityKg);
      _version++;
      state = AsyncData([pool, ...?state.valueOrNull]);
      return pool;
    } on Exception catch (error) {
      debugPrint('PoolsController: create failed: $error');
      return null;
    }
  }

  /// Replaces the list with the repository's. When that fails too, the list
  /// stays as it was.
  Future<void> _reload(PoolRepository repository) async {
    final version = _version;
    try {
      final pools = await repository.pools();
      if (version == _version) state = AsyncData(pools);
    } on Exception catch (error) {
      debugPrint('PoolsController: reload failed: $error');
    }
  }
}

final poolsProvider = AsyncNotifierProvider<PoolsController, List<Pool>>(
  PoolsController.new,
);

/// When the pool list now showing was saved, when the latest read failed and
/// the last saved list is what is on screen. Null for a fresh list.
final poolsSavedAtProvider = Provider<DateTime?>((ref) {
  ref.watch(poolsProvider);
  return ref.watch(lastKnownCacheProvider).staleSince(poolsCacheKey);
});
