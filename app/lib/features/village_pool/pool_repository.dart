import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';
import '../../core/profile.dart';
import '../sell_smart/mandi_repository.dart' show Crop;

/// One farmer's lot in a pool.
class PoolMember {
  const PoolMember({
    required this.id,
    required this.quantityKg,
    this.names = const {},
    this.isYou = false,
  }) : assert(quantityKg > 0);

  final String id;

  /// The farmer's name in each language. English is the fallback for any
  /// language without an entry. Empty for [isYou]: the screen says "You".
  final Map<AppLanguage, String> names;

  /// The lot this farmer adds, in kilograms.
  final int quantityKg;

  /// True for the person using the app.
  final bool isYou;

  String name(AppLanguage language) =>
      names[language] ?? names[AppLanguage.english] ?? id;
}

/// Several farmers' small lots of one crop in one village, pooled to fill a
/// truck for one buyer.
class Pool {
  Pool({
    required this.id,
    required this.crop,
    required this.villageNames,
    this.villageUnverified = false,
    required this.targetKg,
    required this.members,
    this.offerPaisePerKg,
    this.mandiPaisePerKg,
    this.buyerCount = 0,
    this.distanceKm = 0,
    this.truckCostRupees,
    this.soloRupeesPerQuintal,
  }) : assert(targetKg > 0),
       assert(truckCostRupees == null || truckCostRupees > 0),
       assert(soloRupeesPerQuintal == null || soloRupeesPerQuintal > 0),
       assert(offerPaisePerKg == null || offerPaisePerKg > 0),
       assert(mandiPaisePerKg == null || mandiPaisePerKg > 0),
       assert(buyerCount >= 0),
       assert(distanceKm >= 0);

  final String id;
  final Crop crop;

  /// The village's name in each language, English as the fallback.
  final Map<AppLanguage, String> villageNames;

  /// True when the farmer who started the pool typed the village and it is not
  /// from the government's list.
  final bool villageUnverified;

  /// A full truckload, in kilograms.
  final int targetKg;

  /// The buyer's offer in paise per kilogram, or null while no buyer has bid.
  /// Paise keep the money in whole numbers, so no share is ever off by a
  /// floating-point fraction.
  final int? offerPaisePerKg;

  /// What one farmer would get selling alone at the nearest mandi, in paise
  /// per kilogram, or null when not known. The pool's offer is compared with
  /// it.
  final int? mandiPaisePerKg;

  /// How many buyers have shown interest in the pool.
  final int buyerCount;

  /// How far the pool's village is from the farmer's, in kilometres. Zero is
  /// the farmer's own village.
  final int distanceKm;

  /// What hiring the whole truck costs for the pool's sale, in whole rupees,
  /// or null when not known.
  final int? truckCostRupees;

  /// What a farmer would pay to carry one quintal alone to the nearest mandi,
  /// in whole rupees, or null when not known. A small lot pays for a whole
  /// vehicle, so this is far above the truck's cost per quintal.
  final int? soloRupeesPerQuintal;

  final List<PoolMember> members;

  /// True when the pool is in the farmer's own village.
  bool get isLocal => distanceKm == 0;

  /// The whole truck's sale at the buyer's offer, in whole rupees, or null
  /// while there is no offer.
  int? get expectedSaleRupees {
    final offer = offerPaisePerKg;
    return offer == null ? null : memberShareRupees(totalKg, offer);
  }

  /// How much more a kilogram fetches in the pool than at the mandi, in
  /// paise, or null when the pool pays no more or either price is unknown.
  int? get extraPaisePerKg {
    final offer = offerPaisePerKg;
    final mandi = mandiPaisePerKg;
    if (offer == null || mandi == null || offer <= mandi) return null;
    return offer - mandi;
  }

  String villageName(AppLanguage language) =>
      villageNames[language] ?? villageNames[AppLanguage.english] ?? id;

  int get totalKg => poolTotalKg(members);
  int get remainingKg => (targetKg - totalKg).clamp(0, targetKg);
  int get percentFilled => percentFilledOf(totalKg, targetKg);
  bool get isFull => totalKg >= targetKg;
  bool get hasJoined => members.any((m) => m.isYou);

  /// What [member] would take home at the buyer's offer, in whole rupees, or
  /// null while there is no offer.
  int? shareRupees(PoolMember member) {
    final offer = offerPaisePerKg;
    return offer == null ? null : memberShareRupees(member.quantityKg, offer);
  }

