import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// Content of a bottom sheet: title, optional subtitle, body, actions.
/// Radius 24 on top, drag handle, 20 dp gutters.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    this.title,
    this.subtitle,
    required this.child,
    this.actions = const [],
  });

  final String? title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;

  /// Shows [sheet] with the app's sheet styling and motion.
  static Future<T?> show<T>(BuildContext context, Widget sheet) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: AnimationStyle(
        duration: AppMotion.of(context, AppMotion.page),
        reverseDuration: AppMotion.of(context, AppMotion.standard),
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exit,
      ),
      builder: (_) => sheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.gutter,
        0,
        AppSpace.gutter,
        // The system navigation bar (back, home, recents) sits over the
        // sheet's bottom edge, so it is kept clear too.
        AppSpace.s20 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Semantics(header: true, child: Text(title!, style: t.heading)),
          if (subtitle != null) ...[
            const Gap(AppSpace.s4),
            Text(subtitle!, style: t.label.copyWith(color: c.inkMuted)),
          ],
          if (title != null || subtitle != null) const Gap(AppSpace.s16),
          Flexible(child: child),
          if (actions.isNotEmpty) ...[
            const Gap(AppSpace.s20),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const Gap(AppSpace.s8),
              actions[i],
            ],
          ],
        ],
      ),
    );
  }
}

/// A calm dialog: title, message, a primary action and an optional
/// dismiss action. Destructive actions say what they do in [confirmLabel].
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;

  /// Colors the confirm action with the mistake tone.
  final bool destructive;

  static Future<bool?> show(BuildContext context, AppDialog dialog) {
    return showDialog<bool>(context: context, builder: (_) => dialog);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s24,
        vertical: AppSpace.s24,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(title, style: t.heading)),
            const Gap(AppSpace.s8),
            Text(message, style: t.body.copyWith(color: c.inkMuted)),
            const Gap(AppSpace.s24),
            Theme(
              data:
                  destructive
                      ? Theme.of(context).copyWith(
                        extensions: [c.copyWith(primary: c.mistake), t],
                      )
                      : Theme.of(context),
              child: Builder(
                builder:
                    (context) => PrimaryButton(
                      label: confirmLabel,
                      onPressed: () {
                        Navigator.of(context).pop(true);
                        onConfirm?.call();
                      },
                    ),
              ),
            ),
            if (cancelLabel != null) ...[
              const Gap(AppSpace.s8),
              Center(
                child: GhostButton(
                  label: cancelLabel!,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A short confirmation at the bottom of the screen (no emojis, no
/// exclamation marks unless celebrating).
abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    IconData? icon = AppIcons.check,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final c = context.colors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppToastContent(message: message, icon: icon),
          margin: const EdgeInsets.fromLTRB(
            AppSpace.gutter,
            0,
            AppSpace.gutter,
            AppSpace.s16,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s16,
            vertical: AppSpace.s12,
          ),
          action:
              actionLabel == null
                  ? null
                  : SnackBarAction(
                    label: actionLabel,
                    textColor: c.background,
                    onPressed: onAction ?? () {},
                  ),
        ),
        snackBarAnimationStyle: AnimationStyle(
          duration: AppMotion.of(context, AppMotion.standard),
        ),
      );
  }
}

/// The inside of a toast; also used directly in golden tests.
class AppToastContent extends StatelessWidget {
  const AppToastContent({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Row(
      children: [
        if (icon != null) ...[
          AppIcon(icon!, size: 18, color: c.background),
          const Gap(AppSpace.s12),
        ],
        Expanded(
          child: Text(message, style: t.label.copyWith(color: c.background)),
        ),
      ],
    );
  }
}
