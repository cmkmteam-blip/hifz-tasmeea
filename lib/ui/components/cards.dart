import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'pressable.dart';
import 'progress.dart';

/// Flat surface card: radius 16, hairline border, no shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpace.s20),
    this.tone = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Uses the alternate surface tone instead of a border.
  final bool tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone ? c.surfaceAlt : c.surface,
        borderRadius: AppRadius.cardAll,
        border: tone ? null : Border.all(color: c.hairline),
      ),
      child:
          onTap == null
              ? Semantics(container: true, label: semanticLabel, child: content)
              : Pressable(
                onTap: onTap,
                semanticLabel: semanticLabel,
                child: content,
              ),
    );
  }
}

/// The hero card on Today: what is due, how long it takes, progress, and
/// the one primary action. All strings are localized by the caller.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.detail,
    required this.progress,
    required this.progressLabel,
    required this.actionLabel,
    this.onStart,
    this.done = false,
    this.note,
  });

  /// Small line above the title, e.g. the date.
  final String eyebrow;

  /// E.g. "8 pages to review".
  final String title;

  /// E.g. "About 20 minutes".
  final String detail;

  /// 0–1 of today's session completed.
  final double progress;

  /// Text inside the ring, e.g. "3/8".
  final String progressLabel;
  final String actionLabel;
  final VoidCallback? onStart;
  final bool done;

  /// A calm extra line under the header, e.g. how a backlog is spread.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const PositionedDirectional(
            end: -56,
            top: -56,
            child: Ornament(size: 200, opacity: OrnamentOpacity.standard),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow,
                            style: t.caption.copyWith(color: c.inkMuted),
                          ),
                          const Gap(AppSpace.s4),
                          Text(title, style: t.title),
                          const Gap(AppSpace.s4),
                          Row(
                            children: [
                              AppIcon(
                                AppIcons.clock,
                                size: 16,
                                color: c.inkMuted,
                              ),
                              const Gap(AppSpace.s4),
                              Flexible(
                                child: Text(
                                  detail,
                                  style: t.label.copyWith(color: c.inkMuted),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Gap(AppSpace.s16),
                    ProgressRing(
                      value: progress,
                      size: 72,
                      label: progressLabel,
                      color: done ? c.correct : c.primary,
                    ),
                  ],
                ),
                if (note != null) ...[
                  const Gap(AppSpace.s16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s12,
                      vertical: AppSpace.s8,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: AppRadius.chipAll,
                    ),
                    child: Text(note!, style: t.caption.copyWith(color: c.ink)),
                  ),
                ],
                const Gap(AppSpace.s20),
                PrimaryButton(
                  label: actionLabel,
                  onPressed: onStart,
                  icon: done ? AppIcons.check : AppIcons.play,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small statistic: icon, value (tabular figures), label.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.accent = false,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;

  /// Gold icon, for streaks and achievements only.
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return AppCard(
      onTap: onTap,
      semanticLabel: '$value $label',
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s16,
        vertical: AppSpace.s12,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(icon, size: 20, color: accent ? c.accent : c.primary),
            const Gap(AppSpace.s8),
            Text(value, style: t.numeric.copyWith(fontSize: 22, height: 1.3)),
            Text(
              label,
              style: t.caption.copyWith(color: c.inkMuted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
