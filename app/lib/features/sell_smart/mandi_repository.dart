import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';

/// Crops that have sample prices in the demo.
enum Crop {
  paddy,
  wheat,
  maize;

  /// Reads a `?crop=` route value. Unknown, empty or missing values give null,
  /// so a bad link opens the default crop instead of failing.
  static Crop? tryParse(String? value) => Crop.values.asNameMap()[value];
}

/// A market the farmer can sell at.
class Mandi {
  const Mandi({
    required this.id,
    required this.names,
    required this.distanceKm,
    required this.transportCostPerKm,
  }) : assert(distanceKm >= 0),
       assert(transportCostPerKm >= 0);

  final String id;

  /// The mandi's name in each language. English is the fallback for any
  /// language without an entry, so a new draft language needs no data change.
  final Map<AppLanguage, String> names;

  /// Road distance from the farmer, in kilometres.
  final int distanceKm;

  /// Cost of carrying one quintal one kilometre, in rupees.
  final double transportCostPerKm;

  String name(AppLanguage language) =>
      names[language] ?? names[AppLanguage.english] ?? id;
}

/// A mandi's price for one crop today, in rupees per quintal.
class MandiQuote {
  const MandiQuote({required this.mandi, required this.price})
    : assert(price >= 0);

  final Mandi mandi;
  final int price;

  /// Cost of carrying one quintal there: distance times rate.
  double get transportCost => mandi.distanceKm * mandi.transportCostPerKm;

  /// What the farmer takes home per quintal: the mandi price minus
  /// [transportCost]. Not rounded: callers round for display only, so ranking
  /// never loses the fraction.
  double get netPrice => price - transportCost;
}

/// Quotes best first by net price, not gross. Equal net prices go to the
/// nearer mandi, then to the lower id, so the order never depends on the input
/// order. Returns a new list.
List<MandiQuote> rankByNetPrice(Iterable<MandiQuote> quotes) {
  final ranked = quotes.toList();
  ranked.sort((a, b) {
    final byNet = b.netPrice.compareTo(a.netPrice);
    if (byNet != 0) return byNet;
    final byDistance = a.mandi.distanceKm.compareTo(b.mandi.distanceKm);
    if (byDistance != 0) return byDistance;
    return a.mandi.id.compareTo(b.mandi.id);
  });
  return ranked;
}

enum VerdictAction { sellNow, hold }

enum VerdictReason { rising, steady, falling }

/// "Sell now" or "Hold", with the reason and the number behind it.
class SellVerdict {
  const SellVerdict({
    required this.action,
    required this.reason,
    required this.weekChangePercent,
  });

  final VerdictAction action;
  final VerdictReason reason;

  /// Price change over the last 7 days in whole percent; negative when it fell.
  final int weekChangePercent;
}

/// Days back the verdict looks.
const int verdictLookbackDays = 7;

/// A rise of at least this many percent over the lookback means "Hold".
const int holdRisePercent = 2;

/// The verdict rule. Compares today's price with the price 7 days earlier:
/// a rise of 2% or more is Hold (still climbing, wait a few days); anything
/// else is Sell now, whether steady (within 2%) or falling (a drop of 2% or
/// more, sell before it falls further). [history] is one price per day, oldest
/// first, today last. Returns null when there are fewer than 8 days.
SellVerdict? sellVerdict(List<int> history) {
  if (history.length <= verdictLookbackDays) return null;
  final today = history.last;
  final before = history[history.length - 1 - verdictLookbackDays];
  if (before <= 0) return null;

  // Whole-number maths: no rounding error at the 2% boundary.
  final rise = (today - before) * 100;
  final reason = rise >= before * holdRisePercent
      ? VerdictReason.rising
      : rise <= -before * holdRisePercent
      ? VerdictReason.falling
      : VerdictReason.steady;
  return SellVerdict(
    action: reason == VerdictReason.rising
        ? VerdictAction.hold
        : VerdictAction.sellNow,
    reason: reason,
    weekChangePercent: (rise / before).round(),
  );
}

