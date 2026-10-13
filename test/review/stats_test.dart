import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/reminders.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/review/stats.dart';

final _now = DateTime(2026, 10, 11, 20);

ReviewLog log(int daysAgo, {String mode = 'hide', int page = 1}) => ReviewLog(
  id: 0,
  profileId: 1,
  unitPage: page,
  reviewedAt: _now.subtract(Duration(days: daysAgo, hours: 3)),
  mode: mode,
  mistakesCount: 0,
);

Mistake mistake(int daysAgo, int surah, int ayah) => Mistake(
  id: 0,
  profileId: 1,
  surah: surah,
  ayah: ayah,
  type: MistakeType.forgot,
  source: MistakeSource.self,
  createdAt: _now.subtract(Duration(days: daysAgo)),
);

void main() {
  group('ProgressStats', () {
    test('pages per day: today last, drills not counted', () {
      final days = ProgressStats.pagesPerDay([
        log(0),
        log(0),
        log(1),
        log(29),
        log(30),
        log(0, mode: ReviewMode.weakAyah),
        log(0, mode: ReviewMode.mutashabihat),
      ], _now);
      expect(days.length, 30);
      expect(days.last, 2);
      expect(days[28], 1);
      expect(days.first, 1);
      expect(days.reduce((a, b) => a + b), 4);
      expect(ProgressStats.averageActive(days), 1);
      expect(ProgressStats.averageActive(List.filled(5, 0)), 0);
    });

    test('mistakes per week', () {
      final weeks = ProgressStats.mistakesPerWeek([
        mistake(0, 1, 1),
        mistake(6, 1, 1),
        mistake(7, 1, 1),
        mistake(55, 1, 1),
        mistake(56, 1, 1),
      ], _now);
      expect(weeks, [1, 0, 0, 0, 0, 0, 1, 2]);
    });

    test('most-missed ayahs, recent only', () {
      final top = ProgressStats.topAyahs([
        mistake(1, 2, 255),
        mistake(2, 2, 255),
        mistake(3, 1, 2),
        mistake(3, 1, 1),
        mistake(4, 1, 1),
        mistake(200, 1, 7),
      ], since: _now.subtract(const Duration(days: 90)));
      // Absolute: 1:1 = 0, 1:2 = 1, 2:255 = 261.
      expect(top, [(0, 2), (261, 2), (1, 1)]);
    });
  });

  group('ReminderPlanner', () {
    (int, int, int) busy(DateTime _) => (8, 8, 20);

    test('parses the time', () {
      expect(ReminderPlanner.parseTime('07:30'), (7, 30));
      expect(ReminderPlanner.parseTime('7:5'), (7, 5));
      expect(ReminderPlanner.parseTime('24:00'), isNull);
      expect(ReminderPlanner.parseTime('x'), isNull);
      expect(ReminderPlanner.parseTime(null), isNull);
    });

    test('next seven days, not in the past', () {
      final now = DateTime(2026, 10, 11, 9);
      final p = ReminderPlanner.plan(
        now: now,
        time: '07:30',
        todayComplete: false,
        predict: busy,
      );
      // Today's 07:30 has passed: tomorrow and five more days.
      expect(p.length, 6);
      expect(p.first.at, DateTime(2026, 10, 12, 7, 30));
      expect(p.last.at, DateTime(2026, 10, 17, 7, 30));
    });

    test('not today once done; not on days with nothing due', () {
      final now = DateTime(2026, 10, 11, 6);
      final p = ReminderPlanner.plan(
        now: now,
        time: '07:30',
        todayComplete: true,
        predict: (d) => d.day.isEven ? (3, 3, 8) : (0, 0, 0),
      );
      expect(p.map((r) => r.at.day), [12, 14, 16]);
      expect(p.first.minutes, 8);
    });

    test('two daily times: both scheduled, in time order', () {
      final now = DateTime(2026, 10, 11, 9);
      final p = ReminderPlanner.plan(
        now: now,
        time: '19:00',
        time2: '07:30',
        todayComplete: false,
        predict: busy,
      );
      // Today: 19:00 only (07:30 has passed). Then both times, six days.
      expect(p.length, 1 + 6 * 2);
      expect(p.first.at, DateTime(2026, 10, 11, 19));
      expect(p[1].at, DateTime(2026, 10, 12, 7, 30));
      expect(p[2].at, DateTime(2026, 10, 12, 19));
      for (var i = 1; i < p.length; i++) {
        expect(p[i].at.isAfter(p[i - 1].at), isTrue);
      }
    });

    test('the same time twice counts once', () {
      final p = ReminderPlanner.plan(
        now: DateTime(2026, 10, 11, 9),
        time: '07:30',
        time2: '07:30',
        todayComplete: false,
        predict: busy,
      );
      expect(p.length, 6);
    });

    test('a second time alone schedules nothing', () {
      expect(
        ReminderPlanner.plan(
          now: _now,
          time: null,
          time2: '19:00',
          todayComplete: false,
          predict: busy,
        ),
        isEmpty,
      );
    });

    test('off means nothing', () {
      expect(
        ReminderPlanner.plan(
          now: _now,
          time: null,
          todayComplete: false,
          predict: busy,
        ),
        isEmpty,
      );
    });
  });
}
