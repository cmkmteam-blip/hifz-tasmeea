import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';
import 'package:quran_memorization_helper/review/session_builder.dart';

final _now = DateTime(2026, 10, 11, 8, 30);
final _s = ReviewScheduler(fuzz: false);

/// A page rated Good [daysAgo] days before now, [times] times in a row.
PageState rated(int page, {required int daysAgo, int times = 1}) {
  var at = _now.subtract(Duration(days: daysAgo));
  var card = ReviewCard.fresh(page + 1, at);
  for (var i = 0; i < times; i++) {
    card = _s.rate(card, ReviewRating.good, at);
    if (i < times - 1) at = card.due;
  }
  return PageState(page, card: card, lastReviewAt: at);
}

SessionPlan build(
  List<PageState> pages, {
  int minutes = 10,
  double mpp = 2.5,
  List<WeakAyahState> weak = const [],
}) => SessionBuilder.build(
  now: _now,
  pages: pages,
  weakAyahs: weak,
  dailyMinutes: minutes,
  minutesPerPage: mpp,
  scheduler: _s,
);

List<int> pagesOf(SessionPlan p) => [
  for (final i in p.items.whereType<PageItem>()) i.page,
];

void main() {
  group('new pages and the review ratio', () {
    test('new pages added today are counted; older recent ones are not', () {
      final added = [
        PageState(0, addedAt: _now.subtract(const Duration(hours: 2))),
        PageState(1, addedAt: _now.subtract(const Duration(days: 2))),
      ];
      final plan = build(added, minutes: 60);
      expect(plan.newToday, 1);
    });

    test('a short review is flagged as a suggestion, not a rule', () {
      final plan = SessionPlan(
        date: '2026-10-11',
        items: const [PageItem(0, PageReason.recent), PageItem(1, PageReason.due)],
        newToday: 1,
      );
      expect(plan.reviewPageCount, 1);
      expect(plan.shortOfRatio, isTrue);
      final enough = SessionPlan(
        date: '2026-10-11',
        items: [
          const PageItem(0, PageReason.recent),
          for (var p = 1; p <= 5; p++) PageItem(p, PageReason.due),
        ],
        newToday: 1,
      );
      expect(enough.shortOfRatio, isFalse);
    });

    test('no new pages, no hint', () {
      final plan = SessionPlan(
        date: '2026-10-11',
        items: const [PageItem(0, PageReason.due)],
      );
      expect(plan.shortOfRatio, isFalse);
    });
  });

  group('time', () {
    test('capacity from daily minutes', () {
      expect(SessionBuilder.capacity(20, 2.5), 8);
      expect(SessionBuilder.capacity(5, 10), 1);
    });

    test('rolling minutes per page', () {
      expect(SessionBuilder.minutesPerPage([]), 2.5);
      // Outliers (too short, left open) are ignored.
      expect(
        SessionBuilder.minutesPerPage([5000, 180000, 120000, 3600000]),
        2.5,
      );
      final many = [for (var i = 0; i < 30; i++) i < 10 ? 600000 : 60000];
      expect(SessionBuilder.minutesPerPage(many), 1.0, reason: 'last 20');
      expect(SessionBuilder.minutesPerPage([20 * 60000]), 10);
    });

    test('estimate counts weak ayahs as a fifth of a page', () {
      final items = [
        const PageItem(1, PageReason.due),
        const PageItem(2, PageReason.due),
        const WeakAyahItem(2, 255),
      ];
      expect(SessionBuilder.estimateMinutes(items, 2.5), 6);
    });
  });

  group('build', () {
    test('never rated: mushaf rotation, never-reviewed first', () {
      final plan = build([
        PageState(5, lastReviewAt: DateTime(2026, 10, 9)),
        const PageState(9),
        PageState(2, lastReviewAt: DateTime(2026, 10, 1)),
        const PageState(7),
        PageState(3, lastReviewAt: DateTime(2026, 10, 10)),
      ]);
      expect(pagesOf(plan), [7, 9, 2, 5]);
      expect(plan.items.first, const PageItem(7, PageReason.rotation));
      expect(plan.backlogDays, 0);
    });

    test('due pages first, weakest first; not-due pages wait', () {
      final weakish = rated(10, daysAgo: 6); // due 3 days ago
      final fresh = rated(11, daysAgo: 3); // due today
      final notDue = rated(12, daysAgo: 1);
      final plan = build([const PageState(1), fresh, notDue, weakish]);
      expect(pagesOf(plan), [10, 11, 1]);
      expect((plan.items[0] as PageItem).reason, PageReason.due);
      expect((plan.items[2] as PageItem).reason, PageReason.rotation);
    });

    test('too much due: capped, backlog spread kindly', () {
      final due = [for (var p = 0; p < 10; p++) rated(p, daysAgo: 5)];
      final plan = build(due, minutes: 10); // 4 pages a day
      expect(pagesOf(plan).length, 4);
      // 6 left at 4 a day: today + 2 more days.
      expect(plan.backlogDays, 3);
    });

    test('new memorization of the last 7 days is always in', () {
      final recent = PageState(
        30,
        addedAt: _now.subtract(const Duration(days: 2)),
      );
      final old = PageState(
        31,
        addedAt: _now.subtract(const Duration(days: 8)),
      );
      final due = [for (var p = 0; p < 6; p++) rated(p, daysAgo: 5)];
      final plan = build([...due, recent, old], minutes: 5); // 2 a day
      expect(plan.items.first, const PageItem(30, PageReason.recent));
      expect(pagesOf(plan), [30, 0]);
      expect(pagesOf(plan), isNot(contains(31)));
    });

    test('weak ayahs: one after every three pages', () {
      final pages = [for (var p = 0; p < 7; p++) PageState(p)];
      final plan = build(
        pages,
        minutes: 60,
        weak: const [
          WeakAyahState(2, 255),
          WeakAyahState(18, 10),
          WeakAyahState(36, 1),
          WeakAyahState(67, 1),
        ],
      );
      expect(plan.items.map((i) => i.runtimeType.toString()).toList(), [
        'PageItem', 'PageItem', 'PageItem', 'WeakAyahItem', //
        'PageItem', 'PageItem', 'PageItem', 'WeakAyahItem', //
        'PageItem', 'WeakAyahItem',
      ]);
    });

    test('weak ayahs rated and not due are left out', () {
      var card = ReviewCard.fresh(1, _now);
      card = _s.rate(card, ReviewRating.good, _now);
      final plan = build(
        const [PageState(0)],
        weak: [WeakAyahState(2, 255, card: card), const WeakAyahState(2, 1)],
      );
      expect(plan.items.whereType<WeakAyahItem>().single.ayah, 1);
    });

    test('nothing memorized, nothing to do', () {
      expect(build(const []).items, isEmpty);
    });
  });

  test('item keys round-trip', () {
    for (final i in const [
      PageItem(0, PageReason.recent),
      PageItem(603, PageReason.due),
      WeakAyahItem(2, 255),
    ]) {
      expect(SessionItem.fromKey(i.key), i);
    }
    expect(SessionItem.fromKey('x:1'), isNull);
    expect(SessionItem.fromKey('p:1:nope'), isNull);
  });

  group('review order', () {
    PageState rating(int page, ReviewRating r) {
      final at = _now.subtract(const Duration(days: 20));
      final card = _s.rate(ReviewCard.fresh(page + 1, at), r, at);
      return PageState(page, card: card, lastReviewAt: at);
    }

    SessionPlan ordered(List<PageState> pages, ReviewOrder order) =>
        SessionBuilder.build(
          now: _now,
          pages: pages,
          dailyMinutes: 60,
          minutesPerPage: 2.5,
          scheduler: _s,
          order: order,
        );

    test('hardest and easiest use the FSRS difficulty, mushaf order breaks ties', () {
      final hard = rating(7, ReviewRating.again);
      final easy = rating(3, ReviewRating.easy);
      // The premise: forgetting raises difficulty, an easy rating lowers it.
      expect(hard.card!.difficulty!, greaterThan(easy.card!.difficulty!));

      final pages = [easy, hard];
      expect(pagesOf(ordered(pages, ReviewOrder.hardest)), [7, 3]);
      expect(pagesOf(ordered(pages, ReviewOrder.easiest)), [3, 7]);
    });

    test('the default order is unchanged: weakest first', () {
      final pages = [rated(4, daysAgo: 3), rated(9, daysAgo: 30)];
      expect(
        pagesOf(ordered(pages, ReviewOrder.weakest)),
        pagesOf(
          SessionBuilder.build(
            now: _now,
            pages: pages,
            dailyMinutes: 60,
            minutesPerPage: 2.5,
            scheduler: _s,
          ),
        ),
      );
    });

    test('unknown stored names fall back to weakest', () {
      expect(ReviewOrder.fromName('nonsense'), ReviewOrder.weakest);
      expect(ReviewOrder.fromName(null), ReviewOrder.weakest);
      expect(ReviewOrder.fromName('hardest'), ReviewOrder.hardest);
    });
  });

  group('review tiers', () {
    test('pagesFor counts sabqi (recent) and manzil (due) separately', () {
      const plan = SessionPlan(
        date: '2026-10-11',
        items: [
          PageItem(1, PageReason.recent),
          PageItem(2, PageReason.due),
          PageItem(3, PageReason.due),
          PageItem(4, PageReason.rotation),
          WeakAyahItem(2, 255),
        ],
      );
      expect(plan.pagesFor(PageReason.recent), 1);
      expect(plan.pagesFor(PageReason.due), 2);
      expect(plan.pagesFor(PageReason.rotation), 1);
    });
  });

  group('streak', () {
    final today = DateTime(2026, 10, 11);
    test('counts back from today or yesterday', () {
      expect(
        SessionBuilder.streak({
          '2026-10-11',
          '2026-10-10',
          '2026-10-09',
        }, today),
        3,
      );
      expect(SessionBuilder.streak({'2026-10-10', '2026-10-09'}, today), 2);
      expect(SessionBuilder.streak({'2026-10-11', '2026-10-09'}, today), 1);
      expect(SessionBuilder.streak({'2026-10-08'}, today), 0);
    });

    test('recovery: one missed day inside a week is forgiven', () {
      // 10-10 missed, but 10-11 and 10-09 are done: the streak survives.
      expect(
        SessionBuilder.streakWithRecovery({
          '2026-10-11',
          '2026-10-09',
          '2026-10-08',
        }, today),
        3,
      );
    });

    test('recovery: a second miss within a week breaks the streak', () {
      expect(
        SessionBuilder.streakWithRecovery({
          '2026-10-11',
          '2026-10-09',
          '2026-10-07',
        }, today),
        // 10-10 forgiven, 10-08 missed again within 7 days: stop.
        2,
      );
    });

    test('recovery: a miss before any completed day counts for nothing', () {
      expect(SessionBuilder.streakWithRecovery({'2026-10-08'}, today), 0);
      expect(SessionBuilder.streakWithRecovery(const {}, today), 0);
    });

    test('recovery: a miss more than a week after the last one is forgiven', () {
      expect(
        SessionBuilder.streakWithRecovery({
          '2026-10-11',
          '2026-10-09',
          '2026-10-08',
          '2026-10-07',
          '2026-10-06',
          '2026-10-05',
          '2026-10-04',
          '2026-10-02',
          '2026-10-01',
        }, today),
        // 10-10 forgiven (offset 1), 10-03 forgiven again (offset 8, more
        // than a week later), so all 9 completed days count.
        9,
      );
    });

    test('across a month and a DST change', () {
      expect(
        SessionBuilder.streak({
          '2026-11-01',
          '2026-10-31',
          '2026-10-30',
          '2026-10-29',
        }, DateTime(2026, 11, 1, 23)),
        4,
      );
    });

    test('dateKey pads', () {
      expect(dateKey(DateTime(2026, 3, 5)), '2026-03-05');
    });
  });
}
