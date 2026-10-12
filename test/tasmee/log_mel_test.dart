import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/log_mel.dart';

/// The same synthetic tone as the Python reference that wrote the golden file
/// (see NOTES.md, M9 front end). No recorded audio is involved.
Float32List _synthetic(int n) {
  final x = Float32List(n);
  for (var i = 0; i < n; i++) {
    x[i] =
        (0.3 * math.sin(2 * math.pi * 220 * i / 16000) +
                0.2 * math.sin(2 * math.pi * 1375 * i / 16000) +
                0.05 * math.cos(0.37 * i))
            .toDouble();
  }
  return x;
}

void main() {
  test('log-mel features match the Python reference on a synthetic tone', () {
    final golden =
        jsonDecode(
              File('test/fixtures/tasmee/logmel_golden.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final expected = golden['features'] as List;
    final frames = golden['frames'] as int;
    final got = LogMel.features(_synthetic(golden['samples'] as int));

    expect(got.length, 80);
    expect(got[0].length, frames);
    var worst = 0.0;
    for (var m = 0; m < 80; m++) {
      final row = expected[m] as List;
      for (var t = 0; t < frames; t++) {
        final d = ((row[t] as num).toDouble() - got[m][t]).abs();
        if (d > worst) worst = d;
      }
    }
    // The reference runs librosa in float32; the port runs in double.
    expect(worst, lessThan(1e-3), reason: 'max abs difference $worst');
  });

  test('no audio gives no features', () {
    expect(LogMel.features(Float32List(0)), isEmpty);
  });

  test('features are normalised per bin over time', () {
    final got = LogMel.features(_synthetic(8000));
    for (final row in got) {
      var mean = 0.0;
      for (final v in row) {
        mean += v;
      }
      mean /= row.length;
      expect(mean.abs(), lessThan(1e-6));
    }
  });
}