/// Everything known about one crop's market.
class CropMarket {
  const CropMarket({
    required this.crop,
    required this.referenceMandi,
    required this.history,
    required this.quotes,
    this.cachedAt,
  });

  final Crop crop;

  /// The mandi [history] belongs to: the district's main market.
  final Mandi referenceMandi;

  /// One price per day at [referenceMandi], oldest first, today last.
  final List<int> history;

  /// Today's price at each nearby mandi.
  final List<MandiQuote> quotes;

  /// When these prices were saved, when they are the last saved copy because
  /// the latest read failed. Null for fresh prices.
  final DateTime? cachedAt;

  /// The same market marked as a saved copy from [savedAt].
  CropMarket asSavedCopy(DateTime savedAt) => CropMarket(
    crop: crop,
    referenceMandi: referenceMandi,
    history: history,
    quotes: quotes,
    cachedAt: savedAt,
  );
}

/// [market] as JSON the cache can keep. Round-trips with [cropMarketFromJson].
Object? cropMarketToJson(CropMarket market) => {
  'crop': market.crop.name,
  'referenceMandi': _mandiToJson(market.referenceMandi),
  'history': market.history,
  'quotes': [
    for (final q in market.quotes)
      {'mandi': _mandiToJson(q.mandi), 'price': q.price},
  ],
};

CropMarket cropMarketFromJson(Object? json) {
  final map = json! as Map<String, dynamic>;
  return CropMarket(
    crop: Crop.values.byName(map['crop'] as String),
    referenceMandi: _mandiFromJson(map['referenceMandi']),
    history: [for (final p in map['history'] as List) p as int],
    quotes: [
      for (final q in map['quotes'] as List)
        MandiQuote(
          mandi: _mandiFromJson((q as Map<String, dynamic>)['mandi']),
          price: q['price'] as int,
        ),
    ],
  );
}

Map<String, Object?> _mandiToJson(Mandi mandi) => {
  'id': mandi.id,
  'names': {for (final e in mandi.names.entries) e.key.code: e.value},
  'distanceKm': mandi.distanceKm,
  'transportCostPerKm': mandi.transportCostPerKm,
};

Mandi _mandiFromJson(Object? json) {
  final map = json! as Map<String, dynamic>;
  final byCode = {for (final l in AppLanguage.values) l.code: l};
  return Mandi(
    id: map['id'] as String,
    names: {
      for (final e in (map['names'] as Map<String, dynamic>).entries)
        ?byCode[e.key]: e.value as String,
    },
    distanceKm: map['distanceKm'] as int,
    transportCostPerKm: (map['transportCostPerKm'] as num).toDouble(),
  );
}

/// The verdict and the ranked mandi list for one crop. The single place the
/// voice chat card and the Sell Smart screen get their advice from.
class SellAdvice {
  const SellAdvice({required this.verdict, required this.ranked});

  /// Null when the price history is too short to judge.
  final SellVerdict? verdict;
  final List<MandiQuote> ranked;
}

SellAdvice adviseSale(CropMarket market) => SellAdvice(
  verdict: sellVerdict(market.history),
  ranked: rankByNetPrice(market.quotes),
);

/// The single source of mandi prices. The demo uses
/// [ScriptedMandiRepository]; with a backend it is [ApiMandiRepository].
abstract interface class MandiRepository {
  Future<CropMarket> market(Crop crop);
}

