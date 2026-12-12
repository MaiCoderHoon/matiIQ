import '../../l10n/app_localizations.dart';
import 'crop_requirements.dart';

/// The name of [crop] in the language the farmer chose. A new [SoilCrop] needs
/// a new string, and this switch stops compiling until it has one.
String soilCropName(AppLocalizations l10n, SoilCrop crop) => switch (crop) {
  SoilCrop.paddy => l10n.cropPaddy,
  SoilCrop.maize => l10n.cropMaize,
  SoilCrop.groundnut => l10n.cropGroundnut,
  SoilCrop.wheat => l10n.cropWheat,
  SoilCrop.mustard => l10n.cropMustard,
  SoilCrop.chickpea => l10n.cropChickpea,
  SoilCrop.moong => l10n.cropMoong,
};
