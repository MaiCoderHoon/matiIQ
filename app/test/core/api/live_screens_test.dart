import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/api/weather_now.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/alerts/alerts_screen.dart';
import 'package:bhoomiiq/features/calendar/calendar_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_screen.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:bhoomiiq/features/language/language_screen.dart';
import 'package:bhoomiiq/features/sell_smart/sell_smart_screen.dart';
import 'package:bhoomiiq/features/settings/settings_screen.dart';
import 'package:bhoomiiq/features/village_pool/pool_controller.dart';
import 'package:bhoomiiq/features/village_pool/village_pool_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart' show formatRupees;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/crop_doctor/fakes.dart';
import '../../helpers/fake_backend.dart';
import '../../helpers/screen.dart';

/// What the server sends for paddy when no mandi has a recent price.
const _government = {
  'id': 'government-procurement',
  'names': {'english': 'Government procurement', 'hindi': 'सरकारी खरीद'},
  'distanceKm': 0,
  'transportCostPerKm': 0,
  'kind': 'procurement',
};
const _governmentOnly = {
  'crop': 'paddy',
  'referenceMandi': _government,
  'history': <int>[],
  'quotes': <Object>[],
  'asOf': '2026-12-21',
  'procurement': {'mandi': _government, 'price': 3100},
};

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend()
      ..fixture('/status', 'status')
      ..fixture('/alerts', 'alerts')
      ..fixture('/weather', 'weather')
      ..fixture('/pools', 'pools')
      ..fixture('/mandis/prices', 'mandi_paddy');
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    AppLanguage language = AppLanguage.english,
    double textScale = 1,
    FakeBackend? openMeteo,
    DateTime? today,
    FarmerProfile? profile,
  }) async {
    tester.view.physicalSize = Size(360, textScale == 1 ? 1600 : 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(backend.client),
          selectedLanguageProvider.overrideWith((ref) => language),
          farmerProfileProvider.overrideWith((ref) => profile),
          photoPickerProvider.overrideWithValue(FakePhotoPicker()),
          openMeteoProvider.overrideWithValue(
            (openMeteo ?? (FakeBackend()..offline = true)).client.dio,
          ),
          // The day of the fixture's last price.
          calendarTodayProvider.overrideWithValue(
            today ?? DateTime(2026, 12, 21, 9),
          ),
          // Calendar reminders depend on today's date, not on the server.
          calendarDueProvider.overrideWithValue(const []),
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
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Stops the timers that read live data again.
  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  AppLocalizations words(AppLanguage language) =>
      lookupAppLocalizations(language.locale);
  final l10n = words(AppLanguage.english);

  testWidgets('Home shows the live weather and price', (tester) async {
    await pump(tester, const HomeScreen());
    expect(find.text('24°C, cloudy · Bargarh'), findsOneWidget);
    expect(find.textContaining('2,090'), findsOneWidget);
    expect(find.text(l10n.homeWeather), findsNothing);
    await close(tester);
  });

  testWidgets('every request carries the state and district of the farmer', (
    tester,
  ) async {
    await pump(
      tester,
      const HomeScreen(),
      profile: const FarmerProfile(
        name: 'Asha',
        village: '',
        district: 'Pune',
        state: 'Maharashtra',
        landAcres: null,
        crops: {},
      ),
    );
    for (final path in ['/weather', '/alerts', '/mandis/prices']) {
      final asked = backend.requests.firstWhere((r) => r.path == path);
      expect(asked.queryParameters['district'], 'Pune', reason: path);
      expect(asked.queryParameters['state'], 'Maharashtra', reason: path);
    }
    await close(tester);
  });

  testWidgets('Home recovers by itself once the phone is online', (
    tester,
  ) async {
    backend.offline = true;
    await pump(tester, const HomeScreen());
    expect(find.textContaining('2,090'), findsNothing);
    expect(find.text(l10n.homeWeather), findsNothing);
    backend.offline = false;
    await tester.pump(retryRefresh);
    await tester.pumpAndSettle();
    expect(find.textContaining('2,090'), findsOneWidget);
    expect(find.text('24°C, cloudy · Bargarh'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Home shows the newest alert of the server, not the demo one', (
    tester,
  ) async {
    await pump(tester, const HomeScreen());
    expect(
      find.text(l10n.homeTodayAlert('Heavy rain likely tomorrow')),
      findsOneWidget,
    );
    await close(tester);

    backend.json('/alerts', []);
    await pump(tester, const HomeScreen());
    expect(find.text(l10n.homeTodayAlert(l10n.alertRainTitle)), findsNothing);
    await close(tester);
  });

  testWidgets('the weather comes from Open-Meteo when the server has none', (
    tester,
  ) async {
    backend.json('/weather', {'error': 'unavailable'}, status: 503);
    final openMeteo = FakeBackend()
      ..json('/v1/forecast', {
        'current': {'temperature_2m': 19.6, 'weather_code': 0},
      });
    await pump(tester, const HomeScreen(), openMeteo: openMeteo);
    expect(find.text('20°C, clear · Bargarh'), findsOneWidget);
    await close(tester);
  });

  group('the day of the price', () {
    testWidgets('is today: Home and Sell Smart say so', (tester) async {
      await pump(tester, const HomeScreen());
      expect(find.text(l10n.homeBestPrice(l10n.cropPaddy)), findsOneWidget);
      await close(tester);

      await pump(tester, const SellSmartScreen());
      expect(find.byKey(sellPricesDayKey), findsNothing);
      expect(find.text(l10n.chartToday), findsOneWidget);
      await close(tester);
    });

    testWidgets('is earlier: they give the day, never "today"', (tester) async {
      final later = DateTime(2027, 1, 7);
      await pump(tester, const HomeScreen(), today: later);
      expect(find.text(l10n.homeBestPrice(l10n.cropPaddy)), findsNothing);
      expect(
        find.text(l10n.homeLatestPrice(l10n.cropPaddy, 'Dec 21')),
        findsOneWidget,
      );
      await close(tester);

      await pump(tester, const SellSmartScreen(), today: later);
      expect(find.text(l10n.pricesFromDay('Dec 21')), findsOneWidget);
      expect(find.text(l10n.chartToday), findsNothing);
      await close(tester);
    });

    for (final language in AppLanguage.values) {
      testWidgets('fits at 2x text in ${language.name}', (tester) async {
        for (final screen in const [HomeScreen(), SellSmartScreen()]) {
          await pump(
            tester,
            screen,
            language: language,
            textScale: 2,
            today: DateTime(2027, 1, 7),
          );
          expect(tester.takeException(), isNull);
          await close(tester);
        }
      });
    }
  });

  group('only real data with a server', () {
    testWidgets('Sell Smart offers the crops with real prices', (tester) async {
      await pump(tester, const SellSmartScreen());
      for (final crop in [l10n.cropPaddy, l10n.cropTomato, l10n.cropOnion]) {
        expect(find.text(crop), findsWidgets, reason: crop);
      }
      expect(find.text(l10n.cropWheat), findsNothing);
      expect(find.text(l10n.transportEstimateNote), findsOneWidget);
      await close(tester);
    });

    for (final language in AppLanguage.values) {
      testWidgets(
        'paddy with only the government rate, at 2x text in ${language.name}',
        (tester) async {
          backend.json('/mandis/prices', _governmentOnly);
          for (final screen in const [HomeScreen(), SellSmartScreen()]) {
            await pump(tester, screen, language: language, textScale: 2);
            expect(tester.takeException(), isNull);
            expect(
              find.textContaining(formatRupees(words(language), 3100)),
              findsWidgets,
            );
            expect(find.textContaining('0 km'), findsNothing);
            await close(tester);
          }
        },
      );
    }

    testWidgets('Settings has no demo sign in', (tester) async {
      await pump(tester, const SettingsScreen());
      expect(find.byKey(const Key('settings-account')), findsNothing);
      await close(tester);
    });
  });

  group('Alerts', () {
    testWidgets('shows what the server worked out', (tester) async {
      await pump(tester, const AlertsScreen(), language: AppLanguage.hindi);
      expect(find.text('कल भारी बारिश की संभावना'), findsOneWidget);
      expect(find.text('मक्का का दाम गिर रहा है'), findsOneWidget);
      await close(tester);
    });

    testWidgets('says so when there are none', (tester) async {
      backend.json('/alerts', []);
      await pump(tester, const AlertsScreen());
      expect(find.text(l10n.alertsEmpty), findsOneWidget);
      await close(tester);
    });

    testWidgets('an error can be retried', (tester) async {
      backend.offline = true;
      await pump(tester, const AlertsScreen());
      expect(find.text(l10n.alertsError), findsOneWidget);
      backend.offline = false;
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('Heavy rain likely tomorrow'), findsOneWidget);
      await close(tester);
    });
  });

  group('Village Pool shows what neighbours did', () {
    testWidgets('by itself, and keeps the list while offline', (tester) async {
      backend.json('/pools', []);
      await pump(tester, const VillagePoolScreen());
      expect(find.textContaining('Bheden'), findsNothing);
      backend.fixture('/pools', 'pools');
      await tester.pump(poolRefresh);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bheden'), findsWidgets);
      backend.offline = true;
      await tester.pump(poolRefresh);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bheden'), findsWidgets);
      await close(tester);
    });
  });

  group('sample data is labelled, live data is not', () {
    testWidgets('Village Pool', (tester) async {
      await pump(tester, const VillagePoolScreen());
      expect(find.text(l10n.serverSampleNote), findsOneWidget);
      expect(find.text(l10n.poolDemoNote), findsNothing);
      await close(tester);

      backend.json('/status', {'data': 'supabase'});
      await pump(tester, const VillagePoolScreen());
      expect(find.text(l10n.serverSampleNote), findsNothing);
      await close(tester);
    });

    testWidgets('Settings and the language screen', (tester) async {
      await pump(tester, const SettingsScreen());
      expect(find.text(l10n.settingsServerSample), findsOneWidget);
      expect(find.text(l10n.settingsDemoBody), findsNothing);
      // The pretend-offline switch does nothing with a server.
      expect(find.byKey(const Key('settings-offline')), findsNothing);
      await close(tester);

      await pump(tester, const LanguageScreen());
      final hindi = words(AppLanguage.hindi);
      expect(find.text(hindi.serverSampleNote), findsOneWidget);
      expect(find.text(hindi.demoNotice), findsNothing);
      await close(tester);
    });
  });

  group('Crop Doctor', () {
    Future<void> check(
      WidgetTester tester,
      Map<String, Object?> result, {
      AppLanguage language = AppLanguage.english,
      double textScale = 1,
    }) async {
      backend.json('/diagnose', {
        'confidence': 0.9,
        'treatment': null,
        'kvk': {
          'names': {'english': 'KVK Bargarh', 'hindi': 'KVK बरगढ़'},
          'phone': '06682-235238',
          'distanceKm': 24,
        },
        ...result,
      });
      await pump(
        tester,
        const CropDoctorScreen(),
        language: language,
        textScale: textScale,
      );
      await tapVisible(tester, find.text(words(language).cropDoctorTakePhoto));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    Finder spray() => find.byIcon(Icons.water_drop_outlined);

    testWidgets('rice blast names the reviewed spray', (tester) async {
      await check(tester, {
        'disease': 'riceBlast',
        'treatment': {'product': 'isoprothiolane40Ec', 'mlPerLitre': 1.5},
      });
      expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsOneWidget);
      expect(spray(), findsOneWidget);
      expect(find.text(l10n.cropDoctorAiNote), findsOneWidget);
      expect(find.text(l10n.cropDoctorDemoNote), findsNothing);
      await close(tester);
    });

    testWidgets('a disease with no reviewed spray sends to the KVK', (
      tester,
    ) async {
      await check(tester, {'disease': 'brownSpot'});
      expect(find.text(l10n.cropDoctorDiseaseBrownSpot), findsOneWidget);
      expect(find.text(l10n.cropDoctorAskKvkStep), findsOneWidget);
      expect(spray(), findsNothing);
      await close(tester);
    });

    testWidgets('a spray the app cannot name is not half shown', (
      tester,
    ) async {
      await check(tester, {
        'disease': 'riceBlast',
        'treatment': {'product': 'somethingNew', 'mlPerLitre': 3},
      });
      expect(find.text(l10n.cropDoctorAskKvkStep), findsOneWidget);
      expect(spray(), findsNothing);
      await close(tester);
    });

    testWidgets('an unclear photo asks for another and claims nothing', (
      tester,
    ) async {
      await check(tester, {'disease': 'unknown', 'confidence': 0.4});
      expect(find.text(l10n.cropDoctorUnknown), findsOneWidget);
      expect(find.text(l10n.cropDoctorRetakeStep), findsOneWidget);
      expect(find.text(l10n.cropDoctorConfidence(40)), findsNothing);
      expect(spray(), findsNothing);
      await close(tester);
    });

    testWidgets('a healthy leaf needs no spray', (tester) async {
      await check(tester, {'disease': 'healthy'});
      expect(find.text(l10n.cropDoctorHealthyStep), findsOneWidget);
      expect(find.text(l10n.cropDoctorResultLabel), findsNothing);
      await close(tester);
    });

    for (final language in AppLanguage.values) {
      for (final disease in Disease.values) {
        testWidgets('${disease.name} fits at 2x text in ${language.name}', (
          tester,
        ) async {
          await check(
            tester,
            {'disease': disease.name},
            language: language,
            textScale: 2,
          );
          await close(tester);
        });
      }
    }
  });
}
