import '../soil_advisor/crop_requirements.dart' show SoilCrop;
import 'scheme_repository.dart';

/// The schemes in [schemes] that a farmer in [state], growing [crop], on
/// [landHectares] of land can get, in the order they were given.
///
/// A scheme with no states or no crops listed is open to all of them. A
/// scheme with a land limit takes a farmer on exactly that much land. A null
/// [landHectares] means the farmer's land is not known, so the land limit
/// cannot rule a scheme out.
///
/// Pure: no network, no clock, no state.
List<Scheme> eligibleSchemes(
  Iterable<Scheme> schemes, {
  required IndiaState state,
  required SoilCrop crop,
  double? landHectares,
}) {
  assert(landHectares == null || landHectares >= 0);
  return [
    for (final scheme in schemes)
      if (_isEligible(scheme, state, crop, landHectares)) scheme,
  ];
}

bool _isEligible(
  Scheme scheme,
  IndiaState state,
  SoilCrop crop,
  double? landHectares,
) {
  if (scheme.states.isNotEmpty && !scheme.states.contains(state)) return false;
  if (scheme.crops.isNotEmpty && !scheme.crops.contains(crop)) return false;
  final limit = scheme.maxLandHectares;
  if (limit != null && landHectares != null && landHectares > limit) {
    return false;
  }
  return true;
}

/// The scheme in [schemes] with the most conditions on who can get it (state,
/// crop, land limit), or the first one on a tie. A scheme made for this
/// farmer says more than one open to everybody. Null when [schemes] is empty.
Scheme? mostSpecificScheme(Iterable<Scheme> schemes) {
  Scheme? best;
  var bestScore = -1;
  for (final scheme in schemes) {
    final score =
        (scheme.states.isEmpty ? 0 : 1) +
        (scheme.crops.isEmpty ? 0 : 1) +
        (scheme.maxLandHectares == null ? 0 : 1);
    if (score > bestScore) {
      best = scheme;
      bestScore = score;
    }
  }
  return best;
}
