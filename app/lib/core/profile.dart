import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the farmer told us on the profile screen. Demo mode keeps it in
/// memory only; nothing is sent anywhere.
class FarmerProfile {
  const FarmerProfile({
    required this.name,
    required this.village,
    required this.district,
    required this.landAcres,
    required this.crops,
  });

  final String name;
  final String village;
  final String district;

  /// Land size in acres. Null when the farmer skipped it.
  final double? landAcres;

  /// Main crops, by the `Crop` enum's name (`paddy`, `wheat`, `maize`).
  final Set<String> crops;
}

/// The saved profile, or null before the farmer fills one in (or as a guest).
final farmerProfileProvider = StateProvider<FarmerProfile?>((ref) => null);
