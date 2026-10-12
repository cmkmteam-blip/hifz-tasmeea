import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:onnxruntime/onnxruntime.dart';

import 'ctc_decode.dart';
import 'log_mel.dart';

/// Runs the recitation model in a background isolate (PLAN 11.4, 11.5): the
/// model loads once, and every recording is decoded off the UI thread.
/// Input: 16 kHz mono floats. Output: the diacritized transcript, words
/// separated by spaces.
///
/// The front end is [LogMel] (ported and checked against the Python reference)
/// and the model runs in onnxruntime: sherpa-onnx's built-in features differed
/// from the training front end by about 3 WER points on the benchmark.
class AsrWorker {
  AsrWorker._(this._isolate, this._commands);

  /// Status tags of every reply from the worker.
  static const _ok = 'ok';
  static const _error = 'error';

  final Isolate _isolate;
  final SendPort _commands;
  bool _disposed = false;

  static Future<AsrWorker> start({
    required String modelPath,
    required String tokensPath,
  }) async {
    final ready = ReceivePort();
    final isolate = await Isolate.spawn(
      _entry,
      _Init(ready.sendPort, modelPath, tokensPath),
      errorsAreFatal: true,
    );
    final reply = await ready.first as List;
    ready.close();
    if (reply[0] != _ok) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError(reply[1] as String);
    }
    return AsrWorker._(isolate, reply[1] as SendPort);
  }

  /// Decodes one recording. Throws if the worker was disposed.
  Future<String> transcribe(Float32List samples) async {
    if (_disposed) throw StateError('AsrWorker is disposed');
    final reply = ReceivePort();
    _commands.send(_Job(samples, reply.sendPort));
    final result = await reply.first as List;
    reply.close();
    if (result[0] != _ok) throw StateError(result[1] as String);
    return result[1] as String;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _commands.send(null);
    _isolate.kill(priority: Isolate.beforeNextEvent);
  }

  static void _entry(_Init init) {
    final OrtSession session;
    final List<String> pieces;
    try {
      pieces = _readPieces(init.tokensPath);
      final options =
          OrtSessionOptions()
            ..setIntraOpNumThreads(2)
            ..setSessionGraphOptimizationLevel(
              GraphOptimizationLevel.ortEnableAll,
            );
      // The plugin's fromFile mangles Windows paths (narrow-string conversion),
      // so the Windows host, used by tests only, loads the bytes instead.
      // Android keeps fromFile, which avoids holding 132 MB twice.
      session =
          Platform.isWindows
              ? OrtSession.fromBuffer(
                File(init.modelPath).readAsBytesSync(),
                options,
              )
              : OrtSession.fromFile(File(init.modelPath), options);
      options.release();
    } catch (e) {
      init.ready.send([_error, 'model failed to load: $e']);
      return;
    }
    final commands = ReceivePort();
    init.ready.send([_ok, commands.sendPort]);
    commands.listen((message) {
      if (message == null) {
        session.release();
        commands.close();
        return;
      }
      final job = message as _Job;
      try {
        job.reply.send([_ok, _transcribe(session, pieces, job.samples)]);
      } catch (e) {
        job.reply.send([_error, 'decode failed: $e']);
      }
    });
  }

  static String _transcribe(
    OrtSession session,
    List<String> pieces,
    Float32List samples,
  ) {
    final feats = LogMel.features(samples);
    if (feats.isEmpty) return '';
    final mels = feats.length;
    final frames = feats[0].length;
    final flat = Float32List(mels * frames);
    for (var m = 0; m < mels; m++) {
      final row = feats[m];
      for (var t = 0; t < frames; t++) {
        flat[m * frames + t] = row[t];
      }
    }
    final input = OrtValueTensor.createTensorWithDataList(flat, [
      1,
      mels,
      frames,
    ]);
    final length = OrtValueTensor.createTensorWithDataList(
      Int64List.fromList([frames]),
      [1],
    );
    final runOptions = OrtRunOptions();
    final outputs = session.run(runOptions, {
      'audio_signal': input,
      'length': length,
    });
    try {
      final logits = outputs[0] as OrtValueTensor;
      final nested = logits.value as List; // [1][frames][vocab]
      final steps = nested[0] as List;
      final vocab = (steps[0] as List).length;
      final flatLp = Float32List(steps.length * vocab);
      for (var t = 0; t < steps.length; t++) {
        final row = steps[t] as List;
        for (var v = 0; v < vocab; v++) {
          flatLp[t * vocab + v] = (row[v] as num).toDouble();
        }
      }
      return CtcDecode.decode(flatLp, steps.length, vocab, pieces);
    } finally {
      for (final v in outputs) {
        v?.release();
      }
      input.release();
      length.release();
      runOptions.release();
    }
  }

  /// `piece id` per line, as in tokens.txt; the blank is the last id.
  static List<String> _readPieces(String path) {
    final byId = <int, String>{};
    for (final line in File(path).readAsLinesSync()) {
      final cut = line.lastIndexOf(' ');
      if (cut <= 0) continue;
      final id = int.tryParse(line.substring(cut + 1));
      if (id == null) continue;
      byId[id] = line.substring(0, cut);
    }
    final max = byId.keys.fold<int>(0, (a, b) => a > b ? a : b);
    return [for (var i = 0; i <= max; i++) byId[i] ?? ''];
  }
}

class _Init {
  const _Init(this.ready, this.modelPath, this.tokensPath);
  final SendPort ready;
  final String modelPath;
  final String tokensPath;
}

class _Job {
  const _Job(this.samples, this.reply);
  final Float32List samples;
  final SendPort reply;
}
