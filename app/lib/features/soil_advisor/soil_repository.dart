import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/last_known_cache.dart';

/// A district to read the soil of. An empty [state] means the home state.
class District {
  const District(this.name, [this.state = '']);

  static const bargarh = District('bargarh');
  static const sambalpur = District('sambalpur');
  static const koraput = District('koraput');

  /// The sample districts the demo has soil data for. The screen words each
  /// one from the ARB files.
  static const values = [bargarh, sambalpur, koraput];

  /// The district's English name.
  final String name;
  final String state;

  @override
  bool operator ==(Object other) =>
      other is District && other.name == name && other.state == state;

  @override
  int get hashCode => Object.hash(name, state);

  @override
  String toString() => state.isEmpty ? name : '$name, $state';
}

/// Soil texture, ordered from the loosest to the heaviest. The order is used
/// to tell a near miss from a far one.
enum SoilTexture { sandy, loam, clay }

/// What the soil of one district is like. Numbers and ids only: the screen
/// turns them into words in the language the farmer chose.
class SoilProfile {
  const SoilProfile({
    required this.ph,
    required this.organicCarbonPercent,
    required this.texture,
    this.nitrogenKgHa,
    this.phosphorusKgHa,
    this.potassiumKgHa,
  }) : assert(ph >= 0 && ph <= 14),
       assert(organicCarbonPercent >= 0),
       assert(nitrogenKgHa == null || nitrogenKgHa >= 0),
       assert(phosphorusKgHa == null || phosphorusKgHa >= 0),
       assert(potassiumKgHa == null || potassiumKgHa >= 0);

  /// Acidity, on the 0 to 14 pH scale.
  final double ph;

  /// Organic carbon, in percent of the soil.
  final double organicCarbonPercent;

  final SoilTexture texture;

  /// Available nitrogen, phosphorus and potassium, in kilograms per hectare,
  /// the units on a Soil Health Card. Null when there is no measured value.
  final double? nitrogenKgHa;
  final double? phosphorusKgHa;
  final double? potassiumKgHa;
}

/// A district's soil could not be read.
class SoilDataException implements Exception {
  const SoilDataException(this.message);

  final String message;

  @override
  String toString() => 'SoilDataException: $message';
}

/// The single source of soil profiles. The demo uses
/// [ScriptedSoilRepository]; with a backend it is [ApiSoilRepository]. The app
/// never calls SoilGrids itself: its limit is 5 calls a minute, so the backend
/// asks it and keeps the answers.
abstract interface class SoilRepository {
  /// The soil profile of [district]. Throws [SoilDataException] when there is
  /// none.
  Future<SoilProfile> profileFor(District district);
}

// DEMO DATA. Illustrative values for three Odisha districts, not measured and
// not taken from SoilGrids or any Soil Health Card. They exist so the advisor
// has something to rank. Replace them before the app is used outside the demo.
final _sampleProfiles = <District, SoilProfile>{
  District.bargarh: SoilProfile(
    ph: 6.6,
    organicCarbonPercent: 0.65,
    texture: SoilTexture.clay,
    nitrogenKgHa: 230,
    phosphorusKgHa: 17,
    potassiumKgHa: 190,
  ),
  District.sambalpur: SoilProfile(
    ph: 6.1,
    organicCarbonPercent: 0.45,
    texture: SoilTexture.loam,
    nitrogenKgHa: 170,
    phosphorusKgHa: 13,
    potassiumKgHa: 150,
  ),
  District.koraput: SoilProfile(
    ph: 5.3,
    organicCarbonPercent: 0.95,
    texture: SoilTexture.sandy,
    nitrogenKgHa: 260,
    phosphorusKgHa: 9,
    potassiumKgHa: 115,
  ),
};

/// Gives each sample district its fixed profile, after a short pause so the
/// screen shows its loading state the way a real lookup would.
class ScriptedSoilRepository implements SoilRepository {
  const ScriptedSoilRepository({
    this.delay = const Duration(milliseconds: 300),
  });

  /// How long a lookup takes. Tests pass [Duration.zero].
  final Duration delay;

  @override
  Future<SoilProfile> profileFor(District district) async {
    await Future<void>.delayed(delay);
    final profile = _sampleProfiles[district];
    if (profile == null) {
      throw SoilDataException('no soil profile for ${district.name}');
    }
    return profile;
  }
}

/// Soil profiles from the backend's `GET /soil/profile`. A district read once
/// can be read again with no connection; its soil does not change.
class ApiSoilRepository implements SoilRepository {
  const ApiSoilRepository(this._api, this._cache);

  final ApiClient _api;
  final LastKnownCache _cache;

  @override
  Future<SoilProfile> profileFor(District district) async {
    final json = await _cache.fetch(
      'soil-${district.state}-${district.name}',
      () => _api.getMap('/soil/profile', {
        'district': district.name,
        if (district.state.isNotEmpty) 'state': district.state,
      }),
      encode: (value) => value,
      decode: (saved) => saved! as Map<String, dynamic>,
    );
    double number(String key) => (json[key] as num).toDouble();
    final texture = SoilTexture.values.asNameMap()[json['texture']];
    if (texture == null) {
      throw SoilDataException('unknown soil texture ${json['texture']}');
    }
    return SoilProfile(
      ph: number('ph'),
      organicCarbonPercent: number('organicCarbonPercent'),
      texture: texture,
      // The server's soil source has no N, P or K, so they are left out of
      // the ranking.
    );
  }
}

final soilRepositoryProvider = Provider<SoilRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return api == null
      ? const ScriptedSoilRepository()
      : ApiSoilRepository(api, ref.watch(lastKnownCacheProvider));
});
