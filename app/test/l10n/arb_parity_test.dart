import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _messageKeys(String path) {
  final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  // gen-l10n fills a message missing from a translation with the template's
  // English text, so a forgotten Hindi string would ship as English unnoticed.
  test('the Hindi ARB has exactly the messages of the English template', () {
    final en = _messageKeys('lib/l10n/app_en.arb');
    final hi = _messageKeys('lib/l10n/app_hi.arb');
    expect(hi.difference(en), isEmpty, reason: 'only in Hindi');
    expect(en.difference(hi), isEmpty, reason: 'missing from Hindi');
  });

  test('no Hindi message is left as its English text', () {
    final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
        as Map<String, dynamic>;
    final hi = jsonDecode(File('lib/l10n/app_hi.arb').readAsStringSync())
        as Map<String, dynamic>;
    for (final key in _messageKeys('lib/l10n/app_en.arb')) {
      expect(hi[key], isNot(en[key]), reason: '$key is untranslated');
    }
  });
}
