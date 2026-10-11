import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_theme.dart';

/// One calm onboarding screen (PLAN 4.3): step dots, an optional ornament,
/// a display title, one line, custom content, and the primary action.
class OnboardingStep extends StatelessWidget {
  const OnboardingStep({
    super.key,
    required this.step,
    required this.stepCount,
    required this.title,
    required this.message,
    required this.action,
    this.content,
    this.ornament = false,
    this.skip,
  });

  /// 0-based.
  final int step;
  final int stepCount;
  final String title;
  final String message;
  final Widget? content;
  final Widget action;
  final bool ornament;

  /// A ghost "skip" action (allowed from step 2 on).
  final Widget? skip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.gutter,
        AppSpace.s16,
        AppSpace.gutter,
        AppSpace.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < stepCount; i++) ...[
                if (i > 0) const Gap(AppSpace.s4),
                AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.standard),
                  width: i == step ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= step ? c.primary : c.hairline,
                    borderRadius: const BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ],
              const Spacer(),
              if (skip != null)
                skip!
              else
                const SizedBox(height: AppSpace.minTouch),
            ],
          ),
          if (ornament) ...[
            const Gap(AppSpace.s32),
            Center(child: Ornament(size: 140, opacity: 0.9, color: c.accent)),
          ],
          const Gap(AppSpace.s32),
          Semantics(
            header: true,
            child: Text(
              title,
              style: t.display,
              textAlign: ornament ? TextAlign.center : TextAlign.start,
            ),
          ),
          const Gap(AppSpace.s12),
          Text(
            message,
            style: t.body.copyWith(color: c.inkMuted),
            textAlign: ornament ? TextAlign.center : TextAlign.start,
          ),
          const Gap(AppSpace.s24),
          Expanded(child: content ?? const SizedBox.shrink()),
          action,
        ],
      ),
    );
  }
}
