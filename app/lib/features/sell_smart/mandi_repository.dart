import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';
import '../../core/places.dart';
import 'price_forecast.dart';

/// The crops the app prices. Demo mode has samples for [fieldCrops]; a real
/// server has daily prices for [liveSellCrops].
enum Crop {
  paddy,
  wheat,
  maize,
  tomato,
  onion;

  /// Crops with a season calendar, village pools and demo prices.
  static const fieldCrops = [paddy, wheat, maize];

  /// What Sell Smart offers with a server: the government buys paddy at a
  /// published rate, and Odisha mandis report tomato and onion daily. They
  /// report little or nothing for wheat and maize, which other states do.
  static List<Crop> liveSellCrops(String state) =>
      state == homeState ? const [paddy, tomato, onion] : values;

  /// Reads a `?crop=` route value. Unknown, empty or missing values give null,
  /// so a bad link opens the default crop instead of failing.
  static Crop? tryParse(String? value) => Crop.values.asNameMap()[value];
}

/// What kind of place buys the crop.
enum MandiKind {
  /// An ordinary mandi, paying the day's market price.
  market,

  /// A government procurement centre, paying the minimum support price (MSP).
  /// The farmer registers first and the money can take a few days.
  procurement;

  static MandiKind parse(Object? value) =>
      MandiKind.values.asNameMap()[value] ?? MandiKind.market;
}

/// A market the farmer can sell at.
class Mandi {
  const Mandi({
    required this.id,
    required this.names,
    required this.distanceKm,
    required this.transportCostPerKm,
    this.kind = MandiKind.market,
    this.storageCostPerQuintal = 0,
    this.feePercent = 0,
  }) : assert(distanceKm >= 0),
       assert(transportCostPerKm >= 0),
       assert(storageCostPerQuintal >= 0),
       assert(feePercent >= 0 && feePercent < 100);

  final String id;

  final MandiKind kind;

  /// Rupees per quintal to keep the crop until it is sold there.
  final double storageCostPerQuintal;

  /// Commission and market fees, in percent of the price.
  final double feePercent;

  bool get isProcurement => kind == MandiKind.procurement;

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

  /// Rupees per quintal to keep the crop until it is sold here.
  double get storageCost => mandi.storageCostPerQuintal;

  /// Commission and market fees per quintal.
  double get fees => price * mandi.feePercent / 100;

  /// What the farmer takes home per quintal: the price minus [transportCost],
  /// [storageCost] and [fees]. Not rounded: callers round for display only,
  /// so ranking never loses the fraction.
  double get netPrice => price - transportCost - storageCost - fees;

  /// What a lot of [quintals] brings home, in whole rupees.
  int netForQuintals(int quintals) => (netPrice * quintals).round();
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

enum VerdictReason { low, normal, high }

/// "Sell now" or "Hold", with the reason and the number behind it.
class SellVerdict {
  const SellVerdict({
    required this.action,
    required this.reason,
    required this.weekChangePercent,
    required this.averageGapPercent,
  });

  final VerdictAction action;
  final VerdictReason reason;

  /// Price change over the last 7 days in whole percent; negative when it fell.
  final int weekChangePercent;

