import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../soil_advisor/crop_requirements.dart' show SoilCrop;

/// The sample states the demo has schemes for. The screen words each one from
/// the ARB files, so a new value here needs a new string there (the switch in
/// the strings file stops compiling until it has one).
enum IndiaState { odisha, westBengal, telangana, maharashtra }

/// The schemes in the demo catalogue. Each value has its words in the ARB
/// files, looked up in `scheme_strings.dart`.
enum SchemeId { pmKisan, pmfby, kcc, soilHealthCard, kalia, oilseedsMission }

/// The most land, in hectares, of a small or marginal farm. The demo's state
/// scheme uses it as its land limit, and the finder's land size choices split
/// at it, so the two cannot drift apart.
const double smallFarmMaxHectares = 2;

/// How many acres make a hectare. Farmers give land in acres, the scheme rules
/// are in hectares.
const double acresPerHectare = 2.47105;

/// A government scheme and who can get it. Only ids and numbers: the screen
/// turns them into words in the language the farmer chose.
class Scheme {
  const Scheme({
    required this.id,
    this.states = const {},
    this.crops = const {},
    this.maxLandHectares,
  }) : assert(maxLandHectares == null || maxLandHectares > 0);

  final SchemeId id;

  /// The states the scheme is open in. Empty means every state.
  final Set<IndiaState> states;

  /// The crops the scheme covers. Empty means every crop.
  final Set<SoilCrop> crops;

  /// The most land, in hectares, a farmer can hold and still get the scheme.
  /// Null means there is no limit.
  final double? maxLandHectares;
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
  Scheme(id: SchemeId.pmKisan),
  // Covers the demo's seven crops, in every state.
  Scheme(id: SchemeId.pmfby),
  Scheme(id: SchemeId.kcc),
  Scheme(id: SchemeId.soilHealthCard),
  // A state scheme for small and marginal farmers.
  Scheme(
    id: SchemeId.kalia,
    states: {IndiaState.odisha},
    maxLandHectares: smallFarmMaxHectares,
  ),
  // A crop scheme: oilseeds only.
  Scheme(
    id: SchemeId.oilseedsMission,
    crops: {SoilCrop.groundnut, SoilCrop.mustard},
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
/// rules; the words for each scheme are in the app, so a scheme this version
/// of the app has no words for is left out.
class ApiSchemeRepository implements SchemeRepository {
  const ApiSchemeRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Scheme>> allSchemes() async {
    final rows = await _api.getList('/schemes');
    return [
      for (final id in SchemeId.values)
        for (final row in rows)
          if (row['code'] == id.name) ?_scheme(id, row),
    ];
  }

  /// Null when the scheme is only for states or crops the finder does not
  /// offer. Dropping just the unknown part would open it to everyone.
  static Scheme? _scheme(SchemeId id, Map<String, dynamic> json) {
    final state = json['state'] as String;
    final states = {
      for (final value in IndiaState.values)
        if (value.name.toLowerCase() == state.replaceAll(' ', '')) value,
    };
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
    );
  }
}

final schemeRepositoryProvider = Provider<SchemeRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return api == null
      ? const ScriptedSchemeRepository()
      : ApiSchemeRepository(api);
});
