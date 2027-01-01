import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/motion/entrance.dart';
import 'package:bhoomiiq/shared/motion/looping.dart';
import 'package:bhoomiiq/shared/motion/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _still(Widget child, {required bool reduced}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(textDirection: TextDirection.ltr, child: child),
);

void main() {
  // The test config turns loops off; these tests are about the loops.
  setUp(() => Motion.ambient = true);
  tearDown(() => Motion.ambient = false);

  testWidgets('a loop runs, and holds still under reduced motion', (
    tester,
  ) async {
    var seen = 0.0;
    final loop = Looping(
      period: const Duration(seconds: 1),
      rest: 0.25,
      builder: (context, t, _) {
        seen = t;
        return const SizedBox();
      },
    );

    await tester.pumpWidget(_still(loop, reduced: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(seen, closeTo(0.5, 0.05));

    await tester.pumpWidget(_still(loop, reduced: true));
    await tester.pumpAndSettle();
    expect(seen, 0.25);
  });

  testWidgets('an entrance is skipped under reduced motion', (tester) async {
    await tester.pumpWidget(
      _still(const Entrance(order: 5, child: SizedBox()), reduced: true),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });

  for (final language in AppLanguage.values) {
    testWidgets('onboarding plays and fits at 2x text in ${language.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [selectedLanguageProvider.overrideWith((ref) => language)],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
            locale: language.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ),
      );

      // Overflow and paint errors fail the test on their own.
      router.go(AppRoutes.language);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      router.go(AppRoutes.welcome);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final l10n = lookupAppLocalizations(language.locale);
      for (final title in [
        l10n.welcomeSpeakTitle,
        l10n.welcomeSellTitle,
        l10n.welcomePoolTitle,
      ]) {
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.byKey(const Key('welcome-next')));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
    });
  }
}
