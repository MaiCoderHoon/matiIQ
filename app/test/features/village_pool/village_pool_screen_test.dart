import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/sell_smart/sell_smart_screen.dart'
    show sellPoolCropKey;
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:bhoomiiq/features/village_pool/village_pool_screen.dart';
import 'package:bhoomiiq/features/welcome/welcome_scenes.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/home.dart';
import 'package:go_router/go_router.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// A repository that fails to load the first time and works after that.
class _FlakyRepository extends ScriptedPoolRepository {
  bool failed = false;

  @override
  Future<List<Pool>> pools() {
    if (!failed) {
      failed = true;
      return Future.error(StateError('offline'));
    }
    return super.pools();
  }
}

/// The text scale of the app under test. Changed after the pool is open, so
/// Home (which overflows at 200% and is not under test) is never laid out at
/// that scale.
final _textScale = ValueNotifier<double>(1);

/// The real app router on Home, with the scripted pools. Tall, so the whole
/// lazy list is built.
Future<void> _pumpApp(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  PoolRepository? repository,
  Size size = const Size(400, 2400),
  Locale? locale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  _textScale.value = 1;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (repository != null)
          poolRepositoryProvider.overrideWithValue(repository),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(routerProvider),
          locale: locale ?? language.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: resolveAppLocale,
          builder: (context, child) => ValueListenableBuilder<double>(
            valueListenable: _textScale,
            builder: (context, scale, _) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(MaterialApp)),
).read(routerProvider);

/// Opens Village Pool from the Home tile, as a farmer does.
Future<void> _openPools(WidgetTester tester) async {
  await tapOnHome(tester, HomeKeys.villagePool);
}

/// Switches the list to the pools in nearby villages.
Future<void> _showNearby(WidgetTester tester) async {
  await tester.tap(find.byKey(PoolKeys.nearbyTab));
  await tester.pumpAndSettle();
}

/// The list card whose title is [title].
Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(Card)).first;

/// The join button of [card]: the one filled button in it.
Finder _joinButton(Finder card) => find.descendant(
  of: card,
  matching: find.byWidgetPredicate((w) => w is FilledButton),
);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<FilledButton>(button).onPressed != null;

String _title(AppLocalizations l10n, String crop, String village) =>
    l10n.poolCardTitle(crop, village);

