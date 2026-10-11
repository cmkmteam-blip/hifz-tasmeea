import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../mutashabihat/drills.dart';
import '../../mutashabihat/groups.dart';
import '../../mutashabihat/word_diff.dart';
import '../../review/review_store.dart';
import '../../review/scheduler.dart';
import '../../ui/components/components.dart';
import 'verse_card.dart';

/// The drill of the day for a group: kinds rotate day by day.
Drill drillForToday(MutGroup g, DateTime now) => DrillFactory(
  words: wordsOfSpan,
).build(
  g,
  round:
      DateTime(now.year, now.month, now.day).difference(DateTime(2026)).inDays,
);

/// One similar-verse drill (PLAN 8.2). Multiple-choice drills rate
/// themselves (right → Good, wrong → Again and a "similar verse" mistake);
/// "spot the difference" is rated by the user after revealing.
class MutDrillView extends StatefulWidget {
  const MutDrillView({
    super.key,
    required this.drill,
    required this.onDone,
    this.busy = false,
  });

  final Drill drill;
  final void Function(ReviewRating rating, int? wrongAyah) onDone;
  final bool busy;

  @override
  State<MutDrillView> createState() => _MutDrillViewState();
}

class _MutDrillViewState extends State<MutDrillView> {
  AyahSpan? _chosen;
  bool _revealed = false;

  Drill get _drill => widget.drill;

  AyahSpan get _answer => switch (_drill) {
    WhereDrill(:final shown) => shown,
    CompleteDrill(:final target) => target,
    DifferenceDrill(:final a) => a,
  };

  void _choose(AyahSpan s) {
    if (_chosen != null) return;
    if (s == _answer) {
      AppHaptics.success();
    } else {
      AppHaptics.mistake();
    }
    setState(() => _chosen = s);
  }

  OptionState _stateOf(AyahSpan s) {
    final chosen = _chosen;
    if (chosen == null) return OptionState.idle;
    if (s == _answer) return OptionState.right;
    if (s == chosen) return OptionState.wrong;
    return OptionState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final title = switch (_drill) {
      WhereDrill() => l.mutWhereTitle,
      CompleteDrill() => l.mutCompleteTitle,
      DifferenceDrill() => l.mutDifferenceTitle,
    };

    final body = <Widget>[
      Row(
        children: [
          AppIcon(AppIcons.similar, color: c.mutashabih, size: 20),
          const Gap(AppSpace.s8),
          Text(l.mutEyebrow, style: t.label.copyWith(color: c.inkMuted)),
        ],
      ),
      const Gap(AppSpace.s8),
      Semantics(header: true, child: Text(title, style: t.title)),
      const Gap(AppSpace.s16),
      ...switch (_drill) {
        WhereDrill(:final shown, :final options) => [
          VerseCard(span: shown, showPlace: false),
          const Gap(AppSpace.s16),
          for (final o in options) ...[
            AnswerOption(
              state: _stateOf(o),
              onTap: () => _choose(o),
              child: Text(spanPlace(context, o), style: t.bodyStrong),
            ),
            const Gap(AppSpace.s8),
          ],
        ],
        CompleteDrill(:final target, :final prefix, :final options) => [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  spanPlace(context, target),
                  style: t.label.copyWith(color: c.inkMuted),
                ),
                const Gap(AppSpace.s4),
                VerseText(words: prefix, trailingEllipsis: true),
              ],
            ),
          ),
          const Gap(AppSpace.s16),
          for (final (span, rest) in options) ...[
            AnswerOption(
              state: _stateOf(span),
              onTap: () => _choose(span),
              child: VerseText(
                words: rest,
                size: 22,
                leadingEllipsis: true,
                trailingEllipsis: true,
              ),
            ),
            const Gap(AppSpace.s8),
          ],
        ],
        DifferenceDrill(:final a, :final b) => () {
          final (da, db) = diffWords(wordsOfSpan(a), wordsOfSpan(b));
          return [
            Text(
              l.mutDifferenceBody,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const Gap(AppSpace.s12),
            VerseCard(span: a, differs: da, veil: !_revealed),
            const Gap(AppSpace.s8),
            VerseCard(span: b, differs: db, veil: !_revealed),
          ];
        }(),
      },
      if (_chosen != null) ...[
        const Gap(AppSpace.s8),
        Text(
          _chosen == _answer
              ? l.mutCorrect
              : l.mutWrong(spanPlace(context, _answer)),
          style: t.label.copyWith(
            color: _chosen == _answer ? c.correct : c.ink,
          ),
        ),
      ],
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpace.gutter),
            children: body,
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.gutter,
              AppSpace.s8,
              AppSpace.gutter,
              AppSpace.s16,
            ),
            child: _actions(context),
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l = context.l10n;
    if (_drill is DifferenceDrill) {
      if (!_revealed) {
        return SecondaryButton(
          label: l.mutRevealDiff,
          icon: AppIcons.eye,
          onPressed: () {
            AppHaptics.reveal();
            setState(() => _revealed = true);
          },
        );
      }
      final now = AppState.clock();
      final preview = ReviewStore.instance.scheduler.preview(
        ReviewStore.instance.mutCard(_drill.group.id) ??
            ReviewCard.fresh(1, now),
        now,
      );
      return RatingButtons(
        ratings: [
          for (final r in ReviewRating.values)
            RatingOption(switch (r) {
              ReviewRating.again => l.rateAgain,
              ReviewRating.hard => l.rateHard,
              ReviewRating.good => l.rateGood,
              ReviewRating.easy => l.rateEasy,
            }, detail: context.inDays(preview[r] ?? 1)),
        ],
        onRate:
            widget.busy
                ? null
                : (i) => widget.onDone(ReviewRating.values[i], null),
      );
    }
    final chosen = _chosen;
    return PrimaryButton(
      label: l.mutNext,
      loading: widget.busy,
      onPressed:
          chosen == null || widget.busy
              ? null
              : () => widget.onDone(
                chosen == _answer ? ReviewRating.good : ReviewRating.again,
                chosen == _answer ? null : _answer.first,
              ),
    );
  }
}
