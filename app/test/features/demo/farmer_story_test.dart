import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/demo/farmer_story.dart';
import 'package:bhoomiiq/features/demo/farmer_story_screen.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/sell_smart/price_forecast.dart';
import 'package:bhoomiiq/features/village_pool/pool_repository.dart';
import 'package:bhoomiiq/features/village_pool/pool_detail_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/main.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/languages.dart';
import '../../helpers/screen.dart';
import '../chat/fakes.dart';

const _market = ScriptedMandiRepository();

Future<void> _open(
  WidgetTester tester, {
  required AppLanguage language,
  double textScale = 1,
  PoolRepository? pools,
}) async {
  tester.view.physicalSize = const Size(400, 2800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        voiceAssistantProvider.overrideWithValue(
          const ScriptedVoiceAssistant(thinkingDelay: Duration.zero),
        ),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
        if (pools != null) poolRepositoryProvider.overrideWithValue(pools),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 2800),
          textScaler: TextScaler.linear(textScale),
        ),
        child: const BhoomiIqApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(AppRoutes.demoStory);
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(MaterialApp)),
).read(routerProvider);

/// Pools with nothing in the farmer's village.
class _NoPools extends ScriptedPoolRepository {
  _NoPools() : super(pools: []);
}

void main() {
  group('buildFarmerStory', () {
    late CropMarket paddy;
    late List<Pool> pools;

    setUp(() async {
      paddy = await _market.market(Crop.paddy);
      pools = await ScriptedPoolRepository().pools();
    });

    test('sends the ten quintal farmer to the best option for the whole lot', () {
      final story = buildFarmerStory(paddy, pools)!;
      expect(story.best.mandi.isProcurement, isTrue);
      // 2,441 minus 12 km of transport, no fees: 2,429 a quintal.
      expect(story.takeHomeRupees, 24290);
      expect(story.bestMandi?.mandi.id, 'bargarh');
      expect(
        story.extraOverMandiRupees,
        24290 - story.bestMandi!.netForQuintals(10),
      );
      expect(story.extraOverMandiRupees, greaterThan(0));
    });

    test('does not tell a procurement seller to wait for the market', () {
      expect(buildFarmerStory(paddy, pools)!.action, StoryAction.sellNow);
      // Even when the market forecast says wait.
      final rising = CropMarket(
        crop: Crop.paddy,
        referenceMandi: paddy.referenceMandi,
        history: paddy.history,
        quotes: paddy.quotes,
        procurement: paddy.procurement,
        forecast: const PriceForecast(expected: 2300, low: 2250, high: 2350),
      );
      expect(buildFarmerStory(rising, pools)!.action, StoryAction.sellNow);
    });

    test('waits when a mandi is best and the forecast says wait', () async {
      final wheat = await _market.market(Crop.wheat);
      final story = buildFarmerStory(wheat, pools)!;
      expect(story.best.mandi.isProcurement, isFalse);
      expect(story.action, StoryAction.waitThenSell);
      expect(story.extraOverMandiRupees, isNull);
      expect(story.pool, isNull, reason: 'no open wheat pool in the village');
    });

    test('puts the ten quintal lot in the village paddy pool', () {
      final story = buildFarmerStory(paddy, pools)!;
      expect(story.pool?.id, 'paddy-bheden');
      // 10 quintals alone at Rs 90 a quintal; Rs 4,500 truck over 100 quintals.
      expect(story.truck?.aloneRupees, 900);
      expect(story.truck?.sharedRupees, 450);
      expect(story.truck?.savingRupees, 450);
    });

    test('replaces a lot the farmer already put in, not adding a second', () {
      final joined = pools.first.copyWith(
        members: [
          ...pools.first.members,
          const PoolMember(id: 'me', quantityKg: 200, isYou: true),
        ],
      );
      final story = buildFarmerStory(paddy, [joined, ...pools.skip(1)])!;
      expect(story.truck?.aloneRupees, 900);
    });

    test('is still a story with no pool', () {
      final story = buildFarmerStory(paddy, const [])!;
      expect(story.pool, isNull);
      expect(story.truck, isNull);
      expect(story.takeHomeRupees, 24290);
    });

    test('has nothing to say for a market with no prices', () {
      final empty = CropMarket(
        crop: Crop.paddy,
        referenceMandi: paddy.referenceMandi,
        history: const [],
        quotes: const [],
      );
      expect(buildFarmerStory(empty, pools), isNull);
    });
  });

  for (final language in reviewedLanguages) {
    final l10n = lookupAppLocalizations(language.locale);

    group('the story screen in ${language.englishName}', () {
      testWidgets('walks from the question to the recommendation', (tester) async {
        await _open(tester, language: language);

        expect(find.text(l10n.demoTitle), findsOneWidget);
        expect(find.text(l10n.demoQuestion), findsOneWidget);
        for (final step in [
          l10n.demoStepAsk,
          l10n.demoStepSell,
          l10n.demoStepOutlook,
          l10n.demoStepPool,
          l10n.demoStepFinal,
        ]) {
          expect(find.text(step), findsOneWidget, reason: step);
        }

        final place = l10n.demoPlaceMsp(12);
        expect(
          find.text(l10n.demoSellLine(place, formatRupees(l10n, 24290))),
          findsOneWidget,
        );
        expect(find.text(l10n.demoOutlookFixed), findsOneWidget);
        expect(
          find.text(l10n.demoFinalNow(place, formatRupees(l10n, 24290))),
          findsOneWidget,
        );
        expect(
          find.text(l10n.demoFinalPool(formatRupees(l10n, 450))),
          findsOneWidget,
        );
        expect(find.byKey(storyFinalKey), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('asking by voice opens the chat with the farmer\'s question', (
        tester,
      ) async {
        await _open(tester, language: language);

        await tapVisible(tester, find.byKey(storyAskKey));
        await tester.pumpAndSettle();

        expect(find.byType(ChatScreen), findsOneWidget);
        expect(
          _router(tester).state.uri.queryParameters['q'],
          l10n.demoQuestion,
        );
      });

      testWidgets('the buttons open Sell Smart and the pool', (tester) async {
        await _open(tester, language: language);

        await tapVisible(tester, find.byKey(storySellKey));
        await tester.pumpAndSettle();
        expect(_router(tester).state.uri.path, AppRoutes.sellSmart);
        _router(tester).pop();
        await tester.pumpAndSettle();

        await tapVisible(tester, find.byKey(storyPoolKey));
        await tester.pumpAndSettle();
        expect(find.byType(PoolDetailScreen), findsOneWidget);
      });

      testWidgets('says so when no paddy pool is open', (tester) async {
        await _open(tester, language: language, pools: _NoPools());

        expect(find.text(l10n.demoPoolNone), findsOneWidget);
        expect(find.byKey(storyPoolKey), findsNothing);
        expect(find.text(l10n.demoFinalPool(formatRupees(l10n, 450))), findsNothing);
        expect(find.byKey(storyFinalKey), findsOneWidget);
      });

      testWidgets('fits a small phone at 200% text', (tester) async {
        await _open(tester, language: language, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('settings has a row that opens the story', (tester) async {
    await _open(tester, language: AppLanguage.english);
    _router(tester).go(AppRoutes.settings);
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byKey(const Key('settings-demo-story')));
    await tester.pumpAndSettle();

    expect(find.byType(FarmerStoryScreen), findsOneWidget);
  });
}
