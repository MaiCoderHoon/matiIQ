import 'package:bhoomiiq/features/calendar/crop_calendar.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarWindow _window(Crop crop, CalendarTask task) =>
    demoCalendar.firstWhere((w) => w.crop == crop && w.task == task);

void main() {
  group('CalendarWindow.covers', () {
    test('a run inside one year covers its months and no others', () {
      const w = CalendarWindow(Crop.paddy, CalendarTask.sow, 6, 7);
      expect(
        [for (var m = 1; m <= 12; m++) w.covers(m)],
        [
          false,
          false,
          false,
          false,
          false,
          true,
          true,
          false,
          false,
          false,
          false,
          false,
        ],
      );
    });

    test('a run across new year covers both ends', () {
      const w = CalendarWindow(Crop.wheat, CalendarTask.care, 12, 2);
      for (final m in [12, 1, 2]) {
        expect(w.covers(m), isTrue, reason: 'month $m');
      }
      for (final m in [3, 6, 11]) {
        expect(w.covers(m), isFalse, reason: 'month $m');
      }
    });

    test('a one month run covers only that month', () {
      const w = CalendarWindow(Crop.maize, CalendarTask.harvest, 9, 9);
      expect(
        [
          for (var m = 1; m <= 12; m++)
            if (w.covers(m)) m,
        ],
        [9],
      );
    });
  });

  group('statusOn', () {
    final wheatSow = _window(Crop.wheat, CalendarTask.sow);

    test('is now inside the window', () {
      expect(statusOn(wheatSow, DateTime(2026, 11, 1)), CalendarStatus.now);
      expect(statusOn(wheatSow, DateTime(2026, 12, 31)), CalendarStatus.now);
    });

    test('is soon in the month before the window', () {
      expect(statusOn(wheatSow, DateTime(2026, 10, 31)), CalendarStatus.soon);
    });

    test('is soon across new year', () {
      final harvest = _window(Crop.wheat, CalendarTask.harvest); // Mar-Apr
      expect(statusOn(harvest, DateTime(2027, 2, 10)), CalendarStatus.soon);
      const janStart = CalendarWindow(Crop.wheat, CalendarTask.sow, 1, 2);
      expect(statusOn(janStart, DateTime(2026, 12, 20)), CalendarStatus.soon);
    });

    test('is later two or more months away and after the window', () {
      expect(statusOn(wheatSow, DateTime(2026, 9, 15)), CalendarStatus.later);
      expect(statusOn(wheatSow, DateTime(2027, 1, 5)), CalendarStatus.later);
    });
  });

  group('calendarFor', () {
    test('no crops gives no entries', () {
      expect(calendarFor({}, DateTime(2026, 12, 13)), isEmpty);
    });

    test('keeps only the chosen crops', () {
      final entries = calendarFor({Crop.wheat}, DateTime(2026, 12, 13));
      expect(entries.map((e) => e.crop).toSet(), {Crop.wheat});
      expect(entries, hasLength(3));
    });

    test('orders under way, then next month, then later', () {
      // December: wheat sow and care are on, nothing starts in January
      // for paddy or maize, wheat harvest is 3 months off.
      final entries = calendarFor(Crop.values.toSet(), DateTime(2026, 12, 13));
      final statuses = entries.map((e) => e.status).toList();
      expect(statuses, [...statuses]..sort((a, b) => a.index - b.index));
      expect(entries.first.status, CalendarStatus.now);
      expect(
        entries.where((e) => e.status == CalendarStatus.now).map((e) => e.task),
        [CalendarTask.sow, CalendarTask.care],
      );
    });

    test('keeps the calendar order inside a status', () {
      // June: paddy sow and maize sow are both on.
      final now = calendarFor(
        Crop.values.toSet(),
        DateTime(2026, 6, 10),
      ).where((e) => e.status == CalendarStatus.now).toList();
      expect([for (final e in now) e.crop], [Crop.paddy, Crop.maize]);
    });

    test('a day in every month gives every window exactly one status', () {
      for (var m = 1; m <= 12; m++) {
        final entries = calendarFor(Crop.values.toSet(), DateTime(2026, m, 15));
        expect(entries, hasLength(demoCalendar.length));
      }
    });
  });

  group('dueEntries', () {
    test('drops the later ones', () {
      final all = calendarFor(Crop.values.toSet(), DateTime(2026, 12, 13));
      final due = dueEntries(all);
      expect(due.every((e) => e.status != CalendarStatus.later), isTrue);
      expect(due.length, lessThan(all.length));
    });

    test('is empty when nothing is due', () {
      // Only the wheat harvest, in a month 5 months before it.
      const harvestOnly = [
        CalendarWindow(Crop.wheat, CalendarTask.harvest, 3, 4),
      ];
      final entries = calendarFor(
        {Crop.wheat},
        DateTime(2026, 9, 1),
        calendar: harvestOnly,
      );
      expect(dueEntries(entries), isEmpty);
    });
  });
}
