import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'pressable.dart';

/// Empty state: a quiet ornament, one line, and one action (PLAN 3.7).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.detail,
  });

  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    // Centered when there is room, scrollable when space is tight
    // (small phones, 130 % text).
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
              ),
              child: Center(child: _content(c, t)),
            ),
          ),
    );
  }

  Widget _content(AppColors c, AppTextStyles t) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s32,
        vertical: AppSpace.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ornament(size: 112, opacity: 0.35, color: c.accent),
          const Gap(AppSpace.s20),
          Text(message, style: t.heading, textAlign: TextAlign.center),
          if (detail != null) ...[
            const Gap(AppSpace.s8),
            Text(
              detail!,
              style: t.label.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const Gap(AppSpace.s20),
            SecondaryButton(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// A list row: optional leading widget, title, subtitle, trailing widget,
/// and a chevron when it navigates. Min height 56, full-width press state.
class ListTileRow extends StatelessWidget {
  const ListTileRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.navigates = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Shows a chevron pointing to the reading end (mirrored in RTL).
  final bool navigates;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Pressable(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.gutter,
            vertical: AppSpace.s12,
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const Gap(AppSpace.s16)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: t.body),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[const Gap(AppSpace.s12), trailing!],
              if (navigates) ...[
                const Gap(AppSpace.s8),
                AppIcon(AppIcons.chevronEnd, size: 18, color: c.inkMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A settings row: an icon in a toned square, label, current value or a
/// control.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.control,
    this.onTap,
  });

  final IconData icon;
  final String title;

  /// A short hint under the title (e.g. why the row is unavailable).
  final String? subtitle;

  /// Current value shown as text (e.g. "Paper").
  final String? value;

  /// A switch or other control; takes the place of [value].
  final Widget? control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return ListTileRow(
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      navigates: control == null && onTap != null,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: AppRadius.chipAll,
        ),
        child: Center(child: AppIcon(icon, size: 20, color: c.primary)),
      ),
      trailing:
          control ??
          (value == null
              ? null
              : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  value!,
                  style: t.label.copyWith(color: c.inkMuted),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              )),
    );
  }
}

/// Section header for grouped rows.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.gutter,
        AppSpace.s24,
        AppSpace.gutter,
        AppSpace.s8,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: t.caption.copyWith(
            color: c.inkMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
