import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repository = ScriptedSchemeRepository(delay: Duration.zero);

  test('the demo catalogue has six schemes, one for each id', () async {
    final schemes = await repository.allSchemes();

    expect(schemes, hasLength(6));
    expect(schemes.map((scheme) => scheme.id).toSet(), SchemeId.values.toSet());
  });

  test(
    'every scheme lists the papers to keep ready, with no repeats',
    () async {
      for (final scheme in await repository.allSchemes()) {
        expect(scheme.documents, isNotEmpty, reason: '${scheme.id}');
        expect(
          scheme.documents.toSet(),
          hasLength(scheme.documents.length),
          reason: '${scheme.id}',
        );
      }
    },
  );

  test('it gives the same catalogue every time', () async {
    final first = await repository.allSchemes();
    final second = await repository.allSchemes();

    expect(second.map((s) => s.id), first.map((s) => s.id));
  });

  test('it waits for its delay before answering', () async {
    const slow = ScriptedSchemeRepository(delay: Duration(milliseconds: 50));
    final watch = Stopwatch()..start();

    await slow.allSchemes();

    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(45));
  });

  test('a scheme with no limits is open to every state and crop', () async {
    final schemes = await repository.allSchemes();
    final pmKisan = schemes.singleWhere((s) => s.id == SchemeId.pmKisan);

    expect(pmKisan.states, isEmpty);
    expect(pmKisan.crops, isEmpty);
    expect(pmKisan.maxLandHectares, isNull);
  });

  test('the demo mixes open, state, crop and land-limited schemes', () async {
    final schemes = await repository.allSchemes();

    expect(schemes.any((s) => s.states.isNotEmpty), isTrue);
    expect(schemes.any((s) => s.crops.isNotEmpty), isTrue);
    expect(schemes.any((s) => s.maxLandHectares != null), isTrue);
  });
}
