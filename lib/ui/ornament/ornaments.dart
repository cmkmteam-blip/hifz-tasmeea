import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Original geometric motifs (PLAN 3.5), drawn in code. They are decoration
/// only: used at 4–8 % opacity behind headers, empty states, the splash and
/// achievement cards, never behind text that must be read.

/// Path of an {8/3} star polygon (the "khatam": two squares rotated 45°),
/// as one closed outline of 16 points.
Path eightPointStarPath(Offset center, double radius, {double inner = 0.414}) {
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final r = i.isEven ? radius : radius * inner;
    final a = -math.pi / 2 + i * math.pi / 8;
    final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A single 8-point star, outlined, with a small inner star.
class EightPointStarPainter extends CustomPainter {
  EightPointStarPainter({
    required this.color,
    this.strokeWidth = 1.2,
    this.filled = false,
  });

  final Color color;
  final double strokeWidth;

  /// A solid star (small marks), instead of the outlined motif.
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - strokeWidth;
    if (filled) {
      canvas.drawPath(
        eightPointStarPath(c, r, inner: 0.76),
        Paint()..color = color,
      );
      return;
    }
    final stroke =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.miter;
    canvas.drawPath(eightPointStarPath(c, r, inner: 0.76), stroke);
    canvas.drawPath(eightPointStarPath(c, r * 0.46, inner: 0.76), stroke);
    canvas.drawCircle(c, r * 0.12, Paint()..color = color);
  }

  @override
  bool shouldRepaint(EightPointStarPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.filled != filled;
}

/// A rosette: an 8-point star ringed by sixteen petals and two circles.
class RosettePainter extends CustomPainter {
  RosettePainter({required this.color, this.strokeWidth = 1.2});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - strokeWidth;
    final stroke =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;

    canvas.drawCircle(c, r, stroke);
    canvas.drawCircle(c, r * 0.9, stroke);

    // Sixteen pointed-arch petals between the circles and the star.
    const petals = 16;
    final petalOuter = r * 0.86;
    final petalInner = r * 0.56;
    for (var i = 0; i < petals; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / petals;
      final half = math.pi / petals * 0.92;
      Offset at(double radius, double angle) =>
          c + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      final tip = at(petalOuter, a);
      final left = at(petalInner, a - half);
      final right = at(petalInner, a + half);
      final ctrlL = at(petalOuter * 0.86, a - half * 0.95);
      final ctrlR = at(petalOuter * 0.86, a + half * 0.95);
      final petal =
          Path()
            ..moveTo(left.dx, left.dy)
            ..quadraticBezierTo(ctrlL.dx, ctrlL.dy, tip.dx, tip.dy)
            ..quadraticBezierTo(ctrlR.dx, ctrlR.dy, right.dx, right.dy);
      canvas.drawPath(petal, stroke);
    }

    canvas.drawPath(eightPointStarPath(c, r * 0.54, inner: 0.76), stroke);
    canvas.drawPath(
      eightPointStarPath(c, r * 0.3, inner: 0.76),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(RosettePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// A horizontal border strip: small 8-point stars joined by a fine
/// double rule, repeated to fill the width.
class BorderStripPainter extends CustomPainter {
  BorderStripPainter({required this.color, this.strokeWidth = 1});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final unit = h * 2.4;
    final count = math.max(1, (size.width / unit).floor());
    final step = size.width / count;
    final cy = h / 2;
    final stroke =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;
    final r = h / 2 - strokeWidth;

    for (var i = 0; i < count; i++) {
      final cx = step * (i + 0.5);
      canvas.drawPath(
        eightPointStarPath(Offset(cx, cy), r, inner: 0.76),
        stroke,
      );
      canvas.drawCircle(Offset(cx, cy), r * 0.18, Paint()..color = color);
      // Rules between stars.
      final from = cx + r * 1.15;
      final to = cx + step - r * 1.15;
      if (i < count - 1) {
        canvas.drawLine(
          Offset(from, cy - r * 0.22),
          Offset(to, cy - r * 0.22),
          stroke,
        );
        canvas.drawLine(
          Offset(from, cy + r * 0.22),
          Offset(to, cy + r * 0.22),
          stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(BorderStripPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// Opacity for decorative ornaments (PLAN 3.5: 4–8 %).
abstract final class OrnamentOpacity {
  static const double subtle = 0.04;
  static const double standard = 0.06;
  static const double strong = 0.08;
}

enum OrnamentKind {
  star,
  rosette,

  /// A solid 8-point star.
  starFilled,
}

/// A decorative motif, excluded from accessibility.
class Ornament extends StatelessWidget {
  const Ornament({
    super.key,
    this.kind = OrnamentKind.rosette,
    this.size = 160,
    this.opacity = OrnamentOpacity.standard,
    this.color,
  });

  final OrnamentKind kind;
  final double size;

  /// 0–1. Use [OrnamentOpacity] for backgrounds; full opacity is only for
  /// small marks such as the gold ayah marker.
  final double opacity;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? context.colors.accent;
    final paintColor = base.withValues(alpha: base.a * opacity);
    final painter = switch (kind) {
      OrnamentKind.star => EightPointStarPainter(color: paintColor),
      OrnamentKind.starFilled => EightPointStarPainter(
        color: paintColor,
        filled: true,
      ),
      OrnamentKind.rosette => RosettePainter(color: paintColor),
    };
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(size: Size.square(size), painter: painter),
      ),
    );
  }
}

/// A thin decorative strip, e.g. under a header or around a report card.
class OrnamentStrip extends StatelessWidget {
  const OrnamentStrip({
    super.key,
    this.height = 12,
    this.opacity = 0.5,
    this.color,
  });

  final double height;
  final double opacity;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? context.colors.accent;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: BorderStripPainter(
            color: base.withValues(alpha: base.a * opacity),
          ),
        ),
      ),
    );
  }
}
