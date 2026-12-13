import 'package:bhoomiiq/features/schemes/eligibility.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:flutter_test/flutter_test.dart';

const _open = Scheme(id: SchemeId.pmKisan);
const _odishaOnly = Scheme(id: SchemeId.kalia, states: {IndiaState.odisha});
const _oilseedsOnly = Scheme(
  id: SchemeId.oilseedsMission,
  crops: {SoilCrop.groundnut, SoilCrop.mustard},
);
const _smallFarms = Scheme(id: SchemeId.pmfby, maxLandHectares: 2);

List<SchemeId> _ids(List<Scheme> schemes) => [for (final s in schemes) s.id];

List<SchemeId> _match(
  List<Scheme> schemes, {
  IndiaState state = IndiaState.odisha,
  SoilCrop crop = SoilCrop.paddy,
  double? land,
}) => _ids(
  eligibleSchemes(schemes, state: state, crop: crop, landHectares: land),
);

void main() {
  group('state', () {
    test('a scheme with no states is open everywhere', () {
      for (final state in IndiaState.values) {
        expect(_match([_open], state: state), [SchemeId.pmKisan]);
      }
    });

    test('a state scheme is kept in its state and dropped elsewhere', () {
      expect(_match([_odishaOnly]), [SchemeId.kalia]);
      expect(_match([_odishaOnly], state: IndiaState.telangana), isEmpty);
    });
  });

  group('crop', () {
    test('a scheme with no crops covers every crop', () {
      for (final crop in SoilCrop.values) {
        expect(_match([_open], crop: crop), [SchemeId.pmKisan]);
      }
    });

    test('a crop scheme is kept for its crops and dropped for others', () {
      expect(_match([_oilseedsOnly], crop: SoilCrop.groundnut), isNotEmpty);
      expect(_match([_oilseedsOnly], crop: SoilCrop.mustard), isNotEmpty);
      expect(_match([_oilseedsOnly], crop: SoilCrop.paddy), isEmpty);
    });
  });

  group('land size', () {
    test('land under the limit is kept', () {
      expect(_match([_smallFarms], land: 1.5), [SchemeId.pmfby]);
    });

    test('land exactly at the limit is kept', () {
      expect(_match([_smallFarms], land: 2), [SchemeId.pmfby]);
    });

    test('land over the limit is dropped', () {
      expect(_match([_smallFarms], land: 2.01), isEmpty);
    });

    test('unknown land cannot rule a scheme out', () {
      expect(_match([_smallFarms]), [SchemeId.pmfby]);
    });

    test('no land at all still fits a land limit', () {
      expect(_match([_smallFarms], land: 0), [SchemeId.pmfby]);
    });

    test('a scheme with no limit takes any amount of land', () {
      expect(_match([_open], land: 500), [SchemeId.pmKisan]);
    });
  });

  group('together', () {
    test('every rule must pass at once', () {
      const strict = Scheme(
        id: SchemeId.kalia,
        states: {IndiaState.odisha},
        crops: {SoilCrop.paddy},
        maxLandHectares: 2,
      );

      expect(_match([strict], land: 1), [SchemeId.kalia]);
      expect(_match([strict], land: 3), isEmpty);
      expect(_match([strict], crop: SoilCrop.wheat, land: 1), isEmpty);
      expect(_match([strict], state: IndiaState.maharashtra, land: 1), isEmpty);
    });

    test('the catalogue order is kept', () {
      expect(_match([_smallFarms, _open, _odishaOnly]), [
        SchemeId.pmfby,
        SchemeId.pmKisan,
        SchemeId.kalia,
      ]);
    });

    test('nothing matches an empty catalogue', () {
      expect(_match(const []), isEmpty);
    });

    test('when nothing fits, the list is empty rather than an error', () {
      expect(
        _match(
          [_odishaOnly, _oilseedsOnly],
          state: IndiaState.maharashtra,
          crop: SoilCrop.paddy,
        ),
        isEmpty,
      );
    });

    test('the input list is left as it was', () {
      final schemes = [_open, _odishaOnly];
      _match(schemes, state: IndiaState.telangana);
      expect(_ids(schemes), [SchemeId.pmKisan, SchemeId.kalia]);
    });
  });

  group('mostSpecificScheme', () {
    test('picks the scheme with the most conditions', () {
      const both = Scheme(
        id: SchemeId.kcc,
        states: {IndiaState.odisha},
        maxLandHectares: 2,
      );
      expect(
        mostSpecificScheme([_open, _odishaOnly, both, _oilseedsOnly])?.id,
        SchemeId.kcc,
      );
    });

    test('keeps the first on a tie', () {
      expect(
        mostSpecificScheme([_odishaOnly, _smallFarms])?.id,
        SchemeId.kalia,
      );
      expect(mostSpecificScheme([_open, _open])?.id, SchemeId.pmKisan);
    });

    test('is null for no schemes', () {
      expect(mostSpecificScheme(const []), isNull);
    });
  });
}
