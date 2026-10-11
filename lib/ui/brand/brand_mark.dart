import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_colors.dart';

/// The app mark (PLAN 3.9): an original 8-point star framing a stylized open
/// mushaf, primary green on paper with a gold hairline. Drawn in code so the
/// launcher icons, splash, store graphics and in-app uses all come from one
/// source (`tools/brand` renders the PNGs).
/// The variant chosen by the owner (2026-10-11): B, solid.
const BrandVariant kBrandVariant = BrandVariant.solid;

enum BrandVariant {
  /// A: outlined star and book on paper, gold hairline circle.
  outline,

  /// B: paper star and book on a solid green field, gold hairline.
  solid,

  /// C: a solid green star with the book cut out in paper, gold hairline
  /// echoing the star.
  seal,
}

extension BrandVariantInfo on BrandVariant {
  /// True when the mark sits on its own colored field (B), so it needs that
  /// field behind it wherever it appears on paper (splash, store graphic).
  bool get hasField => this == BrandVariant.solid;
}

/// Which layer of an Android adaptive icon to paint.
enum BrandLayer {
  /// Background and foreground together (legacy icon, store icon, previews).
  full,
  background,
  foreground,

  /// Android 13 themed icon: shapes only, one color.
  monochrome,
}

/// Paints the mark on a 108-unit canvas (the adaptive-icon grid; the safe
/// zone is the central 66-unit circle).
class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter({
    required this.variant,
    this.layer = BrandLayer.full,
    this.colors = AppColors.paper,
    this.monochromeColor,
    this.markScale = 1,
  });

  final BrandVariant variant;
  final BrandLayer layer;
  final AppColors colors;

  /// Color for [BrandLayer.monochrome]; Android only reads its alpha.
  final Color? monochromeColor;

  /// Scales the foreground around the center (e.g. smaller for the splash).
  final double markScale;

  static const double grid = 108;
  static const Offset center = Offset(54, 54);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / grid, size.height / grid);

    final paper = colors.surface;
    final green = colors.primary;
    final gold = colors.accent;
    final mono = monochromeColor;

    final drawBackground =
        layer == BrandLayer.full || layer == BrandLayer.background;
    final drawForeground = layer != BrandLayer.background;

    if (drawBackground) {
      final bg = variant == BrandVariant.solid ? green : paper;
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, grid, grid),
        Paint()..color = bg,
      );
    }

    if (drawForeground) {
      canvas.translate(center.dx, center.dy);
      canvas.scale(markScale);
      canvas.translate(-center.dx, -center.dy);
      switch (variant) {
        case BrandVariant.outline:
          _outline(canvas, mono ?? green, mono ?? gold, mono);
        case BrandVariant.solid:
          _solid(canvas, mono ?? paper, mono ?? gold, mono);
        case BrandVariant.seal:
          _seal(canvas, mono ?? green, mono ?? gold, paper, mono);
      }
    }
    canvas.restore();
  }

  Paint _stroke(Color c, double w) =>
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeJoin = StrokeJoin.miter
        ..isAntiAlias = true;

  Paint _fill(Color c) => Paint()..color = c;

  void _outline(Canvas canvas, Color green, Color gold, Color? mono) {
    canvas.drawCircle(center, 35.5, _stroke(gold, mono == null ? 0.9 : 1.6));
    canvas.drawPath(
      eightPointStarPath(center, 31, inner: 0.765),
      _stroke(green, 2.6),
    );
    _book(canvas, _fill(green), gap: null);
  }

  void _solid(Canvas canvas, Color paper, Color gold, Color? mono) {
    canvas.drawCircle(center, 35.5, _stroke(gold, mono == null ? 0.9 : 1.6));
    canvas.drawPath(
      eightPointStarPath(center, 31, inner: 0.765),
      _stroke(paper, 2.6),
    );
    _book(canvas, _fill(paper), gap: null);
  }

  void _seal(Canvas canvas, Color green, Color gold, Color paper, Color? mono) {
    // Gold hairline star, rotated a sixteenth turn behind the seal.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 8);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawPath(
      eightPointStarPath(center, 34, inner: 0.765),
      _stroke(gold, mono == null ? 0.9 : 1.6),
    );
    canvas.restore();

    // The book sits inside the star's inner octagon, clear of the points.
    final sealBook = _bookPath().transform(_scaleAboutCenter(0.74));
    if (mono != null) {
      // Themed icon: the book is cut out of the star.
      final star = eightPointStarPath(center, 31, inner: 0.765);
      final book = sealBook;
      canvas.drawPath(
        Path.combine(PathOperation.difference, star, book),
        _fill(green),
      );
      return;
    }
    canvas.drawPath(eightPointStarPath(center, 31, inner: 0.765), _fill(green));
    canvas.save();
    canvas.transform(_scaleAboutCenter(0.74));
    _book(canvas, _fill(paper), gap: green);
    canvas.restore();
  }

  static Float64List _scaleAboutCenter(double k) {
    return (Matrix4.identity()
          ..translateByDouble(center.dx, center.dy, 0, 1)
          ..scaleByDouble(k, k, 1, 1)
          ..translateByDouble(-center.dx, -center.dy, 0, 1))
        .storage;
  }

  /// Two curved pages meeting at the spine.
  Path _bookPath() {
    Path page(double dir) {
      // dir = -1 left page, +1 right page.
      double x(double dx) => 54 + dir * dx;
      return Path()
        ..moveTo(x(0.8), 66)
        ..quadraticBezierTo(x(8), 61.5, x(16), 63)
        ..lineTo(x(16), 45.5)
        ..quadraticBezierTo(x(8), 43.5, x(0.8), 47.5)
        ..close();
    }

    return Path.combine(PathOperation.union, page(-1), page(1));
  }

  void _book(Canvas canvas, Paint fill, {required Color? gap}) {
    canvas.drawPath(_bookPath(), fill);
    if (gap != null) {
      // Two fine text lines per page, in the field color.
      final line = _stroke(gap, 0.9)..strokeCap = StrokeCap.round;
      for (final dir in [-1.0, 1.0]) {
        double x(double dx) => 54 + dir * dx;
        canvas.drawLine(Offset(x(4.5), 52), Offset(x(12.5), 51), line);
        canvas.drawLine(Offset(x(4.5), 56.5), Offset(x(12.5), 55.5), line);
      }
    }
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.variant != variant ||
      old.layer != layer ||
      old.colors != colors ||
      old.markScale != markScale ||
      old.monochromeColor != monochromeColor;
}

/// The mark as a widget (onboarding, about screen).
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 96,
    this.variant = kBrandVariant,
    this.layer = BrandLayer.foreground,
    this.colors,
  });

  final double size;
  final BrandVariant variant;
  final BrandLayer layer;
  final AppColors? colors;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: BrandMarkPainter(
          variant: variant,
          layer: layer,
          colors:
              colors ??
              Theme.of(context).extension<AppColors>() ??
              AppColors.paper,
        ),
      ),
    );
  }
}
