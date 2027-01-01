import 'dart:typed_data';

import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/api/weather_now.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/offline_copies.dart';
import 'package:bhoomiiq/core/places.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/alerts/alerts_screen.dart';
import 'package:bhoomiiq/features/calendar/calendar_repository.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/saved_answers.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:bhoomiiq/shared/widgets/offline_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';

const _government = {
  'id': 'government-procurement',
  'names': {'english': 'Government procurement'},
  'distanceKm': 0,
  'transportCostPerKm': 0,
  'kind': 'procurement',
};

Map<String, Object?> _mandi(String name, int km) => {
  'id': name,
  'names': {'english': name},
  'distanceKm': km,
  'transportCostPerKm': 1,
};

final _now = DateTime(2027, 1, 1, 16);
const _here = (state: '', district: '');

ProviderContainer _app(FakeBackend backend, KeyValueStore store) {
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(backend.client),
      keyValueStoreProvider.overrideWithValue(store),
      openMeteoProvider.overrideWithValue(
        (FakeBackend()..offline = true).client.dio,
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  late FakeBackend backend;
  late KeyValueStore store;

  // The app's own localizations load the date words; these tests have no app.
  setUpAll(() => GlobalMaterialLocalizations.delegate.load(const Locale('en')));

  setUp(() {
    store = MemoryKeyValueStore();
    backend = FakeBackend()
      ..fixture('/alerts', 'alerts')
      ..fixture('/calendar', 'calendar')
      ..fixture('/schemes', 'schemes')
      ..json('/weather', {
        'names': {'english': 'Bargarh'},
        'current': {'temperature_2m': 26.4, 'weather_code': 0},
        'daily': {
          'time': ['2027-01-01', '2027-01-02'],
          'temperature_2m_max': [26.4, 27.0],
          'temperature_2m_min': [18.2, 15.0],
          'precipitation_sum': [0.0, 9.0],
        },
      })
      ..json('/mandis/prices', {
        'crop': 'tomato',
        'referenceMandi': _mandi('Sambalpur', 51),
        'history': [for (var i = 0; i < 18; i++) 1500, 1440],
        'quotes': [
          {'mandi': _mandi('Sambalpur', 51), 'price': 1440},
          {'mandi': _mandi('Bargarh', 10), 'price': 1600},
        ],
        'asOf': '2026-12-31',
      });
  });

  /// Opens the app once with a connection, so copies are saved.
  Future<void> sync() async {
    final container = _app(backend, store);
    keepOfflineCopies(container);
    await pumpEventQueue(times: 200);
  }

  VoiceAnswer? ask(
    String question, {
    AppLanguage language = AppLanguage.english,
    DateTime? now,
  }) => SavedAnswers(
    LastKnownCache(store),
    place: _here,
    now: () => now ?? _now,
  ).answer(question, language);

  group('answers from what is saved', () {
    test('nothing saved gives no answer, never a sample price', () {
      for (final question in [
        'What is the price of tomato?',
        'Should I sell my paddy now?',
        'Where is the nearest mandi?',
        'Will it rain today?',
      ]) {
        expect(ask(question), isNull, reason: question);
      }
    });

    test('the price says the mandi, its day and when it was saved', () async {
      await sync();
      final answer = ask('What is the price of tomato today?')!;
      expect(answer.text, startsWith('No internet. This was saved on '));
      expect(
        answer.text,
        contains('Tomato was ₹1,440 per quintal at Sambalpur mandi on Dec 31.'),
      );
      expect(answer.verdictCrop, Crop.tomato);
      expect(answer.readAloudIn, AppLanguage.english);
    });

    test('whether to sell gives the same verdict as the screens', () async {
      await sync();
      expect(ask('Should I sell my tomatoes?')!.text, contains('Sell now: '));
    });

    test('a price older than a week comes with no advice', () async {
      await sync();
      final answer = ask(
        'Should I sell my tomatoes?',
        now: DateTime(2027, 1, 9),
      )!;
      expect(answer.text, contains('₹1,440'));
      expect(answer.text, contains('more than a week old'));
      expect(answer.text, isNot(contains('Sell now')));
      expect(answer.verdictCrop, isNull);
    });

    test('paddy with only the government rate says that rate', () async {
      backend.json('/mandis/prices', {
        'crop': 'paddy',
        'referenceMandi': _government,
        'history': <int>[],
        'quotes': <Object>[],
        'asOf': '2027-01-01',
        'procurement': {'mandi': _government, 'price': 3100},
      });
      await sync();
      for (final question in [
        'What is the price of paddy today?',
        'Should I sell my paddy now?',
        'आज धान का भाव क्या है?',
        'ମୁଁ ଏବେ ମୋ ଧାନ ବିକିବା ଉଚିତ କି?',
      ]) {
        final answer = ask(question)!;
        expect(answer.text, contains('government buys Paddy at ₹3,100'));
        expect(answer.verdictCrop, isNull);
      }
      // The government centre is not a mandi.
      expect(ask('Where is the nearest mandi?'), isNull);
    });

    test('the nearest mandi and its distance', () async {
      await sync();
      expect(
        ask('Where is the nearest mandi?')!.text,
        contains('Bargarh, 10 km away'),
      );
    });

    test("today's forecast, from the day it is asked", () async {
      await sync();
      expect(ask('Will it rain today?')!.text, contains('18 to 26°C, no rain'));
      expect(
        ask('Will it rain today?', now: DateTime(2027, 1, 2, 8))!.text,
        contains('15 to 27°C, with rain'),
      );
      // Past the saved days, and for a day it was not asked about: no answer.
      expect(ask('Will it rain today?', now: DateTime(2027, 1, 20)), isNull);
      expect(ask('Will it rain tomorrow?'), isNull);
    });

    test('yellow leaves is read by the phone, not by a silent clip', () {
      for (final (language, spoken) in [
        (AppLanguage.english, AppLanguage.english),
        (AppLanguage.hindi, AppLanguage.hindi),
        (AppLanguage.odia, AppLanguage.english),
      ]) {
        final answer = ask(
          'Why are my paddy leaves turning yellow?',
          language: language,
        )!;
        expect(answer.clipAsset, isNull);
        expect(answer.readAloudIn, spoken);
        expect(answer.text, contains('KVK'));
      }
    });

    test('a crop or a topic it does not know is left alone', () async {
      await sync();
      expect(ask('What is the price of potato?'), isNull);
      expect(ask('How do I apply for PM-KISAN?'), isNull);
    });

    test('an answer comes in every language', () async {
      await sync();
      for (final language in AppLanguage.values) {
        final answer = ask('price of tomato', language: language)!;
        expect(answer.readAloudIn, language);
        expect(answer.text, contains(RegExp('[1১१୧౧]')));
      }
    });

    test("another district's prices are never used", () async {
      await sync();
      final elsewhere = SavedAnswers(
        LastKnownCache(store),
        place: (state: 'Odisha', district: 'Koraput'),
        now: () => _now,
      );
      expect(
        elsewhere.answer('price of tomato', AppLanguage.english),
        isNull,
      );
    });
  });

  group('the assistant with no connection', () {
    test('answers from the saved copies after a restart', () async {
      await sync();
      backend.offline = true;
      final assistant = _app(backend, store).read(voiceAssistantProvider);
      final answer = await assistant.ask(
        'What is the price of tomato?',
        AppLanguage.english,
      );
      expect(answer.text, contains('₹1,440'));
    });

    test('offers questions it can answer instead of the rest', () async {
      await sync();
      backend.offline = true;
      final assistant =
          _app(backend, store).read(voiceAssistantProvider) as SpokenAssistant;
      final typed = await assistant.ask('Tell me a joke', AppLanguage.english);
      final spoken = await assistant.askAloud(
        Uint8List(4),
        AppLanguage.english,
      );
      expect(typed.text, contains('I need the internet'));
      expect(spoken.text, contains('cannot understand speech'));
      expect(typed.suggestions, isNotEmpty);
      expect(spoken.suggestions, typed.suggestions);
    });

    test('a server error is still an error, not a saved answer', () async {
      await sync();
      backend.json('/chat/text', {}, status: 500);
      await expectLater(
        _app(backend, store)
            .read(voiceAssistantProvider)
            .ask('What is the price of tomato?', AppLanguage.english),
        throwsA(
          isA<VoiceException>().having(
            (e) => e.problem,
            'problem',
            VoiceProblem.failed,
          ),
        ),
      );
    });
  });

  test('weather, alerts and the calendar come back after a restart', () async {
    await sync();
    backend.offline = true;
    final container = _app(backend, store);

    final weather = await container.read(weatherNowProvider.future);
    expect(weather.celsius, 26);
    expect(weather.savedAt, isNotNull);
    expect(await container.read(alertsProvider.future), isNotEmpty);
    expect(
      container.read(lastKnownCacheProvider).staleSince(alertsCacheKey(_here)),
      isNotNull,
    );
    final calendar = await container.read(farmCalendarProvider.future);
    expect(calendar.windows, isNotEmpty);
  });

  test('a new place is read and saved too', () async {
    final container = _app(backend, store);
    keepOfflineCopies(container);
    await pumpEventQueue(times: 200);
    container.read(farmerProfileProvider.notifier).state = const FarmerProfile(
      name: 'A',
      village: '',
      district: 'Koraput',
      state: 'Odisha',
      landAcres: null,
      crops: {},
    );
    await pumpEventQueue(times: 200);

    final elsewhere = SavedAnswers(
      LastKnownCache(store),
      place: container.read(farmerPlaceProvider),
      now: () => _now,
    );
    expect(elsewhere.answer('price of tomato', AppLanguage.english), isNotNull);
  });

  testWidgets('Home says it is offline, then stops once it is back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(sync);
    backend.offline = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(backend.client),
          keyValueStoreProvider.overrideWithValue(store),
          selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(offlineNoticeKey), findsOneWidget);
    expect(find.textContaining('26°C'), findsOneWidget);

    backend.offline = false;
    await tester.pump(retryRefresh);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(offlineNoticeKey), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });
}
