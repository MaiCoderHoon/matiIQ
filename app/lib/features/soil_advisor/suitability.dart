import 'dart:math' as math;

import 'crop_requirements.dart';
import 'soil_repository.dart';

/// The soil values a crop is scored on, in the order ties are broken.
enum SoilFactor { ph, organicCarbon, nitrogen, phosphorus, potassium, texture }

/// How a soil value misses what a crop needs.
enum FactorMiss { low, high, notSuited }

/// Why a crop ranks where it does: the soil value that holds it back, or
/// nothing when every value is inside what the crop needs. Ids only: the
/// screen words it in the language the farmer chose.
class SuitabilityReason {
  const SuitabilityReason.fitsWell() : factor = null, miss = null;

  const SuitabilityReason.heldBackBy(
    SoilFactor this.factor,
    FactorMiss this.miss,
  );

  /// The weakest soil value, or null when [fitsWell].
  final SoilFactor? factor;

  /// How that value misses, or null when [fitsWell].
  final FactorMiss? miss;

  bool get fitsWell => factor == null;

  @override
  bool operator ==(Object other) =>
      other is SuitabilityReason &&
      other.factor == factor &&
      other.miss == miss;

  @override
  int get hashCode => Object.hash(factor, miss);
}

/// One crop that suits the soil.
class CropMatch {
  const CropMatch({
    required this.crop,
    required this.score,
    required this.reason,
  }) : assert(score >= 0 && score <= 1);

  final SoilCrop crop;

  /// How well the crop suits the soil, from 0 to 1.
  final double score;
  final SuitabilityReason reason;

  /// [score] in whole percent, for display.
  int get percent => (score * 100).round();
}

enum AdviceStatus {
  /// At least one crop suits the soil in this season.
  ranked,

  /// The table lists no crop for this season, so there was nothing to score.
  noCropsForSeason,

  /// The table lists crops for this season, but none suits the soil.
  noMatch,
}

/// The answer to "what should I grow here this season".
class Advice {
  const Advice(this.status, [this.matches = const []]);

  final AdviceStatus status;

  /// The best crops first. Empty unless [status] is [AdviceStatus.ranked].
  final List<CropMatch> matches;
}

/// A crop scoring below this does not suit the soil well enough to suggest.
const minimumSuitability = 0.7;

/// How many crops the advisor shows.
const maxSuggestions = 3;

/// A value outside a crop's range loses all its score once it is this far
/// outside, as a fraction of the range's width.
const _missTolerance = 0.5;

/// Scores every crop of [season] in [requirements] against [profile] and
/// returns the best [maxSuggestions] with a reason each.
///
/// Each of the six soil values scores 1 inside the crop's range and falls
/// linearly to 0 as it moves away; a texture next to a suitable one scores
/// 0.5. A crop's score is the mean of the six. A crop is left out when its
/// season differs, when any one value scores 0 (a hard miss), or when its
/// score is under [minimumSuitability]. Best score first; equal scores go to
/// the crop that comes first in [SoilCrop], so the order never depends on the
/// order of [requirements]. Pure: no network, no clock.
Advice adviseCrops({
  required SoilProfile profile,
  required Season season,
  required Iterable<CropRequirement> requirements,
}) {
  final inSeason = requirements.where((r) => r.season == season).toList();
  if (inSeason.isEmpty) return const Advice(AdviceStatus.noCropsForSeason);

  final matches = <CropMatch>[];
  for (final requirement in inSeason) {
    final match = _score(profile, requirement);
    if (match != null) matches.add(match);
  }
  if (matches.isEmpty) return const Advice(AdviceStatus.noMatch);

  matches.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    return a.crop.index.compareTo(b.crop.index);
  });
  return Advice(
    AdviceStatus.ranked,
    List.unmodifiable(matches.take(maxSuggestions)),
  );
}

/// How well each soil value suits [requirement], in [SoilFactor] order.
List<(SoilFactor, double, FactorMiss?)> _factorFits(
  SoilProfile profile,
  CropRequirement requirement,
) {
  (SoilFactor, double, FactorMiss?) numeric(
    SoilFactor factor,
    double value,
    SoilRange range,
  ) {
    final miss = value < range.min
        ? FactorMiss.low
        : value > range.max
        ? FactorMiss.high
        : null;
    return (factor, _rangeFit(value, range), miss);
  }

  final textureFit = _textureFit(profile.texture, requirement.textures);
  return [
    numeric(SoilFactor.ph, profile.ph, requirement.ph),
    numeric(
      SoilFactor.organicCarbon,
      profile.organicCarbonPercent,
      requirement.organicCarbonPercent,
    ),
    if (profile.nitrogenKgHa case final value?)
      numeric(SoilFactor.nitrogen, value, requirement.nitrogenKgHa),
    if (profile.phosphorusKgHa case final value?)
      numeric(SoilFactor.phosphorus, value, requirement.phosphorusKgHa),
    if (profile.potassiumKgHa case final value?)
      numeric(SoilFactor.potassium, value, requirement.potassiumKgHa),
    (
      SoilFactor.texture,
      textureFit,
      textureFit < 1 ? FactorMiss.notSuited : null,
    ),
  ];
}

CropMatch? _score(SoilProfile profile, CropRequirement requirement) {
  final fits = _factorFits(profile, requirement);
  if (fits.any((f) => f.$2 == 0)) return null;

  final score = fits.fold<double>(0, (sum, f) => sum + f.$2) / fits.length;
  if (score < minimumSuitability) return null;

  // The weakest value; on a tie the earlier one in [SoilFactor] order.
  var weakest = fits.first;
  for (final fit in fits.skip(1)) {
    if (fit.$2 < weakest.$2) weakest = fit;
  }
  final miss = weakest.$3;
  return CropMatch(
    crop: requirement.crop,
    score: score,
    reason: miss == null
        ? const SuitabilityReason.fitsWell()
        : SuitabilityReason.heldBackBy(weakest.$1, miss),
  );
}

double _rangeFit(double value, SoilRange range) {
  if (value >= range.min && value <= range.max) return 1;
  final distance = value < range.min ? range.min - value : value - range.max;
  final tolerance = range.width * _missTolerance;
  if (tolerance == 0) return 0;
  return math.max(0, 1 - distance / tolerance);
}

/// 1 for a texture the crop likes, 0.5 for one step away from such a texture
/// (loam next to clay), 0 for two steps (sandy against clay).
double _textureFit(SoilTexture texture, Set<SoilTexture> liked) {
  if (liked.contains(texture)) return 1;
  final nearest = liked
      .map((t) => (t.index - texture.index).abs())
      .fold<int>(SoilTexture.values.length, math.min);
  return nearest == 1 ? 0.5 : 0;
}
