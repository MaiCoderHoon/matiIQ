import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _scripted = ScriptedSchemeRepository(delay: Duration.zero);

void main() {
  test('every scheme survives being saved and read back', () async {
    for (final scheme in await _scripted.allSchemes()) {
      final back = schemeFromJson(schemeToJson(scheme));
      expect(back.id, scheme.id);
      expect(back.states, scheme.states);
      expect(back.crops, scheme.crops);
      expect(back.maxLandHectares, scheme.maxLandHectares);
      expect(back.documents, scheme.documents);
    }
  });

  group('CachingSchemeRepository', () {
    late bool offline;
    late LastKnownCache cache;
    late CachingSchemeRepository repository;

    setUp(() {
      offline = false;
      cache = LastKnownCache(
        MemoryKeyValueStore(),
        now: () => DateTime(2026, 12, 13, 9),
      );
      repository = CachingSchemeRepository(
        DemoOfflineSchemeRepository(_scripted, isOffline: () => offline),
        cache,
      );
    });

    test('a fresh catalogue is not marked as saved', () async {
      expect(await repository.allSchemes(), hasLength(6));
      expect(cache.staleSince(schemeCatalogueCacheKey), isNull);
    });

    // Value: protects=a farmer who loses signal still finds their schemes, marked as saved; fails_when=the read throws, the catalogue differs or the mark is missing; why_new=offline mode is new; seam=DemoOfflineSchemeRepository stands in for a lost connection; no_claim=a real network failure
    test('with no connection it gives the saved catalogue, marked', () async {
      final fresh = await repository.allSchemes();
      offline = true;

      final saved = await repository.allSchemes();

      expect([for (final s in saved) s.id], [for (final s in fresh) s.id]);
      expect(
        cache.staleSince(schemeCatalogueCacheKey),
        DateTime(2026, 12, 13, 9),
      );
    });

    test('with no connection and nothing saved, the error goes on', () async {
      offline = true;
      await expectLater(
        repository.allSchemes(),
        throwsA(isA<OfflineException>()),
      );
    });

    test('a real read error also falls back to the saved catalogue', () async {
      final inner = FakeSchemeRepository(await _scripted.allSchemes());
      final real = CachingSchemeRepository(inner, cache);
      await real.allSchemes();
      inner.fail = true;

      expect(await real.allSchemes(), hasLength(6));
      expect(cache.staleSince(schemeCatalogueCacheKey), isNotNull);
    });
  });
}
