import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared pressed state for every tappable surface: a tone ripple from the
/// tokens plus a slight press-in (98 %), skipped when motion is reduced.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = AppRadius.cardAll,
    this.semanticLabel,
    this.button = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;
  final String? semanticLabel;
  final bool button;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: widget.button && _enabled,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: AppMotion.of(context, AppMotion.micro),
        curve: AppMotion.enter,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onHighlightChanged: _set,
            borderRadius: widget.borderRadius,
            splashColor: c.primary.withValues(alpha: 0.10),
            highlightColor: c.ink.withValues(alpha: 0.04),
            hoverColor: c.ink.withValues(alpha: 0.03),
            focusColor: c.primary.withValues(alpha: 0.12),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