/// The seeded pools as the list names them, per language.
const _villages = {
  AppLanguage.english: {
    'bheden': 'Bheden',
    'sohela': 'Sohela',
    'bijepur': 'Bijepur',
    'attabira': 'Attabira',
    'bhatli': 'Bhatli',
  },
  AppLanguage.hindi: {
    'bheden': 'भेडेन',
    'sohela': 'सोहेला',
    'bijepur': 'बिजेपुर',
    'attabira': 'अटाबिरा',
    'bhatli': 'भटली',
  },
};

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);
      final village = _villages[language]!;
      final bheden = _title(l10n, l10n.cropPaddy, village['bheden']!);
      final bijepur = _title(l10n, l10n.cropWheat, village['bijepur']!);
      final attabira = _title(l10n, l10n.cropPaddy, village['attabira']!);
      final bhatli = _title(l10n, l10n.cropMaize, village['bhatli']!);

      // Value: protects=the list a farmer sees from the Home tile, in their language; fails_when=a pool, its progress or its offer is missing or shown in the other language; why_new=the screen was a coming-soon stub; seam=none; no_claim=real village data (scripted)
      testWidgets('lists the open pools with progress and the buyer offer', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        expect(find.text(l10n.poolTitle), findsWidgets);
        expect(find.text(l10n.poolIntro), findsOneWidget);
        // My village opens first, with only the farmer's own village.
        expect(find.text(bheden), findsOneWidget);
        expect(find.text(bijepur), findsNothing);

        final card = _card(bheden);
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolProgress(6400, 10000)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolPercentFull(64)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolOfferPerKg('₹21.50')),
          ),
          findsOneWidget,
        );

        await _showNearby(tester);
        for (final title in [bijepur, attabira, bhatli]) {
          expect(find.text(title), findsOneWidget);
        }
        expect(find.text(bheden), findsNothing);
        expect(find.text(l10n.poolDistance(6)), findsOneWidget);
      });

      testWidgets('says so when no buyer has made an offer', (tester) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);
        await _showNearby(tester);

        expect(
          find.descendant(
            of: _card(bijepur),
            matching: find.text(l10n.poolNoOffer),
          ),
          findsOneWidget,
        );
      });

      // Value: protects=the join action adds the farmer's lot and the card shows it; fails_when=the tap does nothing, the total does not move or the button stays pressable; why_new=no join existed on screen; seam=none; no_claim=a real backend write (in-memory)
      testWidgets(
        'Join pool adds 200 kg, shows it and cannot be pressed again',
        (tester) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);

          final button = _joinButton(_card(bheden));
          expect(
            find.descendant(
              of: _card(bheden),
              matching: find.text(l10n.poolJoin),
            ),
            findsOneWidget,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolJoinedSnack(200)), findsOneWidget);
          final card = _card(bheden);
          expect(
            find.descendant(
              of: card,
              matching: find.text(l10n.poolProgress(6600, 10000)),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: card,
              matching: find.text(l10n.poolJoinedLabel),
            ),
            findsOneWidget,
          );
          expect(_enabled(tester, _joinButton(card)), isFalse);
        },
      );

      testWidgets('a join that fills the truck shows the pool as full', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);
        await _showNearby(tester);

        await tester.tap(_joinButton(_card(attabira)));
        await tester.pumpAndSettle();

        final card = _card(attabira);
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolPercentFull(100)),
          ),
          findsOneWidget,
        );
        // This farmer is in it, so the card says Joined, not Pool full.
        expect(
          find.descendant(of: card, matching: find.text(l10n.poolJoinedLabel)),
          findsOneWidget,
        );
      });

      // Value: protects=a full pool cannot be joined and says why in words; fails_when=the button is pressable or labelled Join pool on a full truck; why_new=full state not shown before; seam=none; no_claim=none beyond protects
      testWidgets('a full pool says so and cannot be joined', (tester) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);
        await _showNearby(tester);

        final card = _card(bhatli);
        expect(
          find.descendant(of: card, matching: find.text(l10n.poolFullLabel)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(l10n.poolJoin)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolPercentFull(100)),
          ),
          findsOneWidget,
        );
        expect(_enabled(tester, _joinButton(card)), isFalse);
      });

      testWidgets('shows the empty state when there are no pools', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          language: language,
          repository: ScriptedPoolRepository(pools: []),
        );
        await _openPools(tester);

        expect(find.text(l10n.poolsEmptyTitle), findsOneWidget);
        expect(find.text(l10n.poolsEmptyHint), findsOneWidget);
        expect(find.byType(WelcomeSceneView), findsOneWidget);
        expect(find.byType(Card), findsNothing);
      });

      testWidgets('shows an error with Retry, and Retry loads the pools', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          language: language,
          repository: _FlakyRepository(),
        );
        await _openPools(tester);

        expect(find.text(l10n.poolsError), findsOneWidget);
        await tester.tap(find.text(l10n.retry));
        await tester.pumpAndSettle();

        expect(find.text(l10n.poolsError), findsNothing);
        expect(find.text(bheden), findsOneWidget);
      });

      group('detail', () {
        testWidgets('compares transport alone with the shared truck', (
          tester,
        ) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);

          await tester.tap(find.text(bheden));
          await tester.pumpAndSettle();

          // 6,400 kg: alone Rs 90 a quintal, truck Rs 4,500 for 10,000 kg.
          expect(find.text(l10n.poolSavingsTitle), findsOneWidget);
          expect(
            find.text(l10n.poolSavingsAlone(formatRupees(l10n, 5760))),
            findsOneWidget,
          );
          expect(
            find.text(l10n.poolSavingsShared(formatRupees(l10n, 2880))),
            findsOneWidget,
          );
          expect(
            find.text(l10n.poolSavingsSaved(formatRupees(l10n, 2880))),
            findsOneWidget,
          );
          expect(find.text(l10n.poolSavingsEveryone), findsOneWidget);
          expect(find.text(l10n.poolSavingsNotEveryone), findsNothing);
          // Ramesh, 1,800 kg: 810 in the truck, 1,620 alone.
          expect(
            find.text(
              l10n.poolMemberTruck(
                formatRupees(l10n, 810),
                formatRupees(l10n, 1620),
              ),
            ),
            findsOneWidget,
          );
        });

        // Value: protects=the pool detail a farmer opens to see who is in and what each gets; fails_when=members, the offer or a rupee share is missing or wrong; why_new=no detail view existed; seam=none; no_claim=real buyer payouts (sample offers)
        testWidgets('shows the members, the offer and each share', (
          tester,
        ) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);

          await tester.tap(find.text(bheden));
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolDetailTitle), findsOneWidget);
          expect(find.text(l10n.poolMembersHeading), findsOneWidget);
          expect(find.text(l10n.poolOfferPerKg('₹21.50')), findsOneWidget);
          expect(find.text(l10n.poolRemaining(3600)), findsOneWidget);
          final ramesh = language == AppLanguage.english
              ? 'Ramesh Sahu'
              : 'रमेश साहू';
          expect(find.text(ramesh), findsOneWidget);
          expect(find.text(l10n.poolMemberKg(1800)), findsOneWidget);
          // 1800 kg at Rs 21.50 a kg.
          expect(
            find.text(l10n.poolMemberShare(formatRupees(l10n, 38700))),
            findsOneWidget,
          );
        });

        testWidgets('joining from the detail adds a You row with its share', (
          tester,
        ) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);
          await tester.tap(find.text(bheden));
          await tester.pumpAndSettle();

          await tester.tap(find.byWidgetPredicate((w) => w is FilledButton));
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolMemberYou), findsOneWidget);
          // 200 kg at Rs 21.50 a kg.
          expect(
            find.text(l10n.poolMemberShare(formatRupees(l10n, 4300))),
            findsOneWidget,
          );
          expect(find.text(l10n.poolRemaining(3400)), findsOneWidget);

          // Back on the list the card agrees with the detail.
          _router(tester).pop();
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: _card(bheden),
              matching: find.text(l10n.poolJoinedLabel),
            ),
            findsOneWidget,
          );
        });

        testWidgets('a pool with no offer shows no shares', (tester) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);
          await _showNearby(tester);

          await tester.tap(find.text(bijepur));
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolNoOffer), findsOneWidget);
          expect(find.text(l10n.poolNoOfferHint), findsOneWidget);
          // No sale money anywhere. The transport comparison still shows: it
          // does not depend on a buyer.
          expect(find.text(l10n.poolExpectedSale), findsNothing);
          expect(
            find.textContaining(l10n.poolMemberShare('').trim()),
            findsNothing,
          );
        });

        testWidgets('a full pool says the truck is full', (tester) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);
          await _showNearby(tester);

          await tester.tap(find.text(bhatli));
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolTruckFull), findsOneWidget);
          expect(find.text(l10n.poolFullLabel), findsOneWidget);
        });

        testWidgets('an unknown pool says it is not available', (tester) async {
          await _pumpApp(tester, language: language);
          _router(tester).go(AppRoutes.poolDetail('no-such-pool'));
          await tester.pumpAndSettle();

          expect(find.text(l10n.poolNotFound), findsOneWidget);
        });
      });

      // Value: protects=nothing overflows or clips at 200% text, in either language; fails_when=a Row or fixed height cuts off a title, count or button; why_new=design requires 200% scaling; seam=none; no_claim=real device fonts (test font)
      for (final scale in [1.3, 2.0]) {
        testWidgets('the list and detail fit at ${scale}x text', (
          tester,
        ) async {
          await _pumpApp(
            tester,
            language: language,
            size: const Size(400, 4000),
          );
          await _openPools(tester);
          _textScale.value = scale;
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(bheden));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(l10n.poolMembersHeading), findsOneWidget);
        });
      }
    });
  }

  testWidgets('the join button is at least 56 dp tall', (tester) async {
    await _pumpApp(tester);
    await _openPools(tester);

    final size = tester.getSize(_joinButton(_card('Paddy in Bheden')));

    expect(size.height, greaterThanOrEqualTo(56));
  });

  // Value: protects=the draft languages show English rather than keys or a crash; fails_when=an unsupported locale throws or shows blanks; why_new=Village Pool strings have their own ARB entries; seam=none; no_claim=how the four draft languages will read once translated
  testWidgets('an unsupported locale shows English', (tester) async {
    await _pumpApp(tester, locale: const Locale('ta'));
    await _openPools(tester);

    expect(find.text('Paddy in Bheden'), findsOneWidget);
    expect(find.text('Join pool'), findsWidgets);
    await _showNearby(tester);
    expect(find.text('Pool full'), findsOneWidget);
  });

  for (final language in reviewedLanguages) {
    group('${language.englishName} my village', () {
      final l10n = _l10n(language);
      final home = _villages[language]!['bheden']!;
      final bheden = _title(l10n, l10n.cropPaddy, home);

      // Value: protects=the hero card's sale, price gain and buyer lines; fails_when=a figure is missing, wrong or in the other language; why_new=the hero card is new; seam=none; no_claim=real buyer bids (sample data)
      testWidgets('the hero card shows the sale, the gain and the buyers', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        final card = _card(bheden);
        Finder inCard(String text) =>
            find.descendant(of: card, matching: find.text(text));
        // 6,400 kg at Rs 21.50 a kg.
        expect(inCard(formatRupees(l10n, 137600)), findsOneWidget);
        // Rs 21.50 against the mandi's Rs 20.10.
        expect(inCard(l10n.poolBetterPriceValue('₹1.40')), findsOneWidget);
        expect(inCard(l10n.poolBuyerCount(3)), findsOneWidget);
        expect(inCard(l10n.poolFarmerCount(5)), findsOneWidget);
        expect(inCard(l10n.poolViewDetails), findsOneWidget);
        expect(find.text(l10n.poolDemoNote), findsOneWidget);
      });

      testWidgets('View pool details opens the detail', (tester) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        await tester.tap(find.text(l10n.poolViewDetails));
        await tester.pumpAndSettle();

        expect(find.text(l10n.poolMembersHeading), findsOneWidget);
        expect(find.text(l10n.poolBuyerCount(3)), findsOneWidget);
      });

      // Value: protects=a farmer can start a pool for a crop with no open pool in the village; fails_when=the sheet offers a crop already pooled, the pool is not added or the farmer is not in it; why_new=create is new; seam=none; no_claim=a real backend write (in-memory)
      testWidgets('Create a new lot starts a pool with the farmer in it', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        await tester.tap(find.byKey(PoolKeys.create));
        await tester.pumpAndSettle();
        expect(find.text(l10n.poolCreateTitle), findsOneWidget);
        expect(find.text(l10n.poolCreateHint), findsOneWidget);
        // The lot starts at the farmer's usual 200 kg and can be changed.
        expect(
          tester
              .widget<TextField>(find.byKey(PoolKeys.createQuantity))
              .controller!
              .text,
          '200',
        );
        // Bheden already has an open paddy pool, so paddy is not offered.
        final sheet = find.byType(BottomSheet);
        expect(
          find.descendant(of: sheet, matching: find.text(l10n.cropPaddy)),
          findsNothing,
        );
        await tester.tap(
          find.descendant(of: sheet, matching: find.text(l10n.cropMaize)),
        );
        await tester.pump();
        await tester.tap(find.byKey(PoolKeys.createStart));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(
          find.text(l10n.poolCreatedSnack(l10n.cropMaize)),
          findsOneWidget,
        );
        final card = _card(_title(l10n, l10n.cropMaize, home));
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolProgress(200, 10000)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(l10n.poolJoinedLabel)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(l10n.poolNoOffer)),
          findsOneWidget,
        );
      });

      // Value: protects=the farmer's own quantity, not a fixed 200 kg, goes into the new pool; fails_when=the typed lot is ignored or a pool starts with the default; why_new=the quantity field is new; seam=none; no_claim=a real backend write (in-memory)
      testWidgets('the typed lot is the first lot of the new pool', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        await tester.tap(find.byKey(PoolKeys.create));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(PoolKeys.createQuantity), '1250');
        await tester.tap(find.byKey(PoolKeys.createStart));
        await tester.pumpAndSettle();

        final card = _card(_title(l10n, l10n.cropWheat, home));
        expect(
          find.descendant(
            of: card,
            matching: find.text(l10n.poolProgress(1250, 10000)),
          ),
          findsOneWidget,
        );
      });

      // Value: protects=an empty, zero or oversize lot is never sent to the repository; fails_when=the sheet closes or a pool appears for a bad quantity; why_new=the quantity field is new; seam=none; no_claim=none
      for (final bad in ['', '0', '10001']) {
        testWidgets('a lot of "$bad" kg is refused and the sheet stays', (
          tester,
        ) async {
          await _pumpApp(tester, language: language);
          await _openPools(tester);
          final pools = find.byKey(PoolKeys.create);

          await tester.tap(pools);
          await tester.pumpAndSettle();
          await tester.enterText(find.byKey(PoolKeys.createQuantity), bad);
          await tester.tap(find.byKey(PoolKeys.createStart));
          await tester.pumpAndSettle();

          expect(
            find.text(l10n.poolCreateQuantityError(10000)),
            findsOneWidget,
          );
          expect(find.byType(BottomSheet), findsOneWidget);
          expect(
            find.text(l10n.poolCreatedSnack(l10n.cropWheat)),
            findsNothing,
          );

          // Typing again clears the message, and a good lot goes through.
          await tester.enterText(find.byKey(PoolKeys.createQuantity), '300');
          await tester.pump();
          expect(find.text(l10n.poolCreateQuantityError(10000)), findsNothing);
          await tester.tap(find.byKey(PoolKeys.createStart));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsNothing);
        });
      }

      // Value: protects=a village with no pools at all still has a way to start one; fails_when=the empty state has no create button or offers too few crops; why_new=the empty-state button is new; seam=none; no_claim=none
      testWidgets('with no pools at all, the empty state can start one', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          language: language,
          repository: ScriptedPoolRepository(pools: []),
        );
        await _openPools(tester);
        expect(find.text(l10n.poolsEmptyTitle), findsOneWidget);

        await tester.tap(find.byKey(PoolKeys.create));
        await tester.pumpAndSettle();
        final sheet = find.byType(BottomSheet);
        // No pool exists, so every crop can have one, paddy included.
        for (final label in [l10n.cropPaddy, l10n.cropWheat, l10n.cropMaize]) {
          expect(
            find.descendant(of: sheet, matching: find.text(label)),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(PoolKeys.createStart));
        await tester.pumpAndSettle();

        expect(find.text(l10n.poolsEmptyTitle), findsNothing);
        expect(find.text(l10n.poolMineEmpty), findsNothing);
      });

      // Value: protects=Sell Smart hands the farmer to the pools for the crop they were just looking at; fails_when=the button is missing or opens another crop; why_new=the button is new; seam=none; no_claim=none
      testWidgets('Sell Smart opens the pools for the same crop', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        _router(tester).go(AppRoutes.sellSmartFor(Crop.maize));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(sellPoolCropKey));
        await tester.pumpAndSettle();

        expect(find.text(l10n.poolTitle), findsWidgets);
        // Maize has no pool, so the new-pool sheet starts on it.
        await tester.tap(find.byKey(PoolKeys.create));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(PoolKeys.createStart));
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.poolCreatedSnack(l10n.cropMaize)),
          findsOneWidget,
        );
      });

      testWidgets('a crop link puts the pool of that crop first', (
        tester,
      ) async {
        Pool local(String id, Crop crop) => Pool(
          id: id,
          crop: crop,
          villageNames: const {AppLanguage.english: 'Home'},
          targetKg: 1000,
          members: const [PoolMember(id: 'a', quantityKg: 100)],
        );
        await _pumpApp(
          tester,
          language: language,
          repository: ScriptedPoolRepository(
            pools: [local('p', Crop.paddy), local('w', Crop.wheat)],
          ),
        );
        _router(tester).go(AppRoutes.villagePoolFor(Crop.wheat));
        await tester.pumpAndSettle();

        final wheat = _title(l10n, l10n.cropWheat, 'Home');
        final paddy = _title(l10n, l10n.cropPaddy, 'Home');
        expect(
          tester.getTopLeft(find.text(wheat)).dy,
          lessThan(tester.getTopLeft(find.text(paddy)).dy),
        );
      });

      testWidgets('the create button goes once every crop has a pool', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        await _openPools(tester);

        for (var i = 0; i < 2; i++) {
          await tester.tap(find.byKey(PoolKeys.create));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(PoolKeys.createStart));
          await tester.pumpAndSettle();
        }

        expect(find.byKey(PoolKeys.create), findsNothing);
      });

      testWidgets('My village says so when it is empty', (tester) async {
        await _pumpApp(
          tester,
          language: language,
          repository: ScriptedPoolRepository(
            pools: [
              Pool(
                id: 'far',
                crop: Crop.wheat,
                villageNames: const {AppLanguage.english: 'Far'},
                targetKg: 1000,
                distanceKm: 20,
                members: const [PoolMember(id: 'a', quantityKg: 100)],
              ),
            ],
          ),
        );
        await _openPools(tester);
        expect(find.text(l10n.poolMineEmpty), findsOneWidget);
        expect(find.byKey(PoolKeys.create), findsOneWidget);
      });

      testWidgets('Nearby says so when it is empty', (tester) async {
        await _pumpApp(
          tester,
          language: language,
          repository: ScriptedPoolRepository(
            pools: [
              Pool(
                id: 'home',
                crop: Crop.wheat,
                villageNames: const {AppLanguage.english: 'Home'},
                targetKg: 1000,
                members: const [PoolMember(id: 'a', quantityKg: 100)],
              ),
            ],
          ),
        );
        await _openPools(tester);
        await _showNearby(tester);
        expect(find.text(l10n.poolNearbyEmpty), findsOneWidget);
      });

      for (final scale in [1.3, 2.0]) {
        testWidgets('the tabs and create sheet fit at ${scale}x text', (
          tester,
        ) async {
          await _pumpApp(
            tester,
            language: language,
            size: const Size(400, 4000),
          );
          await _openPools(tester);
          _textScale.value = scale;
          await tester.pumpAndSettle();
          await _showNearby(tester);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(PoolKeys.mineTab));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(PoolKeys.create));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byKey(PoolKeys.createStart), findsOneWidget);
          expect(find.byKey(PoolKeys.createQuantity), findsOneWidget);
        });
      }
    });
  }

  test('initials take whole letters from the first and last words', () {
    expect(memberInitials('Ramesh Sahu'), 'RS');
    expect(memberInitials('Laxmi'), 'L');
    expect(memberInitials('  Kishore  Kumar Nayak '), 'KN');
    expect(memberInitials('रमेश साहू'), 'रसा');
    expect(memberInitials(''), '');
  });

  testWidgets('the tabs and create button are at least 56 dp tall', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openPools(tester);

    for (final key in [PoolKeys.mineTab, PoolKeys.nearbyTab, PoolKeys.create]) {
      expect(tester.getSize(find.byKey(key)).height, greaterThanOrEqualTo(56));
    }
  });
}
