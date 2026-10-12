import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ctc_decode.dart';

void main() {
  // Vocabulary: 0 = a, 1 = b, 2 = c, and the blank as the last index.
  const vocab = 4;
  const blank = 3;
  final pieces = ['▁ab', 'c', 'd', '<blk>'];

  Float32List frames(List<int> best) {
    final out = Float32List(best.length * vocab);
    for (var t = 0; t < best.length; t++) {
      for (var v = 0; v < vocab; v++) {
        out[t * vocab + v] = v == best[t] ? 0 : -10;
      }
    }
    return out;
  }

  test('the real blank is the last of the 1,025 outputs', () {
    expect(CtcDecode.blank, 1024);
  });

  test('argmax picks the best symbol per frame', () {
    final lp = Float32List.fromList([-1, -0.2, -3, -4, 0, -1, -1, -1]);
    expect(CtcDecode.argmax(lp, 2, vocab), [1, 0]);
  });

  test('collapse merges repeats and drops blanks', () {
    expect(
      CtcDecode.collapse([0, 0, blank, 0, 1, 1, blank, blank, 2], blankId: blank),
      [0, 0, 1, 2],
    );
    expect(CtcDecode.collapse([blank, blank], blankId: blank), isEmpty);
  });

  test('pieces join into words with single spaces', () {
    final text = CtcDecode.text([0, 1, 2], [
      '▁ab',
      '▁cd',
      '▁ef',
    ]);
    expect(text, 'ab cd ef');
  });

  test('a full decode from log-probabilities', () {
    final lp = frames([0, 0, blank, 1, 1, blank, 2]);
    expect(CtcDecode.decode(lp, 7, vocab, pieces, blankId: blank), 'abcd');
  });

  test('unknown ids are skipped, not thrown on', () {
    expect(CtcDecode.text([9, 0], ['x', 'y']), 'x');
  });
}
