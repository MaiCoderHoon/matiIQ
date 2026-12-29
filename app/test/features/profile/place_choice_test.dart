import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/places.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/profile/profile_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('a farmer picks a state, then a district in it', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.hindi),
        indiaPlacesProvider.overrideWith(
          (ref) => IndiaPlaces({
            'Odisha': {'Bargarh': (latitude: 21.3, longitude: 83.6)},
            'Punjab': {
              'Ludhiana': (latitude: 30.9, longitude: 75.8),
              'Moga': (latitude: 30.8, longitude: 75.2),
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
          locale: const Locale('hi'),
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
    final l10n = lookupAppLocalizations(const Locale('hi'));
    await tester.enterText(find.byKey(const Key('profile-name')), 'Asha');

    // Without a state, the district field asks for the state first.
    await tester.tap(find.byKey(const Key('profile-district')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-search')), 'punj');
    await tester.pumpAndSettle();
    expect(find.text('ओडिशा'), findsNothing);
    await tester.tap(find.text('पंजाब'));
    await tester.pumpAndSettle();

    // Leaving the list of districts is not a way to save only a state.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.profileDistrictError), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-district')));
    await tester.pumpAndSettle();
    expect(find.text('Bargarh'), findsNothing);
    await tester.tap(find.text('Ludhiana'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();
    expect(container.read(farmerPlaceProvider), (
      state: 'Punjab',
      district: 'Ludhiana',
    ));
  });
}
