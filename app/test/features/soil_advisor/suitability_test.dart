import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:bhoomiiq/features/soil_advisor/suitability.dart';
import 'package:flutter_test/flutter_test.dart';

/// A soil every [_requirement] below suits perfectly, unless a test says
/// otherwise.
const _soil = SoilProfile(
  ph: 6.5,
  organicCarbonPercent: 0.7,
  texture: SoilTexture.loam,
  nitrogenKgHa: 200,
  phosphorusKgHa: 20,
  potassiumKgHa: 200,
);

SoilProfile _soilWith({
  double? ph,
  double? organicCarbon,
  SoilTexture? texture,
  double? nitrogen,
  double? phosphorus,
  double? potassium,
}) => SoilProfile(
  ph: ph ?? _soil.ph,
  organicCarbonPercent: organicCarbon ?? _soil.organicCarbonPercent,
  texture: texture ?? _soil.texture,
  nitrogenKgHa: nitrogen ?? _soil.nitrogenKgHa,
  phosphorusKgHa: phosphorus ?? _soil.phosphorusKgHa,
  potassiumKgHa: potassium ?? _soil.potassiumKgHa,
);

/// A crop with ranges around [_soil]: every value is inside, with room to
/// spare. Each range is wide enough that its tolerance is easy to compute.
CropRequirement _requirement({
  SoilCrop crop = SoilCrop.paddy,
  Season season = Season.kharif,
  SoilRange ph = const SoilRange(6, 7), // width 1, tolerance 0.5
  SoilRange organicCarbon = const SoilRange(0.5, 1), // width 0.5
  SoilRange nitrogen = const SoilRange(150, 250), // width 100, tolerance 50
  SoilRange phosphorus = const SoilRange(15, 25), // width 10, tolerance 5
  SoilRange potassium = const SoilRange(150, 250),
  Set<SoilTexture> textures = const {SoilTexture.loam},
}) => CropRequirement(
  crop: crop,
  season: season,
  ph: ph,
  organicCarbonPercent: organicCarbon,
  nitrogenKgHa: nitrogen,
  phosphorusKgHa: phosphorus,
  potassiumKgHa: potassium,
  textures: textures,
);

Advice _advise(
  List<CropRequirement> table, {
  SoilProfile profile = _soil,
  Season season = Season.kharif,
}) => adviseCrops(profile: profile, season: season, requirements: table);

