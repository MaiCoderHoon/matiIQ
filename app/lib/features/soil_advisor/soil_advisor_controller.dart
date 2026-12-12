import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'crop_requirements.dart';
import 'soil_repository.dart';
import 'suitability.dart';

/// The district the farmer picked. Bargarh, the demo's home district, is
/// preselected so the screen opens on an answer.
final selectedDistrictProvider = StateProvider.autoDispose<District>(
  (ref) => District.bargarh,
);

/// The season the farmer picked. Kharif is preselected, the season the demo
/// is run in.
final selectedSeasonProvider = StateProvider.autoDispose<Season>(
  (ref) => Season.kharif,
);

/// The soil of one district. Kept per district, so going back to a district
/// that was already read does not read it again while the screen is open.
final soilProfileProvider = FutureProvider.autoDispose
    .family<SoilProfile, District>(
      (ref, district) => ref.watch(soilRepositoryProvider).profileFor(district),
    );

/// What to grow in the picked district and season: the soil is read first
/// (loading, or an error to retry), then the crops are ranked against it.
/// Changing the season ranks again without reading the soil again.
final adviceProvider = Provider.autoDispose<AsyncValue<Advice>>((ref) {
  final district = ref.watch(selectedDistrictProvider);
  final season = ref.watch(selectedSeasonProvider);
  final requirements = ref.watch(cropRequirementsProvider);
  return ref
      .watch(soilProfileProvider(district))
      .whenData(
        (profile) => adviseCrops(
          profile: profile,
          season: season,
          requirements: requirements,
        ),
      );
});
