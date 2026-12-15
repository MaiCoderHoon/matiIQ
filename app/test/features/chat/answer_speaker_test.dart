// Value: protects=spoken answers use the server's audio when it has some and fall back to the phone's voice when it has none; fails_when=ServerAnswerSpeaker throws or returns true on a 404/501/503, empty or non-audio reply, CompositeAnswerSpeaker skips the server or the phone, or stop lets a cut answer start another voice; why_new=every other test swaps in a fake speaker, so the real classes never run; seam=FakeBackend for the server, fake players for the sound; no_claim=real audio output (checked on a device)
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/features/chat/answer_speaker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';

/// Plays what it is given. With [hold] set, a clip "plays" until [stop].
class _SpeechPlayer implements SpeechPlayer {
  final played = <Uint8List>[];
  final types = <String?>[];
  int stops = 0;
  bool hold = false;
  bool playResult = true;
  Completer<bool>? _current;

  @override
  Future<bool> play(Uint8List audio, String? contentType) {
    played.add(audio);
    types.add(contentType);
    if (!hold) return Future.value(playResult);
    return (_current = Completer<bool>()).future;
  }

  @override
  Future<void> stop() async {
    stops++;
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete(true);
  }

  @override
  Future<void> dispose() async {}
}

class _PhoneSpeaker implements AnswerSpeaker {
  final spoken = <(String, AppLanguage)>[];
  bool hasVoice = true;
  int stops = 0;

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    spoken.add((text, language));
    return hasVoice;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  final audio = Uint8List.fromList([1, 2, 3, 4]);
  late FakeBackend backend;
  late _SpeechPlayer player;
  late _PhoneSpeaker phone;
  late ServerAnswerSpeaker server;
  late CompositeAnswerSpeaker both;

  setUp(() {
    backend = FakeBackend();
    player = _SpeechPlayer();
    phone = _PhoneSpeaker();
    server = ServerAnswerSpeaker(backend.client, player);
    both = CompositeAnswerSpeaker([server, phone]);
  });

  group('ServerAnswerSpeaker', () {
    test('sends the text and language, and plays the audio it gets', () async {
      backend.bytes('/chat/speak', audio);

      final spoken = await server.speak('namaste', AppLanguage.hindi);

      expect(spoken, isTrue);
      expect(player.played, [audio]);
      expect(player.types, ['audio/wav']);
      final request = backend.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/chat/speak');
      expect(request.data, {'text': 'namaste', 'language': 'hi'});
    });

    for (final status in [404, 501, 503]) {
      test('a $status means no audio, without throwing', () async {
        backend.bytes('/chat/speak', Uint8List(0), status: status);

        expect(await server.speak('hello', AppLanguage.english), isFalse);
        expect(player.played, isEmpty);
      });
    }

    test('a server that was never told about /chat/speak (404)', () async {
      expect(await server.speak('hello', AppLanguage.english), isFalse);
      expect(player.played, isEmpty);
    });

    test('an unreachable server means no audio', () async {
      backend.offline = true;

      expect(await server.speak('hello', AppLanguage.english), isFalse);
      expect(player.played, isEmpty);
    });

    test('an empty reply or an error body is not audio', () async {
      backend.bytes('/chat/speak', Uint8List(0));
      expect(await server.speak('hello', AppLanguage.english), isFalse);

      backend.bytes(
        '/chat/speak',
        Uint8List.fromList(utf8.encode('{"detail":"off"}')),
        contentType: 'application/json',
      );
      expect(await server.speak('hello', AppLanguage.english), isFalse);
      expect(player.played, isEmpty);
    });

    test('audio that cannot be played means no audio', () async {
      backend.bytes('/chat/speak', audio);
      player.playResult = false;

      expect(await server.speak('hello', AppLanguage.english), isFalse);
    });

    test('stop cuts the audio that is playing', () async {
      backend.bytes('/chat/speak', audio);
      player.hold = true;

      var finished = false;
      final speaking = server.speak('hello', AppLanguage.english).then((v) {
        finished = true;
        return v;
      });
      await pumpEventQueue();
      expect(player.played, [audio]);
      expect(finished, isFalse);

      final stopsBefore = player.stops;
      await server.stop();
      // Cut short is not a failure, so no other voice takes over.
      expect(await speaking, isTrue);
      expect(player.stops, greaterThan(stopsBefore));
    });

    test('stop while the server is still making audio plays nothing', () async {
      backend.bytes('/chat/speak', audio);
      final gate = Completer<void>();
      backend.hold = gate.future;

      final speaking = server.speak('hello', AppLanguage.english);
      await pumpEventQueue();
      await server.stop();
      gate.complete();

      expect(await speaking, isTrue);
      expect(player.played, isEmpty);
    });
  });

  group('CompositeAnswerSpeaker', () {
    test('the server speaks and the phone stays silent', () async {
      backend.bytes('/chat/speak', audio);

      expect(await both.speak('hello', AppLanguage.english), isTrue);
      expect(player.played, [audio]);
      expect(phone.spoken, isEmpty);
    });

    for (final status in [404, 503]) {
      test('a $status from the server falls back to the phone', () async {
        backend.bytes('/chat/speak', Uint8List(0), status: status);

        expect(await both.speak('namaste', AppLanguage.hindi), isTrue);
        expect(phone.spoken, [('namaste', AppLanguage.hindi)]);
      });
    }

    test('both failing reports that nothing could be heard', () async {
      backend.bytes('/chat/speak', Uint8List(0), status: 503);
      phone.hasVoice = false;

      expect(await both.speak('hello', AppLanguage.odia), isFalse);
      expect(phone.spoken, hasLength(1));
    });

    test('stop while the server is busy does not wake the phone', () async {
      backend.bytes('/chat/speak', Uint8List(0), status: 503);
      final gate = Completer<void>();
      backend.hold = gate.future;

      final speaking = both.speak('hello', AppLanguage.english);
      await pumpEventQueue();
      await both.stop();
      gate.complete();

      expect(await speaking, isTrue);
      expect(phone.spoken, isEmpty);
      expect(phone.stops, 1);
    });

    test('stop cuts the server audio mid-playback', () async {
      backend.bytes('/chat/speak', audio);
      player.hold = true;

      final speaking = both.speak('hello', AppLanguage.english);
      await pumpEventQueue();
      await both.stop();

      expect(await speaking, isTrue);
      expect(phone.spoken, isEmpty);
    });
  });
}
