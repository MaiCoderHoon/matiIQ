import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_screen.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../helpers/screen.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

class _Env {
  final picker = FakePhotoPicker();
  final repository = FakeDiagnosisRepository();
  final launcher = FakePhoneLauncher();
}

Future<_Env> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  Locale? locale,
  double textScale = 1,
  Size size = const Size(400, 1400),
  double bottomInset = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  // A system navigation bar along the bottom edge.
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);

  final env = _Env();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        photoPickerProvider.overrideWithValue(env.picker),
        diagnosisRepositoryProvider.overrideWithValue(env.repository),
        phoneLauncherProvider.overrideWithValue(env.launcher),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale ?? language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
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
  return env;
}

Future<void> _takePhoto(WidgetTester tester, AppLanguage language) async {
  await tapVisible(tester, find.text(_l10n(language).cropDoctorTakePhoto));
  await tester.pumpAndSettle();
}

/// The farmer's photo. The brand logo in the app bar is an image too.
Finder _photo() => find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is! AssetImage,
);

void main() {
  group('before a photo', () {
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: the framing guide and two ways to add a photo',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await _pump(tester, language: language);
          final l10n = _l10n(language);

          expect(find.text(l10n.cropDoctorTitle), findsOneWidget);
          expect(find.text(l10n.cropDoctorGuideTitle), findsOneWidget);
          expect(find.text(l10n.cropDoctorGuideHint), findsOneWidget);
          expect(find.text(l10n.cropDoctorTakePhoto), findsOneWidget);
          expect(find.text(l10n.cropDoctorChooseGallery), findsOneWidget);
          expect(
            find.bySemanticsLabel(l10n.cropDoctorGuideSemantics),
            findsOneWidget,
          );
          expect(find.text(l10n.cropDoctorError), findsNothing);
          expect(tester.takeException(), isNull);
          semantics.dispose();
        },
      );
    }

    testWidgets(
      'backing out of the camera returns to the guide with no error',
      (tester) async {
        final env = await _pump(tester);
        env.picker.photo = null;

        await _takePhoto(tester, AppLanguage.english);

        expect(
          find.text(_l10n(AppLanguage.english).cropDoctorGuideTitle),
          findsOneWidget,
        );
        expect(
          find.text(_l10n(AppLanguage.english).cropDoctorError),
          findsNothing,
        );
        expect(env.repository.photos, isEmpty);
      },
    );

    testWidgets('the gallery button asks for the gallery', (tester) async {
      final env = await _pump(tester);

      await tapVisible(
        tester,
        find.text(_l10n(AppLanguage.english).cropDoctorChooseGallery),
      );
      await tester.pumpAndSettle();

      expect(env.picker.requested, [PhotoSource.gallery]);
    });
  });

  group('analysing', () {
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: the photo is dimmed with "Analysing" and no buttons',
        (tester) async {
          final env = await _pump(tester, language: language);
          env.repository.hold = true;
          final l10n = _l10n(language);

          await tapVisible(tester, find.text(l10n.cropDoctorTakePhoto));
          await tester.pump();
          await tester.pump();

          expect(find.text(l10n.cropDoctorAnalysing), findsOneWidget);
          expect(_photo(), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(inBody(find.byType(FilledButton)), findsNothing);
          expect(inBody(find.byType(OutlinedButton)), findsNothing);

          env.repository.release();
          await tester.pumpAndSettle();
          expect(find.text(l10n.cropDoctorAnalysing), findsNothing);
          expect(find.text(l10n.cropDoctorWhatToDo), findsOneWidget);
        },
      );
    }
  });

  group('the result', () {
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: diagnosis, advice, KVK and the three actions',
        (tester) async {
          await _pump(tester, language: language);
          final l10n = _l10n(language);

          await _takePhoto(tester, language);

          expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsOneWidget);
          expect(
            find.text(
              '${l10n.cropDoctorConfHigh} · ${l10n.cropDoctorConfidence(87)}',
            ),
            findsOneWidget,
          );
          expect(find.byKey(cropDoctorNotSureKey), findsNothing);
          expect(find.text(l10n.cropDoctorResultLabel), findsOneWidget);
          expect(find.text(l10n.cropDoctorDemoNote), findsOneWidget);
          expect(find.text(l10n.cropDoctorWhatToDo), findsOneWidget);
          expect(
            find.text(
              l10n.cropDoctorSprayStep(
                l10n.cropDoctorProductIsoprothiolane,
                2.5,
              ),
            ),
            findsOneWidget,
          );
          expect(find.text(l10n.cropDoctorSprayTiming), findsOneWidget);
          expect(find.text(l10n.cropDoctorConfirmKvk), findsOneWidget);
          expect(find.text(l10n.cropDoctorKvkTitle), findsOneWidget);
          expect(find.text(testDiagnosis.kvk.name(language)), findsOneWidget);
          expect(find.text(l10n.cropDoctorKvkDistance(17)), findsOneWidget);
          expect(find.text('01234-567890'), findsOneWidget);
          expect(find.text(l10n.cropDoctorCallKvk), findsOneWidget);
          expect(find.text(l10n.cropDoctorAskByVoice), findsOneWidget);
          expect(find.text(l10n.cropDoctorCheckAnother), findsOneWidget);
          expect(find.text(l10n.cropDoctorAnalysing), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }

    // The translations are checked by reading the same generated strings, so
    // pin the wording and the placeholders once in each language.
    testWidgets('English wording and the dosage unit', (tester) async {
      await _pump(tester);
      await _takePhoto(tester, AppLanguage.english);

      expect(find.text('Rice blast'), findsOneWidget);
      expect(find.text('Confident · 87% sure'), findsOneWidget);
      expect(
        find.text(
          'Spray Isoprothiolane 40% EC: 2.5 ml in every litre of water.',
        ),
        findsOneWidget,
      );
      expect(find.text('17 km away'), findsOneWidget);
    });

    testWidgets('Hindi wording and the dosage unit', (tester) async {
      await _pump(tester, language: AppLanguage.hindi);
      await _takePhoto(tester, AppLanguage.hindi);

      expect(find.text('धान का ब्लास्ट रोग'), findsOneWidget);
      expect(find.text('भरोसा ज़्यादा · 87% पक्का'), findsOneWidget);
      expect(
        find.text('आइसोप्रोथियोलेन 40% EC छिड़कें: हर लीटर पानी में 2.5 मिली।'),
        findsOneWidget,
      );
      expect(find.text('17 किमी दूर'), findsOneWidget);
    });

    testWidgets('a language the app has no strings for shows English', (
      tester,
    ) async {
      await _pump(tester, locale: const Locale('ta'));
      final en = _l10n(AppLanguage.english);

      expect(find.text(en.cropDoctorGuideTitle), findsOneWidget);
      await _takePhoto(tester, AppLanguage.english);
      expect(find.text(en.cropDoctorDiseaseRiceBlast), findsOneWidget);
    });

    testWidgets('check another photo goes back to the guide', (tester) async {
      await _pump(tester);
      final l10n = _l10n(AppLanguage.english);
      await _takePhoto(tester, AppLanguage.english);

      await tapVisible(tester, find.text(l10n.cropDoctorCheckAnother));
      await tester.pumpAndSettle();

      expect(find.text(l10n.cropDoctorGuideTitle), findsOneWidget);
      expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsNothing);
    });
  });

  group('calling the KVK', () {
    testWidgets('opens the dialer with the number and says nothing more', (
      tester,
    ) async {
      final env = await _pump(tester);
      final l10n = _l10n(AppLanguage.english);
      await _takePhoto(tester, AppLanguage.english);

      await tapVisible(tester, find.text(l10n.cropDoctorCallKvk));
      await tester.pumpAndSettle();

      expect(env.launcher.dialed, ['01234-567890']);
      expect(find.byType(SnackBar), findsNothing);
    });

    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: a phone that cannot open shows the number',
        (tester) async {
          final env = await _pump(tester, language: language);
          env.launcher.result = false;
          final l10n = _l10n(language);
          await _takePhoto(tester, language);

          await tapVisible(tester, find.text(l10n.cropDoctorCallKvk));
          await tester.pumpAndSettle();

          expect(
            find.text(l10n.cropDoctorCallFailed('01234-567890')),
            findsOneWidget,
          );
        },
      );
    }
  });

  group('when something goes wrong', () {
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: a camera that will not open shows the error and both buttons',
        (tester) async {
          final env = await _pump(tester, language: language);
          env.picker.fail = true;
          final l10n = _l10n(language);

          await _takePhoto(tester, language);

          expect(find.text(l10n.cropDoctorError), findsOneWidget);
          expect(find.text(l10n.cropDoctorTakePhoto), findsOneWidget);
          expect(find.text(l10n.cropDoctorChooseGallery), findsOneWidget);

          // The gallery still works after the camera failed.
          env.picker.fail = false;
          await tapVisible(tester, find.text(l10n.cropDoctorChooseGallery));
          await tester.pumpAndSettle();
          expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsOneWidget);
          expect(find.text(l10n.cropDoctorError), findsNothing);
        },
      );

      testWidgets(
        '${language.englishName}: a failed diagnosis keeps the photo and can be retried',
        (tester) async {
          final env = await _pump(tester, language: language);
          env.repository.fail = true;
          final l10n = _l10n(language);

          await _takePhoto(tester, language);

          expect(find.text(l10n.cropDoctorError), findsOneWidget);
          expect(_photo(), findsOneWidget);
          expect(find.text(l10n.retry), findsOneWidget);
          expect(find.text(l10n.cropDoctorCheckAnother), findsOneWidget);
          expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsNothing);

          env.repository.fail = false;
          await tapVisible(tester, find.text(l10n.retry));
          await tester.pumpAndSettle();

          expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsOneWidget);
          expect(find.text(l10n.cropDoctorError), findsNothing);
          expect(env.picker.requested, hasLength(1));
        },
      );
    }

    testWidgets(
      'after a failed diagnosis "check another photo" returns to the guide',
      (tester) async {
        final env = await _pump(tester);
        env.repository.fail = true;
        final l10n = _l10n(AppLanguage.english);
        await _takePhoto(tester, AppLanguage.english);

        await tapVisible(tester, find.text(l10n.cropDoctorCheckAnother));
        await tester.pumpAndSettle();

        expect(find.text(l10n.cropDoctorGuideTitle), findsOneWidget);
        expect(find.text(l10n.cropDoctorError), findsNothing);
      },
    );
  });

  group('large text and touch targets', () {
    for (final language in reviewedLanguages) {
      testWidgets(
        '${language.englishName}: at 200% on a small phone nothing overflows and every button is reachable',
        (tester) async {
          await _pump(
            tester,
            language: language,
            textScale: 2,
            size: const Size(360, 640),
          );
          final l10n = _l10n(language);

          final list = find.byType(Scrollable).first;
          expect(tester.takeException(), isNull, reason: 'the guide');
          for (final label in [
            l10n.cropDoctorTakePhoto,
            l10n.cropDoctorChooseGallery,
          ]) {
            await tester.dragUntilVisible(
              find.text(label),
              list,
              const Offset(0, -200),
            );
            expect(find.text(label), findsOneWidget, reason: label);
          }
          await tapVisible(tester, find.text(l10n.cropDoctorTakePhoto));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'the result');

          for (final label in [
            l10n.cropDoctorCallKvk,
            l10n.cropDoctorAskByVoice,
            l10n.cropDoctorCheckAnother,
          ]) {
            await tester.dragUntilVisible(
              find.text(label),
              list,
              const Offset(0, -200),
            );
            expect(find.text(label), findsOneWidget, reason: label);
            expect(tester.takeException(), isNull, reason: label);
          }
        },
      );
    }

    testWidgets('every button is at least 56 dp tall', (tester) async {
      await _pump(tester);
      final guideButtons = inBody(
        find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(guideButtons, findsNWidgets(2));
      for (final button in guideButtons.evaluate()) {
        expect(
          tester.getSize(find.byWidget(button.widget)).height,
          greaterThanOrEqualTo(56),
        );
      }

      await _takePhoto(tester, AppLanguage.english);
      final resultButtons = inBody(
        find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(resultButtons, findsNWidgets(3));
      for (final button in resultButtons.evaluate()) {
        expect(
          tester.getSize(find.byWidget(button.widget)).height,
          greaterThanOrEqualTo(56),
        );
      }
    });

    // The list sets its own padding, so it did not leave room for the system
    // navigation bar and the last button ended up under it.
    const bar = 48.0;
    const phone = Size(360, 640);

    testWidgets(
      'the guide scrolls its last button clear of the navigation bar',
      (tester) async {
        await _pump(tester, size: phone, bottomInset: bar);
        final list = find.byType(Scrollable).first;

        await tester.drag(list, const Offset(0, -2000));
        await tester.pumpAndSettle();

        expect(
          tester.getBottomLeft(inBody(find.byType(OutlinedButton))).dy,
          lessThanOrEqualTo(phone.height - bar),
        );
      },
    );

    testWidgets(
      'the result scrolls its last button clear of the navigation bar',
      (tester) async {
        await _pump(tester, size: phone, bottomInset: bar);
        final list = find.byType(Scrollable).first;
        await tester.dragUntilVisible(
          find.text(_l10n(AppLanguage.english).cropDoctorTakePhoto),
          list,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        await tapVisible(
          tester,
          find.text(_l10n(AppLanguage.english).cropDoctorTakePhoto),
        );
        await tester.pumpAndSettle();

        await tester.drag(list, const Offset(0, -3000));
        await tester.pumpAndSettle();

        expect(
          tester.getBottomLeft(find.byType(TextButton)).dy,
          lessThanOrEqualTo(phone.height - bar),
        );
      },
    );
  });
}
