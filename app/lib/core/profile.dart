import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the farmer told us on the profile screen. It is kept on the phone;
/// the backend, when there is one, gets the state and district, and the village
/// of a pool the farmer starts.
class FarmerProfile {
  const FarmerProfile({
    required this.name,
    required this.village,
    this.villageCode,
    required this.district,
    this.state = '',
    required this.landAcres,
    required this.crops,
  });

  final String name;
  final String village;

  /// The village's number in the government's directory. Null for a name the
  /// farmer typed, which nobody has checked.
  final int? villageCode;
  final String district;

  /// The state, by its English name. Empty when not picked.
  final String state;

  /// Land size in acres. Null when the farmer skipped it.
  final double? landAcres;

  /// Main crops, by the `Crop` enum's name (`paddy`, `wheat`, `maize`).
  final Set<String> crops;
}

/// The saved profile, or null before the farmer fills one in (or as a guest).
final farmerProfileProvider = StateProvider<FarmerProfile?>((ref) => null);

/// The phone number the farmer signed in with, or null as a guest. Demo mode
/// checks a fixed code and sends nothing.
final signedInPhoneProvider = StateProvider<String?>((ref) => null);

/// The code demo mode accepts. No message is ever sent.
const demoSignInCode = '1234';
