import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';

final _t0 = DateTime(2026, 10, 1, 8);

int _days(ReviewCard c, DateTime from) => c.due.difference(from).inHours ~/ 24;

void main() {
  group('RatingCap (PLAN 6.3)', () {
    test('mistakes cap the highest rating', () {
      expect(RatingCap.maxFor(0), ReviewRating.easy);
      expect(RatingCap.maxFor(1), ReviewRating.hard);
      expect(RatingCap.maxFor(2), ReviewRating.hard);
      expect(RatingCap.maxFor(3), ReviewRating.again);
      expect(RatingCap.maxFor(9), ReviewRating.again);
    });

    test('the user may lower, never raise', () {
      expect(RatingCap.apply(ReviewRating.easy, 1), ReviewRating.hard);
      expect(RatingCap.apply(ReviewRating.good, 3), ReviewRating.again);
      expect(RatingCap.apply(ReviewRating.again, 1), ReviewRating.again);
      expect(RatingCap.apply(ReviewRating.good, 0), ReviewRating.good);
      expect(RatingCap.allows(ReviewRating.hard, 2), isTrue);
      expect(RatingCap.allows(ReviewRating.good, 2), isFalse);
    });
  });

  group('ReviewCard', () {
    test('JSON round-trip', () {
      final s = ReviewScheduler(fuzz: false);
      final card = s.rate(ReviewCard.fresh(7, _t0), ReviewRating.good, _t0);
      final back = ReviewCard.fromJson(card.toJson())!;
      expect(back.due, card.due);
      expect(back.lastReview, card.lastReview);
      expect(back.stability, card.stability);
      expect(back.difficulty, card.difficulty);
      expect(back.isRated, isTrue);
    });

    test('whole-number stability and bad JSON', () {
      final c = ReviewCard.fromJson(
        '{"cardId":1,"state":2,"step":null,"stability":3,"difficulty":5,'
        '"due":"2026-10-04T08:00:00.000Z","lastReview":"2026-10-01T08:00:00.000Z"}',
      );
      expect(c!.stability, 3.0);
      expect(ReviewCard.fromJson('{oops'), isNull);
      expect(ReviewCard.fromJson(null), isNull);
    });
  });

  group('ReviewScheduler (FSRS-6, whole days)', () {
    final s = ReviewScheduler(fuzz: false);

    test('first rating sets the first interval (default weights)', () {
      final fresh = ReviewCard.fresh(1, _t0);
      // w[0..3] = 0.2172, 1.1771, 3.2602, 16.1507 days at 90 % retention.
      expect(_days(s.rate(fresh, ReviewRating.again, _t0), _t0), 1);
      expect(_days(s.rate(fresh, ReviewRating.hard, _t0), _t0), 1);
      expect(_days(s.rate(fresh, ReviewRating.good, _t0), _t0), 3);
      expect(_days(s.rate(fresh, ReviewRating.easy, _t0), _t0), 16);
    });

    test('Good again and again: intervals grow, capped at 90 days', () {
      var card = ReviewCard.fresh(1, _t0);
      var at = _t0;
      var last = 0;
      for (var i = 0; i < 12; i++) {
        card = s.rate(card, ReviewRating.good, at);
        final d = _days(card, at);
        expect(d, greaterThanOrEqualTo(last));
        expect(d, lessThanOrEqualTo(ReviewScheduler.maxIntervalDays));
        last = d;
        at = card.due;
      }
      expect(last, ReviewScheduler.maxIntervalDays);
    });

    test('Again on a strong page brings it back tomorrow', () {
      var card = ReviewCard.fresh(1, _t0);
      var at = _t0;
      for (var i = 0; i < 4; i++) {
        card = s.rate(card, ReviewRating.good, at);
        at = card.due;
      }
      final lapsed = s.rate(card, ReviewRating.again, at);
      expect(_days(lapsed, at), 1);
      expect(lapsed.stability!, lessThan(card.stability!));
      // Recalled the next day: back to whole-day intervals.
      final back = s.rate(lapsed, ReviewRating.good, lapsed.due);
      expect(_days(back, lapsed.due), greaterThan(1));
    });

    test('preview orders the answers', () {
      var card = s.rate(ReviewCard.fresh(1, _t0), ReviewRating.good, _t0);
      final p = s.preview(card, card.due);
      expect(p[ReviewRating.again], 1);
      expect(p[ReviewRating.hard]!, lessThanOrEqualTo(p[ReviewRating.good]!));
      expect(p[ReviewRating.good]!, lessThan(p[ReviewRating.easy]!));
      card = s.rate(card, ReviewRating.good, card.due);
      expect(s.preview(card, card.due)[ReviewRating.good]!, greaterThan(3));
    });

    test('retrievability: 1 just after review, ~target at due', () {
      final card = s.rate(ReviewCard.fresh(1, _t0), ReviewRating.good, _t0);
      expect(s.retrievability(card, _t0), closeTo(1, 1e-9));
      expect(s.retrievability(card, card.due), closeTo(0.9, 0.03));
      expect(s.retrievability(ReviewCard.fresh(2, _t0), _t0), 0);
    });

    test('a higher target retention means sooner reviews', () {
      final strict = ReviewScheduler(desiredRetention: 0.95, fuzz: false);
      final relaxed = ReviewScheduler(desiredRetention: 0.85, fuzz: false);
      var a = ReviewCard.fresh(1, _t0), b = ReviewCard.fresh(1, _t0);
      var ta = _t0, tb = _t0;
      for (var i = 0; i < 4; i++) {
        a = strict.rate(a, ReviewRating.good, ta);
        b = relaxed.rate(b, ReviewRating.good, tb);
        ta = a.due;
        tb = b.due;
      }
      expect(a.due.difference(_t0), lessThan(b.due.difference(_t0)));
    });

    test('fuzz stays near the plain interval', () {
      final fuzzy = ReviewScheduler();
      var card = ReviewCard.fresh(1, _t0);
      var at = _t0;
      for (var i = 0; i < 5; i++) {
        card = s.rate(card, ReviewRating.good, at);
        at = card.due;
      }
      final plain = _days(s.rate(card, ReviewRating.good, at), at);
      for (var i = 0; i < 20; i++) {
        final d = _days(fuzzy.rate(card, ReviewRating.good, at), at);
        expect(
          d,
          inInclusiveRange((plain * 0.8).floor(), (plain * 1.2).ceil()),
        );
      }
    });
  });

  test('rating choices: three, Easy after three successes in a row', () {
    expect(RatingChoices.offered(), [
      ReviewRating.again,
      ReviewRating.hard,
      ReviewRating.good,
    ]);
    expect(RatingChoices.offered(easy: true).last, ReviewRating.easy);
    expect(RatingChoices.easyAllowed([3, 4]), isFalse);
    expect(RatingChoices.easyAllowed([1, 3, 3, 4]), isTrue);
    expect(RatingChoices.easyAllowed([3, 3, 2]), isFalse);
    expect(RatingChoices.easyAllowed([null, 3, 3, 3]), isTrue);
    expect(RatingChoices.easyAllowed([3, 3, null]), isFalse);
  });
}