  Pool copyWith({List<PoolMember>? members}) => Pool(
    id: id,
    crop: crop,
    villageNames: villageNames,
    villageUnverified: villageUnverified,
    targetKg: targetKg,
    offerPaisePerKg: offerPaisePerKg,
    mandiPaisePerKg: mandiPaisePerKg,
    buyerCount: buyerCount,
    distanceKm: distanceKm,
    truckCostRupees: truckCostRupees,
    soloRupeesPerQuintal: soloRupeesPerQuintal,
    members: members ?? this.members,
  );
}

/// One farmer's transport cost, alone and in the shared truck.
class TruckShare {
  const TruckShare({
    required this.member,
    required this.aloneRupees,
    required this.sharedRupees,
  });

  final PoolMember member;

  /// What the farmer would pay carrying the lot alone.
  final int aloneRupees;

  /// The farmer's part of the truck.
  final int sharedRupees;

  int get savingRupees => aloneRupees - sharedRupees;
}

/// What the pool's truck saves on transport.
class PoolSavings {
  const PoolSavings(this.shares);

  final List<TruckShare> shares;

  int get aloneRupees => shares.fold(0, (sum, s) => sum + s.aloneRupees);
  int get sharedRupees => shares.fold(0, (sum, s) => sum + s.sharedRupees);
  int get savingRupees => aloneRupees - sharedRupees;

  /// True when no farmer pays more in the truck than going alone. Pooling is
  /// only fair to offer when this holds.
  bool get everyoneSaves => shares.every((s) => s.savingRupees >= 0);

  /// The share of [member], or null for someone not in the pool.
  TruckShare? shareOf(PoolMember member) {
    for (final share in shares) {
      if (share.member.id == member.id) return share;
    }
    return null;
  }
}

/// Transport alone against transport in the shared truck for every member of
/// [pool], or null when the pool does not know its truck cost or the solo
/// rate.
///
/// The truck is split by weight over a full truck: a lot of 10% of the truck
/// pays 10% of the hire, even while the truck is still filling, so a share
/// never goes up when more farmers join. Shares are rounded up to a whole
/// rupee, so together they always cover the hire. The solo cost is rounded to
/// the nearest rupee.
PoolSavings? poolSavings(Pool pool) {
  final truck = pool.truckCostRupees;
  final solo = pool.soloRupeesPerQuintal;
  if (truck == null || solo == null) return null;
  final basisKg = pool.totalKg > pool.targetKg ? pool.totalKg : pool.targetKg;
  return PoolSavings([
    for (final member in pool.members)
      TruckShare(
        member: member,
        aloneRupees: (member.quantityKg * solo + 50) ~/ 100,
        sharedRupees: (truck * member.quantityKg + basisKg - 1) ~/ basisKg,
      ),
  ]);
}

/// Total kilograms in a pool.
int poolTotalKg(Iterable<PoolMember> members) =>
    members.fold(0, (sum, member) => sum + member.quantityKg);

/// How full a truck is, in whole percent. Rounded down, so a pool that is one
/// kilogram short never reads "100%". Clamped to 0..100.
int percentFilledOf(int totalKg, int targetKg) {
  if (targetKg <= 0) return 0;
  return (totalKg * 100 ~/ targetKg).clamp(0, 100);
}

/// A farmer's share of the buyer's offer: their kilograms times the offer per
/// kilogram, in whole rupees, halves rounded up. The shares of a pool can
/// differ from the pool's total by a rupee or two because each is rounded.
int memberShareRupees(int quantityKg, int offerPaisePerKg) =>
    (quantityKg * offerPaisePerKg + 50) ~/ 100;

enum PoolJoinFailure {
  notFound,
  full,
  alreadyJoined,
  invalidQuantity,

  /// The repository could not be reached or failed in some other way. Never
  /// thrown by the repository itself: the controller reports it.
  unavailable,
}

/// A join that was refused. Never thrown for a normal join.
class PoolJoinException implements Exception {
  const PoolJoinException(this.failure);

  final PoolJoinFailure failure;

  @override
  String toString() => 'PoolJoinException(${failure.name})';
}

/// The single source of village pools. The demo uses
/// [ScriptedPoolRepository]; with a backend it is [ApiPoolRepository]. The repository owns the pools: callers keep only
/// what it last returned.
abstract interface class PoolRepository {
  Future<List<Pool>> pools();

