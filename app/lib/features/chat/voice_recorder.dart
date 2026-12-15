import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:record/record.dart';

import '../../core/api/api_client.dart';

/// Records the farmer's question.
abstract interface class VoiceRecorder {
  /// Starts recording. Returns false when the microphone is not allowed, and
  /// throws when there is none.
  Future<bool> start();

  /// Ends the recording and returns it as a WAV file, or null when it is too
  /// short to hold a question.
  Future<Uint8List?> stop();

  /// Ends the recording and throws it away. Safe when nothing is recording.
  Future<void> cancel();

  Future<void> dispose();
}

/// Speech models listen at 16 kHz in one channel; more would only take longer
/// to send over a village connection.
const _sampleRate = 16000;

/// Less than this, 0.4 seconds, is a slip of the finger.
const _shortestBytes = _sampleRate * 2 * 4 ~/ 10;

/// Records through the microphone into memory. Nothing is saved on the phone.
class MicVoiceRecorder implements VoiceRecorder {
  AudioRecorder? _recorder;
  BytesBuilder _samples = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _listener;
  Completer<void>? _ended;

  @override
  Future<bool> start() async {
    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) return false;
    _samples = BytesBuilder(copy: false);
    final ended = _ended = Completer<void>();
    final stream = await recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _sampleRate,
        numChannels: 1,
        noiseSuppress: true,
      ),
    );
    _listener = stream.listen(
      _samples.add,
      onDone: () {
        if (!ended.isCompleted) ended.complete();
      },
    );
    return true;
  }

  @override
  Future<Uint8List?> stop() async {
    await _recorder?.stop();
    // The last samples can still be on their way when stop returns.
    await _ended?.future.timeout(
      const Duration(milliseconds: 500),
      onTimeout: () {},
    );
    await _listener?.cancel();
    _listener = null;
    final samples = _samples.takeBytes();
    return samples.length < _shortestBytes ? null : wavFile(samples);
  }

  @override
  Future<void> cancel() async {
    await _listener?.cancel();
    _listener = null;
    _samples.clear();
    await _recorder?.cancel();
  }

  @override
  Future<void> dispose() async {
    await _listener?.cancel();
    await _recorder?.dispose();
    _recorder = null;
  }
}

/// [samples], 16-bit one-channel sound at [_sampleRate], as a WAV file.
Uint8List wavFile(Uint8List samples) {
  final header = ByteData(44);
  void text(int at, String value) {
    for (var i = 0; i < value.length; i++) {
      header.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  header.setUint32(4, 36 + samples.length, Endian.little);
  text(8, 'WAVEfmt ');
  header.setUint32(16, 16, Endian.little); // size of the format part
  header.setUint16(20, 1, Endian.little); // uncompressed
  header.setUint16(22, 1, Endian.little); // channels
  header.setUint32(24, _sampleRate, Endian.little);
  header.setUint32(28, _sampleRate * 2, Endian.little); // bytes a second
  header.setUint16(32, 2, Endian.little); // bytes a sample
  header.setUint16(34, 16, Endian.little); // bits a sample
  text(36, 'data');
  header.setUint32(40, samples.length, Endian.little);
  return (BytesBuilder(copy: false)
        ..add(header.buffer.asUint8List())
        ..add(samples))
      .takeBytes();
}

/// The microphone, or null in demo mode, where nothing is ever recorded.
final voiceRecorderProvider = Provider<VoiceRecorder?>((ref) {
  if (ref.watch(apiClientProvider) == null) return null;
  final recorder = MicVoiceRecorder();
  ref.onDispose(recorder.dispose);
  return recorder;
});

/// Opens the phone's settings page for this app, where the microphone can be
/// allowed. Returns false when the phone has no such page. A provider, so
/// tests can swap it.
final appSettingsOpenerProvider = Provider<Future<bool> Function()>(
  (ref) => openAppSettings,
);

/// The longest question recorded. Tapping the mic ends it sooner.
final longestQuestionProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 20),
);
