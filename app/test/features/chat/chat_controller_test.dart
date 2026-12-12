import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:bhoomiiq/shared/widgets/mic_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

typedef _Rig = ({
  ProviderContainer container,
  ProviderSubscription<ChatState> subscription,
  ChatController controller,
});

void main() {
  late FakeVoiceAssistant assistant;
  late FakeAnswerPlayer player;

  setUp(() {
    assistant = FakeVoiceAssistant();
    player = FakeAnswerPlayer();
  });

  /// A container with the fakes wired in. The listener keeps the autoDispose
  /// controller alive until the test closes it.
  _Rig rig({Duration listening = const Duration(hours: 1)}) {
    final container = ProviderContainer(
      overrides: [
        voiceAssistantProvider.overrideWithValue(assistant),
        answerPlayerProvider.overrideWithValue(player),
        listeningDurationProvider.overrideWithValue(listening),
        selectedLanguageProvider.overrideWith((ref) => AppLanguage.english),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(chatControllerProvider, (_, _) {});
    return (
      container: container,
      subscription: subscription,
      controller: container.read(chatControllerProvider.notifier),
    );
  }

  ChatState chatOf(_Rig r) => r.container.read(chatControllerProvider);

  group('mic state transitions', () {
    test('idle -> listening -> thinking -> speaking -> idle', () async {
      assistant.hold = true;
      player.hold = true;
      final r = rig();
      expect(chatOf(r).mic, MicState.idle);

      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.listening);

      // A second tap stops listening early; the scripted question is "heard".
      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.thinking);
      expect(chatOf(r).messages.single.role, ChatRole.user);
      expect(chatOf(r).messages.single.text, 'question one');

      assistant.release();
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.speaking);
      expect(player.played, ['assets/audio/fake.wav']);
      final answer = chatOf(r).messages.last;
      expect(answer.role, ChatRole.assistant);
      expect(chatOf(r).speakingMessageId, answer.id);

      player.finish();
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
      expect(chatOf(r).speakingMessageId, isNull);
      expect(chatOf(r).messages, hasLength(2));
    });

    test('listening ends by itself after the listening duration', () async {
      player.hold = true;
      final r = rig(listening: Duration.zero);
      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.listening);
      await pumpEventQueue();
      expect(assistant.asked, ['question one']);
      expect(chatOf(r).mic, MicState.speaking);
    });

    test('a tap while thinking is ignored', () async {
      assistant.hold = true;
      final r = rig();
      r.controller.tapMic();
      r.controller.tapMic(); // -> thinking
      r.controller.tapMic();
      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.thinking);
      expect(assistant.asked, hasLength(1));
      expect(chatOf(r).messages, hasLength(1));
    });

    test('a tap while speaking cuts the clip and returns to idle', () async {
      player.hold = true;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.speaking);
      final stopsBefore = player.stops;

      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.idle);
      expect(player.stops, greaterThan(stopsBefore));

      // The cut clip finishing late must not touch the state again.
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
      expect(chatOf(r).messages.last.clipAsset, isNotNull);
    });

    test('each mic turn hears the next scripted question, then wraps around',
        () async {
      assistant.clipAsset = null; // text only, so every turn ends at idle
      final r = rig();
      for (var i = 0; i < 4; i++) {
        r.controller.tapMic();
        r.controller.tapMic();
        await pumpEventQueue();
        expect(chatOf(r).mic, MicState.idle);
      }
      expect(assistant.asked, [
        'question one',
        'question two',
        'question three',
        'question one',
      ]);
    });
  });

  group('typed questions', () {
    test('blank text is ignored and nothing is sent', () {
      final r = rig();
      expect(r.controller.submitText(''), isFalse);
      expect(r.controller.submitText('   \n '), isFalse);
      expect(assistant.asked, isEmpty);
      expect(chatOf(r).messages, isEmpty);
      expect(chatOf(r).mic, MicState.idle);
    });

    test('typing skips listening: idle -> thinking, trimmed text', () async {
      assistant.hold = true;
      final r = rig();
      expect(r.controller.submitText('  paddy price  '), isTrue);
      expect(chatOf(r).mic, MicState.thinking);
      expect(chatOf(r).messages.single.text, 'paddy price');
    });

    test('is refused while listening or thinking', () async {
      assistant.hold = true;
      final r = rig();
      r.controller.tapMic();
      expect(r.controller.submitText('a'), isFalse); // listening
      r.controller.tapMic();
      expect(r.controller.submitText('b'), isFalse); // thinking
      expect(assistant.asked, ['question one']);
    });

    test('while speaking, stops the clip and asks the new question', () async {
      player.hold = true;
      final r = rig();
      r.controller.submitText('first');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.speaking);

      assistant.hold = true;
      expect(r.controller.submitText('second'), isTrue);
      expect(chatOf(r).mic, MicState.thinking);
      expect(player.stops, greaterThan(0));
      expect(assistant.asked, ['first', 'second']);

      // The first clip being cut must not flip the state back to idle.
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.thinking);
    });
  });

  group('answers and clips', () {
    test('an answer without a clip goes straight back to idle, text only',
        () async {
      assistant.clipAsset = null;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
      expect(player.played, isEmpty);
      expect(chatOf(r).messages.last.clipAsset, isNull);
      expect(chatOf(r).messages.last.text, 'answer to hello');
    });

    test('a clip that cannot play loses its replay and the chat carries on',
        () async {
      player.playResult = false;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
      final answer = chatOf(r).messages.last;
      expect(answer.text, 'answer to hello', reason: 'text stays');
      expect(answer.clipAsset, isNull, reason: 'no replay for a dead clip');
    });

    test('an assistant failure adds an error bubble and returns to idle',
        () async {
      assistant.fail = true;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
      expect(chatOf(r).messages.last.isError, isTrue);
      expect(chatOf(r).messages.last.clipAsset, isNull);
    });
  });

  group('replay', () {
    test('plays that answer again', () async {
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(player.played, hasLength(1));
      final answerId = chatOf(r).messages.last.id;

      player.hold = true;
      r.controller.replay(answerId);
      expect(chatOf(r).mic, MicState.speaking);
      expect(chatOf(r).speakingMessageId, answerId);
      expect(player.played, hasLength(2));

      player.finish();
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
    });

    test('tapping replay on the answer that is playing stops it', () async {
      player.hold = true;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      final answerId = chatOf(r).messages.last.id;
      expect(chatOf(r).mic, MicState.speaking);

      r.controller.replay(answerId);
      expect(chatOf(r).mic, MicState.idle);
      expect(player.played, hasLength(1), reason: 'stopped, not restarted');
    });

    test('replaying another answer cuts the one that is playing', () async {
      final r = rig();
      r.controller.submitText('a'); // user 0, answer 1
      await pumpEventQueue();
      r.controller.submitText('b'); // user 2, answer 3
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);

      player.hold = true;
      r.controller.replay(1);
      expect(chatOf(r).speakingMessageId, 1);
      r.controller.replay(3);
      expect(chatOf(r).speakingMessageId, 3);
      expect(chatOf(r).mic, MicState.speaking);

      // The first clip being cut must not flip the state back to idle.
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.speaking);
      expect(chatOf(r).speakingMessageId, 3);

      player.finish();
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.idle);
    });

    test('is ignored while thinking, and for a message with no clip', () async {
      assistant.hold = true;
      final r = rig();
      r.controller.submitText('hello');
      r.controller.replay(0);
      expect(player.played, isEmpty);
      expect(chatOf(r).mic, MicState.thinking);

      assistant.release();
      await pumpEventQueue();
      expect(player.played, hasLength(1), reason: 'the answer played once');

      // The user's own bubble (id 0) has no clip, so there is nothing to replay.
      r.controller.replay(0);
      expect(player.played, hasLength(1));
      expect(chatOf(r).mic, MicState.idle);
    });

    // Value: protects=a replay tap while the mic is listening is ignored, so no clip talks over the user; fails_when=listening is dropped from replay's early-return guard; why_new=the thinking-case test above covers only the other half of that guard; seam=none; no_claim=none beyond protects
    test('is ignored while listening', () async {
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      final answerId = chatOf(r).messages.last.id;
      expect(player.played, hasLength(1));

      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.listening);
      r.controller.replay(answerId);

      expect(player.played, hasLength(1), reason: 'no clip over the user');
      expect(chatOf(r).mic, MicState.listening);
    });
  });

  group('leaving the screen', () {
    test('mid-thinking: the late answer is dropped and nothing plays', () async {
      assistant.hold = true;
      final r = rig();
      r.controller.submitText('hello');
      expect(chatOf(r).mic, MicState.thinking);
      final stopsBefore = player.stops;

      r.subscription.close(); // the screen is gone
      await pumpEventQueue();
      assistant.release(); // the answer arrives late
      await pumpEventQueue(); // must not throw or play

      expect(player.played, isEmpty);
      expect(player.stops, greaterThan(stopsBefore));
    });

    test('mid-speaking: the clip is stopped', () async {
      player.hold = true;
      final r = rig();
      r.controller.submitText('hello');
      await pumpEventQueue();
      expect(chatOf(r).mic, MicState.speaking);
      final stopsBefore = player.stops;

      r.subscription.close();
      await pumpEventQueue();
      expect(player.stops, greaterThan(stopsBefore));
    });

    test('mid-listening: the listening timer is cancelled', () async {
      final r = rig(listening: const Duration(milliseconds: 30));
      r.controller.tapMic();
      expect(chatOf(r).mic, MicState.listening);

      r.subscription.close();
      // gstack-timing-ok: waits past the 30 ms timer to prove it was cancelled; a pass never depends on timing
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(assistant.asked, isEmpty, reason: 'no question after leaving');
    });
  });
}
