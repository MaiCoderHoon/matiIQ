import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/verdict_card.dart';
import '../sell_smart/mandi_repository.dart';
import 'crop_calendar.dart';

/// A job's name for a crop, in the current language: "Sow wheat".
String calendarTaskTitle(AppLocalizations l10n, CalendarTask task, Crop crop) {
  final name = crop.label(l10n);
  return switch (task) {
    CalendarTask.sow => l10n.calendarSow(name),
    CalendarTask.care => l10n.calendarCare(name),
    CalendarTask.harvest => l10n.calendarHarvest(name),
  };
}

/// Where a job stands: "This month", "Next month" or "Later".
String calendarStatusLabel(AppLocalizations l10n, CalendarStatus status) =>
    switch (status) {
      CalendarStatus.now => l10n.calendarNow,
      CalendarStatus.soon => l10n.calendarSoon,
      CalendarStatus.later => l10n.calendarLater,
    };

/// The months a window runs, in the current language: "Nov to Dec". A
/// one-month window gives just that month.
String calendarMonthsText(AppLocalizations l10n, CalendarWindow window) {
  String month(int m) =>
      DateFormat.MMM(l10n.localeName).format(DateTime(2000, m));
  if (window.startMonth == window.endMonth) return month(window.startMonth);
  return l10n.calendarMonths(month(window.startMonth), month(window.endMonth));
}
