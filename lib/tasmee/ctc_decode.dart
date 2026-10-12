import 'dart:typed_data';

/// Greedy CTC decoding of the recitation model's log-probabilities (PLAN
/// 11.4). Pure; tested.
abstract final class CtcDecode {
  /// Index of the blank symbol: the last of the 1,025 outputs.
  static const blank = 1024;

  /// Best token per frame, from `[frames][vocab]` log-probabilities laid out
  /// frame-major in [logProbs] (`frames * vocab` values).
  static List<int> argmax(Float32List logProbs, int frames, int vocab) {
    final best = List<int>.filled(frames, 0);
    for (var t = 0; t < frames; t++) {
      final base = t * vocab;
      var bestIdx = 0;
      var bestVal = logProbs[base];
      for (var v = 1; v < vocab; v++) {
        final x = logProbs[base + v];
        if (x > bestVal) {
          bestVal = x;
          bestIdx = v;
        }
      }
      best[t] = bestIdx;
    }
    return best;
  }

  /// Collapse repeats and drop blanks.
  static List<int> collapse(List<int> frameIds, {int blankId = blank}) {
    final out = <int>[];
    int? prev;
    for (final id in frameIds) {
      if (id != prev && id != blankId) out.add(id);
      prev = id;
    }
    return out;
  }

  /// SentencePiece pieces joined into text: `▁` starts a new word.
  static String text(List<int> tokenIds, List<String> pieces) {
    final buf = StringBuffer();
    for (final id in tokenIds) {
      if (id < 0 || id >= pieces.length) continue;
      buf.write(pieces[id].replaceAll('▁', ' '));
    }
    return buf.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Full pipeline from frame-major log-probabilities to a transcript.
  static String decode(
    Float32List logProbs,
    int frames,
    int vocab,
    List<String> pieces, {
    int blankId = blank,
  }) => text(collapse(argmax(logProbs, frames, vocab), blankId: blankId), pieces);
}
