import 'dart:convert';
import 'dart:io';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ayah_check.dart';
import 'package:quran_memorization_helper/tasmee/pcm.dart';
import 'package:quran_memorization_helper/tasmee/recognizer.dart';

/// End-to-end checks on the real model, run on this PC only. They are skipped
/// unless the model is in place and the 16 kHz raw clips exist (made by
/// tools/asr_eval; never committed). Set HIFZ_BENCH=1 to score the full
/// benchmark; it writes tools/asr_eval/bench/hyps_dart.jsonl.
const _model = 'tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx';
const _tokens = 'tools/asr_candidates/muno459/sherpa/tokens.txt';
const _raw = 'tools/asr_eval/raw';

Future<AsrWorker> _start() =>
    AsrWorker.start(modelPath: _model, tokensPath: _tokens);

void main() {
  // Windows host only: a System32 copy of onnxruntime.dll is found first and
  // lacks the symbols. Loading the plugin's copy by full path first makes the
  // later load by name reuse it. HIFZ_ORT_DLL names that path.
  setUpAll(() {
    final dll = Platform.environment['HIFZ_ORT_DLL'];
    if (dll != null) DynamicLibrary.open(dll);
  });

  // On Windows the plugin's DLL must be named (see setUpAll); elsewhere the
  // runtime is found by the platform.
  final hostReady =
      !Platform.isWindows || Platform.environment['HIFZ_ORT_DLL'] != null;
  final modelReady =
      hostReady && File(_model).existsSync() && File(_tokens).existsSync();
  final rawReady = Directory(_raw).existsSync();

  test(
    'the five owner recordings are recognised close to their ayahs',
    () async {
      final manifest = [
        for (final l in File('tools/asr_eval/manifest.jsonl').readAsLinesSync())
          if (l.trim().isNotEmpty) jsonDecode(l) as Map<String, dynamic>,
      ];
      final worker = await _start();
      addTearDown(worker.dispose);
      final report = <String>[];
      for (final row in manifest) {
        final id = row['id'] as String;
        final bytes = File('$_raw/owner_$id.raw').readAsBytesSync();
        final text = await worker.transcribe(
          pcm16ToFloat32(Uint8List.fromList(bytes)),
        );
        final check = checkAyah(
          ayahText: row['text'] as String,
          transcript: text,
        );
        report.add(
          '$id accuracy ${(check.accuracy * 100).round()}% | $text',
        );
        expect(text, isNotEmpty, reason: 'nothing heard for $id');
        expect(
          check.accuracy,
          greaterThanOrEqualTo(0.8),
          reason: 'word accuracy for $id',
        );
      }
      // ignore: avoid_print
      print(report.join('\n'));
    },
    skip:
        !(modelReady && rawReady)
            ? 'model, raw clips or HIFZ_ORT_DLL not present'
            : false,
    timeout: const Timeout(Duration(minutes: 10)),
  );

  test(
    'full benchmark transcripts for the official scorer (HIFZ_BENCH=1)',
    () async {
      final rows = [
        for (final l in File(
          'tools/asr_eval/bench/benchmark.jsonl',
        ).readAsLinesSync())
          if (l.trim().isNotEmpty) jsonDecode(l) as Map<String, dynamic>,
      ];
      final worker = await _start();
      addTearDown(worker.dispose);
      final out = File('tools/asr_eval/bench/hyps_dart.jsonl').openWrite();
      var done = 0;
      for (final row in rows) {
        final id = row['id'] as String;
        final bytes = File(
          '$_raw/${id.replaceAll('/', '__')}.raw',
        ).readAsBytesSync();
        final text = await worker.transcribe(
          pcm16ToFloat32(Uint8List.fromList(bytes)),
        );
        out.writeln(jsonEncode({'id': id, 'text': text}));
        done++;
        if (done % 100 == 0) {
          // ignore: avoid_print
          print('$done/${rows.length}');
        }
      }
      await out.close();
      expect(done, rows.length);
    },
    skip:
        !(modelReady &&
                rawReady &&
                Platform.environment['HIFZ_BENCH'] == '1')
            ? 'set HIFZ_BENCH=1 with the model and raw clips in place'
            : false,
    timeout: const Timeout(Duration(hours: 2)),
  );
}