  /// Adds [quantityKg] from the farmer to the pool [poolId] and returns the
  /// updated pool. A pool that has less room than [quantityKg] takes only what
  /// fits. Throws [PoolJoinException] when the pool is unknown, already full,
  /// already has the farmer, or [quantityKg] is not positive.
  Future<Pool> join(String poolId, {required int quantityKg});

  /// Starts a pool of [crop] in the farmer's own village with the farmer's
  /// [quantityKg] as its first lot, and returns it. Throws
  /// [PoolJoinException] when [quantityKg] is not positive.
  Future<Pool> create(Crop crop, {required int quantityKg});
}

/// The most one farmer can put in a new pool: a new pool fills one truck.
const maxNewLotKg = ScriptedPoolRepository.newPoolTargetKg;

// Sample data for the demo. The names, villages and offers are not real.
const _you = 'you';

PoolMember _member(String id, int kg, String en, String hi) => PoolMember(
  id: id,
  quantityKg: kg,
  names: {AppLanguage.english: en, AppLanguage.hindi: hi},
);

/// Five pools: three still filling, one that a single lot of 200 kg fills, and
/// one already full. Bheden is the farmer's own village; the others are
/// nearby.
List<Pool> _seedPools() => [
  Pool(
    id: 'paddy-bheden',
    crop: Crop.paddy,
    villageNames: const {
      AppLanguage.english: 'Bheden',
      AppLanguage.hindi: 'भेडेन',
    },
    targetKg: 10000,
    offerPaisePerKg: 2150,
    mandiPaisePerKg: 2010,
    buyerCount: 3,
    truckCostRupees: 4500,
    soloRupeesPerQuintal: 90,
    members: [
      _member('ramesh', 1800, 'Ramesh Sahu', 'रमेश साहू'),
      _member('sunita', 1200, 'Sunita Bhoi', 'सुनीता भोई'),
      _member('kishore', 900, 'Kishore Nayak', 'किशोर नायक'),
      _member('laxmi', 1500, 'Laxmi Pradhan', 'लक्ष्मी प्रधान'),
      _member('dibakar', 1000, 'Dibakar Meher', 'दिवाकर मेहर'),
    ],
  ),
  Pool(
    id: 'maize-sohela',
    crop: Crop.maize,
    villageNames: const {
      AppLanguage.english: 'Sohela',
      AppLanguage.hindi: 'सोहेला',
    },
    targetKg: 8000,
    offerPaisePerKg: 1900,
    mandiPaisePerKg: 1820,
    buyerCount: 2,
    distanceKm: 12,
    truckCostRupees: 3600,
    soloRupeesPerQuintal: 85,
    members: [
      _member('pramod', 1400, 'Pramod Behera', 'प्रमोद बेहरा'),
      _member('gita', 900, 'Gita Naik', 'गीता नाइक'),
      _member('santosh', 1100, 'Santosh Bag', 'संतोष बाग'),
      _member('mamata', 700, 'Mamata Sahu', 'ममता साहू'),
    ],
  ),
  // No buyer has bid yet.
  Pool(
    id: 'wheat-bijepur',
    crop: Crop.wheat,
    villageNames: const {
      AppLanguage.english: 'Bijepur',
      AppLanguage.hindi: 'बिजेपुर',
    },
    targetKg: 6000,
    distanceKm: 9,
    truckCostRupees: 2400,
    soloRupeesPerQuintal: 80,
    members: [
      _member('harihar', 800, 'Harihar Panda', 'हरिहर पंडा'),
      _member('rina', 600, 'Rina Meher', 'रीना मेहर'),
      _member('bhagaban', 500, 'Bhagaban Sahu', 'भगवान साहू'),
    ],
  ),
  // 200 kg short: the demo farmer's lot fills it.
  Pool(
    id: 'paddy-attabira',
    crop: Crop.paddy,
    villageNames: const {
      AppLanguage.english: 'Attabira',
      AppLanguage.hindi: 'अटाबिरा',
    },
    targetKg: 10000,
    offerPaisePerKg: 2140,
    mandiPaisePerKg: 2010,
    buyerCount: 2,
    distanceKm: 6,
    truckCostRupees: 3800,
    soloRupeesPerQuintal: 80,
    members: [
      _member('surendra', 3200, 'Surendra Barik', 'सुरेंद्र बारिक'),
      _member('kamala', 2600, 'Kamala Dash', 'कमला दास'),
      _member('trilochan', 2400, 'Trilochan Sahu', 'त्रिलोचन साहू'),
      _member('anita', 1600, 'Anita Majhi', 'अनीता माझी'),
    ],
  ),
  Pool(
    id: 'maize-bhatli',
    crop: Crop.maize,
    villageNames: const {
      AppLanguage.english: 'Bhatli',
      AppLanguage.hindi: 'भटली',
    },
    targetKg: 5000,
    offerPaisePerKg: 1920,
    mandiPaisePerKg: 1850,
    buyerCount: 1,
    distanceKm: 15,
    truckCostRupees: 2600,
    soloRupeesPerQuintal: 70,
    members: [
      _member('pitambar', 1500, 'Pitambar Das', 'पीतांबर दास'),
      _member('basanti', 1200, 'Basanti Nag', 'बसंती नाग'),
      _member('jagannath', 1300, 'Jagannath Sahu', 'जगन्नाथ साहू'),
      _member('parbati', 1000, 'Parbati Behera', 'पार्वती बेहरा'),
    ],
  ),
];

