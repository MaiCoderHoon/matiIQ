import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/last_known_cache.dart';
import '../../core/places.dart' show indiaStates;

import '../soil_advisor/crop_requirements.dart' show SoilCrop;

/// A state or union territory, by its English name.
extension type const IndiaState(String name) implements Object {
  static const odisha = IndiaState('Odisha');
  static const westBengal = IndiaState('West Bengal');
  static const telangana = IndiaState('Telangana');
  static const maharashtra = IndiaState('Maharashtra');

  static List<IndiaState> get values => [
    for (final name in indiaStates) IndiaState(name),
  ];

  /// The state [words] name, however they are spaced or capitalised, or null.
  static IndiaState? tryParse(String words) {
    final wanted = _squashed(words);
    for (final name in indiaStates) {
      if (_squashed(name) == wanted) return IndiaState(name);
    }
    return null;
  }

  static String _squashed(String words) =>
      words.replaceAll(' ', '').toLowerCase();
}

/// A scheme's code, as the backend names it. The constants are the schemes the
/// app has words of its own for; the backend can send others.
extension type const SchemeId(String name) implements Object {
  static const pmKisan = SchemeId('pmKisan');
  static const pmfby = SchemeId('pmfby');
  static const kcc = SchemeId('kcc');
  static const soilHealthCard = SchemeId('soilHealthCard');
  static const kalia = SchemeId('kalia');
  static const oilseedsMission = SchemeId('oilseedsMission');

  static const values = [
    pmKisan,
    pmfby,
    kcc,
    soilHealthCard,
    kalia,
    oilseedsMission,
  ];
}

/// A paper a farmer keeps ready before applying. Each value has its words in
/// the ARB files, looked up in `scheme_strings.dart`.
enum SchemeDocument { aadhaar, bankPassbook, landRecord, photo, mobile, sowing }

/// The most land, in hectares, of a small or marginal farm. The demo's state
/// scheme uses it as its land limit, and the finder's land size choices split
/// at it, so the two cannot drift apart.
const double smallFarmMaxHectares = 2;

/// How many acres make a hectare. Farmers give land in acres, the scheme rules
/// are in hectares.
const double acresPerHectare = 2.47105;

/// A scheme's words in one language, as the backend sends them.
class SchemeText {
  const SchemeText({
    required this.name,
    required this.benefit,
    required this.about,
    required this.apply,
  });

  final String name;
  final String benefit;
  final String about;
  final String apply;

  /// The languages of a `texts` object that have all four parts.
  static Map<String, SchemeText> byLanguage(Object? json) => {
    if (json is Map)
      for (final MapEntry(:key, :value) in json.entries)
        if (key case final String language)
          if (value case {
            'name': final String name,
            'benefit': final String benefit,
            'about': final String about,
            'apply': final String apply,
          })
            language: SchemeText(
              name: name,
              benefit: benefit,
              about: about,
              apply: apply,
            ),
  };

  Map<String, String> toJson() => {
    'name': name,
    'benefit': benefit,
    'about': about,
    'apply': apply,
  };
}

/// A government scheme and who can get it. The words come from the backend;
/// without them the screen uses its own, in the language the farmer chose.
class Scheme {
  const Scheme({
    required this.id,
    this.states = const {},
    this.crops = const {},
    this.maxLandHectares,
    this.documents = const [],
    this.texts = const {},
  }) : assert(maxLandHectares == null || maxLandHectares > 0);

  final SchemeId id;

  /// The states the scheme is open in. Empty means every state.
  final Set<IndiaState> states;

  /// The crops the scheme covers. Empty means every crop.
  final Set<SoilCrop> crops;

  /// The most land, in hectares, a farmer can hold and still get the scheme.
  /// Null means there is no limit.
  final double? maxLandHectares;

  /// The papers to keep ready, in the order a farmer usually collects them.
  final List<SchemeDocument> documents;

