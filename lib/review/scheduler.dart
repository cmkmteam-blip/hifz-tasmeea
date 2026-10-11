import 'dart:convert';
import 'dart:math' as math;

import 'package:fsrs/fsrs.dart' as fsrs;

/// The four answers after reviewing a page or an ayah (PLAN 6.3).
enum ReviewRating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const ReviewRating(this.value);

  /// Stored in `review_logs.rating`.
  final int value;

  static ReviewRating fromValue(int v) =>
      values.firstWhere((r) => r.value == v);

  fsrs.Rating get _fsrs => fsrs.Rating.fromValue(value);
}

/// Mistakes cap the rating: 3 or more → at most Again, 1–2 → at most Hard.
/// The user may choose lower, never higher (PLAN 6.3).
abstract final class RatingCap {
  static ReviewRating maxFor(int mistakes) {
    if (mistakes >= 3) return ReviewRating.again;
    if (mistakes >= 1) return ReviewRating.hard;
    return ReviewRating.easy;
  }

  static ReviewRating apply(ReviewRating chosen, int mistakes) {
    final max = maxFor(mistakes);
    return chosen.value <= max.value ? chosen : max;
  }

  static bool allows(ReviewRating r, int mistakes) =>
      r.value <= maxFor(mistakes).value;
}

/// The answers offered after a review (PLAN 6.3): three plain choices,
/// "made a mistake" (Again), "needed a hint" (Hard) and "mastered" (Good).
/// "Easy" joins them only for a page reviewed successfully
/// [easyAfter] times in a row.
abstract final class RatingChoices {
  static const easyAfter = 3;

  static List<ReviewRating> offered({bool easy = false}) => [
    ReviewRating.again,
    ReviewRating.hard,
    ReviewRating.good,
    if (easy) ReviewRating.easy,
  ];

  /// Whether the latest [ratings] (oldest first) end with [easyAfter]
  /// successful ones (Good or Easy).
  static bool easyAllowed(Iterable<int?> ratings) {
    final list = ratings.toList();
    if (list.length < easyAfter) return false;
    return list
        .skip(list.length - easyAfter)
        .every((r) => r != null && r >= ReviewRating.good.value);
  }
}

/// Scheduling state of one page or ayah: an FSRS card.
///
/// Stored as JSON in `fsrs_state`; null means "never rated" (the scheduler
/// treats the first rating as the card's first review).
class ReviewCard {
  ReviewCard._(this._card);

  final fsrs.Card _card;

  /// A card that was never rated.
  factory ReviewCard.fresh(int id, DateTime now) => ReviewCard._(
    fsrs.Card(cardId: id, state: fsrs.State.learning, due: now.toUtc()),
  );

  DateTime get due => _card.due.toLocal();
  DateTime? get lastReview => _card.lastReview?.toLocal();
  double? get stability => _card.stability;
  double? get difficulty => _card.difficulty;
  bool get isRated => _card.stability != null;

  String toJson() => jsonEncode(_card.toMap());

  /// Null for missing or unreadable state.
  static ReviewCard? fromJson(String? json) {
    if (json == null) return null;
    try {
      final m = (jsonDecode(json) as Map).cast<String, dynamic>();
      double? d(Object? v) => (v as num?)?.toDouble();
      return ReviewCard._(
        fsrs.Card(
          cardId: m['cardId'] as int,
          state: fsrs.State.fromValue(m['state'] as int),
          step: m['step'] as int?,
          stability: d(m['stability']),
          difficulty: d(m['difficulty']),
          due: DateTime.parse(m['due'] as String).toUtc(),
          lastReview:
              m['lastReview'] == null
                  ? null
                  : DateTime.parse(m['lastReview'] as String).toUtc(),
        ),
      );
    } catch (_) {
      return null;
    }
  }
}

/// FSRS-6 via the `fsrs` package (open-spaced-repetition, MIT).
///
/// Pages are reviewed at most once a day, so there are no minute-long
/// learning steps: every rating schedules whole days. A forgotten page
/// ("Again") has one relearning step of a day, so it comes back tomorrow
/// however strong it was, then FSRS takes over again.
class ReviewScheduler {
  ReviewScheduler({double desiredRetention = 0.90, bool fuzz = true})
    : _s = fsrs.Scheduler(
        desiredRetention: desiredRetention.clamp(0.85, 0.95),
        learningSteps: const [],
        relearningSteps: const [Duration(days: 1)],
        maximumInterval: maxIntervalDays,
        enableFuzzing: fuzz,
      );

  /// Even a strong page comes back within three months (NOTES.md, M4).
  static const maxIntervalDays = 90;

  final fsrs.Scheduler _s;

  /// The card after rating it [rating] at [at].
  ReviewCard rate(
    ReviewCard card,
    ReviewRating rating,
    DateTime at, {
    int? durationMs,
  }) {
    final r = _s.reviewCard(
      card._card,
      rating._fsrs,
      reviewDateTime: at.toUtc(),
      reviewDuration: durationMs,
    );
    return ReviewCard._(r.card);
  }

  /// Days until the card would be due again for each rating (for the
  /// rating buttons). Fuzz is ignored so the preview is stable.
  Map<ReviewRating, int> preview(ReviewCard card, DateTime at) {
    final plain = ReviewScheduler(
      desiredRetention: _s.desiredRetention,
      fuzz: false,
    );
    return {
      for (final r in ReviewRating.values)
        r: math.max(
          1,
          plain.rate(card, r, at).due.difference(at).inHours ~/ 24,
        ),
    };
  }

  /// Probability of recalling the card at [now] (0 for unrated cards).
  double retrievability(ReviewCard card, DateTime now) {
    if (!card.isRated) return 0;
    return _s.getCardRetrievability(card._card, currentDateTime: now.toUtc());
  }
}