// Sample data for the demo. The prices are not real market data.
//
// The paddy numbers are pinned to the scripted voice answer and its recording
// (voice_assistant.dart): Rs 2,090 at Bargarh, 42 km away, "sell now" because
// the price is steady. A test fails if either side drifts.
const _attabira = Mandi(
  id: 'attabira',
  names: {AppLanguage.english: 'Attabira', AppLanguage.hindi: 'अटाबिरा'},
  distanceKm: 18,
  transportCostPerKm: 1.0,
);
const _bargarh = Mandi(
  id: 'bargarh',
  names: {AppLanguage.english: 'Bargarh', AppLanguage.hindi: 'बरगढ़'},
  distanceKm: 42,
  transportCostPerKm: 1.0,
);
const _padampur = Mandi(
  id: 'padampur',
  names: {AppLanguage.english: 'Padampur', AppLanguage.hindi: 'पद्मपुर'},
  distanceKm: 64,
  transportCostPerKm: 1.25,
);
const _sambalpur = Mandi(
  id: 'sambalpur',
  names: {AppLanguage.english: 'Sambalpur', AppLanguage.hindi: 'संबलपुर'},
  distanceKm: 80,
  transportCostPerKm: 1.25,
);
const _jharsuguda = Mandi(
  id: 'jharsuguda',
  names: {AppLanguage.english: 'Jharsuguda', AppLanguage.hindi: 'झारसुगुड़ा'},
  distanceKm: 96,
  transportCostPerKm: 1.5,
);

// Prices at Bargarh, one per day, oldest first: 30 days ago up to today, so
// 31 values. The chart's 7-day window is the last 8, the same 7-day look-back
// the verdict rule uses.

// Steady at the end: "Sell now", matching the scripted voice answer.
const _paddyHistory = <int>[
  2036, //
  2040, 2044, 2048, 2046, 2050, 2054, 2052, 2058, 2062, 2060,
  2066, 2064, 2070, 2068, 2072, 2076, 2074, 2078, 2080, 2078,
  2082, 2084, 2080, 2086, 2084, 2088, 2086, 2090, 2088, 2090,
];
// Climbing fast at the end: the demo's "Hold".
const _wheatHistory = <int>[
  2296, //
  2300, 2304, 2301, 2308, 2312, 2309, 2316, 2320, 2318, 2324,
  2330, 2327, 2334, 2338, 2336, 2342, 2348, 2346, 2352, 2358,
  2356, 2364, 2370, 2384, 2396, 2410, 2422, 2436, 2444, 2450,
];
// Falling at the end: "Sell now" for a different reason than paddy.
const _maizeHistory = <int>[
  1994, //
  1990, 1986, 1992, 1988, 1984, 1990, 1986, 1982, 1988, 1984,
  1980, 1986, 1982, 1978, 1984, 1980, 1976, 1982, 1978, 1974,
  1970, 1952, 1930, 1918, 1906, 1894, 1884, 1876, 1868, 1860,
];

/// Seeded prices for three crops at five nearby mandis. The last history
/// price of each crop is its Bargarh quote.
class ScriptedMandiRepository implements MandiRepository {
  const ScriptedMandiRepository();

  static const _markets = <Crop, CropMarket>{
    Crop.paddy: CropMarket(
      crop: Crop.paddy,
      referenceMandi: _bargarh,
      history: _paddyHistory,
      quotes: [
        MandiQuote(mandi: _attabira, price: 2055),
        MandiQuote(mandi: _bargarh, price: 2090),
        MandiQuote(mandi: _padampur, price: 2085),
        MandiQuote(mandi: _sambalpur, price: 2120),
        MandiQuote(mandi: _jharsuguda, price: 2100),
      ],
    ),
    Crop.wheat: CropMarket(
      crop: Crop.wheat,
      referenceMandi: _bargarh,
      history: _wheatHistory,
      quotes: [
        MandiQuote(mandi: _attabira, price: 2430),
        MandiQuote(mandi: _bargarh, price: 2450),
        MandiQuote(mandi: _padampur, price: 2470),
        MandiQuote(mandi: _sambalpur, price: 2530),
        MandiQuote(mandi: _jharsuguda, price: 2500),
      ],
    ),
    Crop.maize: CropMarket(
      crop: Crop.maize,
      referenceMandi: _bargarh,
      history: _maizeHistory,
      quotes: [
        MandiQuote(mandi: _attabira, price: 1845),
        MandiQuote(mandi: _bargarh, price: 1860),
        MandiQuote(mandi: _padampur, price: 1875),
        MandiQuote(mandi: _sambalpur, price: 1890),
        MandiQuote(mandi: _jharsuguda, price: 1900),
      ],
    ),
  };

