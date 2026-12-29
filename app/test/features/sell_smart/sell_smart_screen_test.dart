import 'dart:async';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/sell_smart/price_forecast.dart';
import 'package:bhoomiiq/features/sell_smart/sell_smart_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/languages.dart';

const _scripted = ScriptedMandiRepository();

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// A repository whose answer the test decides, per call.
class _FakeRepository implements MandiRepository {
  _FakeRepository(this.handler);

  final Future<CropMarket> Function(Crop crop, int call) handler;
  int calls = 0;

  @override
  Future<CropMarket> market(Crop crop) => handler(crop, ++calls);
}

/// Tall by default, so the whole list is built; the list is lazy.
Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  MandiRepository repository = _scripted,
  Crop crop = Crop.paddy,
  double textScale = 1,
  Size size = const Size(400, 2400),
  Locale? locale,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mandiRepositoryProvider.overrideWithValue(repository),
        selectedLanguageProvider.overrideWith((ref) => language),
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
        home: SellSmartScreen(initialCrop: crop),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// [text] inside the verdict card only: the chart's axis also prints prices.
Finder _inCard(String text) =>
    find.descendant(of: find.byType(VerdictCard), matching: find.text(text));

String _plain(AppLocalizations l10n, num amount) =>
    formatRupees(l10n, amount, symbol: false);

