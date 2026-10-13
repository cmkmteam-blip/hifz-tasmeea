import 'package:flutter/material.dart';

import '../../app/l10n.dart';
import '../../review/day_quality.dart';
import '../../review/session_builder.dart' show dateKey;
import '../../ui/components/components.dart';

/// One month, each day tinted by its review quality (PLAN 11d). Days with
/// no rated review stay plain. Weeks start on Sunday.
class DayQualityCalendar extends StatelessWidget {
  const DayQualityCalendar({
    super.key,
    required this.month,
    required this.qualities,
  });

  /// Any day of the month to show.
  final DateTime month;

  /// From [dayQualities]: keyed by the day key.
  final Map<String, DayQuality> qualities;

  static Color toneOf(AppColors c, DayQuality q) => switch (q) {
    DayQuality.excellent => c.correct,
    DayQuality.good => c.primary,
    DayQuality.fair => c.hesitation,
    DayQuality.needsWork => c.mistake,
  };

  static String labelOf(L10n l, DayQuality q) => switch (q) {
    DayQuality.excellent => l.dayQualityExcellent,
    DayQuality.good => l.dayQualityGood,
    DayQuality.fair => l.dayQualityFair,
    DayQuality.needsWork => l.dayQualityNeedsWork,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Sunday-first: DateTime.weekday is 1 (Mon) .. 7 (Sun).
    final lead = DateTime(month.year, month.month, 1).weekday % 7;
    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++)
        _Cell(
          day: d,
          quality: qualities[dateKey(DateTime(month.year, month.month, d))],
          tone: (q) => toneOf(c, q),
        ),
    ];
    final rows = <Widget>[
      for (var i = 0; i < cells.length; i += 7)
        Row(
          children: [
            for (var j = 0; j < 7; j++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s4),
                  child:
                      i + j < cells.length
                          ? cells[i + j]
                          : const SizedBox.shrink(),
                ),
              ),
          ],
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...rows,
        const Gap(AppSpace.s12),
        Wrap(
          spacing: AppSpace.s16,
          runSpacing: AppSpace.s8,
          children: [
            for (final q in DayQuality.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: toneOf(c, q),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Gap(AppSpace.s4),
                  Text(
                    labelOf(l, q),
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.day, required this.quality, required this.tone});

  final int day;
  final DayQuality? quality;
  final Color Function(DayQuality) tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = quality;
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: q == null ? c.surfaceAlt : tone(q).withValues(alpha: 0.28),
          borderRadius: AppRadius.chipAll,
        ),
        child: Center(
          child: Text(
            context.num(day),
            style: context.text.caption.copyWith(color: c.ink),
          ),
        ),
      ),
    );
  }
}
