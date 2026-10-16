import 'arabic_normalize.dart';
import 'word_align.dart';

/// The result of checking one recited ayah against its text (PLAN 11.6).
class AyahCheck {
  const AyahCheck({required this.reference, required this.ops});

  /// The mushaf words of the ayah, in order.
  final List<String> reference;

  /// Word-level alignment, reference order with insertions in place.
  final List<WordOp> ops;

  /// Share of reference words recited correctly, 0–1.
  double get accuracy => WordAlign.accuracy(ops, reference.length);

  /// Mistakes that count (missing, substituted, inserted).
  int get mistakes => WordAlign.mistakes(ops);

  int count(WordResult r) => ops.where((o) => o.result == r).length;
}

/// Aligns what the recognizer heard with the ayah the student chose.
/// Pure; tested. The recognizer's output is diacritized and space-separated;
/// both sides go through [ArabicNormalize] inside [WordAlign].
AyahCheck checkAyah({required String ayahText, required String transcript}) {
  final reference = ArabicNormalize.words(ayahText);
  final heard = [
    for (final w in transcript.split(RegExp(r'\s+')))
      if (w.trim().isNotEmpty) w.trim(),
  ];
  return AyahCheck(
    reference: reference,
    ops: WordAlign.align(reference, heard),
  );
}

/// One reference word of a range, with the ayah it belongs to.
class RangeWord {
  const RangeWord(this.word, this.ayah);

  final String word;

  /// The ayah number inside its surah (1-based).
  final int ayah;
}

/// A recitation of several ayahs checked as one stream of words (PLAN 11.6).
/// The student recites a whole range without seeing it, so the words are
/// aligned as one sequence and then reported per ayah.
///
/// Two checks on top of the alignment (PLAN 11d.1):
/// - [repeats]: the student recited the whole range again in a row (a loop).
///   Only the first pass is checked; the repeats are not mistakes.
/// - [doubts]: a reference word recited as a near miss (one letter away).
///   It is not counted as a mistake until the student confirms it.
class RangeCheck {
  const RangeCheck({
    required this.words,
    required this.ops,
    this.repeats = 0,
    this.doubts = const {},
    this.missingOnly = false,
  });

  final List<RangeWord> words;

  /// Word-level alignment against [words] (see [WordAlign]), before doubts.
  final List<WordOp> ops;

  /// Extra full passes of the range that were skipped (0 for none).
  final int repeats;

  /// Reference indices recited as a near miss (see [isNearMiss]).
  final Set<int> doubts;

  /// Only words left out count as mistakes. A wrong or extra word is treated
  /// as recited, because the recognizer often mishears a correct word.
  final bool missingOnly;

  /// The alignment with every doubt not in [confirmed] counted as correct.
  /// With [missingOnly], substitutions count as correct and insertions are
  /// dropped.
  List<WordOp> effectiveOps({Set<int> confirmed = const {}}) {
    final out = <WordOp>[];
    for (final op in ops) {
      if (missingOnly) {
        if (op.result == WordResult.inserted) continue;
        if (op.result == WordResult.substituted) {
          out.add(WordOp(WordResult.correct, op.ref));
          continue;
        }
      }
      if (op.result == WordResult.substituted &&
          doubts.contains(op.ref) &&
          !confirmed.contains(op.ref)) {
        out.add(WordOp(WordResult.correct, op.ref));
      } else {
        out.add(op);
      }
    }
    return out;
  }

  /// Share of reference words recited correctly, 0–1 (insertions count
  /// against it, as in [WordAlign.accuracy]).
  double accuracyWith({Set<int> confirmed = const {}}) =>
      WordAlign.accuracy(effectiveOps(confirmed: confirmed), words.length);

  double get accuracy => accuracyWith();

  /// Mistakes that count (missing, substituted, inserted), doubts excluded
  /// unless confirmed.
  int mistakesWith({Set<int> confirmed = const {}}) =>
      WordAlign.mistakes(effectiveOps(confirmed: confirmed));

  int get mistakes => mistakesWith();

  /// Ayah numbers in the range, in order.
  List<int> get ayahs => {for (final w in words) w.ayah}.toList();

  /// Status of every reference word (insertions are not reference words).
  List<WordResult?> statusesWith({Set<int> confirmed = const {}}) {
    final out = List<WordResult?>.filled(words.length, null);
    for (final op in effectiveOps(confirmed: confirmed)) {
      if (op.result == WordResult.inserted) continue;
      if (op.ref < out.length) out[op.ref] = op.result;
    }
    return out;
  }

  List<WordResult?> get statuses => statusesWith();

  /// Per ayah: counts of correct, missing, substituted and inserted words.
  Map<int, Map<WordResult, int>> perAyahWith({Set<int> confirmed = const {}}) {
    final out = <int, Map<WordResult, int>>{
      for (final a in ayahs) a: {for (final r in WordResult.values) r: 0},
    };
    for (final op in effectiveOps(confirmed: confirmed)) {
      final at = op.ref < words.length ? op.ref : words.length - 1;
      if (at < 0) continue;
      out[words[at].ayah]![op.result] = out[words[at].ayah]![op.result]! + 1;
    }
    return out;
  }

