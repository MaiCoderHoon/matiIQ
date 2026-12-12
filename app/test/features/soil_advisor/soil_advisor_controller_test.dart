import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_advisor_controller.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:bhoomiiq/features/soil_advisor/suitability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// A crop that suits [testSoil] perfectly, in [season].
CropRequirement _crop(SoilCrop crop, Season season) => CropRequirement(
  crop: crop,
  season: season,
  ph: const SoilRange(6, 7),
  organicCarbonPercent: const SoilRange(0.5, 1),
  nitrogenKgHa: const SoilRange(150, 250),
  phosphorusKgHa: const SoilRange(15, 25),
  potassiumKgHa: const SoilRange(150, 250),
  textures: const {SoilTexture.loam},
);

ProviderContainer _container(
  FakeSoilRepository repository, {
  List<CropRequirement>? requirements,
}) {
  final container = ProviderContainer(
    overrides: [
      soilRepositoryProvider.overrideWithValue(repository),
      if (requirements != null)
        cropRequirementsProvider.overrideWithValue(requirements),
    ],
  );
  addTearDown(container.dispose);
  // autoDispose providers need a listener to stay alive between reads.
  container.listen(adviceProvider, (_, _) {});
  return container;
}

void main() {
  // Value: protects=the screen opens on Bargarh in kharif and ranks once the soil is read; fails_when=the defaults change or the advice is not built from the soil and the table; why_new=the providers are new; seam=none; no_claim=none beyond protects
  test('opens on Bargarh in kharif and ranks the crops', () async {
    final repository = FakeSoilRepository();
    final container = _container(
      repository,
      requirements: [_crop(SoilCrop.paddy, Season.kharif)],
    );

    expect(container.read(selectedDistrictProvider), District.bargarh);
    expect(container.read(selectedSeasonProvider), Season.kharif);
    expect(container.read(adviceProvider).isLoading, isTrue);

    await container.read(soilProfileProvider(District.bargarh).future);
    final advice = container.read(adviceProvider).requireValue;

    expect(advice.status, AdviceStatus.ranked);
    expect(advice.matches.single.crop, SoilCrop.paddy);
    expect(repository.requested, [District.bargarh]);
  });

  // Value: protects=changing the season ranks again without reading the soil again; fails_when=the season is watched inside the soil provider so each season change re-reads; why_new=the split between soil and season is the design; seam=none; no_claim=none beyond protects
  test('changing the season ranks again without reading the soil', () async {
    final repository = FakeSoilRepository();
    final container = _container(
      repository,
      requirements: [
        _crop(SoilCrop.paddy, Season.kharif),
        _crop(SoilCrop.wheat, Season.rabi),
      ],
    );
    await container.read(soilProfileProvider(District.bargarh).future);

    container.read(selectedSeasonProvider.notifier).state = Season.rabi;

    final advice = container.read(adviceProvider).requireValue;
    expect(advice.matches.single.crop, SoilCrop.wheat);
    expect(repository.requested, [District.bargarh]);
  });

  // Value: protects=picking another district reads that district's soil and ranks against it; fails_when=the district is ignored or the old district's soil is shown; why_new=the district picker drives a new read; seam=none; no_claim=none beyond protects
  test('changing the district reads that district and ranks again', () async {
    final repository = FakeSoilRepository();
    final container = _container(
      repository,
      requirements: [_crop(SoilCrop.paddy, Season.kharif)],
    );
    await container.read(soilProfileProvider(District.bargarh).future);

    container.read(selectedDistrictProvider.notifier).state = District.koraput;
    await container.read(soilProfileProvider(District.koraput).future);

    final advice = container.read(adviceProvider).requireValue;
    expect(advice.status, AdviceStatus.ranked);
    expect(repository.requested, [District.bargarh, District.koraput]);
  });

  // Value: protects=a district already read is not read again when the farmer goes back to it; fails_when=the family provider is replaced by one that re-reads on every change; why_new=the per-district cache is new; seam=none; no_claim=none beyond protects
  test('going back to a district does not read it again', () async {
    final repository = FakeSoilRepository();
    final container = _container(repository);
    await container.read(soilProfileProvider(District.bargarh).future);
    container.listen(soilProfileProvider(District.koraput), (_, _) {});
    await container.read(soilProfileProvider(District.koraput).future);

    container.read(selectedDistrictProvider.notifier).state = District.koraput;
    container.read(selectedDistrictProvider.notifier).state = District.bargarh;
    await container.read(soilProfileProvider(District.bargarh).future);

    expect(repository.requested, [District.bargarh, District.koraput]);
  });

  // Value: protects=a failed soil read reaches the screen as an error, and invalidating the soil provider tries again; fails_when=the error is swallowed or retry does not read again; why_new=the error and retry path is new; seam=none; no_claim=a real network failure (fake repository)
  test('a failed read is an error and can be retried', () async {
    final repository = FakeSoilRepository()..fail = true;
    final container = _container(repository);
    await expectLater(
      container.read(soilProfileProvider(District.bargarh).future),
      throwsA(isA<SoilDataException>()),
    );

    expect(container.read(adviceProvider).hasError, isTrue);

    repository.fail = false;
    container.invalidate(soilProfileProvider(District.bargarh));
    await container.read(soilProfileProvider(District.bargarh).future);

    expect(container.read(adviceProvider).hasValue, isTrue);
    expect(repository.requested, [District.bargarh, District.bargarh]);
  });

  // Value: protects=a slow read for a district the farmer has left is not shown as the answer; fails_when=the old district's soil fills the advice while the new district is still loading; why_new=the picker can change while a read is in flight; seam=none; no_claim=none beyond protects
  test('a slow read for a district left behind is not shown', () async {
    final repository = FakeSoilRepository()..hold = true;
    final container = _container(
      repository,
      requirements: [_crop(SoilCrop.paddy, Season.kharif)],
    );
    container.read(adviceProvider); // starts the Bargarh read
    container.read(selectedDistrictProvider.notifier).state = District.koraput;
    container.read(adviceProvider); // starts the Koraput read

    // Bargarh answers late: the advice is still waiting for Koraput.
    repository.release(District.bargarh);
    await container.read(soilProfileProvider(District.bargarh).future);
    expect(container.read(adviceProvider).isLoading, isTrue);

    repository.release(District.koraput);
    await container.read(soilProfileProvider(District.koraput).future);
    expect(container.read(adviceProvider).hasValue, isTrue);
  });
}
