import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/profile.dart';
import '../soil_advisor/crop_requirements.dart' show SoilCrop;
import 'eligibility.dart';
import 'scheme_repository.dart';

/// The state the farmer picked. Odisha, the demo's home state, is preselected
/// so the screen opens on a list.
final selectedStateProvider = StateProvider.autoDispose<IndiaState>(
  (ref) => IndiaState.odisha,
);

/// The crop the farmer picked. Paddy is preselected, the demo's main crop.
final selectedSchemeCropProvider = StateProvider.autoDispose<SoilCrop>(
  (ref) => SoilCrop.paddy,
);

const _acresPerHectare = 2.47105;

/// The farmer's land in acres, as saved on the profile, or null when there is
/// no profile or no usable land size on it.
final landAcresProvider = Provider.autoDispose<double?>((ref) {
  final acres = ref.watch(farmerProfileProvider)?.landAcres;
  if (acres == null || !acres.isFinite || acres < 0) return null;
  return acres;
});

/// The same land in hectares, the unit the scheme rules use, to four decimal
/// places so a farmer exactly on a limit is not pushed over it by rounding in
/// the conversion. Null means the land is not known, so the land rules cannot
/// rule a scheme out.
final landHectaresProvider = Provider.autoDispose<double?>((ref) {
  final acres = ref.watch(landAcresProvider);
  if (acres == null) return null;
  return double.parse((acres / _acresPerHectare).toStringAsFixed(4));
});

/// Every scheme in the catalogue. Read once while a screen is open, so
/// changing a pick filters again without reading the catalogue again.
final schemeCatalogueProvider = FutureProvider.autoDispose<List<Scheme>>(
  (ref) => ref.watch(schemeRepositoryProvider).allSchemes(),
);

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
