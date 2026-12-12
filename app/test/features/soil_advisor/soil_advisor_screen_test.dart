import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/core/theme/tokens.dart';
import 'package:bhoomiiq/features/soil_advisor/crop_requirements.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_advisor_screen.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import '../../helpers/screen.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// A crop that suits [testSoil] perfectly in [season], unless [phMin] moves
/// its pH range out of reach.
CropRequirement _crop(SoilCrop crop, Season season, {double phMin = 6}) =>
    CropRequirement(
      crop: crop,
      season: season,
      ph: SoilRange(phMin, phMin + 1),
      organicCarbonPercent: const SoilRange(0.5, 1),
      nitrogenKgHa: const SoilRange(150, 250),
      phosphorusKgHa: const SoilRange(15, 25),
      potassiumKgHa: const SoilRange(150, 250),
      textures: const {SoilTexture.loam},
    );

/// Pumps the screen with the scripted soil data and the demo crop table, or
/// with [repository] and [requirements] when a test controls them.
Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  Locale? locale,
  double textScale = 1,
  Size size = const Size(400, 1400),
  double bottomInset = 0,
  SoilRepository? repository,
  List<CropRequirement>? requirements,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  // A system navigation bar along the bottom edge.
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soilRepositoryProvider.overrideWithValue(
          repository ?? const ScriptedSoilRepository(delay: Duration.zero),
        ),
        if (requirements != null)
          cropRequirementsProvider.overrideWithValue(requirements),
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
        home: const SoilAdvisorScreen(),
      ),
    ),
  );
  await (settle ? tester.pumpAndSettle() : tester.pump());
}

/// The tappable area of the choice button labelled [label].
Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell));

Future<void> _choose(WidgetTester tester, String label) async {
  await tapVisible(tester, find.text(label));
  await tester.pumpAndSettle();
}

/// Whether the choice button labelled [label] shows as selected.
bool _selected(String label) => find
    .descendant(of: _button(label), matching: find.byIcon(Icons.check))
    .evaluate()
    .isNotEmpty;

/// The crop cards: a surface panel with a sage edge, as on Sell Smart.
Finder _cards() => find.byWidgetPredicate((widget) {
  if (widget is! DecoratedBox) return false;
  final decoration = widget.decoration;
  return decoration is BoxDecoration &&
      decoration.border == Border.all(color: AppColors.sage, width: 1.5);
});