/// The mandi row names, top to bottom.
List<String> _rowOrder(WidgetTester tester, Iterable<String> names) {
  final found = [
    for (final name in names)
      (name, tester.getTopLeft(find.text(name)).dy),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (name, _) in found) name];
}

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      final l10n = _l10n(language);

      testWidgets('shows the crop picker, verdict card, chart and ranked mandis',
          (tester) async {
        await _pump(tester, language: language);
        final market = await _scripted.market(Crop.paddy);
        final name = market.referenceMandi.name(language);

        expect(find.text(l10n.sellSmartTitle), findsOneWidget);
        expect(find.text(l10n.cropPickerLabel), findsOneWidget);
        expect(find.text(Crop.wheat.label(l10n)), findsOneWidget);
        expect(find.text(Crop.maize.label(l10n)), findsOneWidget);

        // The verdict: words, the key number, the mandi, the reason. Paddy is
        // steady, so Sell now. The card on this screen has no mandi-list button.
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.verdictSellNow), findsOneWidget);
        expect(_inCard('₹2,090'), findsOneWidget);
        expect(find.text(l10n.mandiLine(name)), findsOneWidget);
        expect(find.text(l10n.reasonNormal), findsOneWidget);
        expect(find.text(l10n.seeMandiList), findsNothing);

        // The chart and its 7 and 30 day buttons.
        expect(find.text(l10n.chartTitle), findsOneWidget);
        expect(find.text(l10n.chartRange7), findsOneWidget);
        expect(find.text(l10n.chartRange30), findsOneWidget);
        expect(find.text(l10n.chartCaption(name)), findsOneWidget);
        expect(find.text(l10n.chartToday), findsOneWidget);

        // The list, best net price first: not the order of the sticker prices.
        expect(find.text(l10n.mandiListTitle), findsOneWidget);
        expect(find.text(l10n.mandiListHint), findsOneWidget);
        expect(find.text(l10n.mandiBestBadge), findsOneWidget);
        // The government procurement centre pays most for paddy, so it leads.
        expect(
          _rowOrder(tester, [
            l10n.mspOptionName,
            for (final q in market.quotes) q.mandi.name(language),
          ]),
          [
            l10n.mspOptionName,
            for (final id in ['bargarh', 'attabira', 'sambalpur', 'padampur', 'jharsuguda'])
              market.quotes.singleWhere((q) => q.mandi.id == id).mandi.name(language),
          ],
        );
        // The banner on top repeats the best one.
        expect(find.text(l10n.sellBestNetTitle), findsOneWidget);
        expect(find.text(l10n.sellBestMspCaption(12)), findsOneWidget);
        expect(
          find.text('₹2,429'),
          findsNWidgets(3),
          reason: 'MSP 2,441 - 12 transport, no fees: banner, row, breakdown',
        );
        expect(find.text(l10n.mspNote), findsOneWidget);
        expect(
          find.text('₹2,012'),
          findsNWidgets(2),
          reason: 'Bargarh 2,090 - 42 transport - 5 storage - 31 fees',
        );
        expect(
          find.text('₹1,913'),
          findsNWidgets(2),
          reason: 'Jharsuguda 2,100 - 144 - 12 - 32',
        );
        // Every cost has its own line in a mandi's breakdown.
        expect(find.text(l10n.netRowTransport(42)), findsOneWidget);
        expect(find.text('- ₹42'), findsOneWidget);
        expect(find.text('- ₹31'), findsNWidgets(3), reason: 'fee at 1.5% of 2,055 to 2,100 rounds to 31 or 32');
        expect(tester.takeException(), isNull);
      });

      testWidgets('picking a crop changes the verdict, the reason and the order',
          (tester) async {
        await _pump(tester, language: language);

        await tester.tap(find.text(Crop.wheat.label(l10n)));
        await tester.pumpAndSettle();
        // Wheat has risen this week, but a rise is not a reason to wait.
        expect(find.text(l10n.verdictSellNow), findsOneWidget);
        expect(find.text(l10n.verdictHold), findsNothing);
        expect(find.text(l10n.reasonNormal), findsOneWidget);
        expect(_inCard('₹2,450'), findsOneWidget);
        final wheat = await _scripted.market(Crop.wheat);
        expect(
          _rowOrder(tester, [for (final q in wheat.quotes) q.mandi.name(language)]).first,
          wheat.quotes.singleWhere((q) => q.mandi.id == 'sambalpur').mandi.name(language),
          reason: 'Sambalpur wins on net for wheat',
        );

        await tester.tap(find.text(Crop.maize.label(l10n)));
        await tester.pumpAndSettle();
        // Maize is 10% under its 30-day average: hold, such dips recover.
        expect(find.text(l10n.verdictHold), findsOneWidget);
        expect(find.text(l10n.reasonLow(10)), findsOneWidget);
        expect(_inCard('₹1,860'), findsOneWidget);
      });

      testWidgets('opens on the crop it was given', (tester) async {
        await _pump(tester, language: language, crop: Crop.maize);
        expect(find.text(l10n.reasonLow(10)), findsOneWidget);
      });

      testWidgets('the 7 and 30 day buttons redraw the chart', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, language: language);

        // 7 days: the 8 prices from a week ago (2,080) to today (2,090).
        expect(
          find.bySemanticsLabel(
            l10n.chartSemantics(7, _plain(l10n, 2080), _plain(l10n, 2090)),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.chartStart(7)), findsOneWidget);
        // 2,080 to 2,090: up Rs 10, about half a percent.
        expect(
          find.text(l10n.chartChangeUp(formatRupees(l10n, 10), '0.5', 7)),
          findsOneWidget,
        );

        await tester.tap(find.text(l10n.chartRange30));
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel(
            l10n.chartSemantics(30, _plain(l10n, 2036), _plain(l10n, 2090)),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.chartStart(30)), findsOneWidget);
        expect(find.text(l10n.chartStart(7)), findsNothing);
        // 2,036 to 2,090: up Rs 54, 2.65% shown to one place.
        expect(
          find.text(l10n.chartChangeUp(formatRupees(l10n, 54), '2.7', 30)),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('a screen reader hears the verdict card as one sentence',
          (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, language: language);
        final name = (await _scripted.market(Crop.paddy)).referenceMandi.name(language);

        expect(
          find.bySemanticsLabel(
            l10n.verdictSummary(
              l10n.verdictSellNow,
              Crop.paddy.label(l10n),
              _plain(l10n, 2090),
              name,
              l10n.reasonNormal,
            ),
          ),
          findsOneWidget,
        );
        // And each mandi row as one sentence, with its rank.
        expect(
          find.bySemanticsLabel(l10n.mspRowSummary(1, _plain(l10n, 2429), 12)),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(l10n.mandiRowSummary(2, name, _plain(l10n, 2012), 42)),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('ten quintals is the lot shown, and the total follows the lot',
          (tester) async {
        await _pump(tester, language: language);
        expect(find.text(l10n.netLotLabel), findsOneWidget);
        expect(find.text(l10n.netLotTotal(10, '₹24,290')), findsOneWidget);

        await tester.tap(find.text(l10n.netLotQuintals(20)));
        await tester.pumpAndSettle();
        expect(find.text(l10n.netLotTotal(20, '₹48,580')), findsOneWidget);
        expect(find.text(l10n.netLotTotal(10, '₹24,290')), findsNothing);
      });

      testWidgets('the forecast shows the range and says wait or sell now',
          (tester) async {
        for (final crop in Crop.fieldCrops) {
          await _pump(tester, language: language, crop: crop);
          final advice = adviseSale(await _scripted.market(crop));
          final f = advice.forecast!;

          expect(find.text(l10n.forecastTitle(7)), findsOneWidget, reason: crop.name);
          expect(
            find.text(l10n.forecastExpected(formatRupees(l10n, f.expected))),
            findsOneWidget,
          );
          expect(
            find.text(
              l10n.forecastRange(
                formatRupees(l10n, f.low),
                formatRupees(l10n, f.high),
              ),
            ),
            findsOneWidget,
          );
          // The forecast never argues with the verdict above it.
          final agrees =
              (advice.wait == WaitAdvice.wait) ==
              (advice.verdict!.action == VerdictAction.hold);
          expect(
            find.text(
              advice.wait == WaitAdvice.wait ? l10n.forecastWait : l10n.forecastSellNow,
            ),
            agrees ? findsOneWidget : findsNothing,
          );
          expect(find.text(l10n.forecastNote), findsOneWidget);
        }
        // The demo has one crop of each call.
        expect((adviseSale(await _scripted.market(Crop.wheat))).wait, WaitAdvice.wait);
        expect((adviseSale(await _scripted.market(Crop.paddy))).wait, WaitAdvice.sellNow);
      });

      testWidgets('only paddy has a procurement row', (tester) async {
        await _pump(tester, language: language, crop: Crop.wheat);
        expect(find.text(l10n.mspOptionName), findsNothing);
        expect(find.text(l10n.mspNote), findsNothing);
      });

      // Value: protects=large-text and small-phone layout rules in CLAUDE.md; fails_when=a fixed height or a Row overflows at 200%; why_new=every layout here is new; seam=none; no_claim=real device fonts (the test font is wider than none but is not Noto Sans)
      testWidgets('at 200% text on a 360 dp phone nothing overflows',
          (tester) async {
        await _pump(
          tester,
          language: language,
          textScale: 2.0,
          size: const Size(360, 6000),
        );
        expect(find.byType(VerdictCard), findsOneWidget);
        expect(find.text(l10n.mandiBestBadge), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'paddy');

        for (final crop in [Crop.wheat, Crop.maize]) {
          await tester.tap(find.text(crop.label(l10n)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$crop');
        }
      });

      testWidgets('buttons are at least 56 dp (crops) and 48 dp (chart range)',
          (tester) async {
        await _pump(tester, language: language);
        for (final crop in Crop.fieldCrops) {
          final size = tester.getSize(find.widgetWithText(InkWell, crop.label(l10n)));
          expect(size.height, greaterThanOrEqualTo(56), reason: '$crop');
          expect(size.width, greaterThanOrEqualTo(48), reason: '$crop');
        }
        for (final label in [l10n.chartRange7, l10n.chartRange30]) {
          final size = tester.getSize(find.widgetWithText(InkWell, label));
          expect(size.height, greaterThanOrEqualTo(48), reason: label);
          expect(size.width, greaterThanOrEqualTo(48), reason: label);
        }
      });
    });
  }

  group('states', () {
    final l10n = _l10n(AppLanguage.english);

    // Value: protects=picking another crop never shows an empty frame; fails_when=the next crop's prices are only requested by the tap, so the card and list vanish for one frame; why_new=found by /review reading the frame order; seam=none; no_claim=real network latency (scripted data is ready at once)
    testWidgets('picking a crop shows it on the very next frame', (tester) async {
      await _pump(tester);

      await tester.tap(find.text(Crop.maize.label(l10n)));
      await tester.pump(); // exactly one frame, no settling

      expect(find.byType(VerdictCard), findsOneWidget);
      expect(find.text(l10n.verdictHold), findsOneWidget);
      expect(find.text(l10n.mandiListTitle), findsOneWidget);
    });

    // Value: protects=a slow load shows nothing for 300 ms and then a spinner, never a blank forever; fails_when=the spinner shows at once or never; why_new=design decision 2A is new; seam=none; no_claim=real network timing
    testWidgets('loading shows a spinner only after 300 ms', (tester) async {
      final completer = Completer<CropMarket>();
      await _pump(
        tester,
        repository: _FakeRepository((crop, call) => completer.future),
        settle: false,
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(await _scripted.market(Crop.paddy));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(VerdictCard), findsOneWidget);
    });

    // Value: protects=a failed load shows a message and Retry reloads it; fails_when=the error is swallowed or Retry does nothing; why_new=the screen is new; seam=none; no_claim=real API failures (a fake repository that throws once)
    testWidgets('an error shows a message and Retry loads again', (tester) async {
      final repository = _FakeRepository(
        (crop, call) =>
            call == 1 ? Future.error(StateError('offline')) : _scripted.market(crop),
      );
      await _pump(tester, repository: repository);

      expect(find.text(l10n.sellSmartError), findsOneWidget);
      expect(find.byType(VerdictCard), findsNothing);
      // The crop buttons stay usable while the prices are missing.
      expect(find.text(Crop.wheat.label(l10n)), findsOneWidget);

      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.sellSmartError), findsNothing);
      expect(find.byType(VerdictCard), findsOneWidget);
      // Paddy failed once and was asked for again; wheat and maize loaded once.
      expect(repository.calls, 4);
    });

    testWidgets('a crop with no prices says so, and another crop still works',
        (tester) async {
      final spare = (await _scripted.market(Crop.paddy)).referenceMandi;
      final repository = _FakeRepository(
        (crop, call) => crop == Crop.paddy
            ? Future.value(
                CropMarket(
                  crop: crop,
                  referenceMandi: spare,
                  history: const [],
                  quotes: const [],
                ),
              )
            : _scripted.market(crop),
      );
      await _pump(tester, repository: repository);

      expect(find.text(l10n.noPriceYet(Crop.paddy.label(l10n))), findsOneWidget);
      expect(find.text(l10n.pickAnotherCrop), findsOneWidget);
      expect(find.byType(VerdictCard), findsNothing);

      await tester.tap(find.text(Crop.wheat.label(l10n)));
      await tester.pumpAndSettle();
      expect(find.byType(VerdictCard), findsOneWidget);
      expect(find.text(l10n.noPriceYet(Crop.paddy.label(l10n))), findsNothing);
    });

    // Value: protects=the trend summary says which way the price went in words; fails_when=a fall reads as a rise, or a flat price shows a change; why_new=the summary line is new; seam=none; no_claim=real market data (sample prices)
    testWidgets('the trend line says when the price fell', (tester) async {
      await _pump(tester);
      await tester.tap(find.text(Crop.maize.label(l10n)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.chartRange30));
      await tester.pumpAndSettle();

      // Maize went from 1,994 to 1,860 over 30 days.
      expect(
        find.text(l10n.chartChangeDown(formatRupees(l10n, 134), '6.7', 30)),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.trending_down), findsOneWidget);
    });

    testWidgets('the trend line says when the price did not move', (
      tester,
    ) async {
      final full = await _scripted.market(Crop.paddy);
      final repository = _FakeRepository(
        (crop, call) => Future.value(
          CropMarket(
            crop: crop,
            referenceMandi: full.referenceMandi,
            history: const [2000, 2010, 2020, 2030, 2040, 2030, 2010, 2000],
            quotes: full.quotes,
          ),
        ),
      );
      await _pump(tester, repository: repository);

      expect(find.text(l10n.chartChangeFlat(7)), findsOneWidget);
      expect(find.byIcon(Icons.trending_flat), findsOneWidget);
    });

    testWidgets('too little history hides the verdict and chart, keeps the list',
        (tester) async {
      final full = await _scripted.market(Crop.paddy);
      final repository = _FakeRepository(
        (crop, call) => Future.value(
          CropMarket(
            crop: crop,
            referenceMandi: full.referenceMandi,
            history: const [2000, 2010, 2020, 2030, 2040],
            quotes: full.quotes,
          ),
        ),
      );
      await _pump(tester, repository: repository);

      expect(find.text(l10n.trendUnavailable), findsOneWidget);
      expect(find.byType(VerdictCard), findsNothing);
      expect(find.text(l10n.chartTitle), findsNothing);
      expect(find.text(l10n.mandiListTitle), findsOneWidget);
      expect(find.text(l10n.mandiBestBadge), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('languages with no translation yet', () {
    // Value: protects=the draft languages show English rather than keys or a crash; fails_when=an unsupported locale throws or shows blanks; why_new=no test pins the fallback; seam=none; no_claim=how the four draft languages will read once translated
    testWidgets('an unsupported locale shows English', (tester) async {
      await _pump(tester, locale: const Locale('ta'));
      final en = _l10n(AppLanguage.english);

      expect(find.text(en.sellSmartTitle), findsOneWidget);
      expect(find.text(en.verdictSellNow), findsOneWidget);
      expect(find.text(en.mandiListTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
