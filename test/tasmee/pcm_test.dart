import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/pcm.dart';

void main() {
  test('16-bit little-endian PCM maps to floats in [-1, 1)', () {
    final bytes = Uint8List.fromList([
      0x00, 0x00, // 0
      0x00, 0x40, // 16384 -> 0.5
      0x00, 0x80, // -32768 -> -1
      0xff, 0x7f, // 32767 -> just under 1
    ]);
    final f = pcm16ToFloat32(bytes);
    expect(f.length, 4);
    expect(f[0], 0);
    expect(f[1], closeTo(0.5, 1e-6));
    expect(f[2], -1);
    expect(f[3], closeTo(32767 / 32768, 1e-6));
  });

  test('an odd trailing byte is ignored', () {
    expect(pcm16ToFloat32(Uint8List.fromList([1, 2, 3])).length, 1);
  });

  test('peak level is the largest absolute sample, 0–1', () {
    final bytes = Uint8List.fromList([0x00, 0xc0, 0x00, 0x20]); // -16384, 8192
    expect(pcm16Peak(bytes), closeTo(0.5, 1e-6));
    expect(pcm16Peak(Uint8List(4)), 0);
  });
}
