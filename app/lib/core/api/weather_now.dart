import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../app_language.dart';
import '../last_known_cache.dart';
import '../places.dart';
import 'api_client.dart';

/// The weather right now where the farmer is, for the line under the greeting.
class WeatherNow {
  const WeatherNow({
    required this.celsius,
    required this.code,
    required this.names,
    this.savedAt,
  });

  WeatherNow.fromJson(Map<String, dynamic> json, {DateTime? savedAt})
    : this(
        celsius: (json['current']['temperature_2m'] as num).round(),
        code: json['current']['weather_code'] as int? ?? 0,
        names: namesFromJson(json['names']),
        savedAt: savedAt,
      );

  final int celsius;

  /// The World Meteorological Organization's weather code, from Open-Meteo.
  final int code;

  /// The district's name in each language.
  final Map<AppLanguage, String> names;

  /// When this was saved, when it is the last saved copy because the phone has
  /// no connection. Null for the weather now.
  final DateTime? savedAt;

  /// The weather in one line. A saved copy also says when it is from.
  String words(AppLocalizations l10n, AppLanguage language) => [
    _now(l10n, language),
    if (savedAt case final at?)
      DateFormat.MMMd(l10n.localeName).add_jm().format(at),
  ].join(' · ');

  String _now(AppLocalizations l10n, AppLanguage language) =>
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

/// The weather at [point], in the district called [names].
Future<Map<String, dynamic>> _fromOpenMeteo(
  Dio dio,
  Point point,
  Map<String, String> names,
) async {
  final response = await dio.get<Map<String, dynamic>>(
    '/v1/forecast',
    queryParameters: {
      'latitude': point.latitude,
      'longitude': point.longitude,
      'current': 'temperature_2m,weather_code',
      'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum',
      'timezone': 'auto',
    },
  );
  return {...response.data!, 'names': names};
}

const _bargarh = (latitude: 21.3347, longitude: 83.6194);

/// The cache key of the saved weather in [place].
String weatherCacheKey(FarmerPlace place) =>
    'weather${place.query.values.map((name) => '-$name').join()}';

/// Only read when there is a backend. When the backend answers that its
/// weather service is down, the phone asks Open-Meteo itself.
final weatherNowProvider = FutureProvider<WeatherNow>((ref) {
  final api = ref.watch(apiClientProvider)!;
  final openMeteo = ref.watch(openMeteoProvider);
  final place = ref.watch(farmerPlaceProvider);
  final cache = ref.watch(lastKnownCacheProvider);

  Future<Map<String, dynamic>> load() async {
    try {
      return await api.getMap('/weather', place.query);
    } on DioException catch (error) {
      // No answer at all means the phone is offline or the server is asleep.
      if (error.response == null) rethrow;
      debugPrint('weatherNow: the server has no weather: $error');
      if (place.isBargarh) {
        return _fromOpenMeteo(openMeteo, _bargarh, const {
          'english': 'Bargarh',
          'hindi': 'बरगढ़',
        });
      }
      final point = (await ref.read(indiaPlacesProvider.future)).pointOf(place);
      // Better no weather than another place's.
      if (point == null) rethrow;
      return _fromOpenMeteo(openMeteo, point, {'english': place.district});
    }
  }

  return readLive(ref, () async {
    final key = weatherCacheKey(place);
    final json = await cache.fetch(
      key,
      load,
      encode: (value) => value,
      decode: (saved) => saved! as Map<String, dynamic>,
    );
    return WeatherNow.fromJson(json, savedAt: cache.staleSince(key));
  }, isSaved: (weather) => weather.savedAt != null);
});
