import 'dart:async';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('matchScriptedQuestion', () {
    // text -> scripted question id (null = no match)
    const cases = <String, String?>{
      // English
      'What is the price of paddy today?': 'paddy_price',
      'paddy rate': 'paddy_price',
      'Should I sell my paddy now?': 'sell_or_wait',
      'wait or sell?': 'sell_or_wait',
      'Why are my paddy leaves turning yellow?': 'yellow_leaves',
      'my crop has spots': 'yellow_leaves',
      // The hand-off answer needs a spray or medicine word; "blast" alone stays
      // with the first entry that knows it.
      'which medicine should I spray for blast': 'blast_spray',
      'my crop has blast': 'yellow_leaves',
      // It also needs the disease: loose spray questions about another crop
      // must not get the rice blast dosage.
      'which medicine for wheat rust': null,
      'what dose of fungicide for maize': null,
      'spray': null,
      // Hindi
      'आज धान का भाव क्या है?': 'paddy_price',
      'धान का भाव?': 'paddy_price',
      'क्या मुझे अभी धान बेचना चाहिए?': 'sell_or_wait',
      'धान के पत्ते पीले क्यों हो रहे हैं?': 'yellow_leaves',
      // Chandrabindu and anusvara spell the same word.
      'अभी धान बेचूँ': 'sell_or_wait',
      'अभी धान बेचूं': 'sell_or_wait',
      // Casing, punctuation, extra spaces.
      'ब्लास्ट के लिए कौन सी दवा छिड़कूं': 'blast_spray',
      'गेहूं के लिए कौन सी दवा': null,
      'गेहूं के लिए कौन सी दवाई': null,
      '  PADDY   PRICE!!!  ': 'paddy_price',
      'paddy,price;today': 'paddy_price',
      // A word must match whole: "rice" is a keyword, "price" is not "rice".
      'enterprise pricey': null,
      // Nothing matches.
      'hello there': null,
      'what is the weather': null,
      '': null,
      '   ': null,
      '???': null,
    };

    cases.forEach((text, expected) {
      test('"$text" -> ${expected ?? 'no match'}', () {
        expect(matchScriptedQuestion(text), expected);
      });
    });

    test('more keyword hits beat fewer: "paddy" alone loses to "sell"+"now"', () {
      expect(matchScriptedQuestion('sell paddy now'), 'sell_or_wait');
    });

    test('a tie goes to the first scripted question', () {
      // One price keyword and one sell keyword.
      expect(matchScriptedQuestion('paddy sell'), 'paddy_price');
    });

    test('every example question matches its own answer in both languages', () {
      const assistant = ScriptedVoiceAssistant();
      const expectedOrder = ['paddy_price', 'sell_or_wait', 'yellow_leaves'];
      for (final language in AppLanguage.values) {
        final questions = assistant.exampleQuestions(language);
        expect(questions, hasLength(expectedOrder.length));
        for (var i = 0; i < questions.length; i++) {
          expect(
            matchScriptedQuestion(questions[i]),
            expectedOrder[i],
            reason: '${language.code}: ${questions[i]}',
          );
        }
      }
    });
  });

  group('ScriptedVoiceAssistant', () {
    const assistant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);

    test('answers a known question in the selected language with its clip',
        () async {
      final en = await assistant.ask(
        'What is the price of paddy today?',
        AppLanguage.english,
      );
      expect(en.text, contains('₹2,090'));
      expect(en.clipAsset, 'assets/audio/paddy_price_en.wav');
      expect(en.suggestions, isEmpty);

      final hi = await assistant.ask('धान का भाव?', AppLanguage.hindi);
      expect(hi.text, contains('₹2,090'));
      expect(hi.text, contains('बरगढ़'));
      expect(hi.clipAsset, 'assets/audio/paddy_price_hi.wav');
    });

    test('a Hindi question typed while English is selected is answered in English',
        () async {
      final answer = await assistant.ask('धान का भाव?', AppLanguage.english);
      expect(answer.text, startsWith('Paddy is'));
    });

    test('an unknown question gets the polite reply with three examples and no clip',
        () async {
      final en = await assistant.ask('hello there', AppLanguage.english);
      expect(en.text, contains('Try one of these'));
      expect(en.clipAsset, isNull);
      expect(en.suggestions, assistant.exampleQuestions(AppLanguage.english));
      expect(en.suggestions, hasLength(3));

      final hi = await assistant.ask('नमस्ते', AppLanguage.hindi);
      expect(hi.text, contains('इनमें से कोई एक'));
      expect(hi.suggestions, assistant.exampleQuestions(AppLanguage.hindi));
    });

    testWidgets('the thinking pause is the injected duration', (tester) async {
      var done = false;
      const slow = ScriptedVoiceAssistant(
        thinkingDelay: Duration(milliseconds: 500),
      );
      unawaited(
        slow.ask('paddy price', AppLanguage.english).then((_) => done = true),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(done, isFalse, reason: 'still thinking');
      await tester.pump(const Duration(milliseconds: 200));
      expect(done, isTrue);
    });

    test('the question Crop Doctor types gets the blast spray answer', () async {
      // The ARB text and the scripted keywords are kept in two files, so this
      // reads the real strings: a copy edit that stops matching fails here.
      for (final language in AppLanguage.values) {
        final question =
            lookupAppLocalizations(language.locale).cropDoctorAskRiceBlast;
        final answer = await assistant.ask(question, language);

        expect(
          answer.clipAsset,
          'assets/audio/blast_spray_${language.code}.wav',
          reason: language.code,
        );
        expect(answer.text, contains('1.5'), reason: language.code);
        expect(answer.suggestions, isEmpty, reason: language.code);
      }
    });

    test('the hand-off answer is not an example question', () {
      for (final language in AppLanguage.values) {
        final questions = assistant.exampleQuestions(language);
        expect(questions, hasLength(3), reason: language.code);
        for (final question in questions) {
          expect(
            matchScriptedQuestion(question),
            isNot('blast_spray'),
            reason: question,
          );
        }
      }
    });

    test('has an answer, a clip and a reply for every language', () async {
      // Adding an AppLanguage without its scripted text must fail here, not
      // as a null-check crash when that language is picked.
      for (final language in AppLanguage.values) {
        final known = await assistant.ask('paddy price', language);
        expect(known.text, isNotEmpty, reason: language.code);
        expect(known.clipAsset, endsWith('_${language.code}.wav'));
        final unknown = await assistant.ask('hello there', language);
        expect(unknown.text, isNotEmpty, reason: language.code);
        expect(unknown.suggestions, hasLength(3), reason: language.code);
      }
    });
  });

  test('every clip a scripted answer can play is bundled', () async {
    final clips = ScriptedVoiceAssistant.clipAssets;
    expect(clips, hasLength(8)); // 4 answers x 2 languages
    expect(clips.toSet(), hasLength(clips.length), reason: 'no duplicates');
    for (final clip in clips) {
      final data = await rootBundle.load(clip);
      expect(data.lengthInBytes, greaterThan(44), reason: '$clip is empty');
    }
  });
}
