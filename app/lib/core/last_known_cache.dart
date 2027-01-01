import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Thrown by the demo's "no internet" switch in place of a real network error.
class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'OfflineException: the demo is pretending to be offline';
}

/// The demo's "no internet" switch, in Settings. There is no network in the
/// demo, so this is how the offline behaviour is shown: while it is on, the
/// scripted data sources fail the way a lost connection would, and the app
/// falls back to what it saved last. Demo mode only.
final demoOfflineProvider = StateProvider<bool>((ref) => false);

/// Somewhere to keep a short text under a key, across app restarts in the real
/// app. The interface is what the cache needs and no more.
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
}

/// Keeps values for the life of the app only. The default, and what tests use.
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = {};

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

/// Keeps values in a Hive box, so they survive a restart.
class HiveKeyValueStore implements KeyValueStore {
  const HiveKeyValueStore(this._box);

  final Box<String> _box;

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);
}

final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => MemoryKeyValueStore(),
);

/// The last good copy of data that normally comes from the network, so a lost
/// connection shows old data, labelled as old, instead of an error.
///
/// A failed read is only covered when an earlier read worked: with nothing
/// saved yet the original error goes on to the screen, where it offers Retry.
class LastKnownCache {
  LastKnownCache(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final KeyValueStore _store;
  final DateTime Function() _now;

  /// For each key currently showing saved data, when that data was saved.
  final Map<String, DateTime> _stale = {};

  /// Reads with [load]. On success the result is saved and returned. When
  /// [load] throws an [Exception] and a copy is saved, that copy is returned
  /// and [staleSince] says when it was saved. [decode] must give back what
  /// [encode] was given.
  Future<T> fetch<T>(
    String key,
    Future<T> Function() load, {
    required Object? Function(T value) encode,
    required T Function(Object? json) decode,
  }) async {
    try {
      final value = await load();
      _stale.remove(key);
      await _save(key, encode(value));
      return value;
    } on Exception catch (error, stack) {
      final saved = _read(key);
      if (saved == null) rethrow;
      try {
        final value = decode(saved.json);
        _stale[key] = saved.savedAt;
        return value;
      } catch (_) {
        // A copy that cannot be read is the same as no copy.
        Error.throwWithStackTrace(error, stack);
      }
    }
  }

  /// The saved copy for [key] and when it was saved, without asking the
  /// network. Null when nothing readable is saved.
  ({DateTime savedAt, T value})? saved<T>(
    String key,
    T Function(Object? json) decode,
  ) {
    final copy = _read(key);
    if (copy == null) return null;
    try {
      return (savedAt: copy.savedAt, value: decode(copy.json));
    } catch (_) {
      return null;
    }
  }

  /// When the data now showing for [key] was saved, or null when it is fresh
  /// (or has not been read).
  DateTime? staleSince(String key) => _stale[key];

  Future<void> _save(String key, Object? json) async {
    try {
      await _store.write(
        key,
        jsonEncode({'at': _now().toIso8601String(), 'json': json}),
      );
    } on Exception {
      // A cache that cannot save must not turn a good read into a failure.
    }
  }

  ({DateTime savedAt, Object? json})? _read(String key) {
    try {
      final text = _store.read(key);
      if (text == null) return null;
      final map = jsonDecode(text) as Map<String, dynamic>;
      return (savedAt: DateTime.parse(map['at'] as String), json: map['json']);
    } on Exception {
      // Damaged or unreadable: the same as nothing saved.
      return null;
    }
  }
}

final lastKnownCacheProvider = Provider<LastKnownCache>(
  (ref) => LastKnownCache(ref.watch(keyValueStoreProvider)),
);
