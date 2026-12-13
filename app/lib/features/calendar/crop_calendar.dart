import '../sell_smart/mandi_repository.dart';

/// The jobs on a crop's calendar.
enum CalendarTask { sow, care, harvest }

/// Where a job sits relative to today.
enum CalendarStatus { now, soon, later }

/// When one job is done for one crop, as a run of months. [endMonth] may be
/// before [startMonth] when the run crosses new year (Nov to Feb).
///
/// DEMO DATA: these are rough national seasons for the three demo crops, not
/// advice for any district. Real dates depend on the state, the variety and
/// the monsoon.
class CalendarWindow {
  const CalendarWindow(this.crop, this.task, this.startMonth, this.endMonth)
    : assert(startMonth >= 1 && startMonth <= 12),
      assert(endMonth >= 1 && endMonth <= 12);

  final Crop crop;
  final CalendarTask task;

  /// 1 for January to 12 for December.
  final int startMonth;
  final int endMonth;

  /// Whether [month] (1 to 12) falls inside the run.
  bool covers(int month) => startMonth <= endMonth
      ? month >= startMonth && month <= endMonth
      : month >= startMonth || month <= endMonth;
}

/// The demo calendar, in the order a farmer works through it.
const demoCalendar = <CalendarWindow>[
  CalendarWindow(Crop.paddy, CalendarTask.sow, 6, 7),
  CalendarWindow(Crop.paddy, CalendarTask.care, 8, 9),
  CalendarWindow(Crop.paddy, CalendarTask.harvest, 10, 11),
  CalendarWindow(Crop.wheat, CalendarTask.sow, 11, 12),
  CalendarWindow(Crop.wheat, CalendarTask.care, 12, 2),
  CalendarWindow(Crop.wheat, CalendarTask.harvest, 3, 4),
  CalendarWindow(Crop.maize, CalendarTask.sow, 6, 7),
  CalendarWindow(Crop.maize, CalendarTask.care, 7, 8),
  CalendarWindow(Crop.maize, CalendarTask.harvest, 9, 10),
];

/// One job with its status on a given day.
class CalendarEntry {
  const CalendarEntry(this.window, this.status);

  final CalendarWindow window;
  final CalendarStatus status;

  Crop get crop => window.crop;
  CalendarTask get task => window.task;
}

/// The status of [window] on [today]: `now` while its months run, `soon` in
/// the month before it starts, otherwise `later`. Pure, and free of any clock
/// or network, so the same day always gives the same answer.
CalendarStatus statusOn(CalendarWindow window, DateTime today) {
  final month = today.month;
  if (window.covers(month)) return CalendarStatus.now;
  if (window.covers(month % 12 + 1)) return CalendarStatus.soon;
  return CalendarStatus.later;
}

/// The jobs for [crops] on [today], with those under way first, then those
/// starting next month, then the rest. Within a status the calendar's own
/// order is kept. An empty [crops] gives an empty list.
List<CalendarEntry> calendarFor(
  Set<Crop> crops,
  DateTime today, {
  List<CalendarWindow> calendar = demoCalendar,
}) {
  final entries = [
    for (final window in calendar)
      if (crops.contains(window.crop))
        CalendarEntry(window, statusOn(window, today)),
  ];
  // List.sort is not stable, so rank by status then original position.
  final order = {for (var i = 0; i < entries.length; i++) entries[i]: i};
  entries.sort((a, b) {
    final byStatus = a.status.index.compareTo(b.status.index);
    return byStatus != 0 ? byStatus : order[a]!.compareTo(order[b]!);
  });
  return entries;
}

/// Only the jobs worth a reminder: under way, or starting next month.
List<CalendarEntry> dueEntries(List<CalendarEntry> entries) => [
  for (final entry in entries)
    if (entry.status != CalendarStatus.later) entry,
];
