import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/halaqa/weekly_report.dart';
import 'package:quran_memorization_helper/review/session_builder.dart';
import 'package:quran_memorization_helper/screens/halaqa/peer_screen.dart';
import 'package:quran_memorization_helper/review/review_store.dart';

final _now = DateTime(2026, 10, 11, 20);

ReviewLog _log(int page, int daysAgo, {String mode = 'hide'}) => ReviewLog(
  id: 0,
  profileId: 2,
  unitPage: page,
  reviewedAt: _now.subtract(Duration(days: daysAgo)),
  mode: mode,
  mistakesCount: 0,
);

Mistake _m(int surah, int ayah, int daysAgo) => Mistake(
  id: 0,
  profileId: 2,
  surah: surah,
  ayah: ayah,
  type: MistakeType.forgot,
  source: MistakeSource.teacher,
  createdAt: _now.subtract(Duration(days: daysAgo)),
);

void main() {
  test('weekly report counts the last seven days', () {
    final r = WeeklyReport.build(
      logs: [
        _log(1, 0),
        _log(2, 6),
        _log(3, 7), // eight days ago counting today: outside
        _log(4, 1, mode: ReviewMode.weakAyah),
      ],
      mistakes: [_m(2, 5, 0), _m(2, 5, 3), _m(3, 1, 2), _m(4, 4, 10)],
      now: _now,
      memorized: 20,
      streak: 4,
    );
    expect(r.from, DateTime(2026, 10, 5));
    expect(r.to, DateTime(2026, 10, 11));
    expect(r.pagesReviewed, 2);
    expect(r.mistakes, 3);
    expect(r.trend, hasLength(8));
    expect(r.trend.last, 3);
    expect(r.weakAyahs.first, (absoluteAyahOf(2, 5), 2));
    expect(r.weakAyahs, hasLength(2));
  });

  test('peer pages: due first, then longest unreviewed', () {
    final pages = PeerScreen.pagesFor(
      today: TodaySession(
        plan: SessionPlan(
          date: '2026-10-11',
          items: const [PageItem(9, PageReason.due)],
        ),
        done: const {},
        minutesPerPage: 2.5,
      ),
      memorized: [3, 5, 7, 9],
      lastReviewed: {3: _now, 5: _now.subtract(const Duration(days: 4))},
      count: 3,
    );
    expect(pages, [9, 7, 5]);
  });

  test('peer turns alternate', () {
    expect(PeerScreen.interleave([1, 2, 3], [7]), [
      (0, 1),
      (1, 7),
      (0, 2),
      (0, 3),
    ]);
  });
}
