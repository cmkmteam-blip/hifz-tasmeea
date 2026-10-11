import 'arabic_normalize.dart';

/// What happened to one word of a recitation (PLAN 11.6.2).
enum WordResult {
  /// Recited as written.
  correct,

  /// Not recited (forgot).
  missing,

  /// Another word in its place; [WordOp.heard] holds it.
  substituted,

  /// A word recited that is not in the text, before [WordOp.ref] (or at
  /// the end when [WordOp.ref] is the reference length).
  inserted,
}

/// One step of the alignment.
class WordOp {
  const WordOp(this.result, this.ref, [this.heard]);

  final WordResult result;

  /// Index in the reference words.
  final int ref;

  /// The recognized word, for substitutions and insertions.
  final String? heard;

  @override
  String toString() => '${result.name}($ref${heard == null ? '' : ', $heard'})';

  @override
  bool operator ==(Object other) =>
      other is WordOp &&
      other.result == result &&
      other.ref == ref &&
      other.heard == heard;

  @override
  int get hashCode => Object.hash(result, ref, heard);
}

/// Needleman–Wunsch word alignment of a recitation against the mushaf
/// (PLAN 11.6.2). Pure; tested.
///
/// Costs: a match 0, a substitution 1, a missing or an inserted word 1.
/// On ties the path prefers a match, then a substitution, then a missing
/// word: a garbled word counts as "wrong word", not as "forgot + added".
abstract final class WordAlign {
  static List<WordOp> align(
    List<String> reference,
    List<String> heard, {
    bool Function(String a, String b) same = ArabicNormalize.same,
  }) {
    final n = reference.length;
    final m = heard.length;
    // cost[i][j]: aligning reference[0..i) with heard[0..j).
    final cost = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
    for (var i = 1; i <= n; i++) {
      cost[i][0] = i;
    }
    for (var j = 1; j <= m; j++) {
      cost[0][j] = j;
    }
    final eq = List.generate(
      n,
      (i) => List.generate(m, (j) => same(reference[i], heard[j])),
    );
    for (var i = 1; i <= n; i++) {
      for (var j = 1; j <= m; j++) {
        final diag = cost[i - 1][j - 1] + (eq[i - 1][j - 1] ? 0 : 1);
        final del = cost[i - 1][j] + 1;
        final ins = cost[i][j - 1] + 1;
        var best = diag;
        if (del < best) best = del;
        if (ins < best) best = ins;
        cost[i][j] = best;
      }
    }
    final ops = <WordOp>[];
    var i = n;
    var j = m;
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0) {
        final match = eq[i - 1][j - 1];
        if (cost[i][j] == cost[i - 1][j - 1] + (match ? 0 : 1)) {
          ops.add(
            match
                ? WordOp(WordResult.correct, i - 1)
                : WordOp(WordResult.substituted, i - 1, heard[j - 1]),
          );
          i--;
          j--;
          continue;
        }
      }
      if (i > 0 && cost[i][j] == cost[i - 1][j] + 1) {
        ops.add(WordOp(WordResult.missing, i - 1));
        i--;
      } else {
        ops.add(WordOp(WordResult.inserted, i, heard[j - 1]));
        j--;
      }
    }
    return ops.reversed.toList();
  }

  /// Mistakes that cap the rating (PLAN 6.3): missing, substituted and
  /// inserted words. Pronunciation hints never count (PLAN 11.6.3).
  static int mistakes(List<WordOp> ops) =>
      ops.where((o) => o.result != WordResult.correct).length;

  /// Share of reference words recited correctly.
  static double accuracy(List<WordOp> ops, int referenceLength) {
    if (referenceLength == 0) return 1;
    final ok = ops.where((o) => o.result == WordResult.correct).length;
    final extra = ops.where((o) => o.result == WordResult.inserted).length;
    return ((ok - extra) / referenceLength).clamp(0.0, 1.0);
  }
}
