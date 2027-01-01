import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/profile.dart';
import '../sell_smart/mandi_repository.dart';
import 'calendar_repository.dart';
import 'crop_calendar.dart';

/// Today's date. A provider so tests can pin the day.
final calendarTodayProvider = Provider<DateTime>((ref) => DateTime.now());

/// The crops to plan for: the ones on the farmer's profile, or all three
/// demo crops for a guest or a profile with none chosen.
final calendarCropsProvider = Provider<Set<Crop>>((ref) {
  final named = ref.watch(farmerProfileProvider)?.crops ?? const <String>{};
  final crops = {for (final name in named) ?Crop.tryParse(name)};
  return crops.isEmpty ? Crop.fieldCrops.toSet() : crops;
});

/// Every job for those crops, soonest first.
final calendarEntriesProvider = Provider<List<CalendarEntry>>((ref) {
  return calendarFor(
    ref.watch(calendarCropsProvider),
    ref.watch(calendarTodayProvider),
    // Empty until the server has answered, so no reminder is made up.
    calendar: ref.watch(farmCalendarProvider).valueOrNull?.windows ?? const [],
  );
});

/// The jobs worth a reminder on Home and in Alerts.
final calendarDueProvider = Provider<List<CalendarEntry>>(
  (ref) => dueEntries(ref.watch(calendarEntriesProvider)),
);
