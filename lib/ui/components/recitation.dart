import 'package:flutter/material.dart';

import '../format.dart';
import '../ornament/ornaments.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'controls.dart';
import 'progress.dart';

enum RecordState { idle, listening, processing }

/// The large recitation button (PLAN 11.5): idle microphone, listening with
/// a live level meter, processing with a slowly turning star (no spinner).
class RecordButton extends StatefulWidget {
  const RecordButton({
    super.key,
    required this.state,
    required this.semanticLabel,
    this.level = 0,
    this.onPressed,
    this.size = 88,
  });

  final RecordState state;

  /// Input level 0–1 while listening.
  final double level;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;

  @override
  State<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<RecordButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpin();
  }

  @override
  void didUpdateWidget(RecordButton old) {
    super.didUpdateWidget(old);
    _syncSpin();
  }

  void _syncSpin() {
    final spin =
        widget.state == RecordState.processing && !AppMotion.reduced(context);
    if (spin && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!spin && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = widget.size;
    final level = widget.level.clamp(0.0, 1.0);
    final listening = widget.state == RecordState.listening;
    final processing = widget.state == RecordState.processing;
    // Room for the level halo around the button.
    final outer = s * 1.5;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      enabled: widget.onPressed != null && !processing,
      child: SizedBox.square(
        dimension: outer,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Level halo: grows with the input level.
            AnimatedContainer(
              duration: AppMotion.of(context, const Duration(milliseconds: 90)),
              width: listening ? s + (outer - s) * (0.25 + 0.75 * level) : s,
              height: listening ? s + (outer - s) * (0.25 + 0.75 * level) : s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.primary.withValues(alpha: listening ? 0.14 : 0),
              ),
            ),
            if (processing)
              RotationTransition(
                turns: _spin,
                child: Ornament(
                  kind: OrnamentKind.rosette,
                  size: s * 1.35,
                  opacity: 0.55,
                  color: c.accent,
                ),
              ),
            Material(
              color: processing ? c.surface : c.primary,
              shape: CircleBorder(
                side:
                    processing
                        ? BorderSide(color: c.hairline)
                        : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: processing ? null : widget.onPressed,
                splashColor: c.onPrimary.withValues(alpha: 0.16),
                child: SizedBox.square(
                  dimension: s,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.micro),
                      child:
                          processing
                              ? Ornament(
                                key: const ValueKey('p'),
                                kind: OrnamentKind.starFilled,
                                size: s * 0.36,
                                opacity: 1,
                                color: c.primary,
                              )
                              : AppIcon(
                                listening
                                    ? AppIcons.stop
                                    : AppIcons.microphoneFill,
                                key: ValueKey(listening),
                                size: s * 0.36,
                                color: c.onPrimary,
                              ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A count for one mistake type in [ResultSummary].
class ResultCount {
  const ResultCount(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;
}

/// A rating option shown after a session.
class RatingOption {
  const RatingOption(this.label, {this.enabled = true, this.detail});

  final String label;

  /// A second line, e.g. when the page comes back ("in 3 days").
  final String? detail;

  /// False when mistakes cap the rating below this option (PLAN 6.3).
  final bool enabled;
}

/// End-of-session or recitation result: accuracy ring, counts by type,
/// and the rating buttons (Again / Hard / Good / Easy).
class ResultSummary extends StatelessWidget {
  const ResultSummary({
    super.key,
    required this.title,
    required this.accuracy,
    required this.counts,
    required this.ratingPrompt,
    required this.ratings,
    this.selectedRating,
    this.onRate,
    this.note,
  });

  final String title;

  /// 0–1.
  final double accuracy;
  final List<ResultCount> counts;
  final String ratingPrompt;
  final List<RatingOption> ratings;
  final int? selectedRating;
  final ValueChanged<int>? onRate;

  /// A short line under the ratings, e.g. why some are unavailable.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProgressRing(
              value: accuracy,
              size: 88,
              stroke: 7,
              label: AppNumbers.percent(context, accuracy),
              color:
                  accuracy >= 0.9
                      ? c.correct
                      : accuracy >= 0.7
                      ? c.primary
                      : c.hesitation,
            ),
            const Gap(AppSpace.s20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.title),
                  const Gap(AppSpace.s8),
                  Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      for (final r in counts)
                        AppChip(
                          label:
                              '${r.label} ${AppNumbers.of(context, r.count)}',
                          dotColor: r.color,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const Gap(AppSpace.s24),
        Text(ratingPrompt, style: t.label.copyWith(color: c.inkMuted)),
        const Gap(AppSpace.s8),
        RatingButtons(
          ratings: ratings,
          selected: selectedRating,
          onRate: onRate,
        ),
        if (note != null) ...[
          const Gap(AppSpace.s8),
          Text(note!, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ],
    );
  }
}

/// Again / Hard / Good / Easy in one row. Options a mistake cap rules out
/// are shown but disabled (PLAN 6.3).
class RatingButtons extends StatelessWidget {
  const RatingButtons({
    super.key,
    required this.ratings,
    this.selected,
    this.onRate,
  });

  final List<RatingOption> ratings;
  final int? selected;
  final ValueChanged<int>? onRate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < ratings.length; i++) ...[
          if (i > 0) const Gap(AppSpace.s8),
          Expanded(child: _ratingButton(context, i)),
        ],
      ],
    );
  }

  Widget _ratingButton(BuildContext context, int i) {
    final c = context.colors;
    final t = context.text;
    final r = ratings[i];
    final selected = this.selected == i;
    final muted = !r.enabled ? c.inkMuted.withValues(alpha: 0.6) : null;
    return Semantics(
      selected: selected,
      button: true,
      enabled: r.enabled,
      child: Material(
        color: selected ? c.primary : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonAll,
          side: BorderSide(color: selected ? c.primary : c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: r.enabled && onRate != null ? () => onRate!(i) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: t.label.copyWith(
                        color: muted ?? (selected ? c.onPrimary : c.ink),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (r.detail != null)
                      Text(
                        r.detail!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(
                          color: muted ?? (selected ? c.onPrimary : c.inkMuted),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
