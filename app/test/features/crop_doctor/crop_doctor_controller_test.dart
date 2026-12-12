import 'dart:typed_data';

import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Harness {
  _Harness() {
    container = ProviderContainer(
      overrides: [
        photoPickerProvider.overrideWithValue(picker),
        diagnosisRepositoryProvider.overrideWithValue(repository),
        phoneLauncherProvider.overrideWithValue(launcher),
      ],
    );
    // autoDispose: keep the controller alive, as the screen does.
    subscription = container.listen(cropDoctorControllerProvider, (_, _) {});
  }

  final picker = FakePhotoPicker();
  final repository = FakeDiagnosisRepository();
  final launcher = FakePhoneLauncher();
  late final ProviderContainer container;
  late final ProviderSubscription<CropDoctorState> subscription;

  CropDoctorController get controller =>
      container.read(cropDoctorControllerProvider.notifier);
  CropDoctorState get state => container.read(cropDoctorControllerProvider);

  void dispose() => container.dispose();
}

void main() {
  late _Harness h;

  setUp(() => h = _Harness());
  tearDown(() => h.dispose());

  test('starts on the framing guide', () {
    expect(h.state.stage, CropDoctorStage.prompt);
    expect(h.state.photo, isNull);
  });

  group('a photo from', () {
    for (final source in PhotoSource.values) {
      test('the ${source.name} is analysed, then diagnosed', () async {
        h.repository.hold = true;

        final done = h.controller.pick(source);
        await Future<void>.delayed(Duration.zero);
        expect(h.picker.requested, [source]);
        expect(h.state.stage, CropDoctorStage.analysing);
        expect(h.state.photo, testPhoto);

        h.repository.release();
        await done;
        expect(h.state.stage, CropDoctorStage.result);
        expect(h.state.diagnosis, same(testDiagnosis));
        expect(h.state.photo, testPhoto);
        expect(h.repository.photos, [testPhoto]);
      });
    }
  });

  group('when the picker', () {
    test('is cancelled it goes back to the prompt with no error', () async {
      h.picker.photo = null;

      await h.controller.pick(PhotoSource.camera);

      expect(h.state.stage, CropDoctorStage.prompt);
      expect(h.repository.photos, isEmpty);
    });

    test('cannot open the camera it fails without a photo', () async {
      h.picker.fail = true;

      await h.controller.pick(PhotoSource.camera);

      expect(h.state.stage, CropDoctorStage.failed);
      expect(h.state.photo, isNull);
      expect(h.repository.photos, isEmpty);
    });

    test(
      'failed, retry goes back to the prompt so another source can be tried',
      () async {
        h.picker.fail = true;
        await h.controller.pick(PhotoSource.camera);

        await h.controller.retry();
        expect(h.state.stage, CropDoctorStage.prompt);

        h.picker.fail = false;
        await h.controller.pick(PhotoSource.gallery);
        expect(h.state.stage, CropDoctorStage.result);
      },
    );
  });

  group('when the diagnosis', () {
    test('fails it keeps the photo, and retry diagnoses it again', () async {
      h.repository.fail = true;
      await h.controller.pick(PhotoSource.camera);

      expect(h.state.stage, CropDoctorStage.failed);
      expect(h.state.photo, testPhoto);

      h.repository.fail = false;
      await h.controller.retry();

      expect(h.state.stage, CropDoctorStage.result);
      expect(h.repository.photos, [testPhoto, testPhoto]);
      expect(h.picker.requested, hasLength(1), reason: 'no second photo');
    });

    test(
      'an empty photo from the real repository fails the same way',
      () async {
        final container = ProviderContainer(
          overrides: [
            photoPickerProvider.overrideWithValue(
              FakePhotoPicker(photo: Uint8List(0)),
            ),
            diagnosisRepositoryProvider.overrideWithValue(
              const ScriptedDiagnosisRepository(delay: Duration.zero),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(cropDoctorControllerProvider, (_, _) {});

        await container
            .read(cropDoctorControllerProvider.notifier)
            .pick(PhotoSource.gallery);

        expect(
          container.read(cropDoctorControllerProvider).stage,
          CropDoctorStage.failed,
        );
      },
    );
  });

  test('retry does nothing outside a failure', () async {
    await h.controller.retry();
    expect(h.state.stage, CropDoctorStage.prompt);

    await h.controller.pick(PhotoSource.camera);
    await h.controller.retry();
    expect(h.state.stage, CropDoctorStage.result);
    expect(h.repository.photos, hasLength(1));
  });

  test('check another photo goes back to the prompt', () async {
    await h.controller.pick(PhotoSource.camera);

    h.controller.reset();

    expect(h.state.stage, CropDoctorStage.prompt);
    expect(h.state.photo, isNull);
    expect(h.state.diagnosis, isNull);
  });

  group('a second tap', () {
    test('while the photo is being picked is ignored', () async {
      h.picker.hold = true;

      final first = h.controller.pick(PhotoSource.camera);
      await h.controller.pick(PhotoSource.gallery);
      h.picker.release();
      await first;

      expect(h.picker.requested, [PhotoSource.camera]);
      expect(h.repository.photos, hasLength(1));
    });

    test('while a photo is analysed is ignored', () async {
      h.repository.hold = true;

      final first = h.controller.pick(PhotoSource.camera);
      await Future<void>.delayed(Duration.zero);
      await h.controller.pick(PhotoSource.gallery);
      h.repository.release();
      await first;

      expect(h.picker.requested, [PhotoSource.camera]);
      expect(h.state.stage, CropDoctorStage.result);
    });
  });

  group('a late answer is dropped', () {
    test('after the user checks another photo', () async {
      h.repository.hold = true;
      final done = h.controller.pick(PhotoSource.camera);
      await Future<void>.delayed(Duration.zero);

      h.controller.reset();
      h.repository.release();
      await done;

      expect(h.state.stage, CropDoctorStage.prompt);
    });

    test('after the screen is closed', () async {
      h.repository.hold = true;
      final done = h.controller.pick(PhotoSource.camera);
      await Future<void>.delayed(Duration.zero);

      h.subscription.close(); // the autoDispose controller goes away
      await Future<void>.delayed(Duration.zero);
      h.repository.release();
      await done; // would throw if it touched the disposed controller
    });

    test('when the picker answers after the screen is closed', () async {
      h.picker.hold = true;
      final done = h.controller.pick(PhotoSource.camera);

      h.subscription.close();
      await Future<void>.delayed(Duration.zero);
      h.picker.release();
      await done;

      expect(h.repository.photos, isEmpty, reason: 'no diagnosis was started');
    });
  });

  group('calling the KVK', () {
    test('dials its number and says it worked', () async {
      expect(await h.controller.callKvk(testDiagnosis.kvk), isTrue);
      expect(h.launcher.dialed, ['01234-567890']);
    });

    test('says so when the phone could not be opened', () async {
      h.launcher.result = false;
      expect(await h.controller.callKvk(testDiagnosis.kvk), isFalse);
    });
  });
}
