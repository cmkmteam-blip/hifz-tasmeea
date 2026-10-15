import 'package:flutter/material.dart';

import 'components.dart';

/// The first-run guide (lib/app/tour.dart): dims the screen, leaves a hole
/// around the control the step is about, and explains it in a card above
/// the bottom bar. Taps outside the hole do nothing, so the student reaches
/// the control they are asked to press, and no other.
class TourOverlay extends StatelessWidget {
  const TourOverlay({
    super.key,
    required this.index,
    required this.total,
    required this.title,
    required this.body,
    required this.skipLabel,
    required this.bottomReserve,
    this.hint,
    this.target,
    this.nextLabel,
    this.onNext,
    this.onSkip,
  });

  /// The step, 0-based, out of [total].
  final int index;
  final int total;
  final String title;
  final String body;
  final String skipLabel;

  /// Space the bottom bar takes; the card sits above it.
  final double bottomReserve;

  /// What the student should do, for steps that wait for a tap.
  final String? hint;

  /// The control to leave open, in global coordinates; null for none.
  final Rect? target;

  /// Set for steps the student moves past with a button.
  final String? nextLabel;
  final VoidCallback? onNext;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final size = MediaQuery.sizeOf(context);
    final hole = target?.inflate(6);

    final blockers = <Widget>[];
    void block(Rect r) {
      if (r.width <= 0 || r.height <= 0) return;
      blockers.add(Positioned.fromRect(rect: r, child: const _Blocker()));
    }

    if (hole == null) {
      block(Offset.zero & size);
    } else {
      block(Rect.fromLTRB(0, 0, size.width, hole.top));
      block(Rect.fromLTRB(0, hole.bottom, size.width, size.height));
      block(Rect.fromLTRB(0, hole.top, hole.left, hole.bottom));
      block(Rect.fromLTRB(hole.right, hole.top, size.width, hole.bottom));
    }

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ScrimPainter(
                hole: hole,
                color: c.ink.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
        ...blockers,
        Positioned(
          left: AppSpace.s20,
          right: AppSpace.s20,
          bottom: bottomReserve + AppSpace.s12,
          child: Container(
            padding: const EdgeInsets.all(AppSpace.s20),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.cardAll,
              border: Border.all(color: c.hairline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: t.title),
                const Gap(AppSpace.s8),
                Text(body, style: t.body.copyWith(color: c.inkMuted)),
                if (hint != null) ...[
                  const Gap(AppSpace.s12),
                  Text(hint!, style: t.bodyStrong.copyWith(color: c.primary)),
                ],
                const Gap(AppSpace.s16),
                Row(
                  children: [
                    Expanded(
                      child: GhostButton(label: skipLabel, onPressed: onSkip),
                    ),
                    if (nextLabel != null && onNext != null) ...[
                      const Gap(AppSpace.s8),
                      Expanded(
                        child: PrimaryButton(
                          label: nextLabel!,
                          onPressed: onNext,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Swallows taps on the dimmed part of the screen.
class _Blocker extends StatelessWidget {
  const _Blocker();

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _noop),
    );
  }

  static void _noop() {}
}

/// Paints the dim layer with a rounded hole over [hole].
class _ScrimPainter extends CustomPainter {
  const _ScrimPainter({required this.hole, required this.color});

  final Rect? hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final path =
        hole == null
            ? full
            : Path.combine(
              PathOperation.difference,
              full,
              Path()..addRRect(
                RRect.fromRectAndRadius(hole!, const Radius.circular(16)),
              ),
            );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.hole != hole || old.color != color;
}
