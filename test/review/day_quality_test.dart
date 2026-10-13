import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/review/day_quality.dart';

ReviewLog log(DateTime at, int? rating, {int id = 1}) => ReviewLog(
  id: id,
  profileId: 1,
  unitPage: 1,
  reviewedAt: at,
  rating: rating,
  mode: ReviewMode.read,
  mistakesCount: 0,
);

void main() {
  final day = DateTime(2026, 10, 11, 9);

  List<ReviewLog> ratings(List<int?> rs) => [
    for (var i = 0; i < rs.length; i++) log(day, rs[i], id: i + 1),
  ];

  test('no rated review means no quality', () {
    expect(dayQualityOf(const []), isNull);
    expect(dayQualityOf(ratings([null, null])), isNull);
  });

  test('all good or easy, no again: excellent', () {
    expect(dayQualityOf(ratings([3, 4, 4, 3])), DayQuality.excellent);
  });

  test('one again drops an otherwise perfect day to good', () {
    // 9 of 10 good or easy would be excellent; the Again rules it out.
    final rs = [for (var i = 0; i < 9; i++) 4] + [1];
    expect(dayQualityOf(ratings(rs)), DayQuality.good);
  });

  test('thresholds: 75%, 50%, below', () {
    expect(dayQualityOf(ratings([3, 3, 3, 2])), DayQuality.good); // 75%
    expect(dayQualityOf(ratings([3, 2])), DayQuality.fair); // 50%
    expect(dayQualityOf(ratings([2, 2, 2, 3])), DayQuality.needsWork); // 25%
  });

  test('interim reviews without a rating are ignored', () {
    expect(dayQualityOf(ratings([null, 4, null])), DayQuality.excellent);
  });

  test('dayQualities keys by day and skips days with nothing rated', () {
    final logs = [
      log(DateTime(2026, 10, 10, 8), 4, id: 1),
      log(DateTime(2026, 10, 10, 20), 2, id: 2),
      log(DateTime(2026, 10, 11, 8), null, id: 3),
    ];
    final q = dayQualities(logs);
    expect(q.keys, ['2026-10-10']);
    expect(q['2026-10-10'], DayQuality.fair);
  });
}
