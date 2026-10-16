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
    this.pointer = false,
    this.nextLabel,
    this.showNextPointer = false,
    this.cardAtTop = false,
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

  /// Whether to mark [target] with the blue pulsing dot.
  final bool pointer;

  /// Set for steps the student moves past with a button.
  final String? nextLabel;

  /// After the student did the tap, the pointer moves to the Next button.
  final bool showNextPointer;

  /// Moves the card to the top, so a control near the bottom stays visible.
  final bool cardAtTop;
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
        // The dot sits exactly on the control it marks: the tab or row in a
        // "tap it" step, and the Next button in every other step.
        if (pointer && target != null)
          Positioned(
            left: target!.center.dx - _dotSize / 2,
            top: target!.center.dy - _dotSize / 2,
            child: const IgnorePointer(child: _PulseDot()),
          ),
        // The card moves to the top when the control is low on the screen, so
        // it never hides what the student has to press.
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.s20,
              MediaQuery.paddingOf(context).top + AppSpace.s16,
              AppSpace.s20,
              bottomReserve + AppSpace.s12,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              alignment:
                  cardAtTop ? Alignment.topCenter : Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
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
                        Text(
                          hint!,
                          style: t.bodyStrong.copyWith(color: c.primary),
                        ),
                      ],
                      const Gap(AppSpace.s16),
                      Row(
                        children: [
                          Expanded(
                            child: GhostButton(
                              label: skipLabel,
                              onPressed: onSkip,
                            ),
                          ),
                          if (nextLabel != null && onNext != null) ...[
                            const Gap(AppSpace.s8),
                            Expanded(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  PrimaryButton(
                                    label: nextLabel!,
                                    onPressed: onNext,
                                  ),
                                  // Sits on the top edge of the button, so the
                                  // label stays readable.
                                  if (showNextPointer)
                                    const Positioned(
                                      top: -_dotSize / 2,
                                      left: 0,
                                      right: 0,
                                      child: Center(
                                        child: IgnorePointer(
                                          child: _PulseDot(),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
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

const _dotSize = 20.0;

/// The blue dot that shows where to press; it pulses so it is easy to find.
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.pointer;
    final still = MediaQuery.disableAnimationsOf(context);
    final dot = Container(
      width: _dotSize,
      height: _dotSize,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.pointerRim, width: 2.5),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 12),
        ],
      ),
    );
    if (still) return dot;
    return AnimatedBuilder(
      animation: _c,
      builder:
          (context, child) =>
              Transform.scale(scale: 0.85 + 0.25 * _c.value, child: child),
      child: dot,
    );
  }
}
