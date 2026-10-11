import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../review/review_store.dart';
import '../../ui/components/components.dart';

/// Progress (PLAN 4.2; charts in M7). Each memorized juz is toned by the
/// predicted recall of its pages.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, this.now});

  final DateTime? now;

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
    return ListenableBuilder(
      listenable: Listenable.merge([Settings.instance, ReviewStore.instance]),
      builder: (context, _) {
        final settings = Settings.instance;
        final store = ReviewStore.instance;
        final at = now ?? AppState.clock();
        final values = juzValues(
          memorized: settings.memorizedPages,
          retention: store.pageRetention(at),
          lastReviewed: {
            for (final l in store.logs) l.unitPage - 1: l.reviewedAt,
          },
          mushaf: settings.mushaf,
          now: at,
        );
        return AppScaffold(
          topBar: TopBar(title: l.progressTitle, ornament: true),
          body: ListView(
            padding: EdgeInsets.only(
              top: AppSpace.s8,
              bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: AppIcons.mushaf,
                      value: context.num(settings.memorizedPages.length),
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
                ],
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
              ],
            ],
          ),
        );
      },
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
