import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/database.dart' show ReviewMode;
import '../data/hifz_store.dart';
import '../data/legacy_import.dart' show interimPlanKey;

/// Today's review before the FSRS scheduler exists (M2 only; replaced in M4).
///
/// Rotates through the memorized pages in mushaf order, as many pages per
/// day as fit the daily time. Unfinished pages carry over first. Logs are
/// kept so M3 can migrate them into `review_logs`.
@immutable
class DailyPlan {
  const DailyPlan({
    required this.date,
    required this.pages,
    this.done = const {},
  });

  /// Local date, `yyyy-MM-dd`.
  final String date;

  /// 0-based mushaf page indexes, in review order.
  final List<int> pages;
  final Set<int> done;

  bool get isComplete => pages.isNotEmpty && done.containsAll(pages);
  List<int> get remaining => [
    for (final p in pages)
      if (!done.contains(p)) p,
  ];
  double get progress => pages.isEmpty ? 0 : done.length / pages.length;

  DailyPlan copyWith({Set<int>? done}) =>
      DailyPlan(date: date, pages: pages, done: done ?? this.done);

  Map<String, dynamic> toJson() => {
    'date': date,
    'pages': pages,
    'done': done.toList(),
  };

  static DailyPlan fromJson(Map<String, dynamic> j) => DailyPlan(
    date: j['date'] as String,
    pages: (j['pages'] as List).cast<int>(),
    done: (j['done'] as List).cast<int>().toSet(),
  );
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Pure planning rules (unit-tested).
abstract final class InterimPlanner {
  /// Assumed review speed until real timings exist (M4 uses a rolling mean).
  static const double minutesPerPage = 2.5;

  static int pagesPerDay(int dailyMinutes) =>
      math.max(1, (dailyMinutes / minutesPerPage).floor());

  /// Builds the plan for [date]. [carry] (unfinished pages from the last
  /// plan) comes first, then pages after [cursor] in rotation.
  /// Returns the plan and the new cursor (index into [memorized]).
  static (DailyPlan, int) build({
    required String date,
    required List<int> memorized,
    required int cursor,
    required int dailyMinutes,
    List<int> carry = const [],
  }) {
    if (memorized.isEmpty) return (DailyPlan(date: date, pages: const []), 0);
    final want = math.min(pagesPerDay(dailyMinutes), memorized.length);
    final set = memorized.toSet();
    final pages =
        <int>[
          for (final p in carry)
            if (set.contains(p)) p,
        ].take(want).toList();
    var c = cursor % memorized.length;
    var guard = 0;
    while (pages.length < want && guard < memorized.length) {
      final p = memorized[c];
      if (!pages.contains(p)) pages.add(p);
      c = (c + 1) % memorized.length;
      guard++;
    }
    return (DailyPlan(date: date, pages: pages), c);
  }

  /// Consecutive days with a completed plan, ending today or yesterday.
  static int streak(Set<String> completedDates, DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!completedDates.contains(dateKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var n = 0;
    while (completedDates.contains(dateKey(day))) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }
}

/// One finished page review.
@immutable
class InterimReviewLog {
  const InterimReviewLog(this.page, this.at);
  final int page;
  final DateTime at;

  Map<String, dynamic> toJson() => {'page': page, 'at': at.toIso8601String()};
  static InterimReviewLog fromJson(Map<String, dynamic> j) =>
      InterimReviewLog(j['page'] as int, DateTime.parse(j['at'] as String));
}

/// Keeps the interim plan in the database: its state as one settings
/// value, finished pages as `review_logs`.
class InterimReviewStore extends ChangeNotifier {
  InterimReviewStore._();
  static final InterimReviewStore instance = InterimReviewStore._();

  DailyPlan? _plan;
  int _cursor = 0;
  final Set<String> _completed = {};
  final List<InterimReviewLog> _logs = [];
  bool _loaded = false;

  bool get loaded => _loaded;
  int get totalReviewed => _logs.length;
  List<InterimReviewLog> get logs => List.unmodifiable(_logs);

  Future<void> load() async {
    final store = HifzStore.instance;
    try {
      final j =
          ((await store.readValue(interimPlanKey)) as Map?)
              ?.cast<String, dynamic>() ??
          const {};
      _logs
        ..clear()
        ..addAll([
          for (final r in await store.reviewLogs())
            InterimReviewLog(r.unitPage - 1, r.reviewedAt),
        ]);
      if (j.isNotEmpty) {
        _cursor = j['cursor'] as int? ?? 0;
        _plan =
            j['plan'] == null
                ? null
                : DailyPlan.fromJson(
                  (j['plan'] as Map).cast<String, dynamic>(),
                );
        _completed
          ..clear()
          ..addAll(((j['completed'] as List?) ?? const []).cast<String>());
      }
    } catch (_) {
      // A damaged plan file only loses today's plan; start fresh.
    }
    _loaded = true;
    notifyListeners();
  }

  /// Today's plan, (re)built when the date or the inputs changed.
  DailyPlan today({
    required DateTime now,
    required List<int> memorized,
    required int dailyMinutes,
  }) {
    final key = dateKey(now);
    final plan = _plan;
    if (plan != null && plan.date == key) {
      // Drop pages that are no longer memorized (settings changed).
      final set = memorized.toSet();
      if (plan.pages.every(set.contains)) return plan;
    }
    final carry = plan == null || plan.date == key ? <int>[] : plan.remaining;
    final (next, cursor) = InterimPlanner.build(
      date: key,
      memorized: memorized,
      cursor: _cursor,
      dailyMinutes: dailyMinutes,
      carry: carry,
    );
    _plan = next;
    _cursor = cursor;
    _save();
    return next;
  }

  void markDone(int page, DateTime now) {
    final plan = _plan;
    if (plan == null || plan.done.contains(page)) return;
    _plan = plan.copyWith(done: {...plan.done, page});
    _logs.add(InterimReviewLog(page, now));
    if (_plan!.isComplete) _completed.add(plan.date);
    HifzStore.instance
        .addReviewLog(page: page, at: now, mode: ReviewMode.interim)
        .catchError((Object e) => debugPrint('Review not saved: $e'));
    _save();
    notifyListeners();
  }

  int streak(DateTime now) => InterimPlanner.streak(_completed, now);

  /// Pages reviewed per mushaf page index, for Progress.
  Map<int, int> reviewCounts() {
    final m = <int, int>{};
    for (final l in _logs) {
      m[l.page] = (m[l.page] ?? 0) + 1;
    }
    return m;
  }

  /// Resets in-memory state (tests).
  @visibleForTesting
  void reset() {
    _plan = null;
    _cursor = 0;
    _completed.clear();
    _logs.clear();
    _loaded = false;
  }

  void _save() {
    HifzStore.instance
        .writeValue(interimPlanKey, {
          'cursor': _cursor,
          'plan': _plan?.toJson(),
          'completed': _completed.toList()..sort(),
        })
        .catchError((Object e) => debugPrint('Plan not saved: $e'));
  }
}
