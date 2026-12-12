import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/schemes/schemes_controller.dart';
import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _everywhere = Scheme(id: SchemeId.pmKisan);
const _odishaOnly = Scheme(id: SchemeId.kalia, states: {IndiaState.odisha});
const _oilseeds = Scheme(
  id: SchemeId.oilseedsMission,
  crops: {SoilCrop.groundnut},
);
const _smallFarms = Scheme(id: SchemeId.pmfby, maxLandHectares: 1);

FarmerProfile _profile({double? acres}) => FarmerProfile(
  name: 'Test',
  village: 'Test',
  district: 'Bargarh',
  landAcres: acres,
  crops: const {},
);

ProviderContainer _container(
  FakeSchemeRepository repository, {
  FarmerProfile? profile,
}) {
  final container = ProviderContainer(
    overrides: [
      schemeRepositoryProvider.overrideWithValue(repository),
      farmerProfileProvider.overrideWith((ref) => profile),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<List<SchemeId>> _matching(ProviderContainer container) async {
  await container.read(schemeCatalogueProvider.future);
  return [
    for (final s in container.read(matchingSchemesProvider).requireValue) s.id,
  ];
}

void main() {
  test('it starts on Odisha and paddy', () {
    final container = _container(FakeSchemeRepository());

    expect(container.read(selectedStateProvider), IndiaState.odisha);
    expect(container.read(selectedSchemeCropProvider), SoilCrop.paddy);
  });

  test('picking a state and a crop filters the same catalogue', () async {
    final repository = FakeSchemeRepository([
      _everywhere,
      _odishaOnly,
      _oilseeds,
    ]);
    final container = _container(repository);
    // Keep the screen's providers alive, as a screen watching them would.
    container.listen(matchingSchemesProvider, (_, _) {});

    expect(await _matching(container), [SchemeId.pmKisan, SchemeId.kalia]);

    container.read(selectedStateProvider.notifier).state = IndiaState.telangana;
    container.read(selectedSchemeCropProvider.notifier).state =
        SoilCrop.groundnut;
    expect(await _matching(container), [
      SchemeId.pmKisan,
      SchemeId.oilseedsMission,
    ]);
    expect(repository.reads, 1, reason: 'a new pick does not read again');
  });

  test('a scheme with a land limit is checked against the profile', () async {
    final big = _container(
      FakeSchemeRepository([_smallFarms]),
      profile: _profile(acres: 10),
    );
    big.listen(matchingSchemesProvider, (_, _) {});
    expect(await _matching(big), isEmpty);

    final small = _container(
      FakeSchemeRepository([_smallFarms]),
      profile: _profile(acres: 2),
    );
    small.listen(matchingSchemesProvider, (_, _) {});
    expect(await _matching(small), [SchemeId.pmfby]);
  });

  group('land from the profile', () {
    test('acres are read as they were saved on the profile', () {
      final container = _container(
        FakeSchemeRepository(),
        profile: _profile(acres: 2.5),
      );

      expect(container.read(landAcresProvider), 2.5);
    });

    test('acres become hectares', () {
      final container = _container(
        FakeSchemeRepository(),
        profile: _profile(acres: 2.47105),
      );

      expect(container.read(landHectaresProvider), closeTo(1, 1e-9));
    });

    test('no profile, no land size or a bad one is unknown land', () {
      expect(
        _container(FakeSchemeRepository()).read(landHectaresProvider),
        isNull,
      );
      for (final acres in [null, -1.0, double.nan, double.infinity]) {
        final container = _container(
          FakeSchemeRepository(),
          profile: _profile(acres: acres),
        );
        expect(container.read(landHectaresProvider), isNull, reason: '$acres');
      }
    });

    test('a farmer exactly on a land limit is not pushed over it', () async {
      // 17.29735 acres divided by 2.47105 is 7.000000000000001 in doubles.
      final container = _container(
        FakeSchemeRepository([
          const Scheme(id: SchemeId.pmfby, maxLandHectares: 7),
        ]),
        profile: _profile(acres: 17.29735),
      );
      container.listen(matchingSchemesProvider, (_, _) {});

      expect(container.read(landHectaresProvider), 7);
      expect(await _matching(container), [SchemeId.pmfby]);
    });

    test('unknown land keeps a scheme with a land limit', () async {
      final container = _container(FakeSchemeRepository([_smallFarms]));
      container.listen(matchingSchemesProvider, (_, _) {});

      expect(await _matching(container), [SchemeId.pmfby]);
    });
  });

  test('a scheme is found by id whatever is picked', () async {
    final container = _container(FakeSchemeRepository([_odishaOnly]));
    container.listen(schemeProvider(SchemeId.kalia), (_, _) {});
    container.read(selectedStateProvider.notifier).state =
        IndiaState.maharashtra;
    await container.read(schemeCatalogueProvider.future);

    expect(
      container.read(schemeProvider(SchemeId.kalia)).requireValue?.id,
      SchemeId.kalia,
    );
    container.listen(schemeProvider(SchemeId.pmKisan), (_, _) {});
    expect(
      container.read(schemeProvider(SchemeId.pmKisan)).requireValue,
      isNull,
    );
  });

  test(
    'a catalogue that cannot be read is an error, not an empty list',
    () async {
      final repository = FakeSchemeRepository()..fail = true;
      final container = _container(repository);
      container.listen(matchingSchemesProvider, (_, _) {});

      await expectLater(
        container.read(schemeCatalogueProvider.future),
        throwsA(isA<SchemeDataException>()),
      );
      expect(container.read(matchingSchemesProvider).hasError, isTrue);
    },
  );
}
