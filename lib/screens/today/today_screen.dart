import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/dates.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/para_bounds.dart' show ayahsOnLines;
import '../../quran_data/surahs.dart';
import '../../review/review_store.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../onboarding/onboarding_flow.dart';
import '../listen/random_recitation_screen.dart';
import '../practice/practice_picker_screen.dart';
import '../review/review_session_screen.dart';

/// Today (PLAN 4.4): greeting and dates, the session card with the one
/// primary action, a stats row, and the new-memorization block.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, this.now});

  /// Fixed clock for golden tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([Settings.instance, ReviewStore.instance]),
      builder:
          (context, _) => FutureBuilder<void>(
            future: app.loaded,
            builder: (context, snapshot) {
              final ready = snapshot.connectionState == ConnectionState.done;
              return _TodayBody(now: now ?? AppState.clock(), ready: ready);
            },
          ),
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({required this.now, required this.ready});

  final DateTime now;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final settings = Settings.instance;
    final store = ReviewStore.instance;
    final memorized = settings.memorizedPages;
    final retention = store.retention(now, memorized);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.gutter,
          AppSpace.s24,
          AppSpace.gutter,
          AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _Header(now: now),
          const Gap(AppSpace.s16),
          SecondaryButton(
            label: context.l10n.randomRecitationButton,
            icon: AppIcons.play,
            onPressed:
                () => Navigator.of(context).push(
                  RandomRecitationScreen.route(AppScope.read(context)),
                ),
          ),
          const Gap(AppSpace.s24),
          if (!ready)
            const _SessionSkeleton()
          else if (memorized.isEmpty && !settings.learningNew)
            const _NothingMemorized()
          else
            _SessionSection(
              session: store.today(
                now: now,
                memorized: memorized,
                dailyMinutes: settings.dailyMinutes,
                order: settings.reviewOrder,
              ),
              doneToday: settings.learningNew && store.newDoneToday(now),
            ),
          const Gap(AppSpace.s16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: AppIcons.streakFill,
                  accent: true,
                  value: context.num(store.streak(now)),
                  label: context.l10n.statStreak,
                ),
              ),
              const Gap(AppSpace.s12),
              Expanded(
                child: StatTile(
                  icon: AppIcons.target,
                  value:
                      retention == null
                          ? '—'
                          : AppNumbers.percent(context, retention),
                  label: context.l10n.statRetention,
                ),
              ),
            ],
          ),
          if (settings.learningNew) ...[
            const Gap(AppSpace.s16),
            _NewMemorizationCard(
              page: settings.newPosition,
              doneToday: store.newDoneToday(now),
            ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const PositionedDirectional(
          end: -AppSpace.gutter - 40,
          top: -60,
          child: Ornament(size: 180, opacity: OrnamentOpacity.standard),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(AppDates.greeting(context, now), style: t.display),
            ),
            const Gap(AppSpace.s4),
            Text(
              AppDates.hijri(context, now),
              style: t.bodyStrong.copyWith(color: c.ink),
            ),
            Text(
              AppDates.gregorian(context, now),
              style: t.label.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _SessionSection extends StatelessWidget {
  const _SessionSection({required this.session, required this.doneToday});

  final TodaySession session;

  /// Today's new portion is marked as memorized already.
  final bool doneToday;

  void _start(BuildContext context) {
    final app = AppScope.read(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(items: session.remaining),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (session.isEmpty && Settings.instance.learningNew) {
      return _NoReviewYet(doneToday: doneToday);
    }
    if (session.isComplete || session.isEmpty) {
      return _DoneCard(session: session);
    }
    final remaining = session.remaining;
    final pages = remaining.whereType<PageItem>().length;
    // Weak ayahs and similar-verse drills are both short ayah work.
    final ayahs = remaining.length - pages;
    final backlog = session.plan.backlogDays;
    return SessionCard(
      eyebrow: l.navToday,
      title:
          ayahs == 0
              ? l.todaySession(context.pages(pages))
              : pages == 0
              ? l.todaySession(context.ayahs(ayahs))
              : l.todaySessionWithAyahs(
                context.pages(pages),
                context.ayahs(ayahs),
              ),
      detail:
          '${l.todayAbout(context.minutes(session.remainingMinutes))} · ${l.todayTiers(context.num(session.plan.pagesFor(PageReason.recent)), context.num(session.plan.pagesFor(PageReason.due)))}',
      note:
          backlog > 0
              ? l.todayBacklog(context.days(backlog))
              : session.plan.shortOfRatio
              ? l.todayRatioHint(
                context.num(session.plan.reviewPageCount),
                context.num(session.plan.newToday),
                context.num(SessionPlan.ratioPerNew),
              )
              : null,
      progress: session.progress,
      progressLabel:
          '${context.num(session.doneCount)}/${context.num(session.items.length)}',
      actionLabel: session.doneCount == 0 ? l.todayStart : l.todayContinue,
      onStart: () => _start(context),
    );
  }
}

/// Done state: ornament bloom, a short blessing, optional extra review.
/// Learning something new but nothing to review yet: say so plainly.
class _NoReviewYet extends StatelessWidget {
  const _NoReviewYet({required this.doneToday});

  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.todayNoReviewTitle, style: t.title),
          const Gap(AppSpace.s8),
          Text(
            doneToday ? l.todayNoReviewDoneBody : l.todayNoReviewBody,
            style: t.body.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.session});

  final TodaySession session;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.s24),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1),
            duration: AppMotion.of(context, AppMotion.page),
            curve: AppMotion.enter,
            builder:
                (context, v, child) => Opacity(
                  opacity: ((v - 0.85) / 0.15).clamp(0.0, 1.0),
                  child: Transform.scale(scale: v, child: child),
                ),
            child: Ornament(size: 96, opacity: 0.85, color: c.accent),
          ),
          const Gap(AppSpace.s16),
          Text(l.todayDoneTitle, style: t.title, textAlign: TextAlign.center),
          const Gap(AppSpace.s4),
          Text(
            l.todayDoneBlessing,
            style: t.body.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.s4),
          if (session.pageCount > 0)
            Text(
              l.sessionFinishedBody(context.pages(session.pageCount)),
              style: t.caption.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
          const Gap(AppSpace.s20),
          SecondaryButton(
            label: l.todayExtra,
            icon: AppIcons.mushaf,
            onPressed:
                () => Navigator.of(
                  context,
                ).push(PracticePickerScreen.route(AppScope.read(context))),
          ),
        ],
      ),
    );
  }
}