  /// Today's price against the average of the last 30 days in whole percent;
  /// negative when it is under.
  final int averageGapPercent;
}

/// Days back the week's change looks.
const int verdictLookbackDays = 7;

/// Days the usual price is averaged over.
const int verdictAverageDays = 30;

/// Hold when today's price is at least this many percent under the average.
const int holdBelowPercent = 10;

/// The price is "high" when it is at least this many percent over the average.
const int highAbovePercent = 10;

/// Fewest prices in the average window for a verdict.
const int verdictMinPrices = 8;

/// The verdict rule, the same as the backend's chat advice. Compares today's
/// price with the average of the last 30 days: 10% or more under is Hold (such
/// dips usually recover within a week); anything else is Sell now, whether
/// near the usual level or well above it. A price that rose this week is not
/// more likely to keep rising, so the week's move is only reported.
/// [history] is one price per day, oldest first, today last. Returns null with
/// fewer than 8 prices in the window.
SellVerdict? sellVerdict(List<int> history) {
  if (history.isEmpty) return null;
  final today = history.last;
  final month = history.length > verdictAverageDays
      ? history.sublist(history.length - verdictAverageDays)
      : history;
  if (month.length < verdictMinPrices || today <= 0) return null;

  final sum = month.fold<int>(0, (total, price) => total + price);
  // Whole-number maths: no rounding error at the 10% boundary.
  final gap = (today * month.length - sum) * 100;
  final reason = gap <= -sum * holdBelowPercent
      ? VerdictReason.low
      : gap >= sum * highAbovePercent
      ? VerdictReason.high
      : VerdictReason.normal;

  final weekAgo = history.length > verdictLookbackDays
      ? history[history.length - 1 - verdictLookbackDays]
      : today;
  return SellVerdict(
    action: reason == VerdictReason.low
        ? VerdictAction.hold
        : VerdictAction.sellNow,
    reason: reason,
    weekChangePercent: weekAgo > 0 ? ((today - weekAgo) * 100 / weekAgo).round() : 0,
    averageGapPercent: (gap / sum).round(),
  );
}

/// Everything known about one crop's market.
class CropMarket {
  const CropMarket({
    required this.crop,
    required this.referenceMandi,
    required this.history,
    required this.quotes,
    this.procurement,
    this.forecast,
    this.cachedAt,
    this.asOf,
  });

  final Crop crop;

  /// What the government procurement centre pays for this crop (the minimum
  /// support price), or null when it does not buy it. Kept apart from
  /// [quotes]: it is a different kind of sale, with registration and a wait
  /// for the money.
  final MandiQuote? procurement;

  /// The server's forecast for [referenceMandi], or null to work one out on
  /// the phone from [history].
  final PriceForecast? forecast;

  /// The mandi [history] belongs to: the district's main market.
  final Mandi referenceMandi;

  /// One price per day at [referenceMandi], oldest first, today last.
  final List<int> history;

  /// Today's price at each nearby mandi.
  final List<MandiQuote> quotes;

  /// When these prices were saved, when they are the last saved copy because
  /// the latest read failed. Null for fresh prices.
  final DateTime? cachedAt;

  /// The day of the last price in [history], or null when the source does not
  /// say, as in demo mode, where it counts as today.
  final DateTime? asOf;

  /// [asOf] when it is before [today], so the screens can say which day the
  /// price is from instead of calling it today's. Null for today's price.
  DateTime? olderThan(DateTime today) {
    final day = asOf;
    return day != null && day.isBefore(DateTime(today.year, today.month, today.day))
        ? day
        : null;
  }

  /// The same market marked as a saved copy from [savedAt].
  CropMarket asSavedCopy(DateTime savedAt) => CropMarket(
    crop: crop,
    referenceMandi: referenceMandi,
    history: history,
    quotes: quotes,
    procurement: procurement,
    forecast: forecast,
    cachedAt: savedAt,
    asOf: asOf,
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
  'procurement': market.procurement == null
      ? null
      : {
          'mandi': _mandiToJson(market.procurement!.mandi),
          'price': market.procurement!.price,
        },
  'forecast': market.forecast?.toJson(),
  'asOf': market.asOf?.toIso8601String(),
};

MandiQuote _quoteFromJson(Object? json) {
  final map = json! as Map<String, dynamic>;
  return MandiQuote(
    mandi: _mandiFromJson(map['mandi']),
    price: map['price'] as int,
  );
}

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
    procurement: map['procurement'] == null
        ? null
        : _quoteFromJson(map['procurement']),
    forecast: map['forecast'] == null
        ? null
        : PriceForecast.fromJson(map['forecast'] as Map<String, dynamic>),
    asOf: _day(map['asOf']),
  );
}

