import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';

/// Diseases Crop Doctor can name. The screen words each one from the ARB
/// files, so a new value here needs a new string there (the switch in the
/// screen stops compiling until it has one).
enum Disease { riceBlast }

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
  }) : assert(distanceKm >= 0);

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
  final Treatment treatment;
  final Kvk kvk;

  /// [confidence] in whole percent, for display.
  int get confidencePercent => (confidence * 100).round();
}

/// The photo could not be diagnosed.
class DiagnosisException implements Exception {
  const DiagnosisException(this.message);

  final String message;

  @override
  String toString() => 'DiagnosisException: $message';
}

/// The single source of diagnoses. The demo uses
/// [ScriptedDiagnosisRepository]; the real backend replaces it with one
/// provider override (see TODOS.md).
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

final diagnosisRepositoryProvider = Provider<DiagnosisRepository>(
  (ref) => const ScriptedDiagnosisRepository(),
);