  @override
  Future<CropMarket> market(Crop crop) => Future.value(_markets[crop]!);
}

/// Prices from the backend's `GET /mandis/prices`.
class ApiMandiRepository implements MandiRepository {
  const ApiMandiRepository(this._api);

  final ApiClient _api;

  @override
  Future<CropMarket> market(Crop crop) async {
    final Map<String, dynamic> json;
    try {
      json = await _api.getMap('/mandis/prices', {'crop': crop.name});
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) rethrow;
      // No prices for this crop yet. The screen has words for an empty market.
      return CropMarket(
        crop: crop,
        referenceMandi: const Mandi(
          id: '',
          names: {},
          distanceKm: 0,
          transportCostPerKm: 0,
        ),
        history: const [],
        quotes: const [],
      );
    }
    return CropMarket(
      crop: crop,
      referenceMandi: _mandi(json['referenceMandi'] as Map<String, dynamic>),
      history: (json['history'] as List<dynamic>).cast<int>(),
      quotes: [
        for (final quote
            in (json['quotes'] as List<dynamic>).cast<Map<String, dynamic>>())
          MandiQuote(
            mandi: _mandi(quote['mandi'] as Map<String, dynamic>),
            price: quote['price'] as int,
          ),
      ],
    );
  }

  static Mandi _mandi(Map<String, dynamic> json) => Mandi(
    id: json['id'] as String,
    names: namesFromJson(json['names']),
    distanceKm: json['distanceKm'] as int,
    transportCostPerKm: (json['transportCostPerKm'] as num).toDouble(),
  );
}

/// Fails like a lost connection while the demo's "no internet" switch is on,
/// and otherwise passes every read to [inner]. Demo mode only: a real client
/// fails by itself.
class DemoOfflineMandiRepository implements MandiRepository {
  const DemoOfflineMandiRepository(this.inner, {required this.isOffline});

  final MandiRepository inner;
  final bool Function() isOffline;

  @override
  Future<CropMarket> market(Crop crop) =>
      isOffline() ? Future.error(const OfflineException()) : inner.market(crop);
}

/// Keeps the last good prices. When a read fails and prices were saved, gives
/// them back marked with when they were saved ([CropMarket.cachedAt]).
class CachingMandiRepository implements MandiRepository {
  const CachingMandiRepository(this.inner, this.cache);

  final MandiRepository inner;
  final LastKnownCache cache;

  @override
  Future<CropMarket> market(Crop crop) async {
    final key = 'mandi-${crop.name}';
    final market = await cache.fetch(
      key,
      () => inner.market(crop),
      encode: cropMarketToJson,
      decode: cropMarketFromJson,
    );
    final savedAt = cache.staleSince(key);
    return savedAt == null ? market : market.asSavedCopy(savedAt);
  }
}

/// Demo mode keeps its saved copy and offline switch; with a backend, reads
/// go to the server.
final mandiRepositoryProvider = Provider<MandiRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  if (api != null) return ApiMandiRepository(api);
  return CachingMandiRepository(
    DemoOfflineMandiRepository(
      const ScriptedMandiRepository(),
      isOffline: () => ref.read(demoOfflineProvider),
    ),
    ref.watch(lastKnownCacheProvider),
  );
});

/// One crop's market. Kept alive on purpose (three crops, tiny): a chat card
/// that scrolls off screen and back must not reload and jump in height, and
/// the Sell Smart screen asks for all three at once so switching crops is
/// instant. Scripted prices never change; live ones are read again every
/// [liveRefresh].
final cropMarketProvider = FutureProvider.family<CropMarket, Crop>((ref, crop) {
  final repository = ref.watch(mandiRepositoryProvider);
  return ref.watch(apiClientProvider) == null
      ? repository.market(crop)
      : readLive(ref, () => repository.market(crop));
});
