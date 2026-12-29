import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/calendar/calendar_controller.dart';
import 'package:bhoomiiq/features/calendar/calendar_screen.dart';
import 'package:bhoomiiq/features/calendar/crop_calendar.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/languages.dart';

/// 13 December: wheat sowing and care are under way.
final _december = DateTime(2026, 12, 13);

Future<void> pumpCalendar(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
  DateTime? today,
  FarmerProfile? profile,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        calendarTodayProvider.overrideWithValue(today ?? _december),
        farmerProfileProvider.overrideWith((ref) => profile),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const CalendarScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

FarmerProfile _profile(Set<String> crops) => FarmerProfile(
  name: 'Test',
  village: 'Bheden',
  district: 'Bargarh',
  landAcres: 3,
  crops: crops,
);

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = lookupAppLocalizations(language.locale);

      testWidgets('shows every crop with its three jobs for a guest', (
        tester,
      ) async {
        await pumpCalendar(tester, language: language);

        expect(find.text(l10n.calendarTitle), findsOneWidget);
        for (final crop in Crop.fieldCrops) {
          await _show(tester, find.byKey(CalendarKeys.crop(crop)));
          for (final task in CalendarTask.values) {
            expect(
              find.byKey(CalendarKeys.entry(crop, task), skipOffstage: false),
              findsOneWidget,
              reason: '${crop.name} ${task.name}',
            );
          }
        }
      });

      testWidgets('marks wheat sowing as this month', (tester) async {
        await pumpCalendar(tester, language: language);

        final sow = find.byKey(
          CalendarKeys.entry(Crop.wheat, CalendarTask.sow),
        );
        await _show(tester, sow);
        expect(
          find.descendant(
            of: sow,
            matching: find.textContaining(l10n.calendarNow),
          ),
          findsOneWidget,
        );
      });

      testWidgets('says the dates are demo data', (tester) async {
        await pumpCalendar(tester, language: language);
        await _show(tester, find.byKey(CalendarKeys.note));
        expect(find.text(l10n.calendarDemoNote), findsOneWidget);
      });

      for (final scale in [1.0, 2.0]) {
        testWidgets('fits at ${scale}x text', (tester) async {
          await pumpCalendar(tester, language: language, textScale: scale);
          await _show(tester, find.byKey(CalendarKeys.note));
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('a profile with one crop shows only that crop', (tester) async {
    await pumpCalendar(tester, profile: _profile({'wheat'}));

    expect(find.byKey(CalendarKeys.crop(Crop.wheat)), findsOneWidget);
    expect(find.byKey(CalendarKeys.crop(Crop.paddy)), findsNothing);
    expect(find.byKey(CalendarKeys.crop(Crop.maize)), findsNothing);
  });

  testWidgets('a profile with no known crops falls back to all three', (
    tester,
  ) async {
    await pumpCalendar(tester, profile: _profile({'banana'}));

    for (final crop in Crop.fieldCrops) {
      await _show(tester, find.byKey(CalendarKeys.crop(crop)));
      expect(find.byKey(CalendarKeys.crop(crop)), findsOneWidget);
    }
  });

  testWidgets('a draft language shows the screen with English fallback', (
    tester,
  ) async {
    await pumpCalendar(tester, language: AppLanguage.telugu);
    expect(tester.takeException(), isNull);
    expect(find.byKey(CalendarKeys.crop(Crop.paddy)), findsOneWidget);
  });
}
