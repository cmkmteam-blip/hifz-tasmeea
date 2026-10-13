import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../mutashabihat/groups.dart';
import '../../mutashabihat/mistake_notebook.dart';
import '../../quran_data/surahs.dart';
import '../../review/review_store.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../review/review_session_screen.dart';
import 'group_sheet.dart';
import 'verse_card.dart';

/// Similar verses (PLAN 8): what you know, what is due, and every group by
/// juz.
class MutashabihatScreen extends StatelessWidget {
  const MutashabihatScreen({super.key});

  /// Groups for a practice session: due first (never drilled, then
  /// weakest), then the ones coming up soonest; at most [count].
  static List<int> practiceGroups(DateTime now, {int count = 10}) {
    final store = ReviewStore.instance;
    final groups = store.mutGroups(Settings.instance.memorizedPages);
    final end = DateTime(now.year, now.month, now.day + 1);
    DateTime dueOf(MutGroupState g) =>
        g.card?.isRated ?? false ? g.card!.due : DateTime(2000);
    final sorted = [...groups]..sort((a, b) => dueOf(a).compareTo(dueOf(b)));
    final due = sorted.where((g) => dueOf(g).isBefore(end)).toList();
    return [for (final g in (due.isNotEmpty ? due : sorted).take(count)) g.id];
  }

  static void _practice(BuildContext context, List<int> ids) {
    if (ids.isEmpty) return;
    final app = AppScope.read(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(
                items: [for (final id in ids) MutGroupItem(id)],
                practice: true,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    return ListenableBuilder(
      listenable: Listenable.merge([Settings.instance, ReviewStore.instance]),
      builder: (context, _) {
        final now = AppState.clock();
        final index = MutashabihatIndex.cached;
        final mine = ReviewStore.instance.mutGroups(
          Settings.instance.memorizedPages,
        );
        final end = DateTime(now.year, now.month, now.day + 1);
        final due =
            mine
                .where(
                  (g) =>
                      !(g.card?.isRated ?? false) || g.card!.due.isBefore(end),
                )
                .length;
        // Every group, under the surah of its first verse, so the whole
        // list is ready on this screen (no juz to open first).
        final bySurah = <int, List<MutGroup>>{};
        for (final g in index!.groups) {
          (bySurah[surahForAyah(g.members.first.first)] ??= []).add(g);
        }
        final surahs = bySurah.keys.toList()..sort();

        return AppScaffold(
          topBar: TopBar(
            title: l.moreMutashabihat,
            onBack: () => Navigator.of(context).pop(),
            backLabel: l.back,
          ),
          body:
              mine.isEmpty
                  ? EmptyState(message: l.mutHubEmpty)
                  : ListView(
                    padding: EdgeInsets.only(
                      top: AppSpace.s8,
                      bottom:
                          AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                AppIcon(
                                  AppIcons.similar,
                                  color: c.mutashabih,
                                  size: 22,
                                ),
                                const Gap(AppSpace.s8),
                                Expanded(
                                  child: Text(
                                    l.mutHubSub(context.groups(mine.length)),
                                    style: t.label.copyWith(color: c.inkMuted),
                                  ),
                                ),
                              ],
                            ),
                            const Gap(AppSpace.s8),
                            Text(
                              l.mutHubDue(context.groups(due)),
                              style: t.title,
                            ),
                            const Gap(AppSpace.s20),
                            PrimaryButton(
                              label: l.mutHubStart,
                              icon: AppIcons.play,
                              onPressed:
                                  () => _practice(context, practiceGroups(now)),
                            ),
                          ],
                        ),
                      ),
                      const _RepeatOffenders(),
                      for (final surah in surahs) ...[
                        SectionHeader(context.surahName(surah)),
                        for (final g in bySurah[surah]!)
                          Padding(
                            padding: AppSpace.screen,
                            child: VerseCard(
                              onTap:
                                  () => MutGroupSheet.showForAyah(
                                    context,
                                    g.members.first.first,
                                  ),
                              span: g.members.first,
                              eyebrow:
                                  '${spanPlace(context, g.members.first)} · ${context.ayahs(g.members.length)}',
                            ),
                          ),
                      ],
                    ],
                  ),
        );
      },
    );
  }
}

/// The ayahs the user keeps getting wrong (PLAN 11d.1), from the mistake
/// notebook. Hidden until one ayah has at least two logged mistakes.
class _RepeatOffenders extends StatefulWidget {
  const _RepeatOffenders();

  @override
  State<_RepeatOffenders> createState() => _RepeatOffendersState();
}

class _RepeatOffendersState extends State<_RepeatOffenders> {
  late final Future<MistakeNotebook> _book = MistakeNotebookStore.load(
    ReviewStore.instance.store,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    return FutureBuilder<MistakeNotebook>(
      future: _book,
      builder: (context, snap) {
        final offenders = snap.data?.repeatOffenders() ?? const [];
        if (offenders.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: AppSpace.screen.copyWith(bottom: AppSpace.s8),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.mistakeRepeatTitle, style: t.bodyStrong),
                const Gap(AppSpace.s8),
                for (final (ayah, count) in offenders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.s4),
                    child: Text(
                      l.mistakeRepeatItem(
                        context.surahAyah(ayah),
                        context.num(count),
                      ),
                      style: t.caption.copyWith(color: c.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