/// Nothing memorized yet: first ask what to memorize. Picking a surah starts
/// the new memorization (and from then on the plan adds it every day).
class _NothingMemorized extends StatelessWidget {
  const _NothingMemorized();

  Future<void> _start(BuildContext context) async {
    final l = context.l10n;
    final arabic = AppNumbers.isArabicScript(context);
    final picked = await AppBottomSheet.show<int>(
      context,
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: AppBottomSheet(
          title: l.onbNewWhere,
          child: ListView.builder(
            itemCount: 114,
            itemBuilder:
                (context, s) => ListTileRow(
                  title:
                      '${context.num(s + 1)}. ${surahDataForIdx(s, arabic: arabic).name}',
                  onTap: () => Navigator.of(context).pop(s),
                ),
          ),
        ),
      ),
    );
    if (picked == null) return;
    final s = Settings.instance;
    s.newPosition = surahStartPage(picked, s.mushaf);
    s.learningNew = true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.onbStartTitle, style: t.title),
          const Gap(AppSpace.s8),
          Text(l.onbStartBody, style: t.body.copyWith(color: c.inkMuted)),
          const Gap(AppSpace.s20),
          PrimaryButton(
            label: l.onbStartAction,
            onPressed: () => _start(context),
          ),
          const Gap(AppSpace.s8),
          SecondaryButton(
            label: l.todayEmptyAction,
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MemorizedEditorScreen(),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _NewMemorizationCard extends StatelessWidget {
  const _NewMemorizationCard({required this.page, required this.doneToday});

  final int page;
  final bool doneToday;

  Future<void> _done(BuildContext context) async {
    final l = context.l10n;
    final yes = await AppBottomSheet.show<bool>(
      context,
      AppBottomSheet(
        title: l.todayConfirmDoneTitle,
        subtitle: l.todayConfirmDoneBody,
        actions: [
          PrimaryButton(
            label: l.todayConfirmYes,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          GhostButton(
            label: l.todayConfirmNot,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (yes != true || !context.mounted) return;
    final finished = await ReviewStore.instance.completeNewLines(
      AppState.clock(),
    );
    AppHaptics.success();
    if (!context.mounted || finished.isEmpty) return;
    AppToast.show(context, l.newPageDone(context.num(finished.last + 1)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    final mushaf = Settings.instance.mushaf;
    final surah = surahForPage(page, mushaf);
    final surahName =
        AppNumbers.isArabicScript(context)
            ? surahDataForIdx(surah, arabic: true).name
            : surahNameForIdx(surah);
    final header = Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: AppRadius.chipAll,
          ),
          child: Center(
            child: AppIcon(AppIcons.add, color: c.primary, size: 22),
          ),
        ),
        const Gap(AppSpace.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.todayNewTitle, style: t.bodyStrong),
              Text(
                '${l.todayNewDetail(context.lines(Settings.instance.newLinesPerDay), context.num(page + 1))} · ${l.surahLabel(surahName)}',
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ),
        AppIcon(AppIcons.chevronEnd, color: c.inkMuted, size: 18),
      ],
    );
    return AppCard(
      onTap: () {
        final st = Settings.instance;
        AppScope.read(context).openMushafAt(
          page,
          highlight: ayahsOnLines(
            page,
            st.newLine,
            st.newLinesPerDay,
            st.mushaf,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const Gap(AppSpace.s16),
          if (doneToday)
            Row(
              children: [
                AppIcon(AppIcons.checkCircle, color: c.correct, size: 20),
                const Gap(AppSpace.s8),
                Expanded(
                  child: Text(
                    l.newDoneToday,
                    style: t.label.copyWith(color: c.correct),
                  ),
                ),
              ],
            )
          else
            SecondaryButton(
              label: l.newDoneAction,
              icon: AppIcons.check,
              onPressed: () => _done(context),
            ),
        ],
      ),
    );
  }
}

/// Loading state (PLAN 4.7): a quiet card shape instead of a spinner.
class _SessionSkeleton extends StatelessWidget {
  const _SessionSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadius.chipAll,
      ),
    );
    return Semantics(
      label: context.l10n.loading,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(80, 12),
            const Gap(AppSpace.s12),
            bar(200, 22),
            const Gap(AppSpace.s12),
            bar(120, 14),
            const Gap(AppSpace.s24),
            bar(double.infinity, 52),
          ],
        ),
      ),
    );
  }
}