Map<String, Object?> _mandiToJson(Mandi mandi) => {
  'id': mandi.id,
  'names': {for (final e in mandi.names.entries) e.key.code: e.value},
  'distanceKm': mandi.distanceKm,
  'transportCostPerKm': mandi.transportCostPerKm,
  'kind': mandi.kind.name,
  'storageCostPerQuintal': mandi.storageCostPerQuintal,
  'feePercent': mandi.feePercent,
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
    kind: MandiKind.parse(map['kind']),
    storageCostPerQuintal: _number(map['storageCostPerQuintal']),
    feePercent: _number(map['feePercent']),
  );
}

/// A number the server or the cache may leave out: missing means none.
double _number(Object? value) => (value as num?)?.toDouble() ?? 0;

/// A date the server or the cache may leave out.
DateTime? _day(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// The verdict and the ranked mandi list for one crop. The single place the
/// voice chat card and the Sell Smart screen get their advice from.
class SellAdvice {
  const SellAdvice({
    required this.verdict,
    required this.ranked,
    this.options = const [],
    this.forecast,
    this.wait,
  });

  /// Null when the price history is too short to judge.
  final SellVerdict? verdict;
  final List<MandiQuote> ranked;

  /// Every way to sell, best net first: the mandis in [ranked] and, when the
  /// crop has one, the government procurement centre.
  final List<MandiQuote> options;

  /// Expected price and range a week ahead, or null with too little history.
  final PriceForecast? forecast;

  /// Sell now or wait, from [forecast]. Null when there is no forecast.
  final WaitAdvice? wait;
}

SellAdvice adviseSale(CropMarket market) {
  final forecast = market.forecast ?? forecastFromHistory(market.history);
  return SellAdvice(
    verdict: sellVerdict(market.history),
    ranked: rankByNetPrice(market.quotes),
    options: rankByNetPrice([?market.procurement, ...market.quotes]),
    forecast: forecast,
    wait: forecast == null
        ? null
        : waitAdvice(
            forecast,
            today: market.history.last,
            holdCostPerQuintal: market.referenceMandi.storageCostPerQuintal,
          ),
  );
}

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
  storageCostPerQuintal: 3,
  feePercent: 1.5,
);
const _bargarh = Mandi(
  id: 'bargarh',
  names: {AppLanguage.english: 'Bargarh', AppLanguage.hindi: 'बरगढ़'},
  distanceKm: 42,
  transportCostPerKm: 1.0,
  storageCostPerQuintal: 5,
  feePercent: 1.5,
);
const _padampur = Mandi(
  id: 'padampur',
  names: {AppLanguage.english: 'Padampur', AppLanguage.hindi: 'पद्मपुर'},
  distanceKm: 64,
  transportCostPerKm: 1.25,
  storageCostPerQuintal: 8,
  feePercent: 1.5,
);
const _sambalpur = Mandi(
  id: 'sambalpur',
  names: {AppLanguage.english: 'Sambalpur', AppLanguage.hindi: 'संबलपुर'},
  distanceKm: 80,
  transportCostPerKm: 1.25,
  storageCostPerQuintal: 10,
  feePercent: 1.5,
);
const _jharsuguda = Mandi(
  id: 'jharsuguda',
  names: {AppLanguage.english: 'Jharsuguda', AppLanguage.hindi: 'झारसुगुड़ा'},
  distanceKm: 96,
  transportCostPerKm: 1.5,
  storageCostPerQuintal: 12,
  feePercent: 1.5,
);

