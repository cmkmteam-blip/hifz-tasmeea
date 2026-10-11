import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A quiet bar chart (PLAN 9.1): no axes or grid, rounded bars in the
/// primary tone, the latest bar in the accent, a hairline baseline. Values
/// are counts; empty days show a small dot so the rhythm stays readable.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    this.height = 88,
    this.color,
    this.semanticLabel,
    this.gap = 3,
  });

  final List<int> values;
  final double height;

  /// Bar color; the primary tone by default.
  final Color? color;

  /// Read by screen readers instead of the bars.
  final String? semanticLabel;

  /// Space between bars.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.of(context, AppMotion.page),
        curve: AppMotion.enter,
        builder:
            (context, t, _) => CustomPaint(
              size: Size(double.infinity, height),
              painter: _BarPainter(
                values: values,
                bar: color ?? c.primary,
                latest: c.accent,
                empty: c.hairline,
                baseline: c.hairline,
                gap: gap,
                progress: t,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.values,
    required this.bar,
    required this.latest,
    required this.empty,
    required this.baseline,
    required this.gap,
    required this.progress,
    required this.rtl,
  });

  final List<int> values;
  final Color bar;
  final Color latest;
  final Color empty;
  final Color baseline;
  final double gap;
  final double progress;

  /// Time runs right to left in Arabic.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final n = values.length;
    final w = math.max(1.0, (size.width - gap * (n - 1)) / n);
    final top = values.fold<int>(0, math.max);
    final base = size.height - 1;
    canvas.drawLine(
      Offset(0, base + 0.5),
      Offset(size.width, base + 0.5),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    for (var i = 0; i < n; i++) {
      final x = (rtl ? n - 1 - i : i) * (w + gap);
      final v = values[i];
      if (v == 0 || top == 0) {
        canvas.drawCircle(
          Offset(x + w / 2, base - 3),
          math.min(1.5, w / 2),
          Paint()..color = empty,
        );
        continue;
      }
      final h = math.max(3.0, (base - 4) * v / top * progress);
      final r = math.min(3.0, w / 2);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, base - h, w, h),
          topLeft: Radius.circular(r),
          topRight: Radius.circular(r),
        ),
        Paint()..color = i == n - 1 ? latest : bar.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.values != values ||
      old.progress != progress ||
      old.bar != bar ||
      old.rtl != rtl;
}
