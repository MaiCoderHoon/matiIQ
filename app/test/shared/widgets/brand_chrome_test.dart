import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/core/theme/tokens.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/app_icon.dart';
import 'package:bhoomiiq/shared/widgets/app_nav_bar.dart';
import 'package:bhoomiiq/shared/widgets/brand_app_bar.dart';
import 'package:bhoomiiq/shared/widgets/hero_banner.dart';
import 'package:bhoomiiq/shared/widgets/title_band.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A stand-in screen for each tab: the brand app bar, a title band, a banner
/// and the nav bar, which is what every real tab screen is built from.
class _TabScreen extends StatelessWidget {
  const _TabScreen(this.tab);

  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrandAppBar(),
      body: ListView(
        children: [
          TitleBand(
            title: 'Screen ${tab.name}',
            subtitle: 'Get the best price for your crop today',
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: HeroBanner(
              icon: const AppIcon(AppIcons.mandiPrices),
              title: 'Sell now at Bargarh',
              amount: '₹20,900',
              caption: 'after transport',
              semanticsLabel: 'Sell now at Bargarh, 20,900 rupees',
              onTap: () {},
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppNavBar(current: tab),
    );
  }
}

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      for (final tab in AppTab.values)
        GoRoute(path: tab.route, builder: (_, _) => _TabScreen(tab)),
      GoRoute(
        path: AppRoutes.alerts,
        builder: (_, _) => const Scaffold(body: Text('alerts page')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [selectedLanguageProvider.overrideWith((ref) => language)],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          locale:
              (ref.watch(selectedLanguageProvider) ?? AppLanguage.english)
                  .locale,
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
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Value: protects=the four tabs reach their screens and mark the current one; fails_when=a tab routes to the wrong screen or the order changes; why_new=the nav bar is new; seam=GoRouter; no_claim=real Home content
  testWidgets('each tab opens its screen and is marked selected', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Screen home'), findsOneWidget);

    for (final (label, tab) in [
      ('Sell', AppTab.sell),
      ('Village', AppTab.village),
      ('Doctor', AppTab.doctor),
      ('Home', AppTab.home),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Screen ${tab.name}'), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, tab.index);
    }
  });

  // Value: protects=the language button switches every string at once (decision 8A); fails_when=the sheet does not set the language or stays open; why_new=no language sheet existed; seam=selectedLanguageProvider; no_claim=draft languages
  testWidgets('the language sheet switches the app to Hindi and closes', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-button')));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);

    await tester.tap(find.text('हिन्दी').last);
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsNothing);
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('बेचें'), findsOneWidget);
  });

  testWidgets('the bell opens Alerts', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('alerts page'), findsOneWidget);
  });

  // Value: protects=48 dp targets on the new chrome and 56 dp on the banner; fails_when=a style shrinks a control; why_new=new controls; seam=none; no_claim=physical size on device
  testWidgets('chrome controls meet the tap-target sizes', (tester) async {
    await _pump(tester);
    final lang = tester.getSize(find.byKey(const Key('language-button')));
    expect(lang.height, greaterThanOrEqualTo(AppSizes.tapTarget));
    expect(lang.width, greaterThanOrEqualTo(AppSizes.tapTarget));
    final banner = tester.getSize(find.byType(HeroBanner));
    expect(banner.height, greaterThanOrEqualTo(AppSizes.primaryControl));
    for (final element in find.byType(NavigationDestination).evaluate()) {
      expect(
        tester.getSize(find.byWidget(element.widget)).height,
        greaterThanOrEqualTo(AppSizes.primaryControl),
      );
    }
  });

  for (final language in AppLanguage.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
        'the chrome lays out at ${scale}x text in ${language.englishName}',
        (tester) async {
          await _pump(tester, language: language, textScale: scale);
          expect(tester.takeException(), isNull);
          expect(find.byType(TitleBand), findsOneWidget);
          expect(find.byType(NavigationBar), findsOneWidget);
        },
      );
    }
  }

  testWidgets('the banner reads as one sentence', (tester) async {
    await _pump(tester);
    expect(
      find.bySemanticsLabel('Sell now at Bargarh, 20,900 rupees'),
      findsOneWidget,
    );
  });
}
