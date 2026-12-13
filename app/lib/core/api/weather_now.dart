import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../app_language.dart';
import '../profile.dart';
import 'api_client.dart';

/// The weather right now where the farmer is, for the line under the greeting.
class WeatherNow {
  const WeatherNow({
    required this.celsius,
    required this.code,
    required this.names,
  });

  WeatherNow.fromJson(Map<String, dynamic> json)
    : this(
        celsius: (json['current']['temperature_2m'] as num).round(),
        code: json['current']['weather_code'] as int? ?? 0,
        names: namesFromJson(json['names']),
      );

  final int celsius;

  /// The World Meteorological Organization's weather code, from Open-Meteo.
  final int code;

  /// The district's name in each language.
  final Map<AppLanguage, String> names;

  String words(AppLocalizations l10n, AppLanguage language) =>
      l10n.homeWeatherNow(celsius, switch (code) {
        >= 95 => l10n.skyStorm,
        >= 51 => l10n.skyRain,
        45 || 48 => l10n.skyFog,
        >= 2 => l10n.skyCloudy,
        _ => l10n.skyClear,
      }, names[language] ?? names[AppLanguage.english] ?? '');
}

/// Only read when there is a backend.
final weatherNowProvider = FutureProvider<WeatherNow>((ref) {
  final api = ref.watch(apiClientProvider)!;
  final district = ref.watch(farmerProfileProvider)?.district;
  return readLive(
    ref,
    () async => WeatherNow.fromJson(
      await api.getMap('/weather', {'district': ?district}),
    ),
  );
});
