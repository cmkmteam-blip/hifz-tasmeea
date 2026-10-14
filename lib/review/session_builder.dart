import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'scheduler.dart';

/// `yyyy-MM-dd` for the local day of [d].
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// What the scheduler knows about one memorized page.
@immutable
class PageState {
  const PageState(this.page, {this.card, this.lastReviewAt, this.addedAt});

  /// 0-based page index.
  final int page;
  final ReviewCard? card;
  final DateTime? lastReviewAt;

  /// When new memorization finished the page; null for pages known before.
  final DateTime? addedAt;

  bool get isRated => card?.isRated ?? false;
}

@immutable
class WeakAyahState {
  const WeakAyahState(this.surah, this.ayah, {this.card});
  final int surah;
  final int ayah;
  final ReviewCard? card;
}

/// A group of similar verses the user knows at least two members of.
@immutable
class MutGroupState {
  const MutGroupState(this.id, {this.card});
  final int id;
  final ReviewCard? card;
}

/// How due pages are ordered in today's review (PLAN 11d).
enum ReviewOrder {
  /// Lowest predicted recall first (the default).
  weakest,

  /// Highest FSRS difficulty first.
  hardest,

  /// Lowest FSRS difficulty first.
  easiest;

  /// Stored name; anything unknown falls back to [weakest].
  static ReviewOrder fromName(String? name) =>
      ReviewOrder.values.asNameMap()[name] ?? ReviewOrder.weakest;
}

/// Why a page is in today's review.
enum PageReason {
  /// Memorized in the last [SessionBuilder.recentDays] days.
  recent,

  /// Due by its schedule.
  due,

  /// Never rated yet: taken in mushaf rotation, oldest review first.
  rotation,
}

sealed class SessionItem {
  const SessionItem();

  /// Stable id, persisted for the day.
  String get key;

