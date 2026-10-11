import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

enum _ButtonKind { primary, secondary, ghost }

/// Base for the three text buttons. Height 52 (>= 48 touch target),
/// radius 14, label in the UI font.
class _AppButton extends StatelessWidget {
  const _AppButton({
    required this.kind,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = false,
    this.loading = false,
  });

  final _ButtonKind kind;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final enabled = onPressed != null && !loading;

    final Color bg = switch (kind) {
      _ButtonKind.primary => c.primary,
      _ButtonKind.secondary => c.surface,
      _ButtonKind.ghost => Colors.transparent,
    };
    final Color fg = switch (kind) {
      _ButtonKind.primary => c.onPrimary,
      _ButtonKind.secondary || _ButtonKind.ghost => c.primary,
    };
    final BorderSide side =
        kind == _ButtonKind.secondary
            ? BorderSide(color: c.hairline)
            : BorderSide.none;

    final style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.disabled) && kind == _ButtonKind.primary
                ? c.surfaceAlt
                : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? c.inkMuted : fg,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.pressed)
                ? fg.withValues(alpha: 0.12)
                : s.contains(WidgetState.hovered) ||
                    s.contains(WidgetState.focused)
                ? fg.withValues(alpha: 0.06)
                : null,
      ),
      side: WidgetStatePropertyAll(side),
      elevation: const WidgetStatePropertyAll(0),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.buttonAll),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(AppSpace.minTouch, 52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpace.s20),
      ),
      textStyle: WidgetStatePropertyAll(
        kind == _ButtonKind.ghost ? t.label : t.bodyStrong,
      ),
      animationDuration: AppMotion.of(context, AppMotion.micro),
    );

    final Widget content =
        loading
            ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
            : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  AppIcon(icon!, size: 20),
                  const Gap(AppSpace.s8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            );

    final button = TextButton(
      onPressed: enabled ? onPressed : null,
      style: style,
      child: content,
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The single main action of a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) => _AppButton(
    kind: _ButtonKind.primary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    expand: expand,
    loading: loading,
  );
}

/// A second, quieter action next to the primary one.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) => _AppButton(
    kind: _ButtonKind.secondary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    expand: expand,
  );
}

/// A text-only action (skip, cancel, "show more").
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => _AppButton(
    kind: _ButtonKind.ghost,
    label: label,
    onPressed: onPressed,
    icon: icon,
  );
}

/// A circular icon button with a 48 dp touch target and a required label
/// for TalkBack.
class IconButtonRound extends StatelessWidget {
  const IconButtonRound({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.filled = false,
    this.selected = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  /// Tinted surface background instead of transparent.
  final bool filled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        selected: selected,
        label: semanticLabel,
        child: Material(
          color:
              selected
                  ? c.surfaceAlt
                  : filled
                  ? c.surface
                  : Colors.transparent,
          shape: CircleBorder(
            side:
                filled && !selected
                    ? BorderSide(color: c.hairline)
                    : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            splashColor: c.primary.withValues(alpha: 0.12),
            highlightColor: c.ink.withValues(alpha: 0.05),
            child: SizedBox.square(
              dimension: AppSpace.minTouch,
              child: Center(
                child: ExcludeSemantics(
                  child: AppIcon(
                    icon,
                    size: 22,
                    color:
                        onPressed == null
                            ? c.inkMuted
                            : selected
                            ? c.primary
                            : c.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
