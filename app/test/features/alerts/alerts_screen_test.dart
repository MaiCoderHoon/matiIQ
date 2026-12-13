import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/alerts/alerts_screen.dart';
import 'package:bhoomiiq/features/calendar/calendar_controller.dart';
import 'package:bhoomiiq/features/calendar/calendar_strings.dart';
import 'package:bhoomiiq/features/calendar/crop_calendar.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/shared/widgets/choice_pill.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/screen.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
  List<CalendarEntry> due = const [],
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: AppRoutes.alerts,
    routes: [
      GoRoute(path: AppRoutes.alerts, builder: (_, _) => const AlertsScreen()),
      GoRoute(
        path: AppRoutes.sellSmart,
        builder: (_, _) => const Scaffold(body: Text('sell smart page')),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (_, _) => const Scaffold(body: Text('calendar page')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        // No calendar reminders unless a test asks for them, so the demo
        // alerts do not depend on the day the tests run.
        calendarDueProvider.overrideWithValue(due),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Builds every alert card, so later checks see the whole list.
Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
  await tester.pumpAndSettle();
}

void main() {
  for (final language in [AppLanguage.hindi, AppLanguage.english]) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('shows the title, filters and every demo alert', (
        tester,
      ) async {
        await _pump(tester, language: language);

        expect(find.text(l10n.alertsTitle), findsOneWidget);
        expect(find.text(l10n.alertsSubtitle), findsOneWidget);
        expect(find.text(l10n.alertsFilterAll), findsOneWidget);
        // The kind and the time share one line above the title.
        expect(
          find.text('${l10n.alertsFilterWeather} · ${l10n.alertsHoursAgo(2)}'),
          findsOneWidget,
        );
        for (final alert in demoAlerts) {
          await tester.scrollUntilVisible(
            find.text(alert.title(l10n)),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(alert.title(l10n)), findsOneWidget);
          expect(find.text(alert.body(l10n)), findsOneWidget);
        }
      });

      testWidgets('the weather filter hides price alerts', (tester) async {
        await _pump(tester, language: language);

        await tapVisible(tester, find.text(l10n.alertsFilterWeather).first);
        await tester.pumpAndSettle();

        expect(find.text(l10n.alertRainTitle), findsOneWidget);
        await _scrollToEnd(tester);

        expect(find.text(l10n.alertHeatTitle), findsOneWidget);
        expect(find.text(l10n.alertPaddyTitle), findsNothing);
        expect(find.text(l10n.alertWheatTitle), findsNothing);
        expect(find.text(l10n.alertsOpenSellSmart), findsNothing);
      });

      testWidgets('the price filter hides weather alerts', (tester) async {
        await _pump(tester, language: language);

        await tapVisible(tester, find.text(l10n.alertsFilterPrice).first);
        await tester.pumpAndSettle();

        expect(find.text(l10n.alertRainTitle), findsNothing);
        expect(find.text(l10n.alertHeatTitle), findsNothing);
        expect(find.text(l10n.alertPaddyTitle), findsOneWidget);
      });

      testWidgets('a price alert opens Sell Smart', (tester) async {
        await _pump(tester, language: language);

        await _scrollToEnd(tester);
        await tapVisible(tester, find.text(l10n.alertsOpenSellSmart).first);
        await tester.pumpAndSettle();

        expect(find.text('sell smart page'), findsOneWidget);
      });

      for (final scale in [1.3, 2.0]) {
        testWidgets('at $scale x text nothing overflows', (tester) async {
          await _pump(tester, language: language, textScale: scale);
          expect(tester.takeException(), isNull);
          await _scrollToEnd(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('older alerts show in days', (tester) async {
    final l10n = _l10n(AppLanguage.english);
    expect(l10n.alertsDaysAgo(1), 'Yesterday');
    expect(l10n.alertsDaysAgo(2), '2 days ago');
    expect(l10n.alertsHoursAgo(1), '1 hour ago');
  });

  testWidgets('every filter and link is at least 56 dp tall', (tester) async {
    await _pump(tester);
    final l10n = _l10n(AppLanguage.english);

    for (final label in [
      l10n.alertsFilterAll,
      l10n.alertsFilterWeather,
      l10n.alertsFilterPrice,
    ]) {
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text(label).first,
                matching: find.byType(InkWell),
              ),
            )
            .height,
        greaterThanOrEqualTo(56),
        reason: label,
      );
    }
    final link = inBody(find.byType(TextButton)).first;
    await tester.ensureVisible(link);
    expect(tester.getSize(link).height, greaterThanOrEqualTo(56));
  });

  testWidgets('each alert reads as one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final l10n = _l10n(AppLanguage.english);

    expect(
      find.bySemanticsLabel(
        l10n.alertSemantics(
          l10n.alertsFilterWeather,
          l10n.alertsHoursAgo(2),
          l10n.alertRainTitle,
          l10n.alertRainBody,
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  group('crop calendar reminders', () {
    final due = [
      CalendarEntry(
        demoCalendar.firstWhere(
          (w) => w.crop == Crop.wheat && w.task == CalendarTask.sow,
        ),
        CalendarStatus.now,
      ),
    ];

    // Value: protects=a farmer sees this month's crop job in Alerts, in both languages, ahead of the news; fails_when=the reminder is missing, last, or in the wrong language; why_new=the crop calendar is new; seam=none; no_claim=real seasons (sample data)
    for (final language in [AppLanguage.hindi, AppLanguage.english]) {
      final l10n = _l10n(language);
      testWidgets(
        'lists the job first and opens the calendar (${language.englishName})',
        (tester) async {
          await _pump(tester, language: language, due: due);

          final title = calendarTaskTitle(l10n, CalendarTask.sow, Crop.wheat);
          expect(find.text(title), findsOneWidget);
          expect(
            tester.getTopLeft(find.text(title)).dy,
            lessThan(tester.getTopLeft(find.text(l10n.alertRainTitle)).dy),
          );
          expect(find.text(l10n.alertsFilterCalendar), findsWidgets);

          // The reminder's own button, below the always-visible one.
          await tester.tap(find.text(l10n.alertsOpenCalendar).last);
          await tester.pumpAndSettle();
          expect(find.text('calendar page'), findsOneWidget);
        },
      );
    }

    testWidgets('the calendar filter keeps only the reminders', (tester) async {
      await _pump(tester, due: due);
      final l10n = _l10n(AppLanguage.english);
      await tester.tap(
        find.widgetWithText(ChoicePill, l10n.alertsFilterCalendar),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.alertRainTitle), findsNothing);
      expect(
        find.text(calendarTaskTitle(l10n, CalendarTask.sow, Crop.wheat)),
        findsOneWidget,
      );
    });

    // Value: protects=the calendar can always be opened from Alerts, even with no job due, in both languages; fails_when=the button is missing or only shows with a reminder; why_new=the calendar was only reachable from a reminder; seam=none; no_claim=real seasons (sample data)
    for (final language in [AppLanguage.hindi, AppLanguage.english]) {
      testWidgets(
        'the calendar button opens it with nothing due (${language.englishName})',
        (tester) async {
          await _pump(tester, language: language);

          expect(find.byKey(alertsCalendarButtonKey), findsOneWidget);
          expect(
            tester.getSize(find.byKey(alertsCalendarButtonKey)).height,
            greaterThanOrEqualTo(56),
          );
          await tester.tap(find.byKey(alertsCalendarButtonKey));
          await tester.pumpAndSettle();
          expect(find.text('calendar page'), findsOneWidget);
        },
      );
    }

    testWidgets('with nothing due there is no calendar filter', (tester) async {
      await _pump(tester);
      final l10n = _l10n(AppLanguage.english);
      expect(find.text(l10n.alertsFilterCalendar), findsNothing);
    });

    testWidgets('the reminder fits at 2x text in Hindi', (tester) async {
      await _pump(tester, language: AppLanguage.hindi, textScale: 2, due: due);
      expect(tester.takeException(), isNull);
    });
  });
}