  /// The backend's words, by language code. Empty in the offline demo.
  final Map<String, SchemeText> texts;
}

/// The catalogue could not be read.
class SchemeDataException implements Exception {
  const SchemeDataException(this.message);

  final String message;

  @override
  String toString() => 'SchemeDataException: $message';
}

/// The single source of schemes. The demo uses [ScriptedSchemeRepository]; with
/// a backend it is [ApiSchemeRepository]. The app never calls a
/// live scheme API.
abstract interface class SchemeRepository {
  /// Every scheme in the catalogue, in the order they should be offered.
  /// Throws [SchemeDataException] when the catalogue cannot be read.
  Future<List<Scheme>> allSchemes();
}

// DEMO DATA. These six schemes only illustrate the finder. Who can get each
// one is simplified, and none of it has been checked against the current
// scheme rules or notices. Replace it with data from the backend before the
// app is used outside the demo.
const _demoSchemes = <Scheme>[
  // Open to every farmer family with land, in every state.
  Scheme(
    id: SchemeId.pmKisan,
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.bankPassbook,
      SchemeDocument.landRecord,
      SchemeDocument.mobile,
    ],
  ),
  // Covers the demo's seven crops, in every state.
  Scheme(
    id: SchemeId.pmfby,
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.bankPassbook,
      SchemeDocument.landRecord,
      SchemeDocument.sowing,
    ],
  ),
  Scheme(
    id: SchemeId.kcc,
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.landRecord,
      SchemeDocument.photo,
      SchemeDocument.bankPassbook,
    ],
  ),
  Scheme(
    id: SchemeId.soilHealthCard,
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.landRecord,
      SchemeDocument.mobile,
    ],
  ),
  // A state scheme for small and marginal farmers.
  Scheme(
    id: SchemeId.kalia,
    states: {IndiaState.odisha},
    maxLandHectares: smallFarmMaxHectares,
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.bankPassbook,
      SchemeDocument.landRecord,
      SchemeDocument.mobile,
    ],
  ),
  // A crop scheme: oilseeds only.
  Scheme(
    id: SchemeId.oilseedsMission,
    crops: {SoilCrop.groundnut, SoilCrop.mustard},
    documents: [
      SchemeDocument.aadhaar,
      SchemeDocument.bankPassbook,
      SchemeDocument.landRecord,
    ],
  ),
];

/// Gives the fixed demo catalogue, after a short pause so the screen shows its
/// loading state the way a real lookup would.
class ScriptedSchemeRepository implements SchemeRepository {
  const ScriptedSchemeRepository({
    this.delay = const Duration(milliseconds: 300),
  });

  /// How long a lookup takes. Tests pass [Duration.zero].
  final Duration delay;

  @override
  Future<List<Scheme>> allSchemes() async {
    await Future<void>.delayed(delay);
    return _demoSchemes;
  }
}

/// The catalogue from the backend's `GET /schemes`. The backend holds the
/// rules and the words, so it can add a scheme without a new app release.
class ApiSchemeRepository implements SchemeRepository {
  const ApiSchemeRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Scheme>> allSchemes() async {
    final rows = await _api.getList('/schemes');
    final schemes = [for (final row in rows) ?_scheme(row)];
    // The app's own order first, then the server's for the ones it added.
    return [
      for (final id in SchemeId.values)
        ...schemes.where((scheme) => scheme.id == id),
      ...schemes.where((scheme) => !SchemeId.values.contains(scheme.id)),
    ];
  }

