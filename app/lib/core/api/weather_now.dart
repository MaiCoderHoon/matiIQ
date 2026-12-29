import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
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
      }, _placeName(l10n, language));

  /// The app's own word for the district, which it has in every language. The
  /// server names it in English and Hindi only.
  String _placeName(AppLocalizations l10n, AppLanguage language) =>
      switch (names[AppLanguage.english]) {
        'Bargarh' => l10n.districtBargarh,
        'Sambalpur' => l10n.districtSambalpur,
        'Koraput' => l10n.districtKoraput,
        final english => names[language] ?? english ?? '',
      };
}

/// A district with a point in it for the weather. The same three as the
/// backend's `districts.py`.
const _places = [
  (english: 'Bargarh', hindi: 'बरगढ़', latitude: 21.3347, longitude: 83.6194),
  (english: 'Sambalpur', hindi: 'संबलपुर', latitude: 21.4669, longitude: 83.9812),
  (english: 'Koraput', hindi: 'कोरापुट', latitude: 18.8135, longitude: 82.7123),
];

/// Open-Meteo, asked from the phone when the backend has no weather. It is
/// free, needs no key and is where the backend gets its weather too.
final openMeteoProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'https://api.open-meteo.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  ),
);

/// The weather in [district], or in Bargarh for none or one not known, as the
/// backend does.
Future<WeatherNow> _fromOpenMeteo(Dio dio, String? district) async {
  final wanted = (district ?? '').trim().toLowerCase();
  final place = _places.firstWhere(
    (p) => p.english.toLowerCase() == wanted || p.hindi == wanted,
    orElse: () => _places.first,
  );
  final response = await dio.get<Map<String, dynamic>>(
    '/v1/forecast',
    queryParameters: {
      'latitude': place.latitude,
      'longitude': place.longitude,
      'current': 'temperature_2m,weather_code',
      'timezone': 'auto',
    },
  );
  return WeatherNow.fromJson({
    ...response.data!,
    'names': {'english': place.english, 'hindi': place.hindi},
  });
}

/// Only read when there is a backend. When the backend answers that its
/// weather service is down, the phone asks Open-Meteo itself.
final weatherNowProvider = FutureProvider<WeatherNow>((ref) {
  final api = ref.watch(apiClientProvider)!;
  final openMeteo = ref.watch(openMeteoProvider);
  final district = ref.watch(farmerProfileProvider)?.district;
  return readLive(ref, () async {
    try {
      return WeatherNow.fromJson(
        await api.getMap('/weather', {'district': ?district}),
      );
    } on DioException catch (error) {
      // No answer at all means the phone is offline or the server is asleep.
      if (error.response == null) rethrow;
      debugPrint('weatherNow: the server has no weather: $error');
      return _fromOpenMeteo(openMeteo, district);
    }
  });
});