/// Seeded pools held in memory. Joins last until the app closes.
class ScriptedPoolRepository implements PoolRepository {
  ScriptedPoolRepository({List<Pool>? pools, this.village})
    : _pools = pools ?? _seedPools();

  final List<Pool> _pools;

  /// Reads the farmer's village. The sample farmer's is used without one.
  final String Function()? village;
  int _created = 0;

  /// The sample farmer's village.
  static const _home = {
    AppLanguage.english: 'Bheden',
    AppLanguage.hindi: 'भेडेन',
  };

  /// A new pool fills one truck, the same as the seeded paddy pools.
  static const newPoolTargetKg = 10000;

  @override
  Future<List<Pool>> pools() => Future.value(List.unmodifiable(_pools));

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) {
    final index = _pools.indexWhere((p) => p.id == poolId);
    if (index < 0) return _refuse(PoolJoinFailure.notFound);
    final pool = _pools[index];
    if (quantityKg <= 0) return _refuse(PoolJoinFailure.invalidQuantity);
    if (pool.hasJoined) return _refuse(PoolJoinFailure.alreadyJoined);
    if (pool.isFull) return _refuse(PoolJoinFailure.full);

    final added = quantityKg < pool.remainingKg ? quantityKg : pool.remainingKg;
    final updated = pool.copyWith(
      members: [
        ...pool.members,
        PoolMember(id: _you, quantityKg: added, isYou: true),
      ],
    );
    _pools[index] = updated;
    return Future.value(updated);
  }

  @override
  Future<Pool> create(Crop crop, {required int quantityKg}) {
    if (quantityKg <= 0) return _refuse(PoolJoinFailure.invalidQuantity);
    _created++;
    final own = village?.call() ?? '';
    final pool = Pool(
      id: 'new-${crop.name}-$_created',
      crop: crop,
      villageNames: own.isEmpty ? _home : {AppLanguage.english: own},
      targetKg: newPoolTargetKg,
      truckCostRupees: 4500,
      soloRupeesPerQuintal: 90,
      members: [
        PoolMember(
          id: _you,
          quantityKg: quantityKg.clamp(1, newPoolTargetKg),
          isYou: true,
        ),
      ],
    );
    _pools.insert(0, pool);
    return Future.value(pool);
  }

  Future<Pool> _refuse(PoolJoinFailure failure) =>
      Future.error(PoolJoinException(failure));
}

/// Pools shared by every farmer, from the backend's `/pools`.
class ApiPoolRepository implements PoolRepository {
  const ApiPoolRepository(this._api, {this.farmer});

  final ApiClient _api;

  /// Reads the farmer's profile, for the village of a new pool.
  final FarmerProfile? Function()? farmer;

  @override
  Future<List<Pool>> pools() async => [
    for (final json in await _api.getList('/pools')) poolFromJson(json),
  ];

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) => _send(
    '/pools/${Uri.encodeComponent(poolId)}/join',
    {'quantityKg': quantityKg},
  );

  @override
  Future<Pool> create(Crop crop, {required int quantityKg}) {
    final profile = farmer?.call();
    return _send('/pools', {
      'crop': crop.name,
      'quantityKg': quantityKg,
      if (profile != null && profile.village.isNotEmpty)
        'villageName': profile.village,
      'villageCode': ?profile?.villageCode,
    });
  }

  Future<Pool> _send(String path, Map<String, Object> body) async {
    try {
      return poolFromJson(await _api.post(path, body));
    } on DioException catch (error) {
      final answer = error.response?.data;
      final failure = answer is Map
          ? PoolJoinFailure.values.asNameMap()[answer['error']]
          : null;
      if (failure == null) rethrow;
      throw PoolJoinException(failure);
    }
  }
}

