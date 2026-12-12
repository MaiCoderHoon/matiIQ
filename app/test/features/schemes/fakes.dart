import 'dart:async';

import 'package:bhoomiiq/features/schemes/scheme_repository.dart';

/// A repository whose catalogue the test controls. By default it answers at
/// once with [schemes]; with [hold] set each lookup waits until [release];
/// with [fail] set it throws.
class FakeSchemeRepository implements SchemeRepository {
  FakeSchemeRepository([this.schemes = const []]);

  List<Scheme> schemes;
  bool fail = false;
  bool hold = false;
  int reads = 0;
  Completer<List<Scheme>>? _held;

  @override
  Future<List<Scheme>> allSchemes() {
    reads++;
    if (fail) return Future.error(const SchemeDataException('fake failure'));
    if (!hold) return Future.value(schemes);
    return (_held = Completer<List<Scheme>>()).future;
  }

  void release() => _held!.complete(schemes);
}
