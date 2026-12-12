import '../../l10n/app_localizations.dart';
import '../soil_advisor/soil_crop_name.dart';
import 'scheme_repository.dart';

// Every switch here stops compiling when a new SchemeId or IndiaState is added
// without its strings.

String stateName(AppLocalizations l10n, IndiaState state) => switch (state) {
  IndiaState.odisha => l10n.stateOdisha,
  IndiaState.westBengal => l10n.stateWestBengal,
  IndiaState.telangana => l10n.stateTelangana,
  IndiaState.maharashtra => l10n.stateMaharashtra,
};

String schemeName(AppLocalizations l10n, SchemeId id) => switch (id) {
  SchemeId.pmKisan => l10n.schemePmKisanName,
  SchemeId.pmfby => l10n.schemePmfbyName,
  SchemeId.kcc => l10n.schemeKccName,
  SchemeId.soilHealthCard => l10n.schemeSoilCardName,
  SchemeId.kalia => l10n.schemeKaliaName,
  SchemeId.oilseedsMission => l10n.schemeOilseedsName,
};

/// What the farmer gets. Shown first on a scheme card.
String schemeBenefit(AppLocalizations l10n, SchemeId id) => switch (id) {
  SchemeId.pmKisan => l10n.schemePmKisanBenefit,
  SchemeId.pmfby => l10n.schemePmfbyBenefit,
  SchemeId.kcc => l10n.schemeKccBenefit,
  SchemeId.soilHealthCard => l10n.schemeSoilCardBenefit,
  SchemeId.kalia => l10n.schemeKaliaBenefit,
  SchemeId.oilseedsMission => l10n.schemeOilseedsBenefit,
};

/// A one-line description of the scheme.
String schemeAbout(AppLocalizations l10n, SchemeId id) => switch (id) {
  SchemeId.pmKisan => l10n.schemePmKisanAbout,
  SchemeId.pmfby => l10n.schemePmfbyAbout,
  SchemeId.kcc => l10n.schemeKccAbout,
  SchemeId.soilHealthCard => l10n.schemeSoilCardAbout,
  SchemeId.kalia => l10n.schemeKaliaAbout,
  SchemeId.oilseedsMission => l10n.schemeOilseedsAbout,
};

String schemeHowToApply(AppLocalizations l10n, SchemeId id) => switch (id) {
  SchemeId.pmKisan => l10n.schemePmKisanApply,
  SchemeId.pmfby => l10n.schemePmfbyApply,
  SchemeId.kcc => l10n.schemeKccApply,
  SchemeId.soilHealthCard => l10n.schemeSoilCardApply,
  SchemeId.kalia => l10n.schemeKaliaApply,
  SchemeId.oilseedsMission => l10n.schemeOilseedsApply,
};

/// Who can get the scheme, one line each for state, crop and land. Built from
/// the scheme's own rule, the same one the finder filters with, so the words
/// cannot drift from what the finder does.
List<String> schemeEligibility(AppLocalizations l10n, Scheme scheme) {
  final limit = scheme.maxLandHectares;
  return [
    scheme.states.isEmpty
        ? l10n.schemeEligAllStates
        : l10n.schemeEligStates(
            _joinNames([for (final s in scheme.states) stateName(l10n, s)]),
          ),
    scheme.crops.isEmpty
        ? l10n.schemeEligAllCrops
        : l10n.schemeEligCrops(
            _joinNames([for (final c in scheme.crops) soilCropName(l10n, c)]),
          ),
    limit == null
        ? l10n.schemeEligAnyLand
        : l10n.schemeEligLandUpTo(formatNumber(limit)),
  ];
}

String _joinNames(List<String> names) => names.join(', ');

/// [value] to at most two decimals with no trailing zeros: 2 as "2", 2.5 as
/// "2.5" and 2.123456 as "2.12".
String formatNumber(double value) =>
    value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
