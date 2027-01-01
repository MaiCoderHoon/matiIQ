import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/last_known_cache.dart';
import '../../core/places.dart';
import '../sell_smart/mandi_repository.dart';
import 'crop_calendar.dart';

/// Whose months a calendar holds: the demo's samples, the farmer's district,
/// the usual ones of their state, or nothing because the government's table
/// does not cover the state.
enum CalendarLevel { sample, district, state, none }

class FarmCalendar {
  const FarmCalendar(this.level, this.windows);

  static const sample = FarmCalendar(CalendarLevel.sample, demoCalendar);

  final CalendarLevel level;
  final List<CalendarWindow> windows;

  /// From the backend's `GET /calendar`. A crop or job this version does not
  /// know is left out.
  factory FarmCalendar.fromJson(Map<String, dynamic> json) {
    final windows = <CalendarWindow>[];
    for (final item in json['windows'] as List<dynamic>) {
      final window = item as Map<String, dynamic>;
      final crop = Crop.tryParse(window['crop'] as String);
      final task = CalendarTask.values.asNameMap()[window['task']];
      if (crop == null || task == null) continue;
      windows.add(
        CalendarWindow(
          crop,
          task,
          window['startMonth'] as int,
          window['endMonth'] as int,
        ),
      );
    }
    final level = CalendarLevel.values.asNameMap()[json['level']];
    return FarmCalendar(
      windows.isEmpty ? CalendarLevel.none : level ?? CalendarLevel.state,
      windows,
    );
  }
}

/// The calendar where the farmer is: the government's months from the
/// backend, or the samples in demo mode. With no connection it is the saved
/// copy, with no notice: the government's table does not change by the day.
final farmCalendarProvider = FutureProvider<FarmCalendar>((ref) {
  final api = ref.watch(apiClientProvider);
  if (api == null) return SynchronousFuture(FarmCalendar.sample);
  final place = ref.watch(farmerPlaceProvider);
  return ref
      .watch(lastKnownCacheProvider)
      .fetch(
        'calendar${place.query.values.map((name) => '-$name').join()}',
        () => api.getMap('/calendar', place.query),
        encode: (json) => json,
        decode: (json) => json! as Map<String, dynamic>,
      )
      .then(FarmCalendar.fromJson);
});