/// Farmers join with a random id and no name, so others see this.
const _unnamed = {AppLanguage.english: 'Farmer', AppLanguage.hindi: 'किसान'};

/// Reads a pool the way the backend sends it.
Pool poolFromJson(Map<String, dynamic> json) => Pool(
  id: json['id'] as String,
  crop: Crop.values.byName(json['crop'] as String),
  villageNames: namesFromJson(json['villageNames']),
  // Missing from an older server or a saved copy.
  villageUnverified: json['villageUnverified'] as bool? ?? false,
  targetKg: json['targetKg'] as int,
  offerPaisePerKg: json['offerPaisePerKg'] as int?,
  mandiPaisePerKg: json['mandiPaisePerKg'] as int?,
  buyerCount: json['buyerCount'] as int,
  distanceKm: json['distanceKm'] as int,
  truckCostRupees: json['truckCostRupees'] as int?,
  soloRupeesPerQuintal: json['soloRupeesPerQuintal'] as int?,
  members: [
    for (final member
        in (json['members'] as List<dynamic>).cast<Map<String, dynamic>>())
      _memberFromJson(member),
  ],
);

PoolMember _memberFromJson(Map<String, dynamic> json) {
  final names = namesFromJson(json['names']);
  return PoolMember(
    id: json['id'] as String,
    quantityKg: json['quantityKg'] as int,
    names: names.isEmpty ? _unnamed : names,
    isYou: json['isYou'] as bool,
  );
}

/// A pool the way the backend sends it, so a saved copy reads back through
/// [poolFromJson].
Map<String, Object?> poolToJson(Pool pool) {
  Map<String, String> names(Map<AppLanguage, String> byLanguage) => {
    for (final e in byLanguage.entries) e.key.name: e.value,
  };
  return {
    'id': pool.id,
    'crop': pool.crop.name,
    'villageNames': names(pool.villageNames),
    'villageUnverified': pool.villageUnverified,
    'targetKg': pool.targetKg,
    'offerPaisePerKg': pool.offerPaisePerKg,
    'mandiPaisePerKg': pool.mandiPaisePerKg,
    'buyerCount': pool.buyerCount,
    'distanceKm': pool.distanceKm,
    'truckCostRupees': pool.truckCostRupees,
    'soloRupeesPerQuintal': pool.soloRupeesPerQuintal,
    'members': [
      for (final m in pool.members)
        {
          'id': m.id,
          'quantityKg': m.quantityKg,
          'names': names(m.names),
          'isYou': m.isYou,
        },
    ],
  };
}

/// The cache key of the saved pool list.
const poolsCacheKey = 'pools';

/// Keeps the last pool list that was read. When a read fails and a list was
/// saved, gives it back; [LastKnownCache.staleSince] then says when. Joining
/// and starting a pool need the server and are never answered from the saved
/// list.
class CachingPoolRepository implements PoolRepository {
  const CachingPoolRepository(this.inner, this.cache);

  final PoolRepository inner;
  final LastKnownCache cache;

  @override
  Future<List<Pool>> pools() => cache.fetch(
    poolsCacheKey,
    inner.pools,
    encode: (pools) => [for (final p in pools) poolToJson(p)],
    decode: (json) => [
      for (final p in json! as List) poolFromJson(p as Map<String, dynamic>),
    ],
  );

  @override
  Future<Pool> join(String poolId, {required int quantityKg}) =>
      inner.join(poolId, quantityKg: quantityKg);

  @override
  Future<Pool> create(Crop crop, {required int quantityKg}) =>
      inner.create(crop, quantityKg: quantityKg);
}

final poolRepositoryProvider = Provider<PoolRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return api == null
      ? ScriptedPoolRepository(
          village: () => ref.read(farmerProfileProvider)?.village ?? '',
        )
      : CachingPoolRepository(
          ApiPoolRepository(api, farmer: () => ref.read(farmerProfileProvider)),
          ref.watch(lastKnownCacheProvider),
        );
});
