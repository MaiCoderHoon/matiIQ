import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/profile/profile_screen.dart';
import 'package:bhoomiiq/features/settings/settings_screen.dart';
import 'package:bhoomiiq/features/sign_in/sign_in_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/screen.dart';
import '../chat/fakes.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// Opens the real app at [location] with [language] already chosen.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  String location, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
  FarmerProfile? profile,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      selectedLanguageProvider.overrideWith((ref) => language),
      farmerProfileProvider.overrideWith((ref) => profile),
      answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
    ],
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
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  router.go(location);
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tapVisible(tester, finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  // Close the keyboard, as a farmer would.
  FocusManager.instance.primaryFocus?.unfocus();
  // Typing scrolls the field into view with an animation; let it finish.
  await tester.pumpAndSettle();
}

void main() {
  for (final language in [AppLanguage.hindi, AppLanguage.english]) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('the welcome pages step through to sign in', (tester) async {
        await _pump(tester, AppRoutes.welcome, language: language);

        expect(find.text(l10n.welcomeSpeakTitle), findsOneWidget);
        await _tap(tester, find.text(l10n.welcomeNext));
        expect(find.text(l10n.welcomeSellTitle), findsOneWidget);
        await _tap(tester, find.text(l10n.welcomeNext));
        expect(find.text(l10n.welcomePoolTitle), findsOneWidget);
        // The last page has no Skip; its button starts the app.
        expect(find.text(l10n.welcomeSkip), findsNothing);
        await _tap(tester, find.text(l10n.welcomeStart));

        expect(find.byType(SignInScreen), findsOneWidget);
      });

      testWidgets('sign in checks the number and the demo code', (
        tester,
      ) async {
        final container = await _pump(
          tester,
          AppRoutes.signIn,
          language: language,
        );

        await _enter(tester, 'sign-in-phone', '98765');
        await _tap(tester, find.text(l10n.signInSendCode));
        expect(find.text(l10n.signInPhoneError), findsOneWidget);

        await _enter(tester, 'sign-in-phone', '9876543210');
        await _tap(tester, find.text(l10n.signInSendCode));
        expect(find.text(l10n.signInCodeSent('9876543210')), findsOneWidget);
        expect(find.text(l10n.signInDemoHint), findsOneWidget);

        await _enter(tester, 'sign-in-code', '1111');
        await _tap(tester, find.text(l10n.signInVerify));
        expect(find.text(l10n.signInCodeError), findsOneWidget);

        await _enter(tester, 'sign-in-code', demoSignInCode);
        await _tap(tester, find.text(l10n.signInVerify));

        expect(container.read(signedInPhoneProvider), '9876543210');
        expect(find.byType(ProfileScreen), findsOneWidget);
      });

      testWidgets('the profile needs a name, then greets the farmer on Home', (
        tester,
      ) async {
        final container = await _pump(
          tester,
          AppRoutes.profile,
          language: language,
        );

        await _tap(tester, find.byKey(const Key('profile-save')));
        expect(find.text(l10n.profileNameError), findsOneWidget);

        await _enter(tester, 'profile-name', 'Ramesh');
        await _enter(tester, 'profile-village', 'Attabira');
        await _enter(tester, 'profile-land', '2.5');
        await _tap(tester, find.text(l10n.cropPaddy));
        await _tap(tester, find.text(l10n.cropMaize));
        await _tap(tester, find.byKey(const Key('profile-save')));

        final profile = container.read(farmerProfileProvider)!;
        expect(profile.name, 'Ramesh');
        expect(profile.village, 'Attabira');
        expect(profile.landAcres, 2.5);
        expect(profile.crops, {'paddy', 'maize'});
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text(l10n.homeGreetingName('Ramesh')), findsOneWidget);
      });

      testWidgets('settings shows the profile and opens it to edit', (
        tester,
      ) async {
        await _pump(
          tester,
          AppRoutes.home,
          language: language,
          profile: const FarmerProfile(
            name: 'Ramesh',
            village: 'Attabira',
            district: 'Bargarh',
            landAcres: 2,
            crops: {'paddy'},
          ),
        );

        await _tap(tester, find.byKey(const Key('settings-button')));
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('Ramesh, Attabira'), findsOneWidget);
        expect(find.text(l10n.settingsGuest), findsOneWidget);
        expect(find.text(l10n.settingsDemoBody), findsOneWidget);

        await _tap(tester, find.byKey(const Key('settings-profile')));
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.text('Attabira'), findsOneWidget, reason: 'prefilled');
        expect(find.text('2'), findsOneWidget, reason: 'whole acres');

        // Saving from Settings goes back there, not to Home.
        await _tap(tester, find.byKey(const Key('profile-save')));
        expect(find.byType(SettingsScreen), findsOneWidget);
      });

      testWidgets('settings signs in and out', (tester) async {
        final container = await _pump(
          tester,
          AppRoutes.settings,
          language: language,
        );

        await _tap(tester, find.text(l10n.settingsSignIn));
        expect(find.byType(SignInScreen), findsOneWidget);
        await _enter(tester, 'sign-in-phone', '9876543210');
        await _tap(tester, find.text(l10n.signInSendCode));
        await _enter(tester, 'sign-in-code', demoSignInCode);
        await _tap(tester, find.text(l10n.signInVerify));

        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('+91 9876543210'), findsOneWidget);

        await _tap(tester, find.text(l10n.settingsSignOut));
        expect(container.read(signedInPhoneProvider), isNull);
        expect(find.text(l10n.settingsGuest), findsOneWidget);
      });

      for (final location in [
        AppRoutes.welcome,
        AppRoutes.signIn,
        AppRoutes.profile,
        AppRoutes.settings,
      ]) {
        testWidgets('$location at 2.0 x text does not overflow', (
          tester,
        ) async {
          await _pump(tester, location, language: language, textScale: 2);
          expect(tester.takeException(), isNull);
          final scrollable = find.byType(Scrollable);
          if (scrollable.evaluate().isNotEmpty) {
            await tester.drag(scrollable.last, const Offset(0, -4000));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('first-run buttons are at least 56 dp tall', (tester) async {
    await _pump(tester, AppRoutes.welcome);
    expect(
      tester.getSize(find.byKey(const Key('welcome-next'))).height,
      greaterThanOrEqualTo(56),
    );

    await _tap(tester, find.byKey(const Key('welcome-skip')));
    for (final key in ['sign-in-guest', 'sign-in-phone']) {
      final finder = find.byKey(Key(key));
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getSize(finder).height,
        greaterThanOrEqualTo(56),
        reason: key,
      );
    }

    await _tap(tester, find.byKey(const Key('sign-in-guest')));
    for (final key in ['profile-name', 'profile-save', 'profile-skip']) {
      final finder = find.byKey(Key(key));
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getSize(finder).height,
        greaterThanOrEqualTo(56),
        reason: key,
      );
    }
  });
}
