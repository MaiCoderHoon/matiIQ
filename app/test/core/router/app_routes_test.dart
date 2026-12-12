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
}
