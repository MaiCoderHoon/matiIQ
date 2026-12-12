import 'dart:async';
import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';

/// A result that is easy to tell from the scripted one in assertions.
const testDiagnosis = Diagnosis(
  disease: Disease.riceBlast,
  confidence: 0.87,
  treatment: Treatment(
    product: SprayProduct.isoprothiolane40Ec,
    mlPerLitre: 2.5,
  ),
  kvk: Kvk(
    names: {
      AppLanguage.english: 'KVK Testpur',
      AppLanguage.hindi: 'KVK टेस्टपुर',
    },
    phone: '01234-567890',
    distanceKm: 17,
  ),
);

/// A tiny but real PNG, so [Image.memory] can decode it in widget tests.
final testPhoto = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xD0, 0xAB, 0x35, 0xFA,
  0x0F, 0x00, 0x03, 0x97, 0x01, 0xDD, 0xCC, 0xE6, 0x59, 0x27, 0x00, 0x00,
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Picker whose answer the test controls. By default it hands back
/// [photo] at once; with [hold] set it waits until [release].
class FakePhotoPicker implements PhotoPicker {
  final requested = <PhotoSource>[];

  Uint8List? photo;
  bool fail = false;
  bool hold = false;
  Completer<Uint8List?>? _held;

  FakePhotoPicker({Uint8List? photo}) : photo = photo ?? testPhoto;

  @override
  Future<Uint8List?> pick(PhotoSource source) {
    requested.add(source);
    if (fail) return Future.error(StateError('no camera'));
    if (!hold) return Future.value(photo);
    return (_held = Completer<Uint8List?>()).future;
  }

  void release([Uint8List? answer]) => _held!.complete(answer ?? photo);
}

/// Repository whose answer the test controls. By default it returns
/// [diagnosis] at once; with [hold] set it waits until [release].
class FakeDiagnosisRepository implements DiagnosisRepository {
  final photos = <Uint8List>[];

  Diagnosis diagnosis = testDiagnosis;
  bool fail = false;
  bool hold = false;
  Completer<Diagnosis>? _held;

  @override
  Future<Diagnosis> diagnose(Uint8List photo) {
    photos.add(photo);
    if (fail) return Future.error(const DiagnosisException('fake failure'));
    if (!hold) return Future.value(diagnosis);
    return (_held = Completer<Diagnosis>()).future;
  }

  void release() => _held!.complete(diagnosis);
}

class FakePhoneLauncher implements PhoneLauncher {
  final dialed = <String>[];
  bool result = true;

  @override
  Future<bool> dial(String phone) async {
    dialed.add(phone);
    return result;
  }
}