  /// Null for a scheme there are no words for, or one only for states or crops
  /// the app cannot read. Dropping just the unknown part would open it to
  /// everyone.
  static Scheme? _scheme(Map<String, dynamic> json) {
    final code = json['code'];
    if (code is! String) return null;
    final id = SchemeId(code);
    final texts = SchemeText.byLanguage(json['texts']);
    if (!SchemeId.values.contains(id) && !texts.containsKey('en')) return null;
    final state = json['state'] as String;
    final states = {?IndiaState.tryParse(state)};
    if (states.isEmpty && state != 'all') return null;
    final names = (json['crops'] as List<dynamic>).cast<String>();
    final crops = {
      for (final name in names) ?SoilCrop.values.asNameMap()[name],
    };
    if (crops.isEmpty && names.isNotEmpty) return null;
    return Scheme(
      id: id,
      states: states,
      crops: crops,
      maxLandHectares: (json['maxLandHectares'] as num?)?.toDouble(),
      documents: switch (json['documents']) {
        final List<dynamic> sent => [
          for (final name in sent) ?SchemeDocument.values.asNameMap()[name],
        ],
        _ => [
          for (final demo in _demoSchemes)
            if (demo.id == id) ...demo.documents,
        ],
      },
      texts: texts,
    );
  }
}

/// [scheme] as JSON the cache can keep. Round-trips with [schemeFromJson].
Object? schemeToJson(Scheme scheme) => {
  'id': scheme.id.name,
  'states': [for (final s in scheme.states) s.name],
  'crops': [for (final c in scheme.crops) c.name],
  'maxLandHectares': scheme.maxLandHectares,
  'documents': [for (final d in scheme.documents) d.name],
  'texts': {
    for (final MapEntry(:key, :value) in scheme.texts.entries)
      key: value.toJson(),
  },
};

Scheme schemeFromJson(Object? json) {
  final map = json! as Map<String, dynamic>;
  return Scheme(
    id: SchemeId(map['id'] as String),
    states: {
      for (final s in map['states'] as List) IndiaState.tryParse(s as String)!,
    },
    crops: {
      for (final c in map['crops'] as List) SoilCrop.values.byName(c as String),
    },
    maxLandHectares: (map['maxLandHectares'] as num?)?.toDouble(),
    documents: [
      for (final d in map['documents'] as List)
        SchemeDocument.values.byName(d as String),
    ],
    texts: SchemeText.byLanguage(map['texts']),
  );
}

/// Fails like a lost connection while the demo's "no internet" switch is on,
/// and otherwise passes every read to [inner]. Demo mode only.
class DemoOfflineSchemeRepository implements SchemeRepository {
  const DemoOfflineSchemeRepository(this.inner, {required this.isOffline});

  final SchemeRepository inner;
  final bool Function() isOffline;

  @override
  Future<List<Scheme>> allSchemes() =>
      isOffline() ? Future.error(const OfflineException()) : inner.allSchemes();
}

/// The cache key of the saved scheme catalogue.
const schemeCatalogueCacheKey = 'schemes';

/// Keeps the last good catalogue. When a read fails and one was saved, gives
/// it back; [LastKnownCache.staleSince] then says when it was saved.
class CachingSchemeRepository implements SchemeRepository {
  const CachingSchemeRepository(this.inner, this.cache);

  final SchemeRepository inner;
  final LastKnownCache cache;

  @override
  Future<List<Scheme>> allSchemes() => cache.fetch(
    schemeCatalogueCacheKey,
    inner.allSchemes,
    encode: (schemes) => [for (final s in schemes) schemeToJson(s)],
    decode: (json) => [for (final s in json! as List) schemeFromJson(s)],
  );
}

/// Both modes keep the last good catalogue. Demo mode adds the offline switch;
/// with a backend a failed read falls back to the saved copy.
final schemeRepositoryProvider = Provider<SchemeRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  if (api != null) {
    return CachingSchemeRepository(
      ApiSchemeRepository(api),
      ref.watch(lastKnownCacheProvider),
    );
  }
  return CachingSchemeRepository(
    DemoOfflineSchemeRepository(
      const ScriptedSchemeRepository(),
      isOffline: () => ref.read(demoOfflineProvider),
    ),
    ref.watch(lastKnownCacheProvider),
  );
});
