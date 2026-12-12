// Value: protects=the real answer player reports an unplayable clip as false and never throws, play after play; fails_when=the catch in JustAudioAnswerPlayer.play is removed or rethrows, or stop throws after a failed play; why_new=every other test swaps in FakeAnswerPlayer, so the real class is never run; seam=none; no_claim=real audio output (no platform plugin runs under flutter test; clips are checked on a device)
import 'dart:async';

import 'package:bhoomiiq/features/chat/chat_controller.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_test/flutter_test.dart';

/// `flutter test` has no just_audio plugin, which is the same situation as
/// Windows desktop. just_audio itself reports one more MissingPluginException
/// (`disposeAllPlayers`) from a future it does not hand back, so the player
/// cannot catch it. Collect it here so it cannot fail the test, and check that
/// nothing else leaks.
Future<T> _withoutPlatformPlugin<T>(Future<T> Function() body) async {
  final leaked = <Object>[];
  final done = Completer<T>();
  runZonedGuarded(() async {
    try {
      done.complete(await body());
    } catch (error, stack) {
      done.completeError(error, stack);
    }
  }, (error, stack) => leaked.add(error));
  final result = await done.future.timeout(const Duration(seconds: 10));
  await pumpEventQueue();
  expect(
    leaked.whereType<MissingPluginException>(),
    hasLength(leaked.length),
    reason: 'only the missing plugin may leak from just_audio: $leaked',
  );
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JustAudioAnswerPlayer without a platform audio plugin', () {
    test('play reports false instead of throwing', () async {
      final player = JustAudioAnswerPlayer();

      final played = await _withoutPlatformPlugin(
        () => player.play('assets/audio/paddy_price_en.wav'),
      );

      expect(played, isFalse);
    });

    test('the next play and stop still work after a failed play', () async {
      final player = JustAudioAnswerPlayer();

      final results = await _withoutPlatformPlugin(() async {
        final first = await player.play('assets/audio/paddy_price_en.wav');
        final second = await player.play('assets/audio/sell_or_wait_en.wav');
        await player.stop();
        return [first, second];
      });

      expect(results, [false, false]);
    });
  });
}
