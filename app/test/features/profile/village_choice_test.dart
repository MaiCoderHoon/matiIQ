import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/places.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/saved_farmer.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/profile/profile_screen.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_backend.dart';

const _farmer = FarmerProfile(
  name: 'Asha',
  village: 'Attabira',
  villageCode: 380893,
  district: 'Bargarh',
  state: 'Odisha',
  landAcres: null,
  crops: {},
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  const village = Key('profile-village');
  const search = Key('village-search');
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend()
      ..json('/villages', [
        {'code': 1, 'name': 'Kendubahal', 'block': 'Bheden'},
        {'code': 2, 'name': 'Bahal', 'block': 'Sohela'},
        {'code': 3, 'name': 'Bahal', 'block': 'Padampur'},
      ]);
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    FarmerProfile? profile,
  }) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(backend.client),
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
        farmerProfileProvider.overrideWith((ref) => profile),
        indiaPlacesProvider.overrideWith(
          (ref) => IndiaPlaces({
            'Odisha': {
              'Bargarh': (latitude: 21.3, longitude: 83.6),
              'Puri': (latitude: 19.8, longitude: 85.8),
            },
          }),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const ProfileScreen()),
              GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
            ],
          ),
        ),
      ),
    );
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a farmer picks a listed village after the state and district', (
    tester,
  ) async {
    final container = await open(tester);
    await tester.enterText(find.byKey(const Key('profile-name')), 'Asha');
    await tap(tester, find.byKey(village));
    await tap(tester, find.text('Odisha'));
    await tap(tester, find.text('Bargarh'));
    expect(backend.requests.single.queryParameters, {
      'state': 'Odisha',
      'district': 'Bargarh',
    });

    await tester.enterText(find.byKey(search), 'bahal');
    await tester.pumpAndSettle();
    // Names that start with the letters come first, told apart by block.
    expect(
      tester.getTopLeft(find.text('Padampur')).dy,
      lessThan(tester.getTopLeft(find.text('Kendubahal')).dy),
    );
    expect(find.byKey(const Key('village-typed')), findsNothing);
    await tap(tester, find.text('Padampur'));
    expect(find.text(l10n.villageNotVerified), findsNothing);

    await tap(tester, find.byKey(const Key('profile-save')));
    final saved = container.read(farmerProfileProvider)!;
    expect((saved.village, saved.villageCode), ('Bahal', 3));
  });

  testWidgets('a name that is not listed is kept and marked', (tester) async {
    final container = await open(tester, profile: _farmer);
    await tap(tester, find.byKey(village));
    await tester.enterText(find.byKey(search), ' New  Basti ');
    await tester.pumpAndSettle();
    expect(find.text(l10n.profileSearchEmpty), findsOneWidget);
    await tap(tester, find.text(l10n.villageUseTyped('New Basti')));
    expect(find.text(l10n.villageNotVerified), findsOneWidget);
    await tap(tester, find.byKey(const Key('profile-save')));
    final saved = container.read(farmerProfileProvider)!;
    expect((saved.village, saved.villageCode), ('New Basti', null));
  });

  testWidgets('without the list a farmer can still type a village', (
    tester,
  ) async {
    backend.offline = true;
    await open(tester, profile: _farmer);
    await tap(tester, find.byKey(village));
    expect(find.text(l10n.villageListMissing), findsOneWidget);
    await tester.enterText(find.byKey(search), 'Attabira');
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('village-typed')));
    expect(find.text(l10n.villageNotVerified), findsOneWidget);
  });

  testWidgets('another district empties the village, the same one does not', (
    tester,
  ) async {
    await open(tester, profile: _farmer);
    await tap(tester, find.byKey(const Key('profile-district')));
    await tap(tester, find.text('Bargarh'));
    expect(find.text('Attabira'), findsOneWidget);
    await tap(tester, find.byKey(const Key('profile-district')));
    await tap(tester, find.text('Puri'));
    expect(find.text('Attabira'), findsNothing);
  });

  test('the village number is there after a restart', () {
    final store = MemoryKeyValueStore();
    ProviderContainer start() {
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      keepFarmer(container);
      return container;
    }

    start().read(farmerProfileProvider.notifier).state = _farmer;
    expect(start().read(farmerProfileProvider)!.villageCode, 380893);
  });

  test('a new pool is sent with the village of the farmer', () async {
    backend.json('/pools', {
      'id': 'p',
      'crop': 'paddy',
      'villageNames': {'english': 'Attabira'},
      'villageUnverified': true,
      'targetKg': 10000,
      'buyerCount': 0,
      'distanceKm': 0,
      'members': <Object>[],
    });
    final pool = await ApiPoolRepository(
      backend.client,
      farmer: () => _farmer,
    ).create(Crop.paddy, quantityKg: 100);
    expect(backend.requests.single.data, {
      'crop': 'paddy',
      'quantityKg': 100,
      'villageName': 'Attabira',
      'villageCode': 380893,
    });
    expect(pool.villageUnverified, isTrue);
    expect(poolFromJson({...poolToJson(pool)}).villageUnverified, isTrue);
  });
}
