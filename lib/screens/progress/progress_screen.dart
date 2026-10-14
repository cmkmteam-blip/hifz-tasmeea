import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/dates.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../data/database.dart' show Mistake, ReviewLog;
import '../../data/hifz_store.dart';
import '../../quran_data/para_bounds.dart' show getPageForAyah;
import '../../halaqa/halaqa.dart' show Student;
import '../../review/day_quality.dart';
import '../../review/milestones.dart';
import '../../review/review_store.dart';
import '../../review/stats.dart';
import '../../ui/components/components.dart';
import 'day_quality_calendar.dart';

/// Progress (PLAN 4.2; charts in M7). Each memorized juz is toned by the
/// predicted recall of its pages.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    this.now,
    this.student,
    this.pushed = false,
  });

  /// Opened from the halaqa (teacher mode) rather than as a tab: has a
  /// back button.
  final bool pushed;

  final DateTime? now;

  /// A student's progress (halaqa, PLAN 4.2: Progress moves under each
  /// student); the owner's when null.
  final Student? student;

  /// Tone per juz, 0.25 (weak) to 1 (strong); null = nothing memorized.
  ///
  /// A rated page counts with its predicted recall. A page not rated yet
  /// counts as half strong if it was reviewed in the last 14 days, else as
  /// weak.
  static List<double?> juzValues({
    required List<int> memorized,
    required Map<int, double> retention,
    required Map<int, DateTime> lastReviewed,
    required Mushaf mushaf,
    required DateTime now,
  }) {
    final since = now.subtract(const Duration(days: 14));
    double strength(int page) {
      final r = retention[page];
      if (r != null) return r;
      final last = lastReviewed[page];
      return last != null && last.isAfter(since) ? 0.5 : 0;
    }

    final byJuz = <int, List<int>>{};
    for (final p in memorized) {
      byJuz.putIfAbsent(paraForPage(p, mushaf), () => []).add(p);
    }
    return [
      for (var j = 0; j < 30; j++)
        if (byJuz[j] == null)
          null
        else
          0.25 +
              0.75 *
                  byJuz[j]!.map(strength).reduce((a, b) => a + b) /
                  byJuz[j]!.length,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final student = this.student;
    final store = student?.reviews ?? ReviewStore.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([
        Settings.instance,
        store,
        if (student != null) student,
      ]),
      builder: (context, _) {
        final settings = Settings.instance;
        final memorized = student?.memorized ?? settings.memorizedPages;
        final at = now ?? AppState.clock();
        final cycle = cycleStatus(store.logs, memorized.toSet());
        final streak = store.streak(at);
        final values = juzValues(
          memorized: memorized,
          retention: store.pageRetention(at),
          lastReviewed: {
            for (final l in store.logs) l.unitPage - 1: l.reviewedAt,
          },
          mushaf: settings.mushaf,
          now: at,
        );
        return AppScaffold(
          topBar:
              student == null && !pushed
                  ? TopBar(title: l.progressTitle, ornament: true)
                  : TopBar(
                    title: l.progressTitle,
                    subtitle: student?.name,
                    onBack: () => Navigator.of(context).pop(),
                    backLabel: l.back,
                  ),
          body: ListView(
            padding: EdgeInsets.only(
              top: AppSpace.s8,
              bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              // Equal heights when a label wraps.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatTile(
                        icon: AppIcons.mushaf,
                        value: context.num(memorized.length),
                        label: l.statMemorized,
                      ),
                    ),
                    const Gap(AppSpace.s12),
                    Expanded(
                      child: StatTile(
                        icon: AppIcons.check,
                        value: context.num(store.totalReviewed),
                        label: l.progressReviewedTotal,
                      ),
                    ),
                    const Gap(AppSpace.s12),
                    Expanded(
                      child: StatTile(
                        icon: AppIcons.streakFill,
                        accent: true,
                        value: context.num(store.streak(at)),
                        label: l.statStreak,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(AppSpace.s24),
              Text(l.progressDayQualityTitle, style: t.heading),
              const Gap(AppSpace.s12),
              AppCard(
                child: DayQualityCalendar(
                  month: at,
                  qualities: dayQualities(store.logs),
                ),
              ),
              const Gap(AppSpace.s24),
              Text(l.progressCycleTitle, style: t.heading),
              const Gap(AppSpace.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.progressCycleStatus(
                        context.num(cycle.completed),
                        AppNumbers.percent(context, cycle.progress),
                      ),
                      style: t.body,
                    ),
                    if (cycle.completedOn.isNotEmpty) ...[
                      const Gap(AppSpace.s12),
                      Text(l.progressCycleHistory, style: t.label),
                      const Gap(AppSpace.s4),
                      for (final d in cycle.completedOn.reversed.take(12))
                        Text(
                          AppDates.gregorian(context, d),
                          style: t.caption.copyWith(color: context.colors.inkMuted),
                        ),
                    ],
                    const Gap(AppSpace.s16),
                    Text(l.progressAchievements, style: t.bodyStrong),
                    const Gap(AppSpace.s8),
                    Wrap(
                      spacing: AppSpace.s8,
                      runSpacing: AppSpace.s8,
                      children: [
                        for (final a in Achievement.values)
                          AppChip(
                            label: achievementLabel(l, a),
                            selected: a.unlockedBy(
                              pages: memorized.length,
                              streak: streak,
                              cycles: cycle.completed,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(AppSpace.s24),
              Text(l.progressJuzTitle, style: t.heading),
              const Gap(AppSpace.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    JuzHeatmap(
                      values: values,
                      juzLabel:
                          (juz, v) =>
                              v == null
                                  ? l.progressJuzNotMemorized(context.num(juz))
                                  : l.progressJuzMemorized(context.num(juz)),
                    ),
                    const Gap(AppSpace.s16),
                    _Legend(
                      items: [
                        (null, l.progressLegendNone),
                        (0.25, l.progressLegendWeak),
                        (1.0, l.progressLegendStrong),
                      ],
                    ),
                  ],
                ),
              ),
              if (store.totalReviewed == 0) ...[
                const Gap(AppSpace.s16),
                Text(
                  l.progressEmpty,
                  style: t.label.copyWith(color: c.inkMuted),
                  textAlign: TextAlign.center,
                ),
              ] else
                _Trends(
                  now: at,
                  logs: store.logs,
                  revision: store.totalReviewed,
                  store: store.store,
                  student: student != null || pushed,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Pages per day, mistakes per week and the most-missed ayahs (PLAN 9.1).
class _Trends extends StatefulWidget {
  const _Trends({
    required this.now,
    required this.logs,
    required this.revision,
    required this.store,
    required this.student,
  });

  final HifzStore store;

  /// Opening an ayah first leaves the student's screens.
  final bool student;
  final DateTime now;
  final List<ReviewLog> logs;

  /// Changes when a review is saved; mistakes are read again then.
  final int revision;

  @override
  State<_Trends> createState() => _TrendsState();
}

class _TrendsState extends State<_Trends> {
  late Future<List<Mistake>> _mistakes = widget.store.allMistakes();

  @override
  void didUpdateWidget(_Trends old) {
    super.didUpdateWidget(old);
    if (old.revision != widget.revision) {
      _mistakes = widget.store.allMistakes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final daily = ProgressStats.pagesPerDay(widget.logs, widget.now);
    final avg = ProgressStats.averageActive(daily);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(AppSpace.s24),
        Text(l.progressDailyTitle, style: t.heading),
        const Gap(AppSpace.s12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BarChart(
                values: daily,
                semanticLabel: l.progressDailyCaption(context.pages(avg)),
              ),
              const Gap(AppSpace.s12),
              Text(
                l.progressDailyCaption(context.pages(avg)),
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ),
        FutureBuilder<List<Mistake>>(
          future: _mistakes,
          builder: (context, snapshot) {
            final mistakes = snapshot.data ?? const <Mistake>[];
            final weekly = ProgressStats.mistakesPerWeek(mistakes, widget.now);
            final total = weekly.fold(0, (a, b) => a + b);
            final top = ProgressStats.topAyahs(
              mistakes,
              since: widget.now.subtract(const Duration(days: 90)),
            );
            final mushaf = Settings.instance.mushaf;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(AppSpace.s24),
                Text(l.progressMistakesTitle, style: t.heading),
                const Gap(AppSpace.s12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BarChart(
                        values: weekly,
                        height: 72,
                        gap: 8,
                        color: c.hesitation,
                        semanticLabel: l.progressMistakesCaption(
                          context.mistakes(total),
                        ),
                      ),
                      const Gap(AppSpace.s12),
                      Text(
                        l.progressMistakesCaption(context.mistakes(total)),
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                const Gap(AppSpace.s24),
                Text(l.progressTopTitle, style: t.heading),
                const Gap(AppSpace.s8),
                if (top.isEmpty)
                  Text(
                    l.progressTopEmpty,
                    style: t.label.copyWith(color: c.inkMuted),
                  )
                else
                  for (final (ayah, n) in top)
                    ListTileRow(
                      title: context.surahAyah(ayah),
                      trailing: Text(
                        context.mistakes(n),
                        style: t.label.copyWith(color: c.inkMuted),
                      ),
                      navigates: true,
                      onTap: () {
                        if (widget.student) {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        }
                        AppScope.read(
                          context,
                        ).openMushafAt(getPageForAyah(ayah, mushaf));
                      },
                    ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.items});

  final List<(double?, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Wrap(
      spacing: AppSpace.s16,
      runSpacing: AppSpace.s8,
      children: [
        for (final (v, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: v == null ? c.surface : JuzHeatmap.tone(c, v),
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  border: v == null ? Border.all(color: c.hairline) : null,
                ),
              ),
              const Gap(AppSpace.s8),
              Text(label, style: t.caption.copyWith(color: c.inkMuted)),
            ],
          ),
      ],
    );
  }
}

/// Localized name of a milestone.
String achievementLabel(L10n l, Achievement a) => switch (a) {
  Achievement.firstPage => l.achFirstPage,
  Achievement.tenPages => l.achTenPages,
  Achievement.fiftyPages => l.achFiftyPages,
  Achievement.hundredPages => l.achHundredPages,
  Achievement.week => l.achWeek,
  Achievement.month => l.achMonth,
  Achievement.firstCycle => l.achFirstCycle,
};
