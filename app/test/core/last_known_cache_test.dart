import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:flutter_test/flutter_test.dart';

class _BrokenStore implements KeyValueStore {
  @override
  String? read(String key) => throw Exception('unreadable');

  @override
  Future<void> write(String key, String value) =>
      Future.error(Exception('full'));
}

Object? _encode(int value) => value;
int _decode(Object? json) => json! as int;

void main() {
  late MemoryKeyValueStore store;
  late DateTime now;
  late LastKnownCache cache;

  setUp(() {
    store = MemoryKeyValueStore();
    now = DateTime(2026, 12, 13, 9);
    cache = LastKnownCache(store, now: () => now);
  });

  Future<int> fetch(Future<int> Function() load, {String key = 'k'}) =>
      cache.fetch(key, load, encode: _encode, decode: _decode);

  test('a good read is returned, saved and not stale', () async {
    expect(await fetch(() async => 7), 7);
    expect(cache.staleSince('k'), isNull);
    expect(store.read('k'), contains('"json":7'));
  });

  // Value: protects=a lost connection shows the last good data, marked with when it was saved; fails_when=the error reaches the screen, or the copy is not marked stale; why_new=offline mode is new; seam=none; no_claim=a real network
  test(
    'a failed read gives the saved copy, marked with when it was saved',
    () async {
      await fetch(() async => 7);
      now = DateTime(2026, 12, 14, 18);

      final value = await fetch(() => Future.error(const OfflineException()));

      expect(value, 7);
      expect(cache.staleSince('k'), DateTime(2026, 12, 13, 9));
    },
  );

  test('a good read after a failed one is fresh again', () async {
    await fetch(() async => 7);
    await fetch(() => Future.error(Exception('down')));
    expect(cache.staleSince('k'), isNotNull);

    expect(await fetch(() async => 8), 8);
    expect(cache.staleSince('k'), isNull);
  });

  test('with nothing saved, the original error goes on', () async {
    await expectLater(
      fetch(() => Future.error(const OfflineException())),
      throwsA(isA<OfflineException>()),
    );
    expect(cache.staleSince('k'), isNull);
  });

  test('keys do not share copies', () async {
    await fetch(() async => 1, key: 'a');
    await expectLater(
      fetch(() => Future.error(Exception('down')), key: 'b'),
      throwsException,
    );
  });

  test('a damaged copy is the same as none', () async {
    await store.write('k', 'not json');
    await expectLater(
      fetch(() => Future.error(const OfflineException())),
      throwsA(isA<OfflineException>()),
    );
  });

  test('a copy that cannot be decoded is the same as none', () async {
    await fetch(() async => 7);
    await expectLater(
      cache.fetch<int>(
        'k',
        () => Future.error(const OfflineException()),
        encode: _encode,
        decode: (json) => throw const FormatException('old shape'),
      ),
      throwsA(isA<OfflineException>()),
    );
    expect(cache.staleSince('k'), isNull);
  });

  test('a store that cannot save or read never breaks a good read', () async {
    final broken = LastKnownCache(_BrokenStore());

    expect(
      await broken.fetch('k', () async => 7, encode: _encode, decode: _decode),
      7,
    );
    await expectLater(
      broken.fetch<int>(
        'k',
        () => Future.error(Exception('down')),
        encode: _encode,
        decode: _decode,
      ),
      throwsException,
    );
  });
}
