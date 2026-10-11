import '../data/database.dart' show Mistake, ReviewLog;
import '../review/stats.dart';

/// Numbers for a student's weekly report card (PLAN 10.5). Pure; tested.
class WeeklyReport {
  const WeeklyReport({
    required this.from,
    required this.to,
    required this.pagesReviewed,
    required this.mistakes,
    required this.trend,
    required this.weakAyahs,
    required this.memorized,
    required this.streak,
  });

  /// The seven days ending on [to] (today).
  final DateTime from;
  final DateTime to;

  /// Page reviews in the week (ayah and similar-verse drills excluded).
  final int pagesReviewed;
  final int mistakes;

  /// Mistakes per week, the last eight weeks, oldest first.
  final List<int> trend;

  /// Most-missed ayahs of the week (absolute index, count), at most three.
  final List<(int, int)> weakAyahs;
  final int memorized;
  final int streak;

  static WeeklyReport build({
    required List<ReviewLog> logs,
    required List<Mistake> mistakes,
    required DateTime now,
    required int memorized,
    required int streak,
  }) {
    final to = DateTime(now.year, now.month, now.day);
    final from = to.subtract(const Duration(days: 6));
    final pages = ProgressStats.pagesPerDay(logs, now, days: 7);
    final week = [
      for (final m in mistakes)
        if (!m.createdAt.isBefore(from)) m,
    ];
    return WeeklyReport(
      from: from,
      to: to,
      pagesReviewed: pages.fold(0, (a, b) => a + b),
      mistakes: week.length,
      trend: ProgressStats.mistakesPerWeek(mistakes, now),
      weakAyahs: ProgressStats.topAyahs(week, since: from, limit: 3),
      memorized: memorized,
      streak: streak,
    );
  }
}
