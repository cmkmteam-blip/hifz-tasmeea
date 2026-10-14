import 'package:flutter/foundation.dart';
import '../data/database.dart' show ReviewLog;

/// Progress through one cycle (PLAN 11d): a cycle is complete once every
/// memorized page has been reviewed at least once since it started.
@immutable
class CycleStatus {
  const CycleStatus({
    required this.completed,
    required this.seen,
    required this.total,
    this.completedOn = const [],
  });

  /// Full cycles finished so far.
  final int completed;

  /// The day each finished cycle was completed (its last review), oldest first.
  final List<DateTime> completedOn;

  /// Memorized pages reviewed in the current (unfinished) cycle.
  final int seen;

  /// Memorized pages in total (the size of one cycle).
  final int total;

  /// Share of the current cycle done, 0..1 (0 with nothing memorized).
  double get progress => total == 0 ? 0 : seen / total;
}

/// Counts full cycles by walking the reviews oldest first. Reviews of pages
/// that are not memorized do not count.
CycleStatus cycleStatus(Iterable<ReviewLog> logs, Set<int> memorized) {
  if (memorized.isEmpty) {
    return const CycleStatus(completed: 0, seen: 0, total: 0);
  }
  final ordered = [...logs]
    ..sort((a, b) => a.reviewedAt.compareTo(b.reviewedAt));
  final completedOn = <DateTime>[];
  var seen = <int>{};
  for (final l in ordered) {
    if (!memorized.contains(l.unitPage)) continue;
    seen.add(l.unitPage);
    if (seen.length == memorized.length) {
      completedOn.add(l.reviewedAt);
      seen = <int>{};
    }
  }
  return CycleStatus(
    completed: completedOn.length,
    seen: seen.length,
    total: memorized.length,
    completedOn: completedOn,
  );
}

/// Small, non-pressuring milestones (PLAN 11d). None of them expires or
/// is lost; they are only shown.
enum Achievement {
  firstPage,
  tenPages,
  fiftyPages,
  hundredPages,
  week,
  month,
  firstCycle;

  /// Unlocked from the current numbers. [pages] is the memorized count,
  /// [streak] the current streak (see `streakWithRecovery`), [cycles] the
  /// completed cycles.
  bool unlockedBy({
    required int pages,
    required int streak,
    required int cycles,
  }) => switch (this) {
    Achievement.firstPage => pages >= 1,
    Achievement.tenPages => pages >= 10,
    Achievement.fiftyPages => pages >= 50,
    Achievement.hundredPages => pages >= 100,
    Achievement.week => streak >= 7,
    Achievement.month => streak >= 30,
    Achievement.firstCycle => cycles >= 1,
  };
}
