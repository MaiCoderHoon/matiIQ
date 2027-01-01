import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/alerts/alerts_screen.dart';
import 'package:bhoomiiq/features/calendar/calendar_controller.dart';
import 'package:bhoomiiq/features/calendar/calendar_screen.dart';
import 'package:bhoomiiq/features/calendar/crop_calendar.dart';
import 'package:bhoomiiq/features/calendar/calendar_strings.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart' show Crop;
import 'package:bhoomiiq/features/schemes/scheme_detail_screen.dart';
import 'package:bhoomiiq/shared/widgets/today_card.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/sell_smart/sell_smart_screen.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/feature_tile.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/chat/fakes.dart';
import '../../features/schemes/fakes.dart';
import '../../helpers/languages.dart';

/// The five original English tile labels (eng review D10) plus Alerts.
const _labels = [
  'Sell Smart',
  'Village Pool',
  'Crop Doctor',
  'Soil Advisor',
  'Govt Schemes',
  'Alerts',
];

const _hindiLabels = [
  'सही दाम',
  'गाँव पूल',
  'फ़सल डॉक्टर',
  'मिट्टी सलाह',
  'सरकारी योजनाएँ',
  'सूचनाएँ',
];

/// The real app router on Home. A small phone, so large text has little room.
Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
  FarmerProfile? profile,
  SchemeRepository? schemes,
  List<CalendarEntry>? due,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        selectedLanguageProvider.overrideWith((ref) => language),
        farmerProfileProvider.overrideWith((ref) => profile),
        // Pin the day so the calendar row does not depend on the test date.
        calendarTodayProvider.overrideWithValue(DateTime(2026, 12, 13)),
        if (due != null) calendarDueProvider.overrideWithValue(due),
        schemeRepositoryProvider.overrideWithValue(
          schemes ?? const ScriptedSchemeRepository(delay: Duration.zero),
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

/// Scrolls Home until [finder] is on screen.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  // Value: protects=the five original labels appear once each and Alerts is added (eng review D10); fails_when=a label is renamed, duplicated or dropped; why_new=Home rebuilt in the sage style; seam=none; no_claim=nav bar labels (they differ on purpose)
  testWidgets('shows each service tile once, in English', (tester) async {
    await _pump(tester);
    for (final label in _labels) {
      await _reveal(tester, find.widgetWithText(FeatureTile, label));
      expect(find.widgetWithText(FeatureTile, label), findsOneWidget);
    }
  });

  testWidgets('shows the tiles in Hindi', (tester) async {
    await _pump(tester, language: AppLanguage.hindi);
    for (final label in _hindiLabels) {
      await _reveal(tester, find.widgetWithText(FeatureTile, label));
      expect(find.widgetWithText(FeatureTile, label), findsOneWidget);
    }
  });

  testWidgets('greets the farmer by name once a profile exists', (
    tester,
  ) async {
    await _pump(
      tester,
      profile: const FarmerProfile(
        name: 'Ram Prasad',
        village: 'Kendupali',
        district: 'Bargarh',
        landAcres: 3.5,
        crops: {'paddy'},
      ),
    );
    expect(find.text('Namaste, Ram Prasad'), findsOneWidget);
  });

  // Value: protects=today's price shows on Home with no tap and opens Sell Smart (decision 1A); fails_when=the banner drifts from the scripted Bargarh price or loses its link; why_new=the banner is new; seam=ScriptedMandiRepository; no_claim=live prices
  testWidgets('today\'s paddy price shows without a tap and opens Sell Smart', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('₹2,090 / qtl'), findsOneWidget);
    expect(find.text('Bargarh mandi · Sell now'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-price')));
    await tester.pumpAndSettle();
    expect(find.byType(SellSmartScreen), findsOneWidget);
  });

  group('Today card', () {
    // Value: protects=Home leads with the newest alert and the scheme made for this farmer, in both languages; fails_when=the card is missing, shows a scheme the farmer cannot get or the generic one; why_new=the Today card is new; seam=none; no_claim=real alerts or scheme data (sample data)
    for (final language in reviewedLanguages) {
      final l10n = lookupAppLocalizations(language.locale);

      testWidgets(
        'shows the newest alert and the most specific scheme (\${language.englishName})',
        (tester) async {
          await _pump(tester, language: language);
          await _reveal(tester, find.byKey(TodayKeys.scheme));

          expect(find.text(l10n.homeTodayTitle), findsOneWidget);
          expect(
            find.text(l10n.homeTodayAlert(l10n.alertRainTitle)),
            findsOneWidget,
          );
          // Odisha, paddy and no land on the profile: the state scheme.
          expect(
            find.text(l10n.homeTodayScheme(l10n.schemeKaliaName)),
            findsOneWidget,
          );
          expect(find.text(l10n.schemeKaliaBenefit), findsOneWidget);
        },
      );
    }

    testWidgets('a row opens its own screen', (tester) async {
      await _pump(tester);
      await _reveal(tester, find.byKey(TodayKeys.alert));
      await tester.tap(find.byKey(TodayKeys.alert));
      await tester.pumpAndSettle();
      expect(find.byType(AlertsScreen), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await _reveal(tester, find.byKey(TodayKeys.scheme));
      await tester.tap(find.byKey(TodayKeys.scheme));
      await tester.pumpAndSettle();
      expect(find.byType(SchemeDetailScreen), findsOneWidget);
    });

    // Value: protects=the Today card names this month's first crop job in both languages and opens the calendar; fails_when=the row is missing, names the wrong job or opens another screen; why_new=the crop calendar is new; seam=none; no_claim=real seasons (sample data)
    for (final language in reviewedLanguages) {
      final l10n = lookupAppLocalizations(language.locale);

      testWidgets(
        'shows the first crop job and opens the calendar (\${language.englishName})',
        (tester) async {
          await _pump(tester, language: language);
          await _reveal(tester, find.byKey(TodayKeys.calendar));

          final job = l10n.homeTodayCalendar(
            calendarTaskTitle(l10n, CalendarTask.sow, Crop.wheat),
          );
          expect(find.text(job), findsOneWidget);

          await tester.tap(find.byKey(TodayKeys.calendar));
          await tester.pumpAndSettle();
          expect(find.byType(CalendarScreen), findsOneWidget);
        },
      );
    }

    // Value: protects=no empty calendar row when nothing is due; fails_when=the row shows with no job; why_new=the crop calendar is new; seam=none; no_claim=none
    testWidgets('leaves the calendar row out when nothing is due', (
      tester,
    ) async {
      await _pump(tester, due: const []);
      await _reveal(tester, find.byKey(TodayKeys.alert));
      expect(find.byKey(TodayKeys.calendar), findsNothing);
    });

    // Value: protects=a farmer with more land than the state scheme allows is not pointed at it; fails_when=the card ignores the profile land; why_new=the Today card is new; seam=none; no_claim=none
    testWidgets('does not suggest a scheme the profile land rules out', (
      tester,
    ) async {
      await _pump(
        tester,
        profile: const FarmerProfile(
          name: 'Ravi',
          village: 'Bheden',
          district: 'Bargarh',
          landAcres: 10,
          crops: {'paddy'},
        ),
      );
      await _reveal(tester, find.byKey(TodayKeys.scheme));
      final l10n = lookupAppLocalizations(AppLanguage.english.locale);

      expect(
        find.text(l10n.homeTodayScheme(l10n.schemeKaliaName)),
        findsNothing,
      );
      expect(
        find.text(l10n.homeTodayScheme(l10n.schemePmKisanName)),
        findsOneWidget,
      );
    });

    // Value: protects=a catalogue that cannot be read never breaks Home; fails_when=Home throws, the alert row goes too or the card shows an error; why_new=the Today card is new; seam=FakeSchemeRepository fails the read; no_claim=none
    testWidgets('leaves the scheme row out when the catalogue fails', (
      tester,
    ) async {
      await _pump(tester, schemes: FakeSchemeRepository()..fail = true);
      await _reveal(tester, find.byKey(TodayKeys.alert));

      expect(find.byKey(TodayKeys.alert), findsOneWidget);
      expect(find.byKey(TodayKeys.scheme), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaves the scheme row out when no scheme fits', (
      tester,
    ) async {
      await _pump(tester, schemes: FakeSchemeRepository());
      await _reveal(tester, find.byKey(TodayKeys.alert));

      expect(find.byKey(TodayKeys.scheme), findsNothing);
    });

    testWidgets('both rows are at least 56 dp tall', (tester) async {
      await _pump(tester);
      for (final key in [TodayKeys.alert, TodayKeys.scheme]) {
        await _reveal(tester, find.byKey(key));
        expect(
          tester.getSize(find.byKey(key)).height,
          greaterThanOrEqualTo(56),
        );
      }
    });
  });

  testWidgets('the mic opens the voice chat', (tester) async {
    await _pump(tester);
    await tester.ensureVisible(find.byKey(const Key('home-mic')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-mic')));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
  });

  testWidgets('an example question opens the voice chat with it typed', (
    tester,
  ) async {
    await _pump(tester);
    final chip = find.byType(SuggestionChip).first;
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    final question = tester.widget<SuggestionChip>(chip).text;
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TextField),
        matching: find.text(question),
      ),
      findsOneWidget,
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('example questions are shown whole at ${scale}x text', (
      tester,
    ) async {
      await _pump(tester, textScale: scale);
      await _reveal(tester, find.byKey(const Key('home-mic')));
      final labels = find.descendant(
        of: find.byType(SuggestionChip, skipOffstage: false),
        matching: find.byType(RichText, skipOffstage: false),
        skipOffstage: false,
      );
      expect(labels, findsWidgets);
      for (final label in tester.renderObjectList<RenderParagraph>(labels)) {
        final words = label.text.toPlainText();
        expect(
          label.size.height,
          greaterThanOrEqualTo(label.getMinIntrinsicHeight(label.size.width)),
          reason: words,
        );
        expect(
          label.softWrap ||
              label.getMaxIntrinsicWidth(double.infinity) <= label.size.width,
          isTrue,
          reason: words,
        );
      }
    });
  }

  // Value: protects=Home reflows at the text sizes CLAUDE.md requires, in both reviewed languages; fails_when=a fixed height clips a tile, the banner or the voice card; why_new=Home rebuilt; seam=none; no_claim=real device fonts (test font)
  for (final language in reviewedLanguages) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
        'Home lays out at ${scale}x text in ${language.englishName}',
        (tester) async {
          await _pump(tester, language: language, textScale: scale);
          final labels = language == AppLanguage.english
              ? _labels
              : _hindiLabels;
          for (final label in labels) {
            final tile = find.widgetWithText(FeatureTile, label);
            await _reveal(tester, tile);
            expect(
              tester.getSize(tile).height,
              greaterThanOrEqualTo(56),
              reason: '$label is a 56 dp target',
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('above 1.3x text the grid drops to two columns', (tester) async {
    await _pump(tester, textScale: 2.0);
    await _reveal(tester, find.widgetWithText(FeatureTile, 'Village Pool'));
    final first = tester.getRect(
      find.widgetWithText(FeatureTile, 'Sell Smart'),
    );
    final second = tester.getRect(
      find.widgetWithText(FeatureTile, 'Village Pool'),
    );
    expect(second.top, closeTo(first.top, 1), reason: 'same row');
    await _reveal(tester, find.widgetWithText(FeatureTile, 'Crop Doctor'));
    expect(
      tester.getRect(find.widgetWithText(FeatureTile, 'Crop Doctor')).top,
      greaterThan(
        tester.getRect(find.widgetWithText(FeatureTile, 'Village Pool')).top,
      ),
      reason: 'third tile starts a new row',
    );
  });
}
