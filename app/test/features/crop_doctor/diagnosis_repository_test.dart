import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/languages.dart';

void main() {
  const repository = ScriptedDiagnosisRepository(delay: Duration.zero);

  group('ScriptedDiagnosisRepository', () {
    test('every photo gets the same sample result', () async {
      final first = await repository.diagnose(Uint8List.fromList([1, 2, 3]));
      final second = await repository.diagnose(Uint8List.fromList([9, 9]));

      expect(second, same(first));
      expect(first.disease, Disease.riceBlast);
      expect(first.confidencePercent, 92);
      expect(first.treatment!.mlPerLitre, 1.5);
      expect(first.treatment!.product, SprayProduct.isoprothiolane40Ec);
    });

    test(
      'the nearest KVK has a number to call and a name in each language',
      () async {
        final kvk = (await repository.diagnose(Uint8List.fromList([1]))).kvk;

        expect(kvk.phone.replaceAll(RegExp(r'[^0-9]'), ''), hasLength(11));
        expect(kvk.distanceKm, greaterThan(0));
        for (final language in reviewedLanguages) {
          expect(kvk.name(language), isNotEmpty, reason: language.code);
        }
      },
    );

    test('an empty photo is refused', () {
      expect(
        repository.diagnose(Uint8List(0)),
        throwsA(isA<DiagnosisException>()),
      );
    });
  });

  test('a KVK name falls back to English for a language without one', () {
    const kvk = Kvk(
      names: {AppLanguage.english: 'KVK Test'},
      phone: '0',
      distanceKm: 1,
    );

    expect(kvk.name(AppLanguage.hindi), 'KVK Test');
  });

  test('confidence is shown in whole percent', () {
    const diagnosis = Diagnosis(
      disease: Disease.riceBlast,
      confidence: 0.876,
      treatment: Treatment(
        product: SprayProduct.isoprothiolane40Ec,
        mlPerLitre: 1,
      ),
      kvk: Kvk(names: {}, phone: '0', distanceKm: 0),
    );

    expect(diagnosis.confidencePercent, 88);
  });
}
