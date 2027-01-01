import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/alerts/alerts_screen.dart';
import '../features/calendar/calendar_repository.dart';
import '../features/schemes/scheme_repository.dart';
import '../features/sell_smart/mandi_repository.dart';
import 'api/weather_now.dart';
import 'places.dart';

/// Reads once everything the app can show with no connection, so a copy is
/// saved even of screens the farmer has not opened yet. Reads it again when
/// the farmer changes their place. Only called when there is a backend.
///
/// A read that fails is skipped: the screen that needs it tries by itself.
void keepOfflineCopies(ProviderContainer container) {
  container.listen(farmerPlaceProvider, (_, place) async {
    // Lets the providers that depend on the place hear of it first, or they
    // would hand back what they read for the old one.
    await Future<void>.delayed(Duration.zero);
    final reads = <Future<Object?>>[
      for (final crop in Crop.liveSellCrops(place.stateOrHome))
        container.read(cropMarketProvider(crop).future),
      container.read(weatherNowProvider.future),
      container.read(alertsProvider.future),
      container.read(farmCalendarProvider.future),
      container.read(schemeRepositoryProvider).allSchemes(),
    ];
    for (final read in reads) {
      read.then<void>(
        (_) {},
        onError: (Object error) => debugPrint('keepOfflineCopies: $error'),
      );
    }
  }, fireImmediately: true);
}
