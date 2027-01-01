import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/schemes/scheme_detail_screen.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/schemes/scheme_widgets.dart';
import 'package:bhoomiiq/features/schemes/schemes_screen.dart';
import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_crop_name.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/screen.dart';
import '../chat/fakes.dart' show FakeAnswerPlayer;
import 'fakes.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// Pumps the finder with the scripted catalogue, or with [repository]. A tall
/// phone by default so every card is built; the large-text tests use a small
/// one and scroll.
Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  Locale? locale,
  double textScale = 1,
  Size size = const Size(400, 2600),
  SchemeRepository? repository,
  FarmerProfile? profile,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        schemeRepositoryProvider.overrideWithValue(
          repository ?? const ScriptedSchemeRepository(delay: Duration.zero),
        ),
        farmerProfileProvider.overrideWith((ref) => profile),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale ?? language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const SchemesScreen(),
      ),
    ),
  );
  await (settle ? tester.pumpAndSettle() : tester.pump());
}

/// Pumps the whole app on the finder, to follow a card into its detail view.
Future<void> _pumpApp(
  WidgetTester tester, {
  required AppLanguage language,
  SchemeRepository? repository,
}) async {
  tester.view.physicalSize = const Size(400, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        schemeRepositoryProvider.overrideWithValue(
          repository ?? const ScriptedSchemeRepository(delay: Duration.zero),
        ),
        // The real player needs a platform plugin that tests do not have.
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(routerProvider),
          locale: language.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: resolveAppLocale,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(AppRoutes.schemes);
  await tester.pumpAndSettle();
}

FarmerProfile _profile(double acres) => FarmerProfile(
  name: 'Test',
  village: 'Test',
  district: 'Bargarh',
  landAcres: acres,
  crops: const {},
);

Finder _pill(String label) => find.widgetWithText(InkWell, label);

Future<void> _pick(WidgetTester tester, String label) async {
  await tapVisible(tester, _pill(label));
  await tester.pumpAndSettle();
}

/// Opens the list of states and picks the one shown as [label].
Future<void> _pickState(WidgetTester tester, String label) async {
  await tapVisible(tester, find.byKey(SchemesKeys.state));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('place-search')), label);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, label));
  await tester.pumpAndSettle();
}

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('opens on Odisha and paddy with the schemes that fit', (
        tester,
      ) async {
        await _pump(tester, language: language);

        expect(find.text(l10n.schemesTitle), findsOneWidget);
        expect(find.text(l10n.schemesStateLabel), findsOneWidget);
        expect(find.text(l10n.schemesCropLabel), findsOneWidget);
        // The other states are in the list that opens from this one.
        expect(find.text(l10n.stateOdisha), findsOneWidget);
        expect(find.text(l10n.stateWestBengal), findsNothing);
        expect(find.text(l10n.cropGroundnut), findsOneWidget);

        expect(find.text(l10n.schemesResultTitle), findsOneWidget);
        for (final name in [
          l10n.schemePmKisanName,
          l10n.schemePmfbyName,
          l10n.schemeKccName,
          l10n.schemeSoilCardName,
          l10n.schemeKaliaName,
        ]) {
          expect(find.text(name), findsOneWidget);
        }
        // A scheme for oilseeds only does not show for paddy.
        expect(find.text(l10n.schemeOilseedsName), findsNothing);
      });

      testWidgets('picking a state and a crop changes the list', (
        tester,
      ) async {
        await _pump(tester, language: language);

        await _pickState(tester, l10n.stateTelangana);
        expect(find.text(l10n.schemeKaliaName), findsNothing);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);

        await _pick(tester, l10n.cropGroundnut);
        expect(find.text(l10n.schemeOilseedsName), findsOneWidget);

        await _pickState(tester, l10n.stateOdisha);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
        expect(find.text(l10n.schemeOilseedsName), findsOneWidget);
      });

      testWidgets('each card shows the benefit above the name', (tester) async {
        await _pump(tester, language: language);

        for (final (name, benefit) in [
          (l10n.schemePmKisanName, l10n.schemePmKisanBenefit),
          (l10n.schemeKaliaName, l10n.schemeKaliaBenefit),
        ]) {
          final benefitTop = tester.getTopLeft(find.text(benefit)).dy;
          final nameTop = tester.getTopLeft(find.text(name)).dy;
          expect(benefitTop, lessThan(nameTop), reason: name);
        }
      });

      testWidgets('each card is announced as one button', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, language: language);

        expect(
          tester.getSemantics(find.byType(SchemeSurface).first),
          isSemantics(isButton: true, hasTapAction: true),
        );
        handle.dispose();
      });

      testWidgets('says the data is demo', (tester) async {
        await _pump(tester, language: language);

        expect(find.text(l10n.schemesResultHint), findsOneWidget);
      });

      testWidgets('offers three land sizes, with not sure chosen at first', (
        tester,
      ) async {
        await _pump(tester, language: language);

        expect(find.text(l10n.schemesLandLabel), findsOneWidget);
        expect(find.text(l10n.schemesLandSmall('2', '5')), findsOneWidget);
        expect(find.text(l10n.schemesLandLarge('2')), findsOneWidget);
        expect(find.text(l10n.schemesLandNotSure), findsOneWidget);
        // No profile land: no note, and nothing is ruled out for land.
        expect(find.text(l10n.schemesLandKnown('10')), findsNothing);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
        // The chosen pill carries a tick.
        expect(
          find.descendant(
            of: _pill(l10n.schemesLandNotSure),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );
      });

      testWidgets('picking more land drops the small-farm scheme', (
        tester,
      ) async {
        await _pump(tester, language: language);

        await _pick(tester, l10n.schemesLandLarge('2'));
        expect(find.text(l10n.schemeKaliaName), findsNothing);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);

        await _pick(tester, l10n.schemesLandSmall('2', '5'));
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);

        await _pick(tester, l10n.schemesLandLarge('2'));
        await _pick(tester, l10n.schemesLandNotSure);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
      });

      testWidgets('a profile starts on its land size, and a pick wins', (
        tester,
      ) async {
        await _pump(tester, language: language, profile: _profile(10));
        expect(
          find.descendant(
            of: _pill(l10n.schemesLandLarge('2')),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.schemesLandKnown('10')), findsOneWidget);

        await _pick(tester, l10n.schemesLandSmall('2', '5'));

        // The farmer's pick replaces the profile, and the note goes.
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
        expect(find.text(l10n.schemesLandKnown('10')), findsNothing);
      });

      testWidgets('a profile with too much land drops the small-farm scheme', (
        tester,
      ) async {
        // 10 acres is about 4 hectares, over the 2 hectares KALIA allows.
        await _pump(tester, language: language, profile: _profile(10));

        expect(find.text(l10n.schemesLandKnown('10')), findsOneWidget);
        expect(find.text(l10n.schemeKaliaName), findsNothing);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);
      });

      testWidgets('a profile with little land keeps it', (tester) async {
        await _pump(tester, language: language, profile: _profile(2.5));

        expect(find.text(l10n.schemesLandKnown('2.5')), findsOneWidget);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
      });

      testWidgets('an empty catalogue says no schemes are listed', (
        tester,
      ) async {
        await _pump(
          tester,
          language: language,
          repository: FakeSchemeRepository(),
        );

        expect(find.text(l10n.schemesEmpty), findsOneWidget);
        expect(find.text(l10n.schemesNoMatch), findsNothing);
        expect(find.text(l10n.schemesResultTitle), findsNothing);
      });

      testWidgets('a pick nothing fits says so, and another pick recovers', (
        tester,
      ) async {
        await _pump(
          tester,
          language: language,
          repository: FakeSchemeRepository(const [
            Scheme(id: SchemeId.kalia, states: {IndiaState.odisha}),
          ]),
        );
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);

        await _pickState(tester, l10n.stateMaharashtra);
        expect(find.text(l10n.schemesNoMatch), findsOneWidget);
        expect(find.text(l10n.schemesEmpty), findsNothing);
        expect(find.text(l10n.schemeKaliaName), findsNothing);
        // The pickers stay, so the farmer can try another state.
        expect(find.byKey(SchemesKeys.state), findsOneWidget);

        await _pickState(tester, l10n.stateOdisha);
        expect(find.text(l10n.schemesNoMatch), findsNothing);
        expect(find.text(l10n.schemeKaliaName), findsOneWidget);
      });

      testWidgets('shows loading, then the list', (tester) async {
        final repository = FakeSchemeRepository(const [
          Scheme(id: SchemeId.pmKisan),
        ])..hold = true;
        await _pump(
          tester,
          language: language,
          repository: repository,
          settle: false,
        );

        expect(find.text(l10n.schemesLoading), findsOneWidget);
        expect(find.byType(SchemeSurface), findsNothing);

        repository.release();
        await tester.pumpAndSettle();
        expect(find.text(l10n.schemesLoading), findsNothing);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);
      });

      testWidgets('an error offers a retry that reads again', (tester) async {
        final repository = FakeSchemeRepository(const [
          Scheme(id: SchemeId.pmKisan),
        ])..fail = true;
        await _pump(tester, language: language, repository: repository);

        expect(find.text(l10n.schemesError), findsOneWidget);
        expect(find.text(l10n.schemesNoMatch), findsNothing);

        repository.fail = false;
        await tapVisible(tester, find.text(l10n.retry));
        await tester.pumpAndSettle();

        expect(find.text(l10n.schemesError), findsNothing);
        expect(find.text(l10n.schemePmKisanName), findsOneWidget);
        expect(repository.reads, 2);
      });

      // Value: protects=Scheme Finder has a voice path that types the question into the chat; fails_when=the button is missing or types another question; why_new=the Ask by voice button is new; seam=none; no_claim=the assistant's answer (see the voice assistant tests)
      testWidgets('Ask by voice opens the chat with the schemes question', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);

        await tapVisible(tester, find.byKey(SchemesKeys.askByVoice));
        await tester.pumpAndSettle();

        expect(find.byType(ChatScreen), findsOneWidget);
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, l10n.schemesAskQuestion);
      });

      testWidgets('only PM-KISAN, which has an answer, offers Ask by voice', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final router = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        ).read(routerProvider);

        router.go(AppRoutes.schemeDetail(SchemeId.kalia));
        await tester.pumpAndSettle();
        expect(find.byKey(SchemeDetailKeys.askByVoice), findsNothing);

        router.go(AppRoutes.schemeDetail(SchemeId.pmKisan));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byKey(SchemeDetailKeys.askByVoice));
        await tester.pumpAndSettle();

        expect(find.byType(ChatScreen), findsOneWidget);
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, l10n.schemePmKisanAskQuestion);
      });

      testWidgets('a card opens the detail view, and Back returns', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);

        // The finder first.
        expect(find.text(l10n.schemesResultTitle), findsOneWidget);

        await tapVisible(tester, find.text(l10n.schemeKaliaName));
        await tester.pumpAndSettle();

        expect(find.text(l10n.schemeDetailBenefit), findsOneWidget);
        expect(find.text(l10n.schemeKaliaApply), findsOneWidget);
        expect(find.text(l10n.schemesResultTitle), findsNothing);

        // Not tester.pageBack(): it looks the button up by the English tooltip.
        ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        ).read(routerProvider).pop();
        await tester.pumpAndSettle();
        expect(find.text(l10n.schemesResultTitle), findsOneWidget);
      });

      for (final scale in [1.0, 2.0]) {
        testWidgets('at $scale x text nothing overflows', (tester) async {
          await _pump(
            tester,
            language: language,
            textScale: scale,
            size: const Size(360, 640),
            profile: _profile(1),
          );
          expect(tester.takeException(), isNull, reason: 'the first screen');

          await _pick(tester, l10n.cropGroundnut);
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -400),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'scroll $i');
          }
          expect(find.text(l10n.schemeOilseedsName), findsOneWidget);
        });
      }

      testWidgets('the pills and cards are at least 56 dp tall', (
        tester,
      ) async {
        await _pump(tester, language: language);

        expect(
          tester.getSize(find.byKey(SchemesKeys.state)).height,
          greaterThanOrEqualTo(56),
        );
        for (final label in [
          l10n.cropPaddy,
          l10n.cropMoong,
          l10n.schemesLandNotSure,
          l10n.schemesLandSmall('2', '5'),
          l10n.schemesLandLarge('2'),
        ]) {
          expect(
            tester.getSize(_pill(label)).height,
            greaterThanOrEqualTo(56),
            reason: label,
          );
        }
        final cards = find.byType(SchemeSurface);
        expect(cards, findsWidgets);
        for (final card in cards.evaluate()) {
          expect(
            tester.getSize(find.byElementPredicate((e) => e == card)).height,
            greaterThanOrEqualTo(56),
          );
        }
      });
    });
  }

  testWidgets('a language the app has no strings for shows English', (
    tester,
  ) async {
    await _pump(tester, locale: const Locale('ta'));
    final en = _l10n(AppLanguage.english);

    expect(find.text(en.schemesTitle), findsOneWidget);
    expect(find.text(en.stateOdisha), findsOneWidget);
    expect(find.text(en.cropPaddy), findsOneWidget);
    expect(find.text(en.schemeKaliaName), findsOneWidget);
    expect(find.text(en.schemesSeeDetails), findsWidgets);
  });

  testWidgets('every crop and state can be picked without an error', (
    tester,
  ) async {
    await _pump(tester);
    final en = _l10n(AppLanguage.english);

    for (final state in [
      en.stateWestBengal,
      en.stateTelangana,
      en.stateMaharashtra,
      en.stateOdisha,
    ]) {
      await _pickState(tester, state);
      expect(tester.takeException(), isNull, reason: state);
    }
    for (final crop in SoilCrop.values) {
      await _pick(tester, soilCropName(en, crop));
      expect(tester.takeException(), isNull, reason: crop.name);
      // Every pick still shows the schemes open to all crops.
      expect(find.text(en.schemePmKisanName), findsOneWidget);
    }
  });
}
