import 'dart:async';

import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';

/// A profile that is easy to tell from the scripted ones in assertions.
const testSoil = SoilProfile(
  ph: 6.5,
  organicCarbonPercent: 0.7,
  texture: SoilTexture.loam,
  nitrogenKgHa: 200,
  phosphorusKgHa: 20,
  potassiumKgHa: 200,
);

/// Repository whose answer the test controls. By default it returns [profile]
/// at once; with [hold] set each lookup waits until [release] for its
/// district.
class FakeSoilRepository implements SoilRepository {
  final requested = <District>[];

  SoilProfile profile = testSoil;
  bool fail = false;
  bool hold = false;
  final _held = <District, Completer<SoilProfile>>{};

  @override
  Future<SoilProfile> profileFor(District district) {
    requested.add(district);
    if (fail) return Future.error(const SoilDataException('fake failure'));
    if (!hold) return Future.value(profile);
    return (_held[district] = Completer<SoilProfile>()).future;
  }

  void release(District district) => _held[district]!.complete(profile);
}
