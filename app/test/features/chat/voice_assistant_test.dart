import 'dart:async';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/voice_assistant.dart';
import 'package:bhoomiiq/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/languages.dart';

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
      // Soil Advisor's hand-off needs the word soil, so a loose crop question
      // stays unanswered, and a paddy or price word in it does not win.
      'which crop should I grow in my soil': 'soil_crop',
      'my soil suits paddy': 'soil_crop',
      'which crop should I grow': null,
      'what is the price of paddy in my soil': 'paddy_price',
      // Scheme Finder's hand-offs. A loose crop or price question stays out.
      'which government schemes can I get': 'schemes_list',
      'any scheme for farmers': 'schemes_list',
      'how do I apply for PM-KISAN': 'pm_kisan_apply',
      'which crop should I apply for': null,
      // Hindi
      'आज धान का भाव क्या है?': 'paddy_price',
      'मुझे कौन सी सरकारी योजनाएँ मिल सकती हैं?': 'schemes_list',
      'पीएम-किसान के लिए आवेदन कैसे करें?': 'pm_kisan_apply',
      'धान का भाव?': 'paddy_price',
      'क्या मुझे अभी धान बेचना चाहिए?': 'sell_or_wait',
      'धान के पत्ते पीले क्यों हो रहे हैं?': 'yellow_leaves',
      // Chandrabindu and anusvara spell the same word.
      'अभी धान बेचूँ': 'sell_or_wait',
      'अभी धान बेचूं': 'sell_or_wait',
      // Casing, punctuation, extra spaces.
      'ब्लास्ट के लिए कौन सी दवा छिड़कूं': 'blast_spray',
      'गेहूं के लिए कौन सी दवा': null,
      'मेरी मिट्टी में कौन सी फसल उगाऊँ': 'soil_crop',
      'कौन सी फसल उगाऊँ': null,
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
      for (final language in reviewedLanguages) {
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
      for (final language in reviewedLanguages) {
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

    test('the question Soil Advisor types gets the soil answer for any crop', () async {
      // Each top crop is worded into the question. A crop name that is also a
      // price word (paddy, and धान) must not win the match.
      for (final language in reviewedLanguages) {
        final l10n = lookupAppLocalizations(language.locale);
        final names = [
          l10n.cropPaddy,
          l10n.cropMaize,
          l10n.cropGroundnut,
          l10n.cropWheat,
          l10n.cropMustard,
          l10n.cropChickpea,
          l10n.cropMoong,
        ];
        for (final name in names) {
          final question = l10n.soilAdvisorAskTopCrop(name);
          final answer = await assistant.ask(question, language);

          expect(
            answer.clipAsset,
            'assets/audio/soil_crop_${language.code}.wav',
            reason: '${language.code}: $question',
          );
          expect(answer.verdictCrop, isNull, reason: question);
          expect(answer.suggestions, isEmpty, reason: question);
        }
      }
    });

    test('the hand-off answers are not example questions', () {
      for (final language in reviewedLanguages) {
        final questions = assistant.exampleQuestions(language);
        expect(questions, hasLength(3), reason: language.code);
        for (final question in questions) {
          expect(
            matchScriptedQuestion(question),
            isNot(anyOf('blast_spray', 'soil_crop', 'schemes_list', 'pm_kisan_apply')),
            reason: question,
          );
        }
      }
    });

    test('has an answer, a clip and a reply for every language', () async {
      // Adding an AppLanguage without its scripted text must fail here, not
      // as a null-check crash when that language is picked.
      for (final language in reviewedLanguages) {
        final known = await assistant.ask('paddy price', language);
        expect(known.text, isNotEmpty, reason: language.code);
        expect(known.clipAsset, endsWith('_${language.code}.wav'));
        final unknown = await assistant.ask('hello there', language);
        expect(unknown.text, isNotEmpty, reason: language.code);
        expect(unknown.suggestions, hasLength(3), reason: language.code);
      }
    });
  });

  // Value: protects=the PM-KISAN voice answer says what the scheme page says; fails_when=the amount or where to register in the answer differs from the scripted scheme; why_new=the answer is new; seam=none; no_claim=real scheme rules (sample data)
  test('the PM-KISAN answer agrees with the scripted scheme', () async {
    const assistant = ScriptedVoiceAssistant(thinkingDelay: Duration.zero);
    const places = {
      AppLanguage.english: 'Common Service Centre',
      AppLanguage.hindi: 'जन सेवा केंद्र',
    };
    for (final language in reviewedLanguages) {
      final l10n = lookupAppLocalizations(language.locale);
      final answer = await assistant.ask(
        l10n.schemePmKisanAskQuestion,
        language,
      );

      expect(
        answer.clipAsset,
        'assets/audio/pm_kisan_apply_${language.code}.wav',
      );
      for (final fact in ['₹6,000', places[language]!]) {
        expect(answer.text, contains(fact), reason: language.code);
        expect(
          '${l10n.schemePmKisanBenefit} ${l10n.schemePmKisanApply}',
          contains(fact),
          reason: language.code,
        );
      }
    }
  });

  test('every clip a scripted answer can play is bundled', () async {
    final clips = ScriptedVoiceAssistant.clipAssets;
    expect(clips, hasLength(14)); // 7 answers x 2 languages
    expect(clips.toSet(), hasLength(clips.length), reason: 'no duplicates');
    for (final clip in clips) {
      final data = await rootBundle.load(clip);
      expect(data.lengthInBytes, greaterThan(44), reason: '$clip is empty');
    }
  });
}
