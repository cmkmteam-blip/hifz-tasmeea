import 'package:flutter/foundation.dart';

/// One play of an ayah in listen-and-repeat (PLAN 11b.3).
@immutable
class ListenStep {
  const ListenStep({
    required this.ayah,
    required this.round,
    required this.repeat,
    required this.pauseAfter,
  });

  /// The ayah number (as given in the range).
  final int ayah;

  /// Which pass over the whole range this step belongs to (1-based).
  final int round;

  /// Which repeat of this ayah inside the round (1-based).
  final int repeat;

  /// True on the last repeat of an ayah: the student recites it from
  /// memory during this pause before the next ayah.
  final bool pauseAfter;
}

/// The options offered for each count (PLAN 11b.3).
abstract final class ListenOptions {
  static const eachRepeats = [1, 3, 5, 7, 10];
  static const rangeRepeats = [1, 2, 3, 5];
}

/// The play order for a range: every ayah [repeatEach] times, then the whole
/// range again, [repeatRange] rounds in all. Pure; the player only walks it.
List<ListenStep> listenPlan({
  required List<int> ayahs,
  required int repeatEach,
  required int repeatRange,
}) {
  final each = repeatEach < 1 ? 1 : repeatEach;
  final rounds = repeatRange < 1 ? 1 : repeatRange;
  return [
    for (var round = 1; round <= rounds; round++)
      for (final a in ayahs)
        for (var k = 1; k <= each; k++)
          ListenStep(
            ayah: a,
            round: round,
            repeat: k,
            pauseAfter: k == each,
          ),
  ];
}
