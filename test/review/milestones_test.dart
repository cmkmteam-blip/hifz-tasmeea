import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/review/milestones.dart';

ReviewLog review(int page, DateTime at, [int id = 0]) => ReviewLog(
  id: id,
  profileId: 1,
  unitPage: page,
  reviewedAt: at,
  rating: 3,
  mode: ReviewMode.read,
  mistakesCount: 0,
);

void main() {
  final t = DateTime(2026, 10, 1, 8);
  DateTime day(int d) => t.add(Duration(days: d));

  group('cycles', () {
    test('each finished cycle keeps the day it was completed', () {
      final logs = [
        review(1, day(0), 1),
        review(2, day(1), 2),
        review(3, day(2), 3), // cycle 1 done on day 2
        review(1, day(5), 4),
        review(2, day(6), 5),
        review(3, day(9), 6), // cycle 2 done on day 9
      ];
      final s = cycleStatus(logs, {1, 2, 3});
      expect(s.completedOn, [day(2), day(9)]);
      expect(s.completed, 2);
    });

    test('nothing memorized: no cycle', () {
      final s = cycleStatus([review(1, t)], const {});
      expect(s.total, 0);
      expect(s.progress, 0);
      expect(s.completed, 0);
    });

    test('a cycle completes once every memorized page was reviewed', () {
      final logs = [review(1, day(0), 1), review(2, day(1), 2)];
      final s = cycleStatus(logs, {1, 2, 3});
      expect(s.completed, 0);
      expect(s.seen, 2);
      expect(s.progress, closeTo(2 / 3, 1e-9));

      final done = cycleStatus([...logs, review(3, day(2), 3)], {1, 2, 3});
      expect(done.completed, 1);
      expect(done.seen, 0);
    });

    test('a second cycle starts fresh after the first', () {
      final logs = [
        for (var i = 0; i < 2; i++)
          for (final p in [1, 2]) review(p, day(i * 2 + p), i * 2 + p),
        review(1, day(10), 99),
      ];
      final s = cycleStatus(logs, {1, 2});
      expect(s.completed, 2);
      expect(s.seen, 1);
    });

    test('reviews of pages not memorized do not count', () {
      final s = cycleStatus([review(9, t), review(1, day(1))], {1, 2});
      expect(s.completed, 0);
      expect(s.seen, 1);
    });

    test('logs are read in time order, whatever the input order', () {
      final logs = [review(2, day(1), 2), review(1, day(0), 1)];
      expect(cycleStatus(logs, {1, 2}).completed, 1);
    });
  });

  group('achievements', () {
    test('page milestones', () {
      expect(
        Achievement.firstPage.unlockedBy(pages: 1, streak: 0, cycles: 0),
        isTrue,
      );
      expect(
        Achievement.tenPages.unlockedBy(pages: 9, streak: 0, cycles: 0),
        isFalse,
      );
      expect(
        Achievement.hundredPages.unlockedBy(pages: 100, streak: 0, cycles: 0),
        isTrue,
      );
    });

    test('streak milestones and the first cycle', () {
      expect(
        Achievement.week.unlockedBy(pages: 3, streak: 7, cycles: 0),
        isTrue,
      );
      expect(
        Achievement.month.unlockedBy(pages: 3, streak: 29, cycles: 0),
        isFalse,
      );
      expect(
        Achievement.firstCycle.unlockedBy(pages: 3, streak: 0, cycles: 1),
        isTrue,
      );
    });
  });
}
