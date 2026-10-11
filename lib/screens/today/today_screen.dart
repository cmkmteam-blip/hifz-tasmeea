import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/dates.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/surahs.dart';
import '../../review/interim_plan.dart';
import '../../ui/components/components.dart';
import '../onboarding/onboarding_flow.dart';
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
      listenable: Listenable.merge([
        Settings.instance,
        InterimReviewStore.instance,
      ]),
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
    final store = InterimReviewStore.instance;
    final memorized = settings.memorizedPages;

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
          const Gap(AppSpace.s24),
          if (!ready)
            const _SessionSkeleton()
          else if (memorized.isEmpty)
            const _NothingMemorized()
          else
            _SessionSection(
              now: now,
              plan: store.today(
                now: now,
                memorized: memorized,
                dailyMinutes: settings.dailyMinutes,
              ),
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
                  icon: AppIcons.mushaf,
                  value: context.num(memorized.length),
                  label: context.l10n.statMemorized,
                ),
              ),
            ],
          ),
          if (settings.learningNew) ...[
            const Gap(AppSpace.s16),
            _NewMemorizationCard(page: settings.newPosition),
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
  const _SessionSection({required this.now, required this.plan});

  final DateTime now;
  final DailyPlan plan;

  void _start(BuildContext context) {
    final app = AppScope.read(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(pages: plan.remaining),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = plan.pages.length;
    final done = plan.done.length;
    if (plan.isComplete) return _DoneCard(plan: plan);
    final remaining = total - done;
    final minutes = (remaining * InterimPlanner.minutesPerPage).ceil();
    return SessionCard(
      eyebrow: l.navToday,
      title: l.todaySession(context.pages(remaining)),
      detail: l.todayAbout(context.minutes(minutes)),
      progress: plan.progress,
      progressLabel: '${context.num(done)}/${context.num(total)}',
      actionLabel: done == 0 ? l.todayStart : l.todayContinue,
      onStart: () => _start(context),
    );
  }
}

/// Done state: ornament bloom, a short blessing, optional extra review.
class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.plan});

  final DailyPlan plan;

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
          Text(
            l.sessionFinishedBody(context.pages(plan.pages.length)),
            style: t.caption.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.s20),
          SecondaryButton(
            label: l.todayExtra,
            icon: AppIcons.mushaf,
            onPressed:
                () => AppScope.read(
                  context,
                ).openMushafAt(plan.pages.isEmpty ? 0 : plan.pages.last + 1),
          ),
        ],
      ),
    );
  }
}

class _NothingMemorized extends StatelessWidget {
  const _NothingMemorized();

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
          Text(l.todayEmptyTitle, style: t.title),
          const Gap(AppSpace.s8),
          Text(l.todayEmptyBody, style: t.body.copyWith(color: c.inkMuted)),
          const Gap(AppSpace.s20),
          PrimaryButton(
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
  const _NewMemorizationCard({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    final mushaf = Settings.instance.mushaf;
    final surah = surahForPage(page, mushaf);
    final surahName =
        AppNumbers.isArabic(context)
            ? surahDataForIdx(surah, arabic: true).name
            : surahNameForIdx(surah);
    return AppCard(
      onTap: () => AppScope.read(context).openMushafAt(page),
      child: Row(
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
