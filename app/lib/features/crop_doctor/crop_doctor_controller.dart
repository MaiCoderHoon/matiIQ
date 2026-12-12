import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'diagnosis_repository.dart';

/// Where a photo comes from.
enum PhotoSource { camera, gallery }

/// Gets a photo from the camera or the gallery.
abstract interface class PhotoPicker {
  /// The bytes of the photo, or null when the user backed out. Throws when the
  /// camera or the gallery cannot be opened.
  Future<Uint8List?> pick(PhotoSource source);
}

/// Opens the system camera or photo picker. Neither needs a permission from
/// the app, and a cancelled picker is a normal answer, not an error.
class ImagePhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      // A phone photo decodes to tens of MB at full size; the screen shows it
      // small and the diagnosis does not need more.
      maxWidth: 1280,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  }
}

/// Opens the phone's dialer.
abstract interface class PhoneLauncher {
  /// Opens the dialer with [phone] filled in. Never throws: returns false when
  /// there is no dialer, and the screen then shows the number instead.
  Future<bool> dial(String phone);
}

/// Opens the dialer with the number filled in; the farmer presses call.
class UrlPhoneLauncher implements PhoneLauncher {
  const UrlPhoneLauncher();

  @override
  Future<bool> dial(String phone) async {
    try {
      final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
      return await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (error) {
      debugPrint('PhoneLauncher: could not dial $phone: $error');
      return false;
    }
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => ImagePhotoPicker());

final phoneLauncherProvider = Provider<PhoneLauncher>(
  (ref) => const UrlPhoneLauncher(),
);

enum CropDoctorStage {
  /// The framing guide, before a photo.
  prompt,

  /// The photo is dimmed while the diagnosis is worked out.
  analysing,
  result,

  /// Something went wrong. With a [CropDoctorState.photo] the diagnosis failed
  /// and can be retried; without one the camera or gallery failed.
  failed,
}

class CropDoctorState {
  const CropDoctorState._(this.stage, {this.photo, this.diagnosis});

  const CropDoctorState.prompt() : this._(CropDoctorStage.prompt);

  const CropDoctorState.analysing(Uint8List photo)
    : this._(CropDoctorStage.analysing, photo: photo);

  const CropDoctorState.result(Uint8List photo, Diagnosis diagnosis)
    : this._(CropDoctorStage.result, photo: photo, diagnosis: diagnosis);

  const CropDoctorState.failed({Uint8List? photo})
    : this._(CropDoctorStage.failed, photo: photo);

  final CropDoctorStage stage;

  /// The photo being checked or diagnosed.
  final Uint8List? photo;

  /// Set only in the [CropDoctorStage.result] stage.
  final Diagnosis? diagnosis;
}

final cropDoctorControllerProvider =
    NotifierProvider.autoDispose<CropDoctorController, CropDoctorState>(
      CropDoctorController.new,
    );

class CropDoctorController extends AutoDisposeNotifier<CropDoctorState> {
  /// Bumped by every action that starts or cancels work, and on dispose. A
  /// photo or diagnosis that arrives under an older token is dropped.
  int _token = 0;
  bool _picking = false;

  @override
  CropDoctorState build() {
    ref.onDispose(() => _token++);
    return const CropDoctorState.prompt();
  }

  /// Gets a photo from [source] and diagnoses it. Ignored while another photo
  /// is being picked or diagnosed.
  Future<void> pick(PhotoSource source) async {
    if (_picking || state.stage == CropDoctorStage.analysing) return;
    _picking = true;
    final token = ++_token;
    final picker = ref.read(photoPickerProvider);

    Uint8List? photo;
    try {
      photo = await picker.pick(source);
    } catch (error) {
      debugPrint('CropDoctor: could not get a photo: $error');
      _picking = false;
      if (token == _token) state = const CropDoctorState.failed();
      return;
    }
    _picking = false;
    if (token != _token) return;

    // Backing out of the camera or gallery is not an error.
    if (photo == null) {
      state = const CropDoctorState.prompt();
      return;
    }
    await _diagnose(photo, token);
  }

  /// Tries the failed diagnosis again, or goes back to the prompt when the
  /// failure was getting the photo.
  Future<void> retry() async {
    if (state.stage != CropDoctorStage.failed) return;
    final photo = state.photo;
    if (photo == null) {
      state = const CropDoctorState.prompt();
      return;
    }
    await _diagnose(photo, ++_token);
  }

  /// Back to the framing guide for another photo. Drops a diagnosis that is
  /// still on its way.
  void reset() {
    _token++;
    state = const CropDoctorState.prompt();
  }

  /// Opens the dialer with the KVK's number. False when it could not open.
  Future<bool> callKvk(Kvk kvk) =>
      ref.read(phoneLauncherProvider).dial(kvk.phone);

  Future<void> _diagnose(Uint8List photo, int token) async {
    final repository = ref.read(diagnosisRepositoryProvider);
    state = CropDoctorState.analysing(photo);
    try {
      final diagnosis = await repository.diagnose(photo);
      if (token != _token) return;
      state = CropDoctorState.result(photo, diagnosis);
    } catch (error) {
      debugPrint('CropDoctor: diagnosis failed: $error');
      if (token != _token) return;
      state = CropDoctorState.failed(photo: photo);
    }
  }
}
