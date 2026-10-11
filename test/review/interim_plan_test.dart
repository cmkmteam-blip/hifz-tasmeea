import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/review/interim_plan.dart';

void main() {
  group('InterimPlanner.build', () {
    test('fits the daily time (2.5 min per page)', () {
      final (plan, cursor) = InterimPlanner.build(
        date: '2026-10-11',
        memorized: List.generate(20, (i) => i),
        cursor: 0,
        dailyMinutes: 20,
      );
      expect(plan.pages, [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(cursor, 8);
    });

    test('rotates from the cursor and wraps around', () {
      final (plan, cursor) = InterimPlanner.build(
        date: 'd',
        memorized: [10, 11, 12, 13],
        cursor: 3,
        dailyMinutes: 5,
      );
      expect(plan.pages, [13, 10]);
      expect(cursor, 1);
    });

    test('never plans more pages than are memorized', () {
      final (plan, _) = InterimPlanner.build(
        date: 'd',
        memorized: [5, 6],
        cursor: 0,
        dailyMinutes: 60,
      );
      expect(plan.pages, [5, 6]);
    });

    test('unfinished pages carry over first, without duplicates', () {
      final (plan, _) = InterimPlanner.build(
        date: 'd',
        memorized: [0, 1, 2, 3, 4, 5],
        cursor: 2,
        dailyMinutes: 10,
        carry: [1, 9],
      );
      // 9 is no longer memorized, so it is dropped.
      expect(plan.pages, [1, 2, 3, 4]);
    });

    test('empty when nothing is memorized', () {
      final (plan, cursor) = InterimPlanner.build(
        date: 'd',
        memorized: const [],
        cursor: 7,
        dailyMinutes: 20,
      );
      expect(plan.pages, isEmpty);
      expect(cursor, 0);
    });
  });

  group('DailyPlan', () {
    test('progress, remaining and completion', () {
      const plan = DailyPlan(date: 'd', pages: [1, 2, 3, 4], done: {2, 4});
      expect(plan.progress, 0.5);
      expect(plan.remaining, [1, 3]);
      expect(plan.isComplete, isFalse);
      expect(plan.copyWith(done: {1, 2, 3, 4}).isComplete, isTrue);
    });

    test('json round trip', () {
      const plan = DailyPlan(date: '2026-10-11', pages: [3, 1], done: {1});
      final back = DailyPlan.fromJson(plan.toJson());
      expect(back.date, plan.date);
      expect(back.pages, plan.pages);
      expect(back.done, plan.done);
    });
  });

  group('streak', () {
    final today = DateTime(2026, 10, 11, 9);
    test('counts back from today', () {
      expect(
        InterimPlanner.streak({
          '2026-10-11',
          '2026-10-10',
          '2026-10-09',
        }, today),
        3,
      );
    });
    test('still counts when today is not done yet', () {
      expect(InterimPlanner.streak({'2026-10-10', '2026-10-09'}, today), 2);
    });
    test('a gap ends the streak', () {
      expect(InterimPlanner.streak({'2026-10-11', '2026-10-09'}, today), 1);
      expect(InterimPlanner.streak({'2026-10-08'}, today), 0);
    });
    test('crosses month boundaries', () {
      expect(
        InterimPlanner.streak({
          '2026-10-01',
          '2026-09-30',
        }, DateTime(2026, 10, 1)),
        2,
      );
    });
  });

  test('dateKey pads', () {
    expect(dateKey(DateTime(2026, 3, 5)), '2026-03-05');
  });
}
