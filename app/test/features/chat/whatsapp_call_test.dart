import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/features/chat/chat_screen.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/features/chat/whatsapp_call.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';
import 'fakes.dart';

class _FakeWhatsAppLauncher implements WhatsAppLauncher {
  _FakeWhatsAppLauncher({this.opens = true});

  final bool opens;
  final links = <Uri>[];

  @override
  Future<bool> open(Uri link) async {
    links.add(link);
    return opens;
  }
}

AppLocalizations _l10n(AppLanguage language) =>
    lookupAppLocalizations(language.locale);

Future<void> _pumpChat(
  WidgetTester tester, {
  required FakeBackend backend,
  String number = '',
  _FakeWhatsAppLauncher? launcher,
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(backend.client),
        voiceAssistantProvider.overrideWithValue(
          const ScriptedVoiceAssistant(thinkingDelay: Duration.zero),
        ),
        answerPlayerProvider.overrideWithValue(FakeAnswerPlayer()),
        listeningDurationProvider.overrideWithValue(const Duration(hours: 1)),
        selectedLanguageProvider.overrideWith((ref) => language),
        whatsAppCallConfigProvider.overrideWithValue(
          WhatsAppCallConfig(number: number),
        ),
        whatsAppLauncherProvider.overrideWithValue(
          launcher ?? _FakeWhatsAppLauncher(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: language.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ChatScreen(),
      ),
    ),
  );
  // Lets the /health answer arrive.
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  const number = '+91 98765 43210';
  final label = _l10n(AppLanguage.english).chatCallWhatsApp;

  group('Call on WhatsApp', () {
    testWidgets('is hidden when no number is set', (tester) async {
      final backend = FakeBackend()
        ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
      await _pumpChat(tester, backend: backend);

      expect(find.text(label), findsNothing);
    });

    testWidgets('is hidden when the server has calling off', (tester) async {
      final backend = FakeBackend()
        ..json('/health', {'status': 'ok', 'whatsapp_calling': false});
      await _pumpChat(tester, backend: backend, number: number);

      expect(find.text(label), findsNothing);
    });

    testWidgets('is hidden when /health has no such field', (tester) async {
      final backend = FakeBackend()..json('/health', {'status': 'ok'});
      await _pumpChat(tester, backend: backend, number: number);

      expect(find.text(label), findsNothing);
    });

    testWidgets('is hidden when the server cannot be reached, then shows once '
        'it answers', (tester) async {
      final backend = FakeBackend()..offline = true;
      await _pumpChat(tester, backend: backend, number: number);

      expect(find.text(label), findsNothing);

      backend
        ..offline = false
        ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
      await tester.pump(retryRefresh);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text(label), findsOneWidget);
    });

    testWidgets('shows when the number is set and the server has calling on', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
      await _pumpChat(tester, backend: backend, number: number);

      expect(find.text(label), findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text(label),
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(56),
      );
    });

    for (final language in [AppLanguage.english, AppLanguage.hindi]) {
      testWidgets(
        'fits a small phone at 200% text in ${language.englishName}',
        (tester) async {
          final backend = FakeBackend()
            ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
          await _pumpChat(
            tester,
            backend: backend,
            number: number,
            language: language,
            textScale: 2,
            size: const Size(360, 640),
          );

          // Large text pushes it below the fold; it is one scroll away.
          await tester.dragUntilVisible(
            find.text(_l10n(language).chatCallWhatsApp),
            find.byType(Scrollable).first,
            const Offset(0, -100),
          );
          expect(find.text(_l10n(language).chatCallWhatsApp), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('opens wa.me with the digits of the number', (tester) async {
      final launcher = _FakeWhatsAppLauncher();
      final backend = FakeBackend()
        ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
      await _pumpChat(
        tester,
        backend: backend,
        number: number,
        launcher: launcher,
      );

      await tester.tap(find.text(label));
      await tester.pump();

      expect(launcher.links, [Uri.parse('https://wa.me/919876543210')]);
      expect(find.byType(SnackBar), findsNothing);
    });

    for (final language in AppLanguage.values) {
      testWidgets('a failed launch says so in ${language.englishName}', (
        tester,
      ) async {
        final launcher = _FakeWhatsAppLauncher(opens: false);
        final backend = FakeBackend()
          ..json('/health', {'status': 'ok', 'whatsapp_calling': true});
        await _pumpChat(
          tester,
          backend: backend,
          number: number,
          launcher: launcher,
          language: language,
        );

        await tester.tap(find.text(_l10n(language).chatCallWhatsApp));
        await tester.pump();
        await tester.pump();

        expect(launcher.links, hasLength(1));
        expect(
          find.text(_l10n(language).chatCallWhatsAppFailed),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