void main() {
  group('scoring one crop', () {
    // Value: protects=a crop with every soil value inside its ranges scores 100% and is explained as fitting well; fails_when=the in-range score or the fitsWell reason changes; why_new=the rule is new; seam=none; no_claim=agronomic correctness (demo ranges)
    test('every value inside its range scores 1 and fits well', () {
      final advice = _advise([_requirement()]);

      expect(advice.status, AdviceStatus.ranked);
      final match = advice.matches.single;
      expect(match.crop, SoilCrop.paddy);
      expect(match.score, 1);
      expect(match.percent, 100);
      expect(match.reason, const SuitabilityReason.fitsWell());
    });

    // Value: protects=a value exactly on a range's edge counts as inside; fails_when=the range check uses < or > where it needs <= or >=; why_new=no other test pins the edges; seam=none; no_claim=none beyond protects
    test('a value exactly on either end of a range is inside it', () {
      final low = _advise([
        _requirement(ph: const SoilRange(6.5, 7)),
      ]).matches.single;
      final high = _advise([
        _requirement(ph: const SoilRange(6, 6.5)),
      ]).matches.single;

      expect(low.score, 1);
      expect(high.score, 1);
    });

    // Value: protects=a value just outside a range loses score in proportion and the reason names that value and the side; fails_when=the falloff, the tolerance or the low/high side is wrong; why_new=the partial-score path is new; seam=none; no_claim=none beyond protects
    test('a value below its range loses score and is named low', () {
      // pH 6.5 against 6.8-7.8 (width 1): 0.3 under, so 1 - 0.3/0.5 = 0.4.
      final match = _advise([
        _requirement(ph: const SoilRange(6.8, 7.8)),
      ]).matches.single;

      expect(match.score, closeTo((5 + 0.4) / 6, 1e-9));
      expect(
        match.reason,
        const SuitabilityReason.heldBackBy(SoilFactor.ph, FactorMiss.low),
      );
    });

    test('a value above its range loses score and is named high', () {
      // Nitrogen 200 against 120-180 (width 60): 20 over, tolerance 30, so 1/3.
      final match = _advise([
        _requirement(nitrogen: const SoilRange(120, 180)),
      ]).matches.single;

      expect(match.score, closeTo((5 + 1 / 3) / 6, 1e-9));
      expect(
        match.reason,
        const SuitabilityReason.heldBackBy(
          SoilFactor.nitrogen,
          FactorMiss.high,
        ),
      );
    });

    // Value: protects=the reason is the weakest value, and the earlier value wins a tie; fails_when=the reason picks the last or the strongest value; why_new=reasons are new; seam=none; no_claim=none beyond protects
    test('the reason is the weakest value, the earlier one on a tie', () {
      // pH 6.5 against 5.25-6.25 is 0.25 over a tolerance of 0.5: fit 0.5.
      // Phosphorus 20 against 7.5-17.5 is 2.5 over a tolerance of 5: fit 0.5.
      // The same fit, so the earlier value, pH, is the reason.
      final tie = _advise([
        _requirement(
          ph: const SoilRange(5.25, 6.25),
          phosphorus: const SoilRange(7.5, 17.5),
        ),
      ]).matches.single;
      // Phosphorus 20 against 7.5-16.5 is 3.5 over a tolerance of 4.5: weaker.
      final weaker = _advise([
        _requirement(
          ph: const SoilRange(5.25, 6.25),
          phosphorus: const SoilRange(7.5, 16.5),
        ),
      ]).matches.single;

      expect(tie.reason.factor, SoilFactor.ph);
      expect(weaker.reason.factor, SoilFactor.phosphorus);
    });

    // Value: protects=a value too far outside its range rules the crop out however well the others fit; fails_when=a hard miss is averaged away instead of excluding the crop; why_new=the hard-miss rule is new; seam=none; no_claim=none beyond protects
    test('a value at or past its tolerance rules the crop out', () {
      // pH 6.5 against 7.0-8.0: 0.5 under is the whole tolerance, so fit 0.
      final advice = _advise([_requirement(ph: const SoilRange(7, 8))]);

      expect(advice.status, AdviceStatus.noMatch);
    });

    // Value: protects=a crop whose mean score is under the cut-off is left out although no single value is a hard miss; fails_when=minimumSuitability is dropped or the cut-off is compared the wrong way; why_new=the cut-off is new; seam=none; no_claim=none beyond protects
    test('a crop under the minimum suitability is left out', () {
      // Four values at fit 0.3 and two at 1: mean 0.53, under the 0.7 cut-off,
      // with no value at 0.
      final soil = _soilWith(
        ph: 5.3,
        organicCarbon: 0.3,
        nitrogen: 30,
        phosphorus: 3,
      );
      final table = [
        _requirement(
          ph: const SoilRange(6, 8),
          organicCarbon: const SoilRange(1, 3),
          nitrogen: const SoilRange(100, 300),
          phosphorus: const SoilRange(10, 30),
        ),
      ];

      expect(_advise(table, profile: soil).status, AdviceStatus.noMatch);
    });

    // Value: protects=texture counts fully, half or not at all by how far it is from a liked texture; fails_when=the texture steps or the half credit change; why_new=texture is categorical and scored separately; seam=none; no_claim=none beyond protects
    test(
      'texture: liked scores 1, one step away half, two steps rules out',
      () {
        final liked = _advise([_requirement()]).matches.single;
        final oneStep = _advise([
          _requirement(textures: const {SoilTexture.clay}),
        ]).matches.single;
        final twoSteps = _advise([
          _requirement(textures: const {SoilTexture.sandy}),
        ], profile: _soilWith(texture: SoilTexture.clay));

        expect(liked.score, 1);
        expect(oneStep.score, closeTo((5 + 0.5) / 6, 1e-9));
        expect(
          oneStep.reason,
          const SuitabilityReason.heldBackBy(
            SoilFactor.texture,
            FactorMiss.notSuited,
          ),
        );
        expect(twoSteps.status, AdviceStatus.noMatch);
      },
    );

    test('the nearest liked texture counts, not the first', () {
      // Clay soil; sandy and loam are liked. Loam is one step away.
      final match = _advise([
        _requirement(textures: const {SoilTexture.sandy, SoilTexture.loam}),
      ], profile: _soilWith(texture: SoilTexture.clay)).matches.single;

      expect(match.score, closeTo((5 + 0.5) / 6, 1e-9));
    });
  });

  group('the season', () {
    // Value: protects=only crops of the chosen season are ranked; fails_when=the season filter is removed; why_new=the season is part of the rule; seam=none; no_claim=none beyond protects
    test('a crop of another season is not ranked', () {
      final advice = _advise([
        _requirement(crop: SoilCrop.paddy, season: Season.kharif),
        _requirement(crop: SoilCrop.wheat, season: Season.rabi),
      ], season: Season.rabi);

      expect(advice.matches.map((m) => m.crop), [SoilCrop.wheat]);
    });

    // Value: protects=a season with no crop listed is reported as that, not as 'no crop suits your soil'; fails_when=the two empty states are merged; why_new=the empty state is new; seam=none; no_claim=none beyond protects
    test('no crop listed for the season is its own status', () {
      final other = _advise([_requirement()], season: Season.zaid);
      final none = _advise(const []);

      expect(other.status, AdviceStatus.noCropsForSeason);
      expect(other.matches, isEmpty);
      expect(none.status, AdviceStatus.noCropsForSeason);
    });

    // Value: protects=crops listed for the season but none suiting the soil gives noMatch with no matches; fails_when=noMatch is reported as ranked with an empty list; why_new=the no-match state is new; seam=none; no_claim=none beyond protects
    test('crops listed but none suiting the soil is noMatch', () {
      final advice = _advise([
        _requirement(ph: const SoilRange(8, 9)),
        _requirement(crop: SoilCrop.maize, ph: const SoilRange(3, 4)),
      ]);

      expect(advice.status, AdviceStatus.noMatch);
      expect(advice.matches, isEmpty);
    });
  });

  group('ranking', () {
    // pH 6.5 against ranges that start higher: the further, the lower the score.
    CropRequirement byPh(SoilCrop crop, double phMin) =>
        _requirement(crop: crop, ph: SoilRange(phMin, phMin + 1));

    // Value: protects=the best crop is first and at most three are shown; fails_when=the sort is ascending or the limit is lost; why_new=ranking is new; seam=none; no_claim=none beyond protects
    test('shows the best three, best first', () {
      final advice = _advise([
        byPh(SoilCrop.mustard, 6.8), // 0.3 under: 0.4
        byPh(SoilCrop.maize, 6.6), // 0.1 under: 0.8
        byPh(SoilCrop.paddy, 6.0), // inside: 1
        byPh(SoilCrop.groundnut, 6.7), // 0.2 under: 0.6
        byPh(SoilCrop.chickpea, 6.55), // 0.05 under: 0.9
      ]);

      expect(advice.matches.map((m) => m.crop), [
        SoilCrop.paddy,
        SoilCrop.chickpea,
        SoilCrop.maize,
      ]);
    });

    // Value: protects=fewer than three suitable crops gives fewer than three rows; fails_when=the list is padded with unsuitable crops; why_new=short lists are new; seam=none; no_claim=none beyond protects
    test('gives fewer than three when fewer suit the soil', () {
      final advice = _advise([
        byPh(SoilCrop.paddy, 6.0),
        byPh(SoilCrop.maize, 6.6),
        byPh(SoilCrop.mustard, 8.0), // hard miss
      ]);

      expect(advice.matches.map((m) => m.crop), [
        SoilCrop.paddy,
        SoilCrop.maize,
      ]);
    });

    // Value: protects=equal scores order by SoilCrop and never by the table's order; fails_when=the sort has no tie-break and the order follows the input; why_new=tie-breaking is new; seam=none; no_claim=none beyond protects
    test(
      'equal scores go to the crop that comes first, in any table order',
      () {
        final table = [
          _requirement(crop: SoilCrop.chickpea),
          _requirement(crop: SoilCrop.paddy),
          _requirement(crop: SoilCrop.mustard),
        ];

        final forward = _advise(table).matches.map((m) => m.crop).toList();
        final backward = _advise(
          table.reversed.toList(),
        ).matches.map((m) => m.crop).toList();

        expect(forward, [SoilCrop.paddy, SoilCrop.mustard, SoilCrop.chickpea]);
        expect(backward, forward);
      },
    );

    test('does not change the table it is given', () {
      final table = [byPh(SoilCrop.maize, 6.6), byPh(SoilCrop.paddy, 6.0)];

      _advise(table);

      expect(table.map((r) => r.crop), [SoilCrop.maize, SoilCrop.paddy]);
    });
  });

  group('the demo table', () {
    // Value: protects=every SoilCrop has exactly one row in the demo table and every season has a crop; fails_when=a crop is added to the enum without a row, or listed twice; why_new=the enum and the table are two lists kept by hand; seam=none; no_claim=agronomic correctness
    test('lists each crop once and covers every season', () {
      final crops = demoCropRequirements.map((r) => r.crop).toList();

      expect(crops.toSet(), SoilCrop.values.toSet());
      expect(crops, hasLength(SoilCrop.values.length));
      expect(
        demoCropRequirements.map((r) => r.season).toSet(),
        Season.values.toSet(),
      );
    });

    // Value: protects=the demo districts keep the answers the demo shows; fails_when=a demo range or soil value is edited and the ranking shifts without anyone choosing it; why_new=the demo path depends on these values; seam=none; no_claim=agronomic correctness (demo data)
    test('gives each sample district the answers the demo shows', () async {
      const repository = ScriptedSoilRepository(delay: Duration.zero);
      // district, season -> the crops in order.
      const expected = {
        (District.bargarh, Season.kharif): [
          SoilCrop.paddy,
          SoilCrop.maize,
          SoilCrop.groundnut,
        ],
        (District.bargarh, Season.rabi): [
          SoilCrop.wheat,
          SoilCrop.mustard,
          SoilCrop.chickpea,
        ],
        (District.bargarh, Season.zaid): [SoilCrop.moong],
        (District.sambalpur, Season.kharif): [
          SoilCrop.groundnut,
          SoilCrop.paddy,
          SoilCrop.maize,
        ],
        (District.sambalpur, Season.rabi): [
          SoilCrop.mustard,
          SoilCrop.chickpea,
          SoilCrop.wheat,
        ],
        (District.sambalpur, Season.zaid): [SoilCrop.moong],
        (District.koraput, Season.kharif): [SoilCrop.groundnut, SoilCrop.paddy],
        (District.koraput, Season.rabi): [SoilCrop.mustard],
        (District.koraput, Season.zaid): [SoilCrop.moong],
      };

      for (final entry in expected.entries) {
        final (district, season) = entry.key;
        final advice = adviseCrops(
          profile: await repository.profileFor(district),
          season: season,
          requirements: demoCropRequirements,
        );
        expect(
          advice.matches.map((m) => m.crop),
          entry.value,
          reason: '${district.name} in ${season.name}',
        );
      }
    });
  });
}
