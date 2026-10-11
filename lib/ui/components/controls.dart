import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// A segment of [SegmentedControl].
class Segment<T> {
  const Segment(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Two to five mutually exclusive options on a toned track, with the
/// selected one raised on the surface color.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadius.buttonAll,
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == selected,
                inMutuallyExclusiveGroup: true,
                child: AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.standard),
                  curve: AppMotion.enter,
                  decoration: BoxDecoration(
                    color:
                        s.value == selected
                            ? c.surface
                            : c.surfaceAlt.withValues(alpha: 0),
                    borderRadius: AppRadius.chipAll,
                    border: Border.all(
                      color:
                          s.value == selected
                              ? c.hairline
                              : c.hairline.withValues(alpha: 0),
                    ),
                  ),
                  child: Pressable(
                    borderRadius: AppRadius.chipAll,
                    onTap: () => onChanged(s.value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpace.minTouch - AppSpace.s8,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.s8,
                          vertical: AppSpace.s4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (s.icon != null) ...[
                              AppIcon(
                                s.icon!,
                                size: 16,
                                color:
                                    s.value == selected
                                        ? c.primary
                                        : c.inkMuted,
                              ),
                              const Gap(AppSpace.s4),
                            ],
                            Flexible(
                              child: Text(
                                s.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.label.copyWith(
                                  color:
                                      s.value == selected ? c.ink : c.inkMuted,
                                  fontWeight:
                                      s.value == selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A compact label, optionally selectable, with an optional colored dot
/// (used for mistake types in legends and summaries).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.dotColor,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Semantics(
      selected: onTap == null ? null : selected,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.micro),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.10) : c.surface,
          borderRadius: AppRadius.chipAll,
          border: Border.all(color: selected ? c.primary : c.hairline),
        ),
        child: Pressable(
          borderRadius: AppRadius.chipAll,
          onTap: onTap,
          button: onTap != null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s12,
                vertical: AppSpace.s4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Gap(AppSpace.s8),
                  ],
                  if (icon != null) ...[
                    AppIcon(
                      icon!,
                      size: 16,
                      color: selected ? c.primary : c.inkMuted,
                    ),
                    const Gap(AppSpace.s4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: t.label.copyWith(
                        color: selected ? c.primary : c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
