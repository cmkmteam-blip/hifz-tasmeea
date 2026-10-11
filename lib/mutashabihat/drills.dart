import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'groups.dart';
import 'word_diff.dart';

/// The three drills (PLAN 8.2).
enum DrillKind {
  /// Which of these places is this ayah from?
  where,

  /// Two similar spans side by side; recall the differences, then reveal.
  difference,

  /// Given a place and the shared start, choose the right continuation.
  complete,
}

@immutable
sealed class Drill {
  const Drill(this.group);
  final MutGroup group;
  DrillKind get kind;
}

/// Shows [shown]; the answer is its place among [options].
class WhereDrill extends Drill {
  const WhereDrill(super.group, this.shown, this.options);
  final AyahSpan shown;
  final List<AyahSpan> options;

  @override
  DrillKind get kind => DrillKind.where;
}

/// Two members, differing words revealed on demand.
class DifferenceDrill extends Drill {
  const DifferenceDrill(super.group, this.a, this.b);
  final AyahSpan a;
  final AyahSpan b;

  @override
  DrillKind get kind => DrillKind.difference;
}

/// [target]'s place and its first [prefix] words; choose its continuation.
class CompleteDrill extends Drill {
  const CompleteDrill(super.group, this.target, this.prefix, this.options);
  final AyahSpan target;
  final List<String> prefix;

  /// Continuations (a few words each), one per member that differs.
  final List<(AyahSpan, List<String>)> options;

  @override
  DrillKind get kind => DrillKind.complete;
}

/// Builds drills; [words] gives a span's words (the mushaf text in the
/// app, fixed strings in tests).
class DrillFactory {
  DrillFactory({required this.words, this.maxOptions = 4});

  final List<String> Function(AyahSpan) words;
  final int maxOptions;

  /// Words shown of each continuation.
  static const continuationWords = 6;

  /// The drill for the [round]-th time this group comes up: kinds rotate,
  /// the shown member rotates, options are shuffled by [seed].
  Drill build(MutGroup g, {required int round, int seed = 0}) {
    final rnd = math.Random(seed ^ g.id ^ (round * 7919));
    final kinds = DrillKind.values;
    for (var k = 0; k < kinds.length; k++) {
      final kind = kinds[(round + k) % kinds.length];
      final d = switch (kind) {
        DrillKind.where => _where(g, round, rnd),
        DrillKind.difference => _difference(g, round),
        DrillKind.complete => _complete(g, round, rnd),
      };
      if (d != null) return d;
    }
    return DifferenceDrill(g, g.members[0], g.members[1]);
  }

  List<AyahSpan> _pick(MutGroup g, AyahSpan must, math.Random rnd) {
    final others = [...g.members.where((m) => m != must)]..shuffle(rnd);
    return [must, ...others.take(maxOptions - 1)]..shuffle(rnd);
  }

  WhereDrill? _where(MutGroup g, int round, math.Random rnd) {
    final shown = g.members[round % g.members.length];
    return WhereDrill(g, shown, _pick(g, shown, rnd));
  }

  DifferenceDrill? _difference(MutGroup g, int round) {
    final a = g.members[round % g.members.length];
    final b = g.members[(round + 1) % g.members.length];
    final (da, db) = diffWords(words(a), words(b));
    if (!da.contains(true) && !db.contains(true)) return null;
    return DifferenceDrill(g, a, b);
  }

  CompleteDrill? _complete(MutGroup g, int round, math.Random rnd) {
    final target = g.members[round % g.members.length];
    final tw = words(target);
    // The start every member shares with the target.
    var prefix = tw.length;
    for (final m in g.members) {
      if (m == target) continue;
      prefix = math.min(prefix, commonPrefix(tw, words(m)));
    }
    if (prefix == 0 || prefix >= tw.length) return null;
    List<String> rest(AyahSpan s) {
      final w = words(s);
      return w.sublist(
        math.min(prefix, w.length),
        math.min(prefix + continuationWords, w.length),
      );
    }

    final seen = <String>{};
    final options = <(AyahSpan, List<String>)>[];
    for (final m in _pick(g, target, rnd)) {
      final r = rest(m);
      final key = r.map(normalizeWord).join(' ');
      if (r.isEmpty || !seen.add(key)) continue;
      options.add((m, r));
    }
    if (options.length < 2 || !options.any((o) => o.$1 == target)) {
      return null;
    }
    return CompleteDrill(g, target, tw.sublist(0, prefix), options);
  }
}
