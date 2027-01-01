import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/calendar/calendar_controller.dart';
import 'package:bhoomiiq/features/calendar/calendar_screen.dart';
import 'package:bhoomiiq/features/calendar/crop_calendar.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_advisor_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';

const _pune = FarmerProfile(
  name: 'Test',
  village: 'Wagholi',
  district: 'Pune',
  state: 'Maharashtra',
  landAcres: 3,
  crops: {},
);

Future<void> _pump(
  WidgetTester tester,
  FakeBackend backend,
  Widget screen,
) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(backend.client),
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
        farmerProfileProvider.overrideWith((ref) => _pune),
        calendarTodayProvider.overrideWithValue(DateTime(2026, 12, 13)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets("the calendar shows the server's months for the district", (
    tester,
  ) async {
    final backend = FakeBackend()..fixture('/calendar', 'calendar');
    await _pump(tester, backend, const CalendarScreen());

    expect(backend.requests.single.queryParameters, {
      'district': 'Pune',
      'state': 'Maharashtra',
    });
    expect(
      find.byKey(CalendarKeys.entry(Crop.paddy, CalendarTask.sow)),
      findsOneWidget,
    );
    expect(find.text(l10n.calendarDistrictNote), findsOneWidget);
    expect(find.text(l10n.calendarDemoNote), findsNothing);
  });

  testWidgets('a state the official table lacks gets no made up months', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..json('/calendar', {
        'level': null,
        'windows': <Object>[],
        'source': 'https://pmfby.gov.in/',
      });
    await _pump(tester, backend, const CalendarScreen());

    expect(find.byKey(CalendarKeys.crop(Crop.paddy)), findsNothing);
    expect(find.text(l10n.calendarNone), findsOneWidget);
  });

  testWidgets('a calendar that cannot be read offers to try again', (
    tester,
  ) async {
    final backend = FakeBackend()..offline = true;
    await _pump(tester, backend, const CalendarScreen());
    expect(find.text(l10n.calendarError), findsOneWidget);

    backend
      ..offline = false
      ..fixture('/calendar', 'calendar');
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.calendarDistrictNote), findsOneWidget);
  });

  testWidgets("the soil advisor reads the farmer's own district", (
    tester,
  ) async {
    final backend = FakeBackend()..fixture('/soil/profile', 'soil_koraput');
    await _pump(tester, backend, const SoilAdvisorScreen());

    expect(backend.requests.single.queryParameters, {
      'district': 'Pune',
      'state': 'Maharashtra',
    });
    expect(find.byKey(SoilKeys.district), findsOneWidget);
    expect(find.text('Pune, Maharashtra'), findsOneWidget);
    expect(find.text(l10n.soilAdvisorMapNote), findsOneWidget);
  });
}
