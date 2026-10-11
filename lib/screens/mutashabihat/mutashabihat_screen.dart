import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../mutashabihat/groups.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/para_bounds.dart' show getPageForAyah;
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
        final mushaf = Settings.instance.mushaf;
        final byJuz = <int, List<int>>{};
        final known = Settings.instance.memorizedPages.toSet();
        for (final g in mine) {
          // Filed under the first juz of a member the user knows.
          final page = index!
              .byId(g.id)!
              .members
              .map((m) => getPageForAyah(m.first, mushaf))
              .firstWhere(known.contains);
          (byJuz[paraForPage(page, mushaf)] ??= []).add(g.id);
        }
        final juzList = byJuz.keys.toList()..sort();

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
                      SectionHeader(l.mutHubByJuz),
                      for (final juz in juzList)
                        ListTileRow(
                          title: context.juzName(juz + 1),
                          subtitle: context.groups(byJuz[juz]!.length),
                          navigates: true,
                          onTap:
                              () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder:
                                      (_) => _JuzGroups(
                                        juz: juz,
                                        groups: byJuz[juz]!,
                                      ),
                                ),
                              ),
                        ),
                    ],
                  ),
        );
      },
    );
  }
}

/// The groups of one juz; a tap opens the group.
class _JuzGroups extends StatelessWidget {
  const _JuzGroups({required this.juz, required this.groups});

  final int juz;
  final List<int> groups;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final index = MutashabihatIndex.cached!;
    return AppScaffold(
      topBar: TopBar(
        title: context.juzName(juz + 1),
        subtitle: context.groups(groups.length),
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      body: ListView.separated(
        padding: EdgeInsets.only(
          top: AppSpace.s8,
          bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: groups.length,
        separatorBuilder: (_, _) => const Gap(AppSpace.s8),
        itemBuilder: (context, i) {
          final g = index.byId(groups[i])!;
          final first = g.members.first;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => MutGroupSheet.showForAyah(context, first.first),
            child: VerseCard(
              span: first,
              eyebrow:
                  '${spanPlace(context, first)} · ${context.ayahs(g.members.length)}',
            ),
          );
        },
      ),
    );
  }
}
