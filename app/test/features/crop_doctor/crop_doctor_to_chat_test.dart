import 'dart:async' show unawaited;

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/router/app_router.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_controller.dart';
import 'package:bhoomiiq/features/crop_doctor/crop_doctor_screen.dart';
import 'package:bhoomiiq/features/crop_doctor/diagnosis_repository.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/home.dart';
import 'package:go_router/go_router.dart';

import '../chat/fakes.dart';
import 'fakes.dart';
import '../../helpers/screen.dart';
import '../../helpers/languages.dart';

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

/// The real app router and the real scripted repository and assistant; only
/// the camera, the dialer and the audio player are fakes.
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
        photoPickerProvider.overrideWithValue(FakePhotoPicker()),
        diagnosisRepositoryProvider.overrideWithValue(
          const ScriptedDiagnosisRepository(delay: Duration.zero),
        ),
        phoneLauncherProvider.overrideWithValue(FakePhoneLauncher()),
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

Future<void> _openResult(WidgetTester tester, AppLanguage language) async {
  unawaited(_router(tester).push(AppRoutes.cropDoctor));
  await tester.pumpAndSettle();
  await tapVisible(tester, find.text(_l10n(language).cropDoctorTakePhoto));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the home tile opens Crop Doctor', (tester) async {
    await _pumpApp(tester);

    await tapOnHome(tester, HomeKeys.cropDoctor);

    expect(find.byType(CropDoctorScreen), findsOneWidget);
    expect(
      find.text(_l10n(AppLanguage.english).cropDoctorGuideTitle),
      findsOneWidget,
    );
  });

  for (final language in reviewedLanguages) {
    group(language.englishName, () {
      testWidgets('Ask by voice opens the chat with the question typed in', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openResult(tester, language);

        await tapVisible(tester, find.text(l10n.cropDoctorAskByVoice));
        await tester.pumpAndSettle();

        expect(find.byType(ChatScreen), findsOneWidget);
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, l10n.cropDoctorAskRiceBlast);
        // Typed in, not sent: the example chips are still showing.
        expect(find.byType(SuggestionChip), findsNWidgets(3));
      });

      testWidgets(
        'sending it gets the blast answer, with its dosage and clip',
        (tester) async {
          final player = await _pumpApp(tester, language: language);
          final l10n = _l10n(language);
          await _openResult(tester, language);
          // The dosage on the result is the one the voice answer says.
          expect(find.textContaining('1.5'), findsOneWidget);
          await tapVisible(tester, find.text(l10n.cropDoctorAskByVoice));
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip(l10n.chatSend));
          await tester.pump(); // the question bubble, thinking
          await tester.pump(); // the instant assistant answers
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }

          expect(find.textContaining('1.5'), findsNWidgets(1));
          expect(find.textContaining('KVK'), findsWidgets);
          expect(
            find.text(l10n.cropDoctorAskRiceBlast),
            findsOneWidget,
            reason: 'the question bubble; the field was cleared',
          );
          expect(player.played, [
            'assets/audio/blast_spray_${language.code}.wav',
          ]);
          expect(find.text(_notUnderstood(language)), findsNothing);
        },
      );

      testWidgets('back from the chat returns to the same result', (
        tester,
      ) async {
        await _pumpApp(tester, language: language);
        final l10n = _l10n(language);
        await _openResult(tester, language);
        await tapVisible(tester, find.text(l10n.cropDoctorAskByVoice));
        await tester.pumpAndSettle();

        _router(tester).pop();
        await tester.pumpAndSettle();

        expect(find.byType(CropDoctorScreen), findsOneWidget);
        expect(find.text(l10n.cropDoctorDiseaseRiceBlast), findsOneWidget);
        expect(find.text(l10n.cropDoctorAskByVoice), findsOneWidget);
      });
    });
  }
}

/// The start of the assistant's "I did not understand" reply.
String _notUnderstood(AppLanguage language) => switch (language) {
  AppLanguage.hindi =>
    'माफ़ कीजिए, मैं यह समझ नहीं पाया। इनमें से कोई एक पूछकर देखें:',
  // A language with no scripted reply answers in English.
  _ => "Sorry, I didn't understand that. Try one of these:",
};
