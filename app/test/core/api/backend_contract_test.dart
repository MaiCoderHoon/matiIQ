import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/api/weather_now.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/features/alerts/alerts_screen.dart';
import 'package:bhoomiiq/features/chat/api_voice_assistant.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/saved_answers.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/chat/voice_recorder.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:bhoomiiq/features/schemes/eligibility.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/schemes/scheme_strings.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/sell_smart/price_forecast.dart';
import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:bhoomiiq/features/soil_advisor/suitability.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';

/// Reads the backend's real answers with every live repository. The backend's
/// sample data is a copy of the demo's, so the two must come out the same.
void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());

  ProviderContainer live() {
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(backend.client)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('with a backend every repository is the live one', () {
    final c = live();
    // Reads that can fall back to a saved copy are wrapped; the wrapped one is
    // the live repository.
    expect(
      (c.read(mandiRepositoryProvider) as CachingMandiRepository).inner,
      isA<ApiMandiRepository>(),
    );
    expect(
      (c.read(poolRepositoryProvider) as CachingPoolRepository).inner,
      isA<ApiPoolRepository>(),
    );
    expect(c.read(soilRepositoryProvider), isA<ApiSoilRepository>());
    expect(
      (c.read(schemeRepositoryProvider) as CachingSchemeRepository).inner,
      isA<ApiSchemeRepository>(),
    );
    expect(c.read(diagnosisRepositoryProvider), isA<ApiDiagnosisRepository>());
    expect(c.read(voiceAssistantProvider), isA<OfflineReadyAssistant>().having(
        (a) => a.inner,
        'inner',
        isA<ApiVoiceAssistant>(),
      ));
  });

  test('without one the app is the demo and the mic never records', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(mandiRepositoryProvider), isA<CachingMandiRepository>());
    expect(c.read(poolRepositoryProvider), isA<ScriptedPoolRepository>());
    expect(c.read(voiceAssistantProvider), isA<ScriptedVoiceAssistant>());
    expect(c.read(voiceRecorderProvider), isNull);
  });

  group('prices', () {
    test('read the same as the demo prices', () async {
      backend.fixture('/mandis/prices', 'mandi_paddy');
      final api = ApiMandiRepository(backend.client);
      final market = await api.market(Crop.paddy);
      final demo = await const ScriptedMandiRepository().market(Crop.paddy);

      expect(backend.requests.single.queryParameters, {'crop': 'paddy'});
      expect(market.history, demo.history);
      String row(MandiQuote q) =>
          '${q.mandi.name(AppLanguage.english)} '
          '${q.mandi.name(AppLanguage.hindi)} '
          '${q.price} ${q.mandi.distanceKm} ${q.transportCost}';
      expect(
        adviseSale(market).ranked.map(row),
        adviseSale(demo).ranked.map(row),
      );
      expect(adviseSale(market).verdict!.action, VerdictAction.sellNow);
    });

    test(
      'storage, fees, procurement and forecast read the same as the demo',
      () async {
        backend.fixture('/mandis/prices', 'mandi_paddy');
        final market = await ApiMandiRepository(
          backend.client,
        ).market(Crop.paddy);
        final demo = await const ScriptedMandiRepository().market(Crop.paddy);

        String option(MandiQuote q) =>
            '${q.mandi.name(AppLanguage.english)} ${q.mandi.kind.name} '
            '${q.price} ${q.netPrice.toStringAsFixed(2)}';
        // Every way to sell, best take-home first, the MSP centre included.
        expect(
          adviseSale(market).options.map(option),
          adviseSale(demo).options.map(option),
        );
        expect(adviseSale(market).options.first.mandi.isProcurement, isTrue);
        expect(market.procurement!.price, 2441);
        // The server's forecast is the one the app would work out itself.
        final own = forecastFromHistory(market.history)!;
        expect(
          (
            market.forecast!.low,
            market.forecast!.expected,
            market.forecast!.high,
          ),
          (own.low, own.expected, own.high),
        );
        expect(market.forecast!.horizonDays, own.horizonDays);
        expect(adviseSale(market).wait, adviseSale(demo).wait);
      },
    );

    test(
      'a server that sends no storage, fees or procurement still reads',
      () async {
        // An older server: the new fields taken out of a real answer.
        final body =
            jsonDecode(
                  File(
                    'test/fixtures/backend/mandi_paddy.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        body.remove('procurement');
        body.remove('forecast');
        for (final mandi in [
          body['referenceMandi'],
          for (final q in body['quotes'] as List) (q as Map)['mandi'],
        ]) {
          (mandi as Map).removeWhere(
            (k, _) => const {
              'kind',
              'storageCostPerQuintal',
              'feePercent',
            }.contains(k),
          );
        }
        backend.json('/mandis/prices', body);
        final market = await ApiMandiRepository(
          backend.client,
        ).market(Crop.paddy);

        expect(market.procurement, isNull);
        expect(market.forecast, isNull);
        for (final q in market.quotes) {
          expect(q.storageCost, 0);
          expect(q.fees, 0);
          expect(q.netPrice, q.price - q.transportCost);
        }
      },
    );

    test('a crop with no prices is an empty market, not an error', () async {
      backend.json('/mandis/prices', {
        'error': 'notFound',
        'message': 'No prices',
      }, status: 404);
      final market = await ApiMandiRepository(
        backend.client,
      ).market(Crop.wheat);
      expect(market.history, isEmpty);
      expect(market.quotes, isEmpty);
    });
  });

  group('pools', () {
    test('read with their members, offers and names', () async {
      backend.fixture('/pools', 'pools');
      final pools = await ApiPoolRepository(backend.client).pools();
      final demo = await ScriptedPoolRepository().pools();

      expect(pools, hasLength(demo.length));
      final bheden = pools.singleWhere(
        (p) => p.villageName(AppLanguage.english) == 'Bheden',
      );
      expect(bheden.villageName(AppLanguage.hindi), 'भेडेन');
      expect(bheden.extraPaisePerKg, 140);
      expect(bheden.isLocal, isTrue);
      // Someone who joined from another phone has no name to show.
      final stranger = bheden.members.last;
      expect(stranger.isYou, isFalse);
      expect(stranger.name(AppLanguage.english), 'Farmer');
      expect(stranger.name(AppLanguage.hindi), 'किसान');
    });

    test(
      'every pool has its truck costs, so the transport card shows',
      () async {
        backend.fixture('/pools', 'pools');
        final pools = await ApiPoolRepository(backend.client).pools();
        final demo = await ScriptedPoolRepository().pools();

        String costs(Pool p) =>
            '${p.villageName(AppLanguage.english)} '
            '${p.truckCostRupees} ${p.soloRupeesPerQuintal}';
        expect(pools.map(costs).toSet(), demo.map(costs).toSet());
        for (final pool in pools) {
          final savings = poolSavings(pool);
          expect(savings, isNotNull);
        }
      },
    );

    test('joining gives the pool back with the farmer in it', () async {
      backend.fixture('/pools/a%2Fb/join', 'pool_joined');
      final pool = await ApiPoolRepository(
        backend.client,
      ).join('a/b', quantityKg: 200);
      expect(backend.requests.single.data, {'quantityKg': 200});
      expect(pool.hasJoined, isTrue);
      expect(pool.members.last.quantityKg, 200);
    });

    test('a refusal keeps its reason, any other failure does not', () async {
      final api = ApiPoolRepository(backend.client);
      backend.fixture('/pools/x/join', 'pool_refused', status: 409);
      await expectLater(
        api.join('x', quantityKg: 200),
        throwsA(
          isA<PoolJoinException>().having(
            (e) => e.failure,
            'failure',
            PoolJoinFailure.alreadyJoined,
          ),
        ),
      );
      backend.json('/pools', {
        'error': 'rateLimited',
        'message': 'Too many requests',
      }, status: 429);
      await expectLater(
        api.create(Crop.paddy, quantityKg: 200),
        throwsA(isA<DioException>()),
      );
    });
  });

  test('soil reads the same as the demo soil', () async {
    backend.fixture('/soil/profile', 'soil_koraput');
    final soil = await ApiSoilRepository(
      backend.client,
      LastKnownCache(MemoryKeyValueStore()),
    ).profileFor(District.koraput);
    final demo = await const ScriptedSoilRepository(
      delay: Duration.zero,
    ).profileFor(District.koraput);
    expect(backend.requests.single.queryParameters, {'district': 'koraput'});
    expect(
      (soil.ph, soil.organicCarbonPercent, soil.texture),
      (demo.ph, demo.organicCarbonPercent, demo.texture),
    );
    // The server's N, P and K are sample values, so they are not taken.
    expect(
      (soil.nitrogenKgHa, soil.phosphorusKgHa, soil.potassiumKgHa),
      (null, null, null),
    );
  });

  test('the server suggests the same crops as the app', () async {
    final soil = const ScriptedSoilRepository(delay: Duration.zero);
    for (final district in District.values) {
      for (final season in Season.values) {
        final name = '${district.name}_${season.name}';
        final file = File('test/fixtures/backend/crop_advice.json');
        final all = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final server = all[name] as Map<String, dynamic>;
        final app = adviseCrops(
          profile: await soil.profileFor(district),
          season: season,
          requirements: demoCropRequirements,
        );
        expect(server['status'], app.status.name, reason: name);
        expect(
          [
            for (final m in server['matches'] as List)
              (
                m['crop'],
                (m['score'] as num).toStringAsFixed(6),
                m['reason']?['factor'],
                m['reason']?['miss'],
              ),
          ],
          [
            for (final m in app.matches)
              (
                m.crop.name,
                m.score.toStringAsFixed(6),
                m.reason.factor?.name,
                m.reason.miss?.name,
              ),
          ],
          reason: name,
        );
      }
    }
  });

  group('schemes', () {
    String row(Scheme s) =>
        '${s.id} ${s.states} ${s.crops} ${s.maxLandHectares}';

    test('read the same as the demo schemes, in the same order', () async {
      backend.fixture('/schemes', 'schemes');
      final schemes = await ApiSchemeRepository(backend.client).allSchemes();
      final demo = await const ScriptedSchemeRepository(
        delay: Duration.zero,
      ).allSchemes();
      // The demo's six, then the state schemes only the server has.
      expect(schemes.take(demo.length).map(row), demo.map(row));
      expect(schemes.length, greaterThan(demo.length));
    });

    test(
      'a state scheme only the server knows is shown to that state',
      () async {
        backend.fixture('/schemes', 'schemes');
        final schemes = await ApiSchemeRepository(backend.client).allSchemes();
        final names =
            eligibleSchemes(
              schemes,
              state: IndiaState.telangana,
              crop: SoilCrop.paddy,
            ).map(
              (s) => schemeName(
                lookupAppLocalizations(const Locale('en')),
                s.id,
                s,
              ),
            );
        expect(names, contains('Rythu Bharosa'));
        expect(names, isNot(contains('Krishak Bandhu')));
      },
    );

    test('the words come from the server and are kept when saved', () async {
      backend.fixture('/schemes', 'schemes');
      final schemes = await ApiSchemeRepository(backend.client).allSchemes();
      final saved = schemeFromJson(
        jsonDecode(jsonEncode(schemeToJson(schemes.first))),
      );
      for (final language in ['en', 'hi', 'bn', 'mr', 'or', 'te']) {
        final l10n = lookupAppLocalizations(Locale(language));
        expect(
          schemeBenefit(l10n, saved.id, saved),
          schemes.first.texts[language]!.benefit,
        );
      }
    });

    test('a rule the app cannot read never opens a scheme to all', () async {
      Map<String, Object?> scheme(
        String code,
        String state,
        List<String> crops,
      ) => {
        'code': code,
        'state': state,
        'crops': crops,
        'maxLandHectares': null,
      };
      backend.json('/schemes', [
        scheme('kalia', 'atlantis', []),
        scheme('oilseedsMission', 'all', ['sunflower']),
        scheme('brandNewScheme', 'all', []),
        scheme('pmfby', 'west bengal', ['paddy', 'jute']),
      ]);
      final schemes = await ApiSchemeRepository(backend.client).allSchemes();
      expect(schemes.map((s) => s.id), [SchemeId.pmfby]);
      expect(schemes.single.states, {IndiaState.westBengal});
      expect(
        eligibleSchemes(
          schemes,
          state: IndiaState.odisha,
          crop: SoilCrop.paddy,
        ),
        isEmpty,
      );
    });
  });

  group('diagnosis', () {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 1, 2]);

    test('rice blast comes with its spray and the KVK', () async {
      backend.fixture('/diagnose', 'diagnosis_riceBlast');
      final result = await ApiDiagnosisRepository(
        backend.client,
      ).diagnose(jpeg);
      expect(result.disease, Disease.riceBlast);
      // Calibrated on the server: a clear photo is "Confident".
      expect(result.confidencePercent, 85);
      expect(result.level, ConfidenceLevel.high);
      expect(result.treatment!.mlPerLitre, 1.5);
      expect(result.kvk.phone, '9437414979');
      final file = (backend.requests.single.data as FormData).files.single;
      expect(file.key, 'photo');
      expect('${file.value.contentType}', 'image/jpeg');
    });

    test('other diseases and unclear photos name no spray', () async {
      final api = ApiDiagnosisRepository(backend.client);
      backend.fixture('/diagnose', 'diagnosis_brownSpot');
      final spot = await api.diagnose(jpeg);
      expect((spot.disease, spot.treatment), (Disease.brownSpot, null));
      expect(spot.level, ConfidenceLevel.medium);
      expect(spot.kvk.phone, '9437414979');
      // A blurred photo: not sure, no spray, and still the KVK to call.
      backend.fixture('/diagnose', 'diagnosis_unknown');
      final unclear = await api.diagnose(jpeg);
      expect((unclear.disease, unclear.treatment), (Disease.unknown, null));
      expect(unclear.level, ConfidenceLevel.low);
      expect(unclear.kvk.phone, '9437414979');
    });

    test('the server is told where the farmer is, for their KVK', () async {
      final answer =
          jsonDecode(
                File(
                  'test/fixtures/backend/diagnosis_riceBlast.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      backend.json('/diagnose?district=Pune&state=Maharashtra', {
        ...answer,
        'kvk': null,
      });
      final result = await ApiDiagnosisRepository(
        backend.client,
        place: const {'district': 'Pune', 'state': 'Maharashtra'},
      ).diagnose(jpeg);
      // No KVK listed for the district, so the national helpline.
      expect(result.kvk.phone, Kvk.helpline.phone);
    });
  });

  group('voice', () {
    test('a typed question brings the answer and its price card', () async {
      backend.fixture('/chat/text', 'chat_text');
      final answer = await ApiVoiceAssistant(
        backend.client,
        place: const {'district': 'Bargarh'},
      ).ask('Should I sell?', AppLanguage.english);
      expect(backend.requests.single.data, {
        'text': 'Should I sell?',
        'language': 'en',
        'district': 'Bargarh',
      });
      expect(answer.text, contains('₹2,090'));
      expect(answer.verdictCrop, Crop.paddy);
      expect(answer.readAloudIn, AppLanguage.english);
      expect(answer.heard, isNull);
    });

    test('an English answer to a draft language is read in English', () async {
      backend.fixture('/chat/text', 'chat_text');
      final answer = await ApiVoiceAssistant(
        backend.client,
      ).ask('ଧାନ', AppLanguage.odia);
      expect((backend.requests.single.data as Map)['language'], 'or');
      expect(answer.readAloudIn, AppLanguage.english);
    });

    test('a spoken question also says what was heard', () async {
      backend.fixture('/chat/voice', 'chat_voice');
      final answer = await ApiVoiceAssistant(
        backend.client,
      ).askAloud(wavFile(Uint8List(8)), AppLanguage.hindi);
      expect(answer.heard, 'आज धान का भाव क्या है?');
      expect(answer.text, contains('बरगढ़'));
      final form = backend.requests.single.data as FormData;
      expect(form.files.single.key, 'audio');
      expect(form.fields.single.key, 'language');
      expect(form.fields.single.value, 'hi');
    });

    test('each failure has its own words', () async {
      final api = ApiVoiceAssistant(backend.client);
      Future<VoiceProblem> problem(Future<VoiceAnswer> answer) async {
        try {
          await answer;
        } on VoiceException catch (error) {
          return error.problem;
        }
        fail('no exception');
      }

      final wav = wavFile(Uint8List(8));
      for (final (status, expected) in [
        (422, VoiceProblem.notHeard),
        (503, VoiceProblem.voiceDown),
        (500, VoiceProblem.failed),
      ]) {
        backend.json('/chat/voice', {}, status: status);
        expect(await problem(api.askAloud(wav, AppLanguage.hindi)), expected);
      }
      backend.json('/chat/text', {}, status: 429);
      expect(
        await problem(api.ask('q', AppLanguage.hindi)),
        VoiceProblem.failed,
      );
      backend.offline = true;
      expect(
        await problem(api.ask('q', AppLanguage.hindi)),
        VoiceProblem.offline,
      );
    });
  });

  test('alerts read in both languages', () async {
    backend.fixture('/alerts', 'alerts');
    final alerts = await live().read(alertsProvider.future);
    final en = lookupAppLocalizations(AppLanguage.english.locale);
    final hi = lookupAppLocalizations(AppLanguage.hindi.locale);
    expect(alerts.map((a) => a.kind), [
      AlertKind.weather,
      AlertKind.price,
      AlertKind.price,
    ]);
    expect(alerts.first.title(en), 'Heavy rain likely tomorrow');
    expect(alerts.first.title(hi), 'कल भारी बारिश की संभावना');
    expect(alerts.first.body(en), contains('70.5 mm'));
  });

  test('the weather line is in words', () async {
    backend.fixture('/weather', 'weather');
    final now = await live().read(weatherNowProvider.future);
    final en = lookupAppLocalizations(AppLanguage.english.locale);
    final hi = lookupAppLocalizations(AppLanguage.hindi.locale);
    expect(now.words(en, AppLanguage.english), '24°C, cloudy · Bargarh');
    expect(now.words(hi, AppLanguage.hindi), '24°C · बादल · बरगढ़');
  });

  group('where the data comes from', () {
    test('a server with sample data says so', () async {
      backend.fixture('/status', 'status');
      expect(
        await live().read(dataSourceProvider.future),
        DataSource.sampleServer,
      );
    });

    test('a server with its own data', () async {
      backend.json('/status', {'data': 'supabase'});
      expect(
        await live().read(dataSourceProvider.future),
        DataSource.liveServer,
      );
    });

    test('no connection', () async {
      backend.offline = true;
      expect(await live().read(dataSourceProvider.future), DataSource.offline);
    });
  });
}
