import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_theme.dart';

/// A student's avatar (PLAN 10.1): a geometric monogram generated from the
/// name, never a photo. The hue, the star's points (8 or 12) and its inner
/// ring follow a stable hash of [seed], so a student keeps their mark.
class Monogram extends StatelessWidget {
  const Monogram({
    super.key,
    required this.name,
    required this.seed,
    this.size = 44,
  });

  final String name;

  /// Usually the profile's identity, so a rename keeps the mark.
  final String seed;
  final double size;

  /// The first letter (with its marks) of [name], or a star when empty.
  static String initial(String name) {
    final t = name.trim();
    if (t.isEmpty) return '';
    final chars = t.characters;
    // Skip the Arabic article: «عبد الله» → «ع», «الحسن» → «ح».
    var s = chars.toString();
    if (s.startsWith('ال') && chars.length > 2) s = s.substring(2);
    return s.characters.first.toUpperCase();
  }

  /// FNV-1a; stable across runs (unlike `String.hashCode`).
  static int hash(String s) {
    var h = 0x811c9dc5;
    for (final u in s.codeUnits) {
      h = ((h ^ u) * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final h = hash(seed);
    final hues = [c.primary, c.mutashabih, c.accent, c.correct, c.hint];
    final hue = hues[h % hues.length];
    final letter = initial(name);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MonogramPainter(
            hue: hue,
            surface: c.surface,
            points: (h >> 4).isEven ? 8 : 12,
            ring: (h >> 8) % 3,
          ),
          child: Center(
            child:
                letter.isEmpty
                    ? SizedBox.square(
                      dimension: size * 0.3,
                      child: CustomPaint(
                        painter: EightPointStarPainter(
                          color: hue,
                          filled: true,
                        ),
                      ),
                    )
                    : Text(
                      letter,
                      style: context.text.heading.copyWith(
                        color: hue,
                        fontSize: size * 0.4,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                      textScaler: TextScaler.noScaling,
                    ),
          ),
        ),
      ),
    );
  }
}

class _MonogramPainter extends CustomPainter {
  _MonogramPainter({
    required this.hue,
    required this.surface,
    required this.points,
    required this.ring,
  });

  final Color hue;
  final Color surface;
  final int points;

  /// 0: none, 1: a circle, 2: a dotted circle.
  final int ring;

  Path _star(Offset c, double r, double inner) {
    final path = Path();
    final n = points * 2;
    for (var i = 0; i < n; i++) {
      final rr = i.isEven ? r : r * inner;
      final a = -math.pi / 2 + i * math.pi / points;
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    final star = _star(c, r, points == 8 ? 0.80 : 0.86);
    canvas.drawPath(
      star,
      Paint()..color = Color.alphaBlend(hue.withValues(alpha: 0.12), surface),
    );
    canvas.drawPath(
      star,
      Paint()
        ..color = hue.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.miter,
    );
    final line =
        Paint()
          ..color = hue.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8;
    if (ring == 1) {
      canvas.drawCircle(c, r * 0.66, line);
    } else if (ring == 2) {
      final dot = Paint()..color = hue.withValues(alpha: 0.4);
      for (var i = 0; i < points; i++) {
        final a = -math.pi / 2 + (i + 0.5) * 2 * math.pi / points;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * r * 0.7,
          r * 0.035,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MonogramPainter old) =>
      old.hue != hue ||
      old.surface != surface ||
      old.points != points ||
      old.ring != ring;
}
