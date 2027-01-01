import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/places.dart';

/// What Crop Doctor can find. The screen words each one from the ARB files, so
/// a new value here needs a new string there (the switch in the screen stops
/// compiling until it has one).
enum Disease {
  riceBlast,
  brownSpot,
  bacterialLeafBlight,

  /// A leaf with no sign of disease.
  healthy,

  /// Not a rice leaf, not a clear photo, or the check was not sure enough.
  unknown,
}

/// Spray products, named on screen as written on the bottle.
enum SprayProduct { isoprothiolane40Ec }

/// How much of a product goes into the sprayer.
class Treatment {
  const Treatment({required this.product, required this.mlPerLitre})
    : assert(mlPerLitre > 0);

  final SprayProduct product;

  /// Millilitres of the product in each litre of water.
  final double mlPerLitre;
}

/// The nearest Krishi Vigyan Kendra, the district farm advice centre.
class Kvk {
  const Kvk({
    required this.names,
    required this.phone,
    required this.distanceKm,
    this.isHelpline = false,
  }) : assert(distanceKm >= 0);

  /// The national Kisan Call Centre, for farmers whose KVK the app has no
  /// number for.
  static const helpline = Kvk(
    names: {
      AppLanguage.english: 'Kisan Call Centre',
      AppLanguage.hindi: 'किसान कॉल सेंटर',
      AppLanguage.odia: 'କିସାନ କଲ୍ ସେଣ୍ଟର',
      AppLanguage.bengali: 'কিষাণ কল সেন্টার',
      AppLanguage.telugu: 'కిసాన్ కాల్ సెంటర్',
      AppLanguage.marathi: 'किसान कॉल सेंटर',
    },
    phone: '1800-180-1551',
    distanceKm: 0,
    isHelpline: true,
  );

  final bool isHelpline;

  /// The centre's name in each language. English is the fallback for any
  /// language without an entry, so a new draft language needs no data change.
  final Map<AppLanguage, String> names;

  /// The number the call button dials, as people write it.
  final String phone;

  /// Road distance from the farmer, in kilometres.
  final int distanceKm;

  String name(AppLanguage language) =>
      names[language] ?? names[AppLanguage.english] ?? phone;
}

/// What Crop Doctor found in one photo. Ids and numbers only: the screen turns
/// them into words in the language the farmer chose.
class Diagnosis {
  const Diagnosis({
    required this.disease,
    required this.confidence,
    required this.treatment,
    required this.kvk,
  }) : assert(confidence >= 0 && confidence <= 1);

  final Disease disease;

  /// How sure the diagnosis is, from 0 to 1.
  final double confidence;

  /// What to spray, or null when there is no reviewed spray to name.
  final Treatment? treatment;
  final Kvk kvk;

  /// [confidence] in whole percent, for display.
  int get confidencePercent => (confidence * 100).round();

  ConfidenceLevel get level => ConfidenceLevel.of(confidence);

  /// True when the farmer should not act on this result: the check could not
  /// tell what the leaf has, or was too unsure. No spray is shown then.
  bool get needsBetterAnswer =>
      disease == Disease.unknown || level == ConfidenceLevel.low;
}

/// How far to trust a diagnosis, from how sure the check was.
enum ConfidenceLevel {
  high,
  medium,

  /// Too unsure to act on: the farmer retakes the photo or asks a KVK.
  low;

  /// 80% and over is high, 60% and over is medium, anything under is low.
  static ConfidenceLevel of(double confidence) => confidence >= 0.8
      ? high
      : confidence >= 0.6
      ? medium
      : low;
}

/// The photo could not be diagnosed.
class DiagnosisException implements Exception {
  const DiagnosisException(this.message);

  final String message;

  @override
  String toString() => 'DiagnosisException: $message';
}

