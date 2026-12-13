import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../soil_advisor/crop_requirements.dart' show SoilCrop;

/// The sample states the demo has schemes for. The screen words each one from
/// the ARB files, so a new value here needs a new string there (the switch in
/// the strings file stops compiling until it has one).
enum IndiaState { odisha, westBengal, telangana, maharashtra }

/// The schemes in the demo catalogue. Each value has its words in the ARB
/// files, looked up in `scheme_strings.dart`.
enum SchemeId { pmKisan, pmfby, kcc, soilHealthCard, kalia, oilseedsMission }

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

/// A government scheme and who can get it. Only ids and numbers: the screen
/// turns them into words in the language the farmer chose.
class Scheme {
  const Scheme({
    required this.id,
    this.states = const {},
    this.crops = const {},
    this.maxLandHectares,
    this.documents = const [],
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
}

/// The catalogue could not be read.
class SchemeDataException implements Exception {
  const SchemeDataException(this.message);

  final String message;

  @override
  String toString() => 'SchemeDataException: $message';
}

/// The single source of schemes. The demo uses [ScriptedSchemeRepository]; the
/// real backend replaces it with one provider override. The app never calls a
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

final schemeRepositoryProvider = Provider<SchemeRepository>(
  (ref) => const ScriptedSchemeRepository(),
);