// Government procurement centre for paddy, 12 km away. The price is the
// 2026-27 minimum support price for common paddy, Rs 2,441 a quintal
// (Cabinet decision of 13 May 2026). No market fee; the farmer registers
// first and payment can take a few days.
const _bargarhProcurement = Mandi(
  id: 'procurement-bargarh',
  names: {
    AppLanguage.english: 'Government procurement (MSP)',
    AppLanguage.hindi: 'सरकारी खरीद (एमएसपी)',
  },
  distanceKm: 12,
  transportCostPerKm: 1.0,
  kind: MandiKind.procurement,
);
const _paddyMsp = 2441;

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
// Climbing steadily: the local forecast says wait, but the verdict follows the
// 30-day average, which a rise does not change.
const _wheatHistory = <int>[
  2296, //
  2300, 2304, 2301, 2308, 2312, 2309, 2316, 2320, 2318, 2324,
  2330, 2327, 2334, 2338, 2336, 2342, 2348, 2346, 2352, 2358,
  2356, 2364, 2370, 2384, 2396, 2410, 2422, 2436, 2444, 2450,
];
// Well under its 30-day average at the end: "Hold", for a dip that usually
// recovers.
const _maizeHistory = <int>[
  1994, //
  2156, 2164, 2158, 2162, 2156, 2164, 2160, 2160, 2156, 2164,
  2158, 2162, 2156, 2164, 2160, 2160, 2156, 2164, 2158, 2162,
  2060, 1960, 1900, 1870, 1862, 1860, 1861, 1860, 1861, 1860,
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
      procurement: MandiQuote(mandi: _bargarhProcurement, price: _paddyMsp),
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
  Future<CropMarket> market(Crop crop) => Future.value(
    _markets[crop] ??
        CropMarket(
          crop: crop,
          referenceMandi: _bargarh,
          history: const [],
          quotes: const [],
        ),
  );
}

/// Prices from the backend's `GET /mandis/prices`.
class ApiMandiRepository implements MandiRepository {
  const ApiMandiRepository(this._api, {this.place = const {}});

  final ApiClient _api;

  /// The farmer's district and state, which decide the mandis.
  final Map<String, String> place;

  @override
  Future<CropMarket> market(Crop crop) async {
    final Map<String, dynamic> json;
    try {
      json = await _api.getMap('/mandis/prices', {
        'crop': crop.name,
        ...place,
      });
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
      procurement: json['procurement'] == null
          ? null
          : MandiQuote(
              mandi: _mandi(
                (json['procurement'] as Map<String, dynamic>)['mandi']
                    as Map<String, dynamic>,
              ),
              price:
                  (json['procurement'] as Map<String, dynamic>)['price'] as int,
            ),
      forecast: json['forecast'] == null
          ? null
          : PriceForecast.fromJson(json['forecast'] as Map<String, dynamic>),
      asOf: _day(json['asOf']),
    );
  }

  static Mandi _mandi(Map<String, dynamic> json) => Mandi(
    id: json['id'] as String,
    names: namesFromJson(json['names']),
    distanceKm: json['distanceKm'] as int,
    transportCostPerKm: (json['transportCostPerKm'] as num).toDouble(),
    kind: MandiKind.parse(json['kind']),
    storageCostPerQuintal: _number(json['storageCostPerQuintal']),
    feePercent: _number(json['feePercent']),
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

/// The cache key of the saved prices of [crop] in [place].
String mandiCacheKey(Crop crop, String place) => 'mandi-${crop.name}$place';

/// [query], from a farmer's place, as the end of a cache key.
String placeCacheSuffix(Map<String, String> query) =>
    query.values.map((name) => '-$name').join();

/// Keeps the last good prices. When a read fails and prices were saved, gives
/// them back marked with when they were saved ([CropMarket.cachedAt]).
class CachingMandiRepository implements MandiRepository {
  const CachingMandiRepository(this.inner, this.cache, {this.place = ''});

  final MandiRepository inner;
  final LastKnownCache cache;

  /// Kept apart in the saved copies, so a farmer who moves is never shown the
  /// prices of the place before.
  final String place;

  @override
  Future<CropMarket> market(Crop crop) async {
    final key = mandiCacheKey(crop, place);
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

/// Both modes keep the last good prices. Demo mode adds the offline switch;
/// with a backend a failed read falls back to the saved copy.
final mandiRepositoryProvider = Provider<MandiRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  if (api != null) {
    final place = ref.watch(farmerPlaceProvider).query;
    return CachingMandiRepository(
      ApiMandiRepository(api, place: place),
      ref.watch(lastKnownCacheProvider),
      place: placeCacheSuffix(place),
    );
  }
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
      : readLive(
          ref,
          () => repository.market(crop),
          isSaved: (market) => market.cachedAt != null,
        );
});
