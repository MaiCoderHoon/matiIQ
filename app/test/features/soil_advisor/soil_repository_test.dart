import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repository = ScriptedSoilRepository(delay: Duration.zero);

  // Value: protects=every sample district has a profile with plausible soil numbers; fails_when=a district is added to the enum without data or a value is typed out of range; why_new=the repository is new; seam=none; no_claim=the values are demo data, not measurements
  for (final district in District.values) {
    test('${district.name} has a plausible profile', () async {
      final profile = await repository.profileFor(district);

      expect(profile.ph, inInclusiveRange(3.5, 9.5));
      expect(profile.organicCarbonPercent, inInclusiveRange(0.1, 3));
      expect(profile.nitrogenKgHa, inInclusiveRange(50, 500));
      expect(profile.phosphorusKgHa, inInclusiveRange(1, 80));
      expect(profile.potassiumKgHa, inInclusiveRange(50, 500));
    });
  }

  test('the sample districts differ from each other', () async {
    final profiles = [
      for (final district in District.values)
        await repository.profileFor(district),
    ];

    expect(profiles.map((p) => p.ph).toSet(), hasLength(profiles.length));
    expect(
      profiles.map((p) => p.texture).toSet(),
      hasLength(greaterThan(1)),
      reason: 'texture is a factor in the ranking, so it must vary',
    );
  });

  test('waits for the delay before answering', () async {
    const slow = ScriptedSoilRepository(delay: Duration(milliseconds: 50));
    final watch = Stopwatch()..start();

    await slow.profileFor(District.bargarh);

    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(40));
  });
}
