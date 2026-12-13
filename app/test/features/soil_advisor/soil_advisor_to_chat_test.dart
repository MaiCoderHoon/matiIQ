import 'dart:async' show unawaited;

import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_advisor_screen.dart';
import 'package:bhoomiiq/features/soil_advisor/soil_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/verdict_card.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/home.dart';
import 'package:go_router/go_router.dart';

import '../chat/fakes.dart';
import '../../helpers/screen.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// The real app router, the real scripted soil data and the real scripted
/// assistant; only the audio player is a fake.
Future<FakeAnswerPlayer> _pumpApp(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
}) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final player = FakeAnswerPlayer();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soilRepositoryProvider.overrideWithValue(
          const ScriptedSoilRepository(delay: Duration.zero),
        ),
        schemeRepositoryProvider.overrideWithValue(
          const ScriptedSchemeRepository(delay: Duration.zero),
        ),
        voiceAssistantProvider.overrideWithValue(
          const ScriptedVoiceAssistant(thinkingDelay: Duration.zero),
        ),
        answerPlayerProvider.overrideWithValue(player),
        listeningDurationProvider.overrideWithValue(const Duration(hours: 1)),
        selectedLanguageProvider.overrideWith((ref) => language),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(routerProvider),
          locale: language.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return player;
}

GoRouter _router(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(MaterialApp)),
).read(routerProvider);

Future<void> _openAdvisor(WidgetTester tester) async {
  unawaited(_router(tester).push(AppRoutes.soilAdvisor));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the home tile opens Soil Advisor', (tester) async {
    await _pumpApp(tester);

    await tapOnHome(tester, HomeKeys.soilAdvisor);

    expect(find.byType(SoilAdvisorScreen), findsOneWidget);
    expect(
      find.text(_l10n(AppLanguage.english).soilAdvisorBestCrops),
      findsOneWidget,
    );
  });

  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      testWidgets('Ask by voice opens the chat with the top crop typed in', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openAdvisor(tester);

        await tapVisible(tester, find.text(l10n.soilAdvisorAskByVoice));
        await tester.pumpAndSettle();

        expect(find.byType(ChatScreen), findsOneWidget);
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(
          field.controller!.text,
          l10n.soilAdvisorAskTopCrop(l10n.cropPaddy),
        );
        // Typed in, not sent: the example chips are still showing.
        expect(find.byType(SuggestionChip), findsNWidgets(3));
      });

      testWidgets('the question names the top crop of the picked district', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openAdvisor(tester);
        await tapVisible(tester, find.text(l10n.districtKoraput));
        await tester.pumpAndSettle();

        await tapVisible(tester, find.text(l10n.soilAdvisorAskByVoice));
        await tester.pumpAndSettle();

        final field = tester.widget<TextField>(find.byType(TextField));
        expect(
          field.controller!.text,
          l10n.soilAdvisorAskTopCrop(l10n.cropGroundnut),
        );
      });

      testWidgets('sending it gets the soil answer and its clip, not a price', (
        tester,
      ) async {
        final player = await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openAdvisor(tester);
        // Paddy tops Bargarh in kharif, and paddy is also a price word.
        expect(find.text(l10n.cropPaddy), findsWidgets);
        await tapVisible(tester, find.text(l10n.soilAdvisorAskByVoice));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(l10n.chatSend));
        await tester.pump(); // the question bubble, thinking
        await tester.pump(); // the instant assistant answers
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }

        expect(find.textContaining('KVK'), findsWidgets);
        expect(
          find.text(l10n.soilAdvisorAskTopCrop(l10n.cropPaddy)),
          findsOneWidget,
          reason: 'the question bubble; the field was cleared',
        );
        expect(player.played, ['assets/audio/soil_crop_${language.code}.wav']);
        expect(find.byType(VerdictCard), findsNothing);
      });

      testWidgets('back from the chat keeps the district and season picked', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openAdvisor(tester);
        await tapVisible(tester, find.text(l10n.districtSambalpur));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text(l10n.seasonRabi));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text(l10n.soilAdvisorAskByVoice));
        await tester.pumpAndSettle();

        _router(tester).pop();
        await tester.pumpAndSettle();

        expect(find.byType(SoilAdvisorScreen), findsOneWidget);
        // Sambalpur in rabi: mustard first.
        expect(find.text(l10n.cropMustard), findsOneWidget);
        expect(find.text(l10n.soilAdvisorAskByVoice), findsOneWidget);
      });
    });
  }
}
