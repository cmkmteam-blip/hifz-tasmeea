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
