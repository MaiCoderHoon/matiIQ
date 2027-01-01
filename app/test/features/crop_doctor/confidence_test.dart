import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_screen.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/languages.dart';
import '../../helpers/screen.dart';
import 'fakes.dart';

Diagnosis _result(double confidence, {Disease disease = Disease.riceBlast}) =>
    Diagnosis(
      disease: disease,
      confidence: confidence,
      treatment: testDiagnosis.treatment,
      kvk: testDiagnosis.kvk,
    );

Future<(FakeDiagnosisRepository, FakePhoneLauncher)> _open(
  WidgetTester tester,
  Diagnosis diagnosis, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = FakeDiagnosisRepository()..diagnosis = diagnosis;
  final launcher = FakePhoneLauncher();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        photoPickerProvider.overrideWithValue(FakePhotoPicker()),
        diagnosisRepositoryProvider.overrideWithValue(repository),
        phoneLauncherProvider.overrideWithValue(launcher),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const CropDoctorScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tapVisible(
    tester,
    find.text(lookupAppLocalizations(language.locale).cropDoctorTakePhoto),
  );
  await tester.pumpAndSettle();
  return (repository, launcher);
}

void main() {
  group('ConfidenceLevel', () {
    test('80% and over is high, 60% and over is medium, under is low', () {
      expect(ConfidenceLevel.of(1), ConfidenceLevel.high);
      expect(ConfidenceLevel.of(0.8), ConfidenceLevel.high);
      expect(ConfidenceLevel.of(0.79), ConfidenceLevel.medium);
      expect(ConfidenceLevel.of(0.6), ConfidenceLevel.medium);
      expect(ConfidenceLevel.of(0.59), ConfidenceLevel.low);
      expect(ConfidenceLevel.of(0), ConfidenceLevel.low);
    });

    test('a low result or an unknown one needs a better answer', () {
      expect(_result(0.5).needsBetterAnswer, isTrue);
      expect(_result(0.95, disease: Disease.unknown).needsBetterAnswer, isTrue);
      expect(_result(0.7).needsBetterAnswer, isFalse);
      expect(_result(0.92).needsBetterAnswer, isFalse);
    });
  });

  for (final language in reviewedLanguages) {
    final l10n = lookupAppLocalizations(language.locale);

    group(language.englishName, () {
      testWidgets('a medium result is labelled and still gives a spray', (
        tester,
      ) async {
        await _open(tester, _result(0.72), language: language);

        expect(
          find.text(
            '${l10n.cropDoctorConfMedium} · ${l10n.cropDoctorConfidence(72)}',
          ),
          findsOneWidget,
        );
        expect(find.byKey(cropDoctorNotSureKey), findsNothing);
        expect(find.text(l10n.cropDoctorSprayTiming), findsOneWidget);
      });

      testWidgets(
        'a low result says so, hides the spray and offers two ways on',
        (tester) async {
          await _open(tester, _result(0.45), language: language);

          expect(
            find.text(
              '${l10n.cropDoctorConfLow} · ${l10n.cropDoctorConfidence(45)}',
            ),
            findsOneWidget,
          );
          expect(find.text(l10n.cropDoctorLowTitle), findsOneWidget);
          expect(find.text(l10n.cropDoctorLowBody), findsOneWidget);
          expect(find.byKey(cropDoctorRetakeKey), findsOneWidget);
          expect(find.byKey(cropDoctorAskKvkKey), findsOneWidget);
          expect(find.text(l10n.cropDoctorSprayTiming), findsNothing);
          expect(find.text(l10n.cropDoctorRetakeStep), findsOneWidget);
        },
      );

      testWidgets('retake photo goes back to the framing guide', (
        tester,
      ) async {
        await _open(tester, _result(0.45), language: language);

        await tapVisible(tester, find.byKey(cropDoctorRetakeKey));
        await tester.pumpAndSettle();

        expect(find.text(l10n.cropDoctorGuideTitle), findsOneWidget);
        expect(find.byKey(cropDoctorNotSureKey), findsNothing);
      });

      testWidgets('ask a KVK dials the nearest centre', (tester) async {
        final (_, launcher) = await _open(
          tester,
          _result(0.45),
          language: language,
        );

        await tapVisible(tester, find.byKey(cropDoctorAskKvkKey));
        await tester.pumpAndSettle();

        expect(launcher.dialed, ['01234-567890']);
      });

      testWidgets('a clear photo with a sure answer shows no warning', (
        tester,
      ) async {
        await _open(tester, _result(0.92), language: language);

        expect(find.byKey(cropDoctorNotSureKey), findsNothing);
        expect(find.text(l10n.cropDoctorLowTitle), findsNothing);
      });

      testWidgets('the warning fits a small phone at 200% text', (
        tester,
      ) async {
        await _open(tester, _result(0.45), language: language, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('an unknown result gets the same two ways on', (tester) async {
    await _open(tester, _result(0.4, disease: Disease.unknown));
    expect(find.byKey(cropDoctorRetakeKey), findsOneWidget);
    expect(find.byKey(cropDoctorAskKvkKey), findsOneWidget);
  });

  testWidgets('a low "healthy" result is not trusted as healthy', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(AppLanguage.english.locale);
    await _open(tester, _result(0.5, disease: Disease.healthy));
    expect(find.byKey(cropDoctorNotSureKey), findsOneWidget);
    expect(find.text(l10n.cropDoctorHealthyStep), findsNothing);
  });
}
