import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sell_smart/mandi_repository.dart';
import '../sell_smart/price_forecast.dart';
import '../village_pool/pool_controller.dart';
import '../village_pool/pool_repository.dart';

/// The crop of the farmer story.
const storyCrop = Crop.paddy;

/// The farmer's lot in the story, in quintals.
const storyQuintals = 10;

enum StoryAction {
  /// Sell now at [FarmerStory.best].
  sellNow,

  /// Hold the crop about a week, then sell at [FarmerStory.best].
  waitThenSell,
}

/// One farmer with ten quintals of paddy: where to sell, what the price may
/// do, what sharing a truck saves, and the one thing to do. Everything comes
/// from the same market and pool data as the Sell Smart and Village Pool
/// screens, so the story never disagrees with them.
class FarmerStory {
  const FarmerStory({
    required this.best,
    required this.bestMandi,
    required this.forecast,
    required this.action,
    this.pool,
    this.truck,
  });

  /// The way of selling that leaves the most in hand, a mandi or the
  /// government procurement centre.
  final MandiQuote best;

  /// The best ordinary mandi, to compare with when [best] is procurement.
  final MandiQuote? bestMandi;

  final PriceForecast? forecast;
  final StoryAction action;

  /// The village pool the lot would join, and the farmer's transport in its
  /// truck against alone. Null when no paddy pool is open.
  final Pool? pool;
  final TruckShare? truck;

  int get takeHomeRupees => best.netForQuintals(storyQuintals);

  /// How much more [best] leaves than [bestMandi] for the whole lot, or null
  /// when [best] is the best mandi.
  int? get extraOverMandiRupees {
    final mandi = bestMandi;
    if (mandi == null || identical(mandi, best)) return null;
    final extra = takeHomeRupees - mandi.netForQuintals(storyQuintals);
    return extra > 0 ? extra : null;
  }
}

/// Works the story out of [market] and [pools], or null when [market] has no
/// way to sell.
///
/// Waiting only matters for a market price. The procurement price is fixed,
/// so when procurement is best the advice is to sell there, not to wait.
FarmerStory? buildFarmerStory(CropMarket market, List<Pool> pools) {
  final advice = adviseSale(market);
  final best = advice.options.firstOrNull;
  if (best == null) return null;

  final waits = !best.mandi.isProcurement && advice.wait == WaitAdvice.wait;

  Pool? pool;
  TruckShare? truck;
  for (final candidate in pools) {
    if (candidate.crop == market.crop &&
        candidate.isLocal &&
        !candidate.isFull) {
      pool = candidate;
      break;
    }
  }
  if (pool != null) {
    const you = PoolMember(
      id: 'story-you',
      quantityKg: storyQuintals * 100,
      isYou: true,
    );
    final joined = pool.copyWith(
      members: [...pool.members.where((m) => !m.isYou), you],
    );
    truck = poolSavings(joined)?.shareOf(you);
    if (truck == null) pool = null;
  }

  return FarmerStory(
    best: best,
    bestMandi: advice.ranked.firstOrNull,
    forecast: advice.forecast,
    action: waits ? StoryAction.waitThenSell : StoryAction.sellNow,
    pool: pool,
    truck: truck,
  );
}

/// The story for the farmer's crop. A pool list that cannot be read leaves
/// out the pool step; a market that cannot be read is an error.
final farmerStoryProvider = FutureProvider.autoDispose<FarmerStory?>((
  ref,
) async {
  final market = await ref.watch(cropMarketProvider(storyCrop).future);
  List<Pool> pools;
  try {
    pools = await ref.watch(poolsProvider.future);
  } on Exception {
    pools = const [];
  }
  return buildFarmerStory(market, pools);
});
