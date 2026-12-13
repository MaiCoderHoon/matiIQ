import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Set<String> _messageKeys(String path) =>
    _arb(path).keys.where((k) => !k.startsWith('@')).toSet();

/// The languages a native speaker has not reviewed. Their files carry every
/// message of the template, and never one the template does not have.
const _draftLocales = ['or', 'bn', 'te', 'mr'];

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
    final en = _arb('lib/l10n/app_en.arb');
    final hi = _arb('lib/l10n/app_hi.arb');
    for (final key in _messageKeys('lib/l10n/app_en.arb')) {
      expect(hi[key], isNot(en[key]), reason: '$key is untranslated');
    }
  });

  for (final locale in _draftLocales) {
    final path = 'lib/l10n/app_$locale.arb';
    final exists = File(path).existsSync();

    test('the $locale draft only has messages the template has', () {
      if (!exists) return;
      final extra = _messageKeys(
        path,
      ).difference(_messageKeys('lib/l10n/app_en.arb'));
      expect(extra, isEmpty, reason: 'only in $locale');
    });

    test('the $locale draft has every message of the template', () {
      if (!exists) return;
      final missing = _messageKeys(
        'lib/l10n/app_en.arb',
      ).difference(_messageKeys(path));
      expect(missing, isEmpty, reason: 'missing from $locale');
    });

    test('the $locale draft keeps every placeholder of the template', () {
      if (!exists) return;
      final en = _arb('lib/l10n/app_en.arb');
      final draft = _arb(path);
      final holder = RegExp(r'\{(\w+)\}');
      // A plural branch such as =1{Yesterday} holds words, not a placeholder.
      final branch = RegExp(r'=\d+\{[^{}]*\}');
      for (final key in _messageKeys(path)) {
        Set<String> names(Object? text) => holder
            .allMatches('$text'.replaceAll(branch, ''))
            .map((m) => m.group(1)!)
            .toSet();
        expect(
          names(draft[key]),
          names(en[key]),
          reason: '$key placeholders differ from English in $locale',
        );
      }
    });

    test('the $locale draft is marked with its locale', () {
      if (!exists) return;
      expect(_arb(path)['@@locale'], locale);
    });
  }
}
