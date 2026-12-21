import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/live_prices/live_prices.dart';
import 'package:bhoomiiq/features/live_prices/live_prices_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';

Future<void> _pump(WidgetTester tester, FakeBackend? backend) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
        apiClientProvider.overrideWithValue(backend?.client),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLanguage.english.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LivePricesScreen(),
      ),
    ),
  );
}

void main() {
  test('a price reads the backend fields and keeps missing prices null', () {
    final price = LivePrice.fromJson({
      'market': 'Bargarh',
      'commodity': 'Maize',
      'modalPrice': 2100,
      'minPrice': null,
    });
    expect(price.modalPrice, 2100);
    expect(price.minPrice, isNull);
    expect(price.district, '');
  });

  testWidgets('shows market, commodity and min, usual and max price', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..json('/mandis/live', {
        'total': 1,
        'prices': [
          {
            'state': 'Odisha',
            'district': 'Bargarh',
            'market': 'Bargarh',
            'commodity': 'Paddy(Common)',
            'variety': 'Common',
            'arrivalDate': '21/12/2026',
            'minPrice': 2000,
            'maxPrice': 2200,
            'modalPrice': 2100,
          },
        ],
      });
    await _pump(tester, backend);
    await tester.pumpAndSettle();

    expect(find.text('Today\'s mandi prices'), findsWidgets);
    expect(find.text('Paddy(Common)'), findsWidgets);
    expect(
      find.textContaining('Bargarh · Bargarh · 21/12/2026'),
      findsOneWidget,
    );
    expect(find.text('₹2,000'), findsOneWidget);
    expect(find.text('₹2,100'), findsOneWidget);
    expect(find.text('₹2,200'), findsOneWidget);
    expect(backend.requests.single.queryParameters['state'], 'Odisha');
  });

  testWidgets('picking a crop asks for that commodity', (tester) async {
    final backend = FakeBackend()
      ..json('/mandis/live', {'total': 0, 'prices': []});
    await _pump(tester, backend);
    await tester.pumpAndSettle();
    expect(find.text('No prices today for this crop.'), findsOneWidget);

    await tester.tap(find.text('Wheat'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.queryParameters['commodity'], 'Wheat');
  });

  testWidgets('shows an error with retry when the server fails', (
    tester,
  ) async {
    final backend = FakeBackend()..json('/mandis/live', {}, status: 502);
    await _pump(tester, backend);
    await tester.pumpAndSettle();
    expect(find.text('Prices could not be loaded.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('demo mode, with no backend, shows the error state', (
    tester,
  ) async {
    await _pump(tester, null);
    await tester.pumpAndSettle();
    expect(find.text('Prices could not be loaded.'), findsOneWidget);
  });
}