void main() {
  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      testWidgets('opens on Bargarh in kharif with the three best crops', (
        tester,
      ) async {
        await _pump(tester, language: language);
        final l10n = _l10n(language);

        expect(find.text(l10n.soilAdvisorTitle), findsOneWidget);
        expect(find.text(l10n.soilAdvisorDistrictLabel), findsOneWidget);
        expect(find.text(l10n.soilAdvisorSeasonLabel), findsOneWidget);
        expect(find.text(l10n.soilAdvisorDemoNote), findsOneWidget);
        for (final label in [
          l10n.districtBargarh,
          l10n.districtSambalpur,
          l10n.districtKoraput,
          l10n.seasonKharif,
          l10n.seasonRabi,
          l10n.seasonZaid,
        ]) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
        expect(_selected(l10n.districtBargarh), isTrue);
        expect(_selected(l10n.seasonKharif), isTrue);
        expect(_selected(l10n.districtKoraput), isFalse);

        expect(find.text(l10n.soilAdvisorBestCrops), findsOneWidget);
        final names = [l10n.cropPaddy, l10n.cropMaize, l10n.cropGroundnut];
        for (final name in names) {
          expect(find.text(name), findsOneWidget, reason: name);
        }
        // Best first, top to bottom.
        final tops = [
          for (final n in names) tester.getTopLeft(find.text(n)).dy,
        ];
        expect(tops, orderedEquals([...tops]..sort()));
        expect(find.text(l10n.soilAdvisorSuitability(100)), findsOneWidget);
        expect(find.text(l10n.soilAdvisorSuitability(92)), findsOneWidget);
        expect(find.text(l10n.soilAdvisorSuitability(88)), findsOneWidget);
        expect(find.text(l10n.soilReasonFitsWell), findsOneWidget);
        expect(find.text(l10n.soilReasonTexture), findsNWidgets(2));
        expect(find.text(l10n.soilAdvisorAskByVoice), findsOneWidget);
      });

      testWidgets(
        'another district ranks against its own soil, with the reason',
        (tester) async {
          await _pump(tester, language: language);
          final l10n = _l10n(language);

          await _choose(tester, l10n.districtKoraput);

          expect(_selected(l10n.districtKoraput), isTrue);
          expect(_selected(l10n.districtBargarh), isFalse);
          // Koraput's soil is acidic: groundnut first, then paddy.
          expect(find.text(l10n.cropGroundnut), findsOneWidget);
          expect(find.text(l10n.cropPaddy), findsOneWidget);
          expect(find.text(l10n.cropMaize), findsNothing);
          expect(
            tester.getTopLeft(find.text(l10n.cropGroundnut)).dy,
            lessThan(tester.getTopLeft(find.text(l10n.cropPaddy)).dy),
          );
          expect(find.text(l10n.soilAdvisorSuitability(91)), findsOneWidget);
          expect(
            find.text(l10n.soilReasonLow(l10n.soilFactorPh)),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'another season ranks that season, even with fewer than three',
        (tester) async {
          await _pump(tester, language: language);
          final l10n = _l10n(language);

          await _choose(tester, l10n.seasonRabi);
          expect(_selected(l10n.seasonRabi), isTrue);
          expect(find.text(l10n.cropWheat), findsOneWidget);
          expect(find.text(l10n.cropPaddy), findsNothing);

          await _choose(tester, l10n.seasonZaid);
          expect(find.text(l10n.cropMoong), findsOneWidget);
          expect(find.text(l10n.cropWheat), findsNothing);
          expect(_cards(), findsOneWidget);
        },
      );

      testWidgets(
        'shows a loading state, with no voice button, until the soil is read',
        (tester) async {
          final repository = FakeSoilRepository()..hold = true;
          await _pump(
            tester,
            language: language,
            repository: repository,
            settle: false,
          );
          final l10n = _l10n(language);

          expect(find.text(l10n.soilAdvisorLoading), findsOneWidget);
          expect(find.text(l10n.soilAdvisorAskByVoice), findsNothing);
          // The pickers work while it loads.
          expect(find.text(l10n.districtKoraput), findsOneWidget);

          repository.release(District.bargarh);
          await tester.pumpAndSettle();

          expect(find.text(l10n.soilAdvisorLoading), findsNothing);
          expect(find.text(l10n.soilAdvisorBestCrops), findsOneWidget);
        },
      );

      testWidgets('a failed read says so and Retry reads again', (
        tester,
      ) async {
        final repository = FakeSoilRepository()..fail = true;
        await _pump(tester, language: language, repository: repository);
        final l10n = _l10n(language);

        expect(find.text(l10n.soilAdvisorError), findsOneWidget);
        expect(find.text(l10n.soilAdvisorAskByVoice), findsNothing);

        repository.fail = false;
        await _choose(tester, l10n.retry);

        expect(find.text(l10n.soilAdvisorError), findsNothing);
        expect(find.text(l10n.soilAdvisorBestCrops), findsOneWidget);
        expect(repository.requested, [District.bargarh, District.bargarh]);
      });

      testWidgets(
        'a season with no crop listed says so, with no voice button',
        (tester) async {
          await _pump(
            tester,
            language: language,
            repository: FakeSoilRepository(),
            requirements: [_crop(SoilCrop.paddy, Season.kharif)],
          );
          final l10n = _l10n(language);
          expect(find.text(l10n.cropPaddy), findsOneWidget);

          await _choose(tester, l10n.seasonZaid);

          expect(find.text(l10n.soilAdvisorNoSeason), findsOneWidget);
          expect(find.text(l10n.soilAdvisorNoMatch), findsNothing);
          expect(find.text(l10n.soilAdvisorBestCrops), findsNothing);
          expect(find.text(l10n.soilAdvisorAskByVoice), findsNothing);
        },
      );

      testWidgets(
        'crops that do not suit the soil say so, with no voice button',
        (tester) async {
          await _pump(
            tester,
            language: language,
            repository: FakeSoilRepository(),
            requirements: [_crop(SoilCrop.paddy, Season.kharif, phMin: 8)],
          );
          final l10n = _l10n(language);

          expect(find.text(l10n.soilAdvisorNoMatch), findsOneWidget);
          expect(find.text(l10n.soilAdvisorNoSeason), findsNothing);
          expect(find.text(l10n.cropPaddy), findsNothing);
          expect(find.text(l10n.soilAdvisorAskByVoice), findsNothing);
        },
      );
    });
  }

  group('words', () {
    // Value: protects=the Hindi and English strings carry the numbers and the values, not just the keys; fails_when=an ARB placeholder is dropped or two strings are swapped; why_new=the reason sentence is built from two strings; seam=none; no_claim=how the draft languages read
    testWidgets('English says what it ranks and why', (tester) async {
      await _pump(tester, repository: FakeSoilRepository());

      expect(find.text('Soil & Crop Advisor'), findsOneWidget);
      expect(find.text('Paddy'), findsOneWidget);
      expect(find.text('100% suitable'), findsWidgets);
      expect(find.text('All your soil values suit it.'), findsWidgets);
      expect(find.text('Kharif (monsoon)'), findsOneWidget);
    });

    testWidgets('Hindi says what it ranks and why', (tester) async {
      await _pump(
        tester,
        language: AppLanguage.hindi,
        repository: FakeSoilRepository(),
      );

      expect(find.text('मिट्टी और फसल सलाहकार'), findsOneWidget);
      expect(find.text('धान'), findsOneWidget);
      expect(find.text('100% उपयुक्त'), findsWidgets);
      expect(
        find.text('आपकी मिट्टी के सभी मान इसके अनुकूल हैं।'),
        findsWidgets,
      );
      expect(find.text('खरीफ़ (बरसात)'), findsOneWidget);
    });

    testWidgets('a low value is named in the sentence in Hindi', (
      tester,
    ) async {
      await _pump(tester, language: AppLanguage.hindi);
      await _choose(tester, 'कोरापुट');

      expect(find.text('इसके लिए मिट्टी का pH कम है।'), findsOneWidget);
    });

    testWidgets('a language the app has no strings for shows English', (
      tester,
    ) async {
      await _pump(tester, locale: const Locale('ta'));
      final en = _l10n(AppLanguage.english);

      expect(find.text(en.soilAdvisorTitle), findsOneWidget);
      expect(find.text(en.districtBargarh), findsOneWidget);
      expect(find.text(en.cropPaddy), findsOneWidget);
      expect(find.text(en.soilAdvisorAskByVoice), findsOneWidget);
    });
  });

  group('large text and touch targets', () {
    const phone = Size(360, 640);

    for (final language in reviewedLanguages) {
      for (final scale in [1.3, 2.0]) {
        testWidgets(
          '${language.englishName}: at $scale x text nothing overflows and the voice button is reachable',
          (tester) async {
            await _pump(
              tester,
              language: language,
              textScale: scale,
              size: phone,
            );
            final l10n = _l10n(language);

            expect(tester.takeException(), isNull, reason: 'the first screen');
            await tester.dragUntilVisible(
              find.text(l10n.soilAdvisorAskByVoice),
              find.byType(Scrollable).first,
              const Offset(0, -200),
            );
            expect(tester.takeException(), isNull);
            expect(find.text(l10n.soilAdvisorAskByVoice), findsOneWidget);

            // The longest answer in each state also fits.
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, 4000),
            );
            await tester.pumpAndSettle();
            await _choose(tester, l10n.districtKoraput);
            expect(tester.takeException(), isNull, reason: 'Koraput');
          },
        );
      }
    }

    // Value: protects=every tappable control is at least 56 dp tall; fails_when=a picker button or the voice button shrinks below the minimum CLAUDE.md sets; why_new=the pickers are new buttons; seam=none; no_claim=real device fonts (test font)
    testWidgets('every picker and button is at least 56 dp tall', (
      tester,
    ) async {
      await _pump(tester);
      final l10n = _l10n(AppLanguage.english);

      for (final label in [
        l10n.districtBargarh,
        l10n.districtSambalpur,
        l10n.districtKoraput,
        l10n.seasonKharif,
        l10n.seasonRabi,
        l10n.seasonZaid,
      ]) {
        expect(
          tester.getSize(_button(label)).height,
          greaterThanOrEqualTo(56),
          reason: label,
        );
      }
      final voice = inBody(
        find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(voice, findsOneWidget);
      expect(tester.getSize(voice).height, greaterThanOrEqualTo(56));
    });

    // The list sets its own padding, so it must leave room for the system
    // navigation bar or the last button ends up under it.
    testWidgets('the voice button scrolls clear of the navigation bar', (
      tester,
    ) async {
      const bar = 48.0;
      await _pump(tester, size: phone, bottomInset: bar, textScale: 2);

      // The list builds lazily: reach the button, then the very end.
      await tester.dragUntilVisible(
        inBody(find.byType(OutlinedButton)),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await tester.pumpAndSettle();

      expect(
        tester.getBottomLeft(inBody(find.byType(OutlinedButton))).dy,
        lessThanOrEqualTo(phone.height - bar),
      );
    });
  });

  // The crop cards share Sell Smart's panel: a surface card, a sage edge and
  // the hero corner radius. The percentage is the biggest text on each.
  group('crop card style', () {
    // Tall, so the lazy list builds every card even at 200% text.
    const tall = Size(400, 4000);

    for (final language in [AppLanguage.english, AppLanguage.hindi]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '${language.englishName} at $scale x text: sage cards, percentage largest',
          (tester) async {
            await _pump(
              tester,
              language: language,
              textScale: scale,
              size: tall,
            );

            expect(_cards(), findsNWidgets(3));
            for (final card in tester.widgetList<DecoratedBox>(_cards())) {
              final decoration = card.decoration as BoxDecoration;
              expect(
                decoration.borderRadius,
                BorderRadius.circular(AppRadius.hero),
              );
              expect(decoration.color, AppColors.surface);
            }

            for (var i = 0; i < 3; i++) {
              final texts = tester
                  .widgetList<Text>(
                    find.descendant(
                      of: _cards().at(i),
                      matching: find.byType(Text),
                    ),
                  )
                  .toList();
              final percent = texts.singleWhere(
                (text) => (text.data ?? '').contains('%'),
              );
              final others = texts.where((text) => text != percent);
              for (final other in others) {
                expect(
                  percent.style!.fontSize!,
                  greaterThan(other.style?.fontSize ?? 0),
                  reason: '${other.data} on card ${i + 1}',
                );
              }
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