  static SessionItem? fromKey(String key) {
    final p = key.split(':');
    try {
      return switch (p.first) {
        'p' => PageItem(int.parse(p[1]), PageReason.values.byName(p[2])),
        'a' => WeakAyahItem(int.parse(p[1]), int.parse(p[2])),
        'm' => MutGroupItem(int.parse(p[1])),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }
}

class PageItem extends SessionItem {
  const PageItem(this.page, this.reason);
  final int page;
  final PageReason reason;

  @override
  String get key => 'p:$page:${reason.name}';

  @override
  bool operator ==(Object other) =>
      other is PageItem && other.page == page && other.reason == reason;

  @override
  int get hashCode => Object.hash(page, reason);

  @override
  String toString() => 'PageItem($page, ${reason.name})';
}

/// An ayah with repeated recent mistakes, drilled on its own (PLAN 6.2).
class WeakAyahItem extends SessionItem {
  const WeakAyahItem(this.surah, this.ayah);
  final int surah;
  final int ayah;

  @override
  String get key => 'a:$surah:$ayah';

  @override
  bool operator ==(Object other) =>
      other is WeakAyahItem && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => 'WeakAyahItem($surah:$ayah)';
}

/// A similar-verse drill (PLAN 8), in the same slot as weak ayahs.
class MutGroupItem extends SessionItem {
  const MutGroupItem(this.group);
  final int group;

  @override
  String get key => 'm:$group';

  @override
  bool operator ==(Object other) =>
      other is MutGroupItem && other.group == group;

  @override
  int get hashCode => group.hashCode;

  @override
  String toString() => 'MutGroupItem($group)';
}

/// Today's review as built in the morning.
@immutable
class SessionPlan {
  const SessionPlan({
    required this.date,
    required this.items,
    this.backlogDays = 0,
    this.newToday = 0,
  });

  final String date;
  final List<SessionItem> items;

  /// Pages memorized today (sabaq) that are in this plan. Used for the review
  /// ratio hint only; sabaq itself is not a review item.
  final int newToday;

  /// The usual pace: about this many review pages for each new page (PLAN 11d).
  static const ratioPerNew = 5;

  /// Review pages in today's plan, not counting the new ones.
  int get reviewPageCount => math.max(0, pageCount - newToday);

  /// A suggestion, never a rule: true when today's review is short of the pace.
  bool get shortOfRatio =>
      newToday > 0 && reviewPageCount < ratioPerNew * newToday;

  /// Pages in today's plan for one reason (sabqi = [PageReason.recent],
  /// manzil = [PageReason.due]).
  int pagesFor(PageReason reason) =>
      items.whereType<PageItem>().where((p) => p.reason == reason).length;

  /// When more pages are due than fit today: over how many days (including
  /// today) they are being spread. 0 when everything fits.
  final int backlogDays;

  int get pageCount => items.whereType<PageItem>().length;
}

/// Builds "Today's review" (PLAN 6.5). Pure; tested in
/// `test/review/session_builder_test.dart`.
abstract final class SessionBuilder {
  /// New memorization stays in the daily review this many days.
  static const recentDays = 7;

  /// One weak-ayah drill per this many pages.
  static const weakEvery = 3;

  /// A weak ayah takes about this share of a page's time.
  static const weakAyahShare = 0.2;

  static const defaultMinutesPerPage = 2.5;

  /// Mean of the user's recent page times (the last 20 plausible ones);
  /// 2.5 minutes until there are any.
  static double minutesPerPage(Iterable<int> durationsMs) {
    final ok = [
      for (final d in durationsMs)
        if (d >= 20 * 1000 && d <= 20 * 60 * 1000) d,
    ];
    if (ok.isEmpty) return defaultMinutesPerPage;
    final last = ok.sublist(math.max(0, ok.length - 20));
    final mean = last.reduce((a, b) => a + b) / last.length / 60000;
    return mean.clamp(1.0, 10.0);
  }

  static int capacity(int dailyMinutes, double minutesPerPage) =>
      math.max(1, (dailyMinutes / minutesPerPage).floor());

  static int estimateMinutes(Iterable<SessionItem> items, double mpp) {
    var m = 0.0;
    for (final i in items) {
      m += i is PageItem ? mpp : mpp * weakAyahShare;
    }
    return m.ceil();
  }

  static SessionPlan build({
    required DateTime now,
    required List<PageState> pages,
    List<WeakAyahState> weakAyahs = const [],
    List<MutGroupState> mutGroups = const [],
    required int dailyMinutes,
    required double minutesPerPage,
    required ReviewScheduler scheduler,
    ReviewOrder order = ReviewOrder.weakest,
  }) {
    final endOfDay = DateTime(now.year, now.month, now.day + 1);
    final cap = capacity(dailyMinutes, minutesPerPage);

    bool isRecent(PageState p) =>
        p.addedAt != null &&
        now.difference(p.addedAt!) < const Duration(days: recentDays);

    final recent = [
      for (final p in pages)
        if (isRecent(p)) p,
    ]..sort((a, b) => a.page.compareTo(b.page));

    final due = [
      for (final p in pages)
        if (!isRecent(p) && p.isRated && p.card!.due.isBefore(endOfDay)) p,
    ];
    final r = {
      for (final p in due) p.page: scheduler.retrievability(p.card!, now),
    };
    // Default: weakest first. Hardest / easiest use the FSRS difficulty.
    // Ties keep mushaf order.
    double diff(PageState p) => p.card!.difficulty ?? 0;
    due.sort((a, b) {
      final c = switch (order) {
        ReviewOrder.weakest => r[a.page]!.compareTo(r[b.page]!),
        ReviewOrder.hardest => diff(b).compareTo(diff(a)),
        ReviewOrder.easiest => diff(a).compareTo(diff(b)),
      };
      return c != 0 ? c : a.page.compareTo(b.page);
    });

    final rotation = [
      for (final p in pages)
        if (!isRecent(p) && !p.isRated) p,
    ]..sort((a, b) {
      final la = a.lastReviewAt, lb = b.lastReviewAt;
      if (la == null && lb != null) return -1;
      if (la != null && lb == null) return 1;
      if (la != null && lb != null && la != lb) return la.compareTo(lb);
      return a.page.compareTo(b.page);
    });

    final room = math.max(0, cap - recent.length);
    final dueTaken = due.take(room).toList();
    final rotationTaken =
        rotation.take(math.max(0, room - dueTaken.length)).toList();

    final pageItems = <PageItem>[
      for (final p in recent) PageItem(p.page, PageReason.recent),
      for (final p in dueTaken) PageItem(p.page, PageReason.due),
      for (final p in rotationTaken) PageItem(p.page, PageReason.rotation),
    ];

    final leftOver = due.length - dueTaken.length;
    final backlogDays = leftOver <= 0 ? 0 : 1 + (leftOver / cap).ceil();

    // Weak ayahs that are due, unrated first, then weakest.
    final weakDue = [
      for (final w in weakAyahs)
        if (w.card == null ||
            !w.card!.isRated ||
            w.card!.due.isBefore(endOfDay))
          w,
    ];
    double wr(WeakAyahState w) =>
        w.card == null ? -1 : scheduler.retrievability(w.card!, now);
    weakDue.sort((a, b) {
      final c = wr(a).compareTo(wr(b));
      if (c != 0) return c;
      final s = a.surah.compareTo(b.surah);
      return s != 0 ? s : a.ayah.compareTo(b.ayah);
    });
    // Similar-verse groups that are due: never drilled first, then weakest.
    final mutDue = [
      for (final m in mutGroups)
        if (m.card == null ||
            !m.card!.isRated ||
            m.card!.due.isBefore(endOfDay))
          m,
    ];
    double mr(MutGroupState m) =>
        m.card == null || !m.card!.isRated
            ? -1
            : scheduler.retrievability(m.card!, now);
    mutDue.sort((a, b) {
      final c = mr(a).compareTo(mr(b));
      return c != 0 ? c : a.id.compareTo(b.id);
    });

    // Weak ayahs and similar-verse drills share the slots, alternating.
    final slots = math.max(1, (pageItems.length / weakEvery).ceil());
    final weak = <SessionItem>[];
    var wa = 0, mg = 0;
    while (weak.length < slots && (wa < weakDue.length || mg < mutDue.length)) {
      final takeAyah =
          mg >= mutDue.length || (wa < weakDue.length && weak.length.isEven);
      if (takeAyah) {
        final w = weakDue[wa++];
        weak.add(WeakAyahItem(w.surah, w.ayah));
      } else {
        weak.add(MutGroupItem(mutDue[mg++].id));
      }
    }

    // Interleave: one weak ayah after every [weakEvery] pages.
    final items = <SessionItem>[];
    var wi = 0;
    for (var i = 0; i < pageItems.length; i++) {
      items.add(pageItems[i]);
      if ((i + 1) % weakEvery == 0 && wi < weak.length) items.add(weak[wi++]);
    }
    items.addAll(weak.skip(wi));

    final addedOn = {for (final p in pages) p.page: p.addedAt};
    final newToday =
        items.whereType<PageItem>().where((p) {
          final added = addedOn[p.page];
          return p.reason == PageReason.recent &&
              added != null &&
              dateKey(added) == dateKey(now);
        }).length;

    return SessionPlan(
      date: dateKey(now),
      items: items,
      backlogDays: backlogDays,
      newToday: newToday,
    );
  }

  /// Streak with recovery: one missed day is forgiven per rolling week, so a
  /// single bad day does not wipe the streak. A miss before the first
  /// completed day never counts (there is no streak to protect yet).
  static int streakWithRecovery(Set<String> completedDates, DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!completedDates.contains(dateKey(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var n = 0;
    int? lastForgiven;
    for (var offset = 0; offset < 3650; offset++) {
      if (completedDates.contains(dateKey(day))) {
        n++;
      } else {
        final forgivenRecently =
            lastForgiven != null && offset - lastForgiven < 7;
        if (n == 0 || forgivenRecently) break;
        lastForgiven = offset;
      }
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }

  /// Consecutive days with a completed review, ending today or yesterday.
  static int streak(Set<String> completedDates, DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!completedDates.contains(dateKey(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var n = 0;
    while (completedDates.contains(dateKey(day))) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }
}