/// The single source of diagnoses. The demo uses
/// [ScriptedDiagnosisRepository]; with a backend it is
/// [ApiDiagnosisRepository].
abstract interface class DiagnosisRepository {
  /// Diagnoses the leaf in [photo], the bytes of a JPEG or PNG. Throws
  /// [DiagnosisException] when there is nothing to diagnose.
  Future<Diagnosis> diagnose(Uint8List photo);
}

// Sample result for the demo. The dosage and the distance are sample values,
// not advice. The phone number is the landline listed for the Bargarh KVK in
// the public ICAR/TNAU KVK telephone directory (undated), so check it before
// the app is used outside the demo.
const _sampleDiagnosis = Diagnosis(
  disease: Disease.riceBlast,
  confidence: 0.92,
  treatment: Treatment(
    product: SprayProduct.isoprothiolane40Ec,
    mlPerLitre: 1.5,
  ),
  kvk: Kvk(
    names: {AppLanguage.english: 'KVK Bargarh', AppLanguage.hindi: 'KVK बरगढ़'},
    phone: '06682-235238',
    distanceKm: 24,
  ),
);

/// Gives every photo the same sample result, after a short "analysing" pause.
class ScriptedDiagnosisRepository implements DiagnosisRepository {
  const ScriptedDiagnosisRepository({
    this.delay = const Duration(milliseconds: 1500),
  });

  /// How long the screen stays in the analysing state. Tests pass
  /// [Duration.zero].
  final Duration delay;

  @override
  Future<Diagnosis> diagnose(Uint8List photo) async {
    if (photo.isEmpty) throw const DiagnosisException('the photo is empty');
    await Future<void>.delayed(delay);
    return _sampleDiagnosis;
  }
}

/// Diagnoses from the backend's `POST /diagnose`, which shows the photo to an
/// AI model. The sprays come from the backend's reviewed list, not the model.
class ApiDiagnosisRepository implements DiagnosisRepository {
  const ApiDiagnosisRepository(this._api, {this.place = const {}});

  final ApiClient _api;

  /// The farmer's district and state, so the server names their KVK.
  final Map<String, String> place;

  @override
  Future<Diagnosis> diagnose(Uint8List photo) async {
    if (photo.isEmpty) throw const DiagnosisException('the photo is empty');
    final isPng = photo.length > 1 && photo[0] == 0x89 && photo[1] == 0x50;
    final json = await _api.post(
      Uri(
        path: '/diagnose',
        queryParameters: place.isEmpty ? null : place,
      ).toString(),
      FormData.fromMap({
        'photo': MultipartFile.fromBytes(
          photo,
          filename: isPng ? 'leaf.png' : 'leaf.jpg',
          contentType: DioMediaType('image', isPng ? 'png' : 'jpeg'),
        ),
      }),
    );
    // Null where the directory has no KVK for the district.
    final kvk = json['kvk'] as Map<String, dynamic>?;
    return Diagnosis(
      disease: Disease.values.asNameMap()[json['disease']] ?? Disease.unknown,
      confidence: (json['confidence'] as num).toDouble(),
      treatment: _treatment(json['treatment'] as Map<String, dynamic>?),
      kvk: kvk == null
          ? Kvk.helpline
          : Kvk(
              names: namesFromJson(kvk['names']),
              phone: kvk['phone'] as String,
              // 0 is a distance the server does not know.
              distanceKm: (kvk['distanceKm'] as num?)?.toInt() ?? 0,
            ),
    );
  }

  /// Null for a product this version of the app cannot name: no spray advice
  /// is safer than half of it.
  static Treatment? _treatment(Map<String, dynamic>? json) {
    final product = SprayProduct.values.asNameMap()[json?['product']];
    if (json == null || product == null) return null;
    return Treatment(
      product: product,
      mlPerLitre: (json['mlPerLitre'] as num).toDouble(),
    );
  }
}

final diagnosisRepositoryProvider = Provider<DiagnosisRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return api == null
      ? const ScriptedDiagnosisRepository()
      : ApiDiagnosisRepository(
          api,
          place: ref.watch(farmerPlaceProvider).query,
        );
});
