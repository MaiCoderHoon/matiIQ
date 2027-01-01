import '../../core/app_language.dart';
import '../../core/places.dart' show stateNameIn;
import '../../l10n/app_localizations.dart';
import '../soil_advisor/soil_crop_name.dart';
import 'scheme_repository.dart';
import 'schemes_controller.dart' show LandBand;

// A scheme's words come from the backend. The ones written here are for the
// offline demo and for a server that sends none.

String stateName(AppLocalizations l10n, IndiaState state) => switch (state) {
  IndiaState.odisha => l10n.stateOdisha,
  IndiaState.westBengal => l10n.stateWestBengal,
  IndiaState.telangana => l10n.stateTelangana,
  IndiaState.maharashtra => l10n.stateMaharashtra,
  _ => stateNameIn(
    state.name,
    AppLanguage.values.firstWhere(
      (language) => language.code == l10n.localeName,
      orElse: () => AppLanguage.english,
    ),
  ),
};

/// The words on a land size choice. The numbers come from the same limit the
/// small-farm schemes use, so the choice cannot say one thing and filter on
/// another.
String landBandLabel(AppLocalizations l10n, LandBand band) {
  final hectares = formatNumber(smallFarmMaxHectares);
  return switch (band) {
    LandBand.notSure => l10n.schemesLandNotSure,
    LandBand.small => l10n.schemesLandSmall(
      hectares,
      formatNumber((smallFarmMaxHectares * acresPerHectare).roundToDouble()),
    ),
    LandBand.large => l10n.schemesLandLarge(hectares),
  };
}

String schemeName(AppLocalizations l10n, SchemeId id, [Scheme? scheme]) =>
    scheme?.texts[l10n.localeName]?.name ??
    switch (id) {
      SchemeId.pmKisan => l10n.schemePmKisanName,
      SchemeId.pmfby => l10n.schemePmfbyName,
      SchemeId.kcc => l10n.schemeKccName,
      SchemeId.soilHealthCard => l10n.schemeSoilCardName,
      SchemeId.kalia => l10n.schemeKaliaName,
      SchemeId.oilseedsMission => l10n.schemeOilseedsName,
      _ => null,
    } ??
    scheme?.texts['en']?.name ??
    id.name;

/// What the farmer gets. Shown first on a scheme card.
String schemeBenefit(AppLocalizations l10n, SchemeId id, [Scheme? scheme]) =>
    scheme?.texts[l10n.localeName]?.benefit ??
    switch (id) {
      SchemeId.pmKisan => l10n.schemePmKisanBenefit,
      SchemeId.pmfby => l10n.schemePmfbyBenefit,
      SchemeId.kcc => l10n.schemeKccBenefit,
      SchemeId.soilHealthCard => l10n.schemeSoilCardBenefit,
      SchemeId.kalia => l10n.schemeKaliaBenefit,
      SchemeId.oilseedsMission => l10n.schemeOilseedsBenefit,
      _ => null,
    } ??
    scheme?.texts['en']?.benefit ??
    id.name;

/// A one-line description of the scheme.
String schemeAbout(AppLocalizations l10n, SchemeId id, [Scheme? scheme]) =>
    scheme?.texts[l10n.localeName]?.about ??
    switch (id) {
      SchemeId.pmKisan => l10n.schemePmKisanAbout,
      SchemeId.pmfby => l10n.schemePmfbyAbout,
      SchemeId.kcc => l10n.schemeKccAbout,
      SchemeId.soilHealthCard => l10n.schemeSoilCardAbout,
      SchemeId.kalia => l10n.schemeKaliaAbout,
      SchemeId.oilseedsMission => l10n.schemeOilseedsAbout,
      _ => null,
    } ??
    scheme?.texts['en']?.about ??
    id.name;

String schemeHowToApply(AppLocalizations l10n, SchemeId id, [Scheme? scheme]) =>
    scheme?.texts[l10n.localeName]?.apply ??
    switch (id) {
      SchemeId.pmKisan => l10n.schemePmKisanApply,
      SchemeId.pmfby => l10n.schemePmfbyApply,
      SchemeId.kcc => l10n.schemeKccApply,
      SchemeId.soilHealthCard => l10n.schemeSoilCardApply,
      SchemeId.kalia => l10n.schemeKaliaApply,
      SchemeId.oilseedsMission => l10n.schemeOilseedsApply,
      _ => null,
    } ??
    scheme?.texts['en']?.apply ??
    id.name;

/// The question the "Ask by voice" button on a scheme types into the voice
/// chat, or null for a scheme the scripted assistant has no answer about.
String? schemeVoiceQuestion(AppLocalizations l10n, SchemeId id) => switch (id) {
  SchemeId.pmKisan => l10n.schemePmKisanAskQuestion,
  _ => null,
};

String schemeDocumentName(AppLocalizations l10n, SchemeDocument document) =>
    switch (document) {
      SchemeDocument.aadhaar => l10n.schemeDocAadhaar,
      SchemeDocument.bankPassbook => l10n.schemeDocBank,
      SchemeDocument.landRecord => l10n.schemeDocLand,
      SchemeDocument.photo => l10n.schemeDocPhoto,
      SchemeDocument.mobile => l10n.schemeDocMobile,
      SchemeDocument.sowing => l10n.schemeDocSowing,
    };

/// The message a farmer shares: the scheme in a few lines they can read out
/// or forward. It asks them to check the rules, so a forwarded copy is not
/// taken for the government's notice.
String schemeShareText(AppLocalizations l10n, Scheme scheme) =>
    l10n.schemeShareMessage(
      schemeName(l10n, scheme.id, scheme),
      schemeBenefit(l10n, scheme.id, scheme),
      schemeHowToApply(l10n, scheme.id, scheme),
      [
        for (final d in scheme.documents) schemeDocumentName(l10n, d),
      ].join(', '),
    );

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
