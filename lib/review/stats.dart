import '../data/database.dart' show Mistake, ReviewLog, ReviewMode;
import '../data/hifz_store.dart' show absoluteAyahOf;

/// Numbers for the Progress screen (PLAN 9.1). Pure; tested.
abstract final class ProgressStats {
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Pages reviewed on each of the last [days] days, oldest first (the last
  /// entry is today). Ayah drills are not pages.
  static List<int> pagesPerDay(
    Iterable<ReviewLog> logs,
    DateTime now, {
    int days = 30,
  }) {
    final today = _day(now);
    final out = List<int>.filled(days, 0);
    for (final l in logs) {
      if (l.mode == ReviewMode.weakAyah || l.mode == ReviewMode.mutashabihat) {
        continue;
      }
      final ago = today.difference(_day(l.reviewedAt)).inDays;
      if (ago >= 0 && ago < days) out[days - 1 - ago]++;
    }
    return out;
  }

  /// Mistakes made in each of the last [weeks] 7-day windows, oldest first
  /// (the last window ends today).
  static List<int> mistakesPerWeek(
    Iterable<Mistake> mistakes,
    DateTime now, {
    int weeks = 8,
  }) {
    final today = _day(now);
    final out = List<int>.filled(weeks, 0);
    for (final m in mistakes) {
      final ago = today.difference(_day(m.createdAt)).inDays;
      if (ago < 0) continue;
      final w = ago ~/ 7;
      if (w < weeks) out[weeks - 1 - w]++;
    }
    return out;
  }

  /// The ayahs with the most mistakes since [since] (absolute index and
  /// count), most first, ties in mushaf order.
  static List<(int, int)> topAyahs(
    Iterable<Mistake> mistakes, {
    required DateTime since,
    int limit = 5,
  }) {
    final counts = <int, int>{};
    for (final m in mistakes) {
      if (m.createdAt.isBefore(since)) continue;
      final a = absoluteAyahOf(m.surah, m.ayah);
      counts.update(a, (n) => n + 1, ifAbsent: () => 1);
    }
    final list =
        counts.entries.toList()..sort(
          (x, y) => x.value != y.value ? y.value - x.value : x.key - y.key,
        );
    return [for (final e in list.take(limit)) (e.key, e.value)];
  }

  /// Mean of [values] over the days that have any, rounded; 0 if none.
  static int averageActive(List<int> values) {
    final active = values.where((v) => v > 0).toList();
    if (active.isEmpty) return 0;
    return (active.reduce((a, b) => a + b) / active.length).round();
  }
}
