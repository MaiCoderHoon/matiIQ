import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'soil_repository.dart';

/// Indian cropping seasons. The screen words each one from the ARB files.
enum Season { kharif, rabi, zaid }

/// Crops the advisor can recommend. Not the same list as Sell Smart's `Crop`,
/// which is limited to the crops that have sample prices. The screen words
/// each one from the ARB files, so a new value here needs a new string there
/// (the switch in the screen stops compiling until it has one).
enum SoilCrop { paddy, maize, groundnut, wheat, mustard, chickpea, moong }

/// An inclusive range of one soil value. A value on either end is inside.
class SoilRange {
  const SoilRange(this.min, this.max) : assert(min <= max);

  final double min;
  final double max;

  /// How wide the range is. Used to scale how far outside it a value may be
  /// before it counts as a miss.
  double get width => max - min;
}

/// What one crop needs from the soil, and the season it grows in.
class CropRequirement {
  const CropRequirement({
    required this.crop,
    required this.season,
    required this.ph,
    required this.organicCarbonPercent,
    required this.nitrogenKgHa,
    required this.phosphorusKgHa,
    required this.potassiumKgHa,
    required this.textures,
  });

  final SoilCrop crop;
  final Season season;
  final SoilRange ph;
  final SoilRange organicCarbonPercent;
  final SoilRange nitrogenKgHa;
  final SoilRange phosphorusKgHa;
  final SoilRange potassiumKgHa;

  /// The textures the crop grows best in.
  final Set<SoilTexture> textures;
}

/// The crop table the advisor ranks against. DEMO DATA: the ranges are
/// rounded, illustrative values chosen so the three sample districts give
/// different answers. They are not agronomic advice. Replace them with values
/// reviewed by an agronomist before the app is used outside the demo.
const demoCropRequirements = <CropRequirement>[
  CropRequirement(
    crop: SoilCrop.paddy,
    season: Season.kharif,
    ph: SoilRange(5.5, 7.0),
    organicCarbonPercent: SoilRange(0.5, 1.5),
    nitrogenKgHa: SoilRange(180, 350),
    phosphorusKgHa: SoilRange(10, 30),
    potassiumKgHa: SoilRange(120, 300),
    textures: {SoilTexture.clay, SoilTexture.loam},
  ),
  CropRequirement(
    crop: SoilCrop.maize,
    season: Season.kharif,
    ph: SoilRange(5.8, 7.5),
    organicCarbonPercent: SoilRange(0.5, 1.5),
    nitrogenKgHa: SoilRange(200, 350),
    phosphorusKgHa: SoilRange(15, 35),
    potassiumKgHa: SoilRange(150, 300),
    textures: {SoilTexture.loam},
  ),
  CropRequirement(
    crop: SoilCrop.groundnut,
    season: Season.kharif,
    ph: SoilRange(5.5, 7.0),
    organicCarbonPercent: SoilRange(0.4, 1.0),
    nitrogenKgHa: SoilRange(100, 250),
    phosphorusKgHa: SoilRange(10, 25),
    potassiumKgHa: SoilRange(100, 180),
    textures: {SoilTexture.sandy, SoilTexture.loam},
  ),
  CropRequirement(
    crop: SoilCrop.wheat,
    season: Season.rabi,
    ph: SoilRange(6.0, 7.5),
    organicCarbonPercent: SoilRange(0.5, 1.2),
    nitrogenKgHa: SoilRange(200, 320),
    phosphorusKgHa: SoilRange(15, 35),
    potassiumKgHa: SoilRange(150, 300),
    textures: {SoilTexture.loam, SoilTexture.clay},
  ),
  CropRequirement(
    crop: SoilCrop.mustard,
    season: Season.rabi,
    ph: SoilRange(6.0, 7.8),
    organicCarbonPercent: SoilRange(0.4, 1.0),
    nitrogenKgHa: SoilRange(120, 260),
    phosphorusKgHa: SoilRange(10, 25),
    potassiumKgHa: SoilRange(100, 250),
    textures: {SoilTexture.sandy, SoilTexture.loam},
  ),
  CropRequirement(
    crop: SoilCrop.chickpea,
    season: Season.rabi,
    ph: SoilRange(6.0, 8.0),
    organicCarbonPercent: SoilRange(0.4, 1.0),
    nitrogenKgHa: SoilRange(80, 200),
    phosphorusKgHa: SoilRange(12, 30),
    potassiumKgHa: SoilRange(120, 280),
    textures: {SoilTexture.loam, SoilTexture.clay},
  ),
  CropRequirement(
    crop: SoilCrop.moong,
    season: Season.zaid,
    ph: SoilRange(6.0, 7.5),
    organicCarbonPercent: SoilRange(0.4, 1.0),
    nitrogenKgHa: SoilRange(80, 220),
    phosphorusKgHa: SoilRange(10, 25),
    potassiumKgHa: SoilRange(100, 250),
    textures: {SoilTexture.loam, SoilTexture.sandy},
  ),
];

/// The table the advisor ranks against. Tests override it with their own.
final cropRequirementsProvider = Provider<List<CropRequirement>>(
  (ref) => demoCropRequirements,
);
