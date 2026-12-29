import 'package:bhoomiiq/core/api/weather_now.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the district is named in the app language', () async {
    const now = WeatherNow(
      celsius: 19,
      code: 0,
      names: {AppLanguage.english: 'Bargarh', AppLanguage.hindi: 'बरगढ़'},
    );
    for (final language in AppLanguage.values) {
      final l10n = await AppLocalizations.delegate.load(language.locale);
      expect(now.words(l10n, language), contains(l10n.districtBargarh));
    }
  });
}
