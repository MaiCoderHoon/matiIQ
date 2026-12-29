import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/last_known_cache.dart';
import '../../core/places.dart';
import '../../core/profile.dart';
import '../soil_advisor/crop_requirements.dart' show SoilCrop;
import 'eligibility.dart';
import 'scheme_repository.dart';

/// The state on the profile, as the scheme list knows it. Odisha when none was
/// picked, and "other" for a state with no scheme of its own on the list.
final homeStateProvider = Provider<IndiaState>(
  (ref) => switch (ref.watch(farmerPlaceProvider).stateOrHome) {
    'Odisha' => IndiaState.odisha,
    'West Bengal' => IndiaState.westBengal,
    'Telangana' => IndiaState.telangana,
    'Maharashtra' => IndiaState.maharashtra,
    _ => IndiaState.other,
  },
);

/// The state the farmer picked. The home state is preselected so the screen
/// opens on a list.
final selectedStateProvider = StateProvider.autoDispose<IndiaState>(
  (ref) => ref.watch(homeStateProvider),
);

/// The crop the farmer picked. Paddy is preselected, the demo's main crop.
final selectedSchemeCropProvider = StateProvider.autoDispose<SoilCrop>(
  (ref) => SoilCrop.paddy,
);

/// The farmer's land in acres, as saved on the profile, or null when there is
/// no profile or no usable land size on it.
final landAcresProvider = Provider.autoDispose<double?>((ref) {
  final acres = ref.watch(farmerProfileProvider)?.landAcres;
  if (acres == null || !acres.isFinite || acres < 0) return null;
  return acres;
});

/// The land on the profile in hectares, the unit the scheme rules use, to four
/// decimal places so a farmer exactly on a limit is not pushed over it by
/// rounding in the conversion. Null when the profile has no usable land.
final profileLandHectaresProvider = Provider.autoDispose<double?>((ref) {
  final acres = ref.watch(landAcresProvider);
  if (acres == null) return null;
  return double.parse((acres / acresPerHectare).toStringAsFixed(4));
});

/// The land size choices on the finder. Each stands for the least land it
/// allows, so a scheme the farmer may get is never hidden by a rough choice.
enum LandBand {
  /// The farmer does not know. No land limit rules a scheme out.
  notSure(null),

  /// Up to [smallFarmMaxHectares]: any land limit can still be met.
  small(0),

  /// Just over [smallFarmMaxHectares].
  large(smallFarmMaxHectares + 0.01);

  const LandBand(this.hectares);

  /// The land the finder matches with, in hectares. Null means not known.
  final double? hectares;
}

/// The land size the farmer picked, or null while they have not picked one.
final selectedLandBandProvider = StateProvider.autoDispose<LandBand?>(
  (ref) => null,
);

/// The land size choice to show as chosen: the farmer's pick, or else the one
/// the profile's land falls in, or "not sure" with no profile land.
final landBandProvider = Provider.autoDispose<LandBand>((ref) {
  final picked = ref.watch(selectedLandBandProvider);
  if (picked != null) return picked;
  final hectares = ref.watch(profileLandHectaresProvider);
  if (hectares == null) return LandBand.notSure;
  return hectares <= smallFarmMaxHectares ? LandBand.small : LandBand.large;
});

/// The land, in hectares, the schemes are matched with: the farmer's pick when
/// they made one, otherwise the exact land on the profile. Null means the land
/// is not known, so the land rules cannot rule a scheme out.
final landHectaresProvider = Provider.autoDispose<double?>((ref) {
  final picked = ref.watch(selectedLandBandProvider);
  if (picked != null) return picked.hectares;
  return ref.watch(profileLandHectaresProvider);
});

/// Every scheme in the catalogue. Read once while a screen is open, so
/// changing a pick filters again without reading the catalogue again.
final schemeCatalogueProvider = FutureProvider.autoDispose<List<Scheme>>(
  (ref) => ref.watch(schemeRepositoryProvider).allSchemes(),
);

/// When the catalogue now showing was saved, when the latest read failed and
/// the last saved copy is what is on screen. Null for a fresh catalogue.
final schemeCatalogueSavedAtProvider = Provider.autoDispose<DateTime?>((ref) {
  ref.watch(schemeCatalogueProvider);
  return ref.watch(lastKnownCacheProvider).staleSince(schemeCatalogueCacheKey);
});

/// The schemes that fit the picked state and crop and the farmer's land: the
/// catalogue is read first (loading, or an error to retry), then filtered.
final matchingSchemesProvider = Provider.autoDispose<AsyncValue<List<Scheme>>>((
  ref,
) {
  final state = ref.watch(selectedStateProvider);
  final crop = ref.watch(selectedSchemeCropProvider);
  final land = ref.watch(landHectaresProvider);
  return ref
      .watch(schemeCatalogueProvider)
      .whenData(
        (all) =>
            eligibleSchemes(all, state: state, crop: crop, landHectares: land),
      );
});

/// One scheme from the whole catalogue, whatever is picked, so a detail view
/// opens the same scheme it was asked for. Null when there is no such scheme.
final schemeProvider = Provider.autoDispose
    .family<AsyncValue<Scheme?>, SchemeId>(
      (ref, id) => ref
          .watch(schemeCatalogueProvider)
          .whenData(
            (all) => all.where((scheme) => scheme.id == id).firstOrNull,
          ),
    );

/// The one scheme Home suggests today: of the schemes this farmer can get, in
/// the home state, for their first crop and their profile land, the most
/// specific one. Null while the catalogue loads, if it cannot be read, or when
/// no scheme fits, so Home just leaves the row out.
final todaySchemeProvider = Provider.autoDispose<Scheme?>((ref) {
  final catalogue = ref.watch(schemeCatalogueProvider).valueOrNull;
  if (catalogue == null) return null;
  final names = ref.watch(farmerProfileProvider)?.crops ?? const <String>{};
  return mostSpecificScheme(
    eligibleSchemes(
      catalogue,
      state: ref.watch(homeStateProvider),
      crop: _firstKnownCrop(names),
      landHectares: ref.watch(profileLandHectaresProvider),
    ),
  );
});

/// The first of the profile's crops the schemes know, or paddy, the demo's
/// main crop, when the profile names none of them.
SoilCrop _firstKnownCrop(Set<String> names) {
  final known = SoilCrop.values.asNameMap();
  for (final name in names) {
    final crop = known[name];
    if (crop != null) return crop;
  }
  return SoilCrop.paddy;
}
