import '../data/database.dart' show ReviewLog;
import 'session_builder.dart' show dateKey;

/// How well a day's reviews went (PLAN 11d): the share of rated reviews
/// that were Good or Easy, with any Again pulling the day down a level.
enum DayQuality {
  /// Nearly all good, no Again.
  excellent,

  /// Mostly good.
  good,

  /// Mixed.
  fair,

  /// Mostly Again or Hard: more practice needed.
  needsWork;

  /// Stored and tested thresholds; see [dayQualityOf].
  static const excellentShare = 0.9;
  static const goodShare = 0.75;
  static const fairShare = 0.5;
}

/// Quality of one day from its rated reviews (rating 1 Again, 2 Hard, 3 Good,
/// 4 Easy). Interim reviews (no rating) are ignored. Null when the day has no
/// rated review.
DayQuality? dayQualityOf(Iterable<ReviewLog> logs) {
  var rated = 0, goodOrEasy = 0, again = 0;
  for (final l in logs) {
    final r = l.rating;
    if (r == null) continue;
    rated++;
    if (r >= 3) goodOrEasy++;
    if (r == 1) again++;
  }
  if (rated == 0) return null;
  final share = goodOrEasy / rated;
  if (share >= DayQuality.excellentShare && again == 0) {
    return DayQuality.excellent;
  }
  if (share >= DayQuality.goodShare) return DayQuality.good;
  if (share >= DayQuality.fairShare) return DayQuality.fair;
  return DayQuality.needsWork;
}

/// Quality per day, keyed by [dateKey], for every day with a rated review.
Map<String, DayQuality> dayQualities(Iterable<ReviewLog> logs) {
  final byDay = <String, List<ReviewLog>>{};
  for (final l in logs) {
    (byDay[dateKey(l.reviewedAt)] ??= []).add(l);
  }
  return {
    for (final e in byDay.entries)
      if (dayQualityOf(e.value) case final q?) e.key: q,
  };
}
