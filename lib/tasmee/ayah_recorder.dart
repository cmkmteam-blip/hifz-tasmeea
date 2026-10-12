import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

import 'pcm.dart';

/// Records one recitation as 16 kHz mono PCM (PLAN 11.5). The audio stays in
/// memory on this phone and is never written to storage or sent anywhere.
class AyahRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  final BytesBuilder _pcm = BytesBuilder(copy: false);
  final StreamController<double> _levels = StreamController<double>.broadcast();
  StreamSubscription<Uint8List>? _sub;

  /// Peak input level 0–1 for the live meter.
  Stream<double> get levels => _levels.stream;

  /// Whether the microphone may be used; asks the system when [request].
  Future<bool> hasPermission({bool request = true}) =>
      _recorder.hasPermission(request: request);

  Future<void> start() async {
    _pcm.clear();
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );
    _sub = stream.listen((chunk) {
      _pcm.add(chunk);
      if (!_levels.isClosed) _levels.add(pcm16Peak(chunk));
    });
  }

  /// Everything recorded so far, without stopping (for live checks).
  Float32List snapshot() => pcm16ToFloat32(_pcm.toBytes());

  /// Stops and returns everything recorded since [start].
  Future<Float32List> stop() async {
    await _recorder.stop();
    await _sub?.cancel();
    _sub = null;
    return pcm16ToFloat32(_pcm.takeBytes());
  }

  Future<void> cancel() async {
    await _sub?.cancel();
    _sub = null;
    _pcm.clear();
    await _recorder.cancel();
  }

  Future<void> dispose() async {
    await cancel();
    await _levels.close();
    await _recorder.dispose();
  }
}
