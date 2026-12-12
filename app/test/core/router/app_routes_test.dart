import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRoutes.chatWith', () {
    const questions = [
      'My crop has rice blast. Which medicine should I spray?',
      'मेरी फसल में ब्लास्ट रोग है। कौन सी दवा डालूँ?',
      // Characters that would end or split a query if they were not escaped.
      'a&b=c?d#e 100%',
    ];

    for (final question in questions) {
      test('keeps "$question" whole', () {
        final uri = Uri.parse(AppRoutes.chatWith(question));

        expect(uri.path, AppRoutes.chat);
        expect(uri.queryParameters['q'], question);
        expect(uri.fragment, isEmpty);
      });
    }
  });

  group('AppRoutes.poolDetail', () {
    // Value: protects=a pool id with a reserved character still opens its own pool; fails_when=the id is not escaped and splits the path or query; why_new=the detail route is new; seam=none; no_claim=none beyond protects
    for (final id in ['paddy-bheden', 'a/b', 'a?b=c', 'a b#c']) {
      test('keeps "$id" whole', () {
        final uri = Uri.parse(AppRoutes.poolDetail(id));

        expect(uri.pathSegments, [AppRoutes.villagePool.substring(1), id]);
        expect(uri.hasQuery, isFalse);
        expect(uri.fragment, isEmpty);
      });
    }
  });
}
