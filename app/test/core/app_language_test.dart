import 'package:bhoomiiq/core/app_language.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const supported = [Locale('bn'), Locale('en'), Locale('hi'), Locale('te')];

  group('resolveAppLocale', () {
    test('keeps a supported language', () {
      expect(resolveAppLocale(const Locale('hi'), supported), const Locale('hi'));
      expect(resolveAppLocale(const Locale('te'), supported), const Locale('te'));
    });

    test('matches on the language, whatever the country', () {
      expect(
        resolveAppLocale(const Locale('hi', 'IN'), supported),
        const Locale('hi'),
      );
    });

    test('shows English for a language the app does not have', () {
      expect(resolveAppLocale(const Locale('ta'), supported), const Locale('en'));
    });

    test('shows English when there is no locale', () {
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });

  group('AppLanguage', () {
    test('only Hindi and English are reviewed', () {
      expect(
        AppLanguage.values.where((l) => !l.isDraft),
        [AppLanguage.hindi, AppLanguage.english],
      );
    });

    test('each language has its own locale code', () {
      final codes = AppLanguage.values.map((l) => l.code).toList();
      expect(codes.toSet(), hasLength(codes.length));
      expect(codes, containsAll(['hi', 'en', 'or', 'bn', 'te', 'mr']));
    });
  });
}
