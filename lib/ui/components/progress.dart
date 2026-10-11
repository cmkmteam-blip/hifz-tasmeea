import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// A thin ring with rounded ends, animating to [value] (0–1).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 6,
    this.label,
    this.color,
    this.semanticLabel,
  });

  final double value;
  final double size;
  final double stroke;

  /// Centered text, e.g. "3/8" or "92%".
  final String? label;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel ?? label,
      value: AppNumbers.percent(context, v),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: v),
          duration: AppMotion.of(context, AppMotion.page),
          curve: AppMotion.enter,
          builder:
              (context, animated, _) => CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  value: animated,
                  stroke: stroke,
                  track: c.surfaceAlt,
                  color: color ?? c.primary,
                ),
                child: SizedBox.square(
                  dimension: size,
                  child:
                      label == null
                          ? null
                          : Center(
                            child: Padding(
                              padding: EdgeInsets.all(stroke + 2),
                              child: FittedBox(
                                child: Text(
                                  label!,
                                  style: t.numeric.copyWith(
                                    fontSize: size * 0.24,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                ),
              ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.track,
    required this.color,
  });

  final double value;
  final double stroke;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final base =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, 2 * math.pi, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// 30 tiles, one per juz, toned by retrievability (0–1); `null` = not
/// memorized. Juz 1 starts at the reading start (right in Arabic).
class JuzHeatmap extends StatelessWidget {
  const JuzHeatmap({
    super.key,
    required this.values,
    this.onTap,
    this.columns = 6,
    this.juzLabel,
  }) : assert(values.length == 30);

  final List<double?> values;
  final ValueChanged<int>? onTap;
  final int columns;

  /// Builds the TalkBack label for juz n (1-based), localized by the caller.
  final String Function(int juz, double? value)? juzLabel;

  /// Five steps (0, .25, .5, .75, 1) so the levels are distinguishable.
  static double step(double v) => (v.clamp(0.0, 1.0) * 4).round() / 4;

  static Color tone(AppColors c, double v) {
    final step = JuzHeatmap.step(v);
    return Color.lerp(c.primary.withValues(alpha: 0.12), c.primary, step)!;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final rows = (30 / columns).ceil();
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpace.s8;
        final cell = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          children: [
            for (var r = 0; r < rows; r++)
              Padding(
                padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : gap),
                child: Row(
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0) const SizedBox(width: gap),
                      _cell(context, c, t, r * columns + col, cell),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cell(
    BuildContext context,
    AppColors c,
    AppTextStyles t,
    int index,
    double size,
  ) {
    if (index >= 30) return SizedBox(width: size);
    final v = values[index];
    final Color bg = v == null ? c.surface : tone(c, v);
    // Light digits only on the two darkest steps, where they reach 4.5:1.
    final bool darkText = v == null || step(v) < 0.75;
    final Color fg = darkText ? c.ink : c.onPrimary;
    final juz = index + 1;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.chipAll,
          border: v == null ? Border.all(color: c.hairline) : null,
        ),
        child: Pressable(
          borderRadius: AppRadius.chipAll,
          onTap: onTap == null ? null : () => onTap!(juz),
          semanticLabel: juzLabel?.call(juz, v) ?? '$juz',
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                AppNumbers.of(context, juz),
                style: t.label.copyWith(
                  color: v == null ? c.inkMuted : fg,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