  Map<int, Map<WordResult, int>> perAyah() => perAyahWith();
}

/// Two words one letter apart (after [ArabicNormalize.skeleton]), each at
/// least three letters long: the usual case of a recognizer slip, not a
/// clearly different word. Short words are never doubts.
bool isNearMiss(String reference, String heard) {
  final a = ArabicNormalize.skeleton(reference);
  final b = ArabicNormalize.skeleton(heard);
  if (a.length < 3 || b.length < 3) return false;
  return _editDistance(a, b) <= 1;
}

int _editDistance(String a, String b) {
  var prev = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Removes full extra passes of [ref] at the start of [heard]: if the
/// student recited the range two or more times in a row, only one pass is
/// kept. Returns the kept words and how many passes were skipped.
(List<String>, int) collapseRepeats(List<String> ref, List<String> heard) {
  final n = ref.length;
  if (n == 0) return (heard, 0);
  var passes = 0;
  var pos = 0;
  while (pos + n <= heard.length && _samePass(ref, heard, pos)) {
    passes++;
    pos += n;
  }
  if (passes <= 1) return (heard, 0);
  return ([...heard.sublist(0, n), ...heard.sublist(pos)], passes - 1);
}

/// Whether a word close to [word] (one letter away, or equal for short words)
/// appears anywhere in [heard].
bool _heardSomewhere(String word, List<String> heard) {
  final a = ArabicNormalize.skeleton(word);
  final tolerance = a.length < 3 ? 0 : 1;
  for (final h in heard) {
    final b = ArabicNormalize.skeleton(h);
    if (_editDistance(a, b) <= tolerance) return true;
  }
  return false;
}

bool _samePass(List<String> ref, List<String> heard, int at) {
  for (var k = 0; k < ref.length; k++) {
    if (ArabicNormalize.skeleton(ref[k]) !=
        ArabicNormalize.skeleton(heard[at + k])) {
      return false;
    }
  }
  return true;
}

/// Checks [transcript] against the words of [ayahs] (number and text each).
RangeCheck checkRange({
  required List<({int ayah, String text})> ayahs,
  required String transcript,
  bool missingOnly = false,
}) {
  final words = [
    for (final a in ayahs)
      for (final w in ArabicNormalize.words(a.text)) RangeWord(w, a.ayah),
  ];
  final refWords = [for (final w in words) w.word];
  final heard = [
    for (final w in transcript.split(RegExp(r'\s+')))
      if (w.trim().isNotEmpty) w.trim(),
  ];
  final collapsed = collapseRepeats(refWords, heard);
  var ops = WordAlign.align(refWords, collapsed.$1);
  if (missingOnly) {
    // Strict: a word is reported missing only when nothing close to it was
    // heard anywhere in the recitation. A near-match means the word was
    // probably said, so it is not guessed as missing.
    final heardNow = collapsed.$1;
    ops = [
      for (final op in ops)
        if (op.result == WordResult.missing &&
            _heardSomewhere(refWords[op.ref], heardNow))
          WordOp(WordResult.correct, op.ref)
        else
          op,
    ];
  }
  final doubts = {
    for (final op in ops)
      if (op.result == WordResult.substituted &&
          op.heard != null &&
          isNearMiss(refWords[op.ref], op.heard!))
        op.ref,
  };
  return RangeCheck(
    words: words,
    ops: ops,
    repeats: collapsed.$2,
    doubts: doubts,
    missingOnly: missingOnly,
  );
}

/// A mistake that is safe to announce while the student is still reciting:
/// a word that is wrong or missing, followed by at least [after] words that
/// were recited correctly. The last words of a partial recording are never
/// announced, because the recognizer has not heard them yet.
class LiveMistake {
  const LiveMistake(this.index, this.word, this.ayah, this.result);

  /// Index in [RangeCheck.words].
  final int index;
  final String word;
  final int ayah;
  final WordResult result;
}

/// The first announceable mistake whose index is not in [announced], or null.
LiveMistake? nextLiveMistake(
  RangeCheck check, {
  required Set<int> announced,
  int after = 3,
}) {
  final st = check.statuses;
  for (var i = 0; i < st.length; i++) {
    final s = st[i];
    if (s != WordResult.missing && s != WordResult.substituted) continue;
    if (announced.contains(i)) continue;
    if (i + after >= st.length) continue;
    var clean = true;
    for (var k = 1; k <= after; k++) {
      if (st[i + k] != WordResult.correct) {
        clean = false;
        break;
      }
    }
    if (!clean) continue;
    return LiveMistake(i, check.words[i].word, check.words[i].ayah, s!);
  }
  return null;
}
