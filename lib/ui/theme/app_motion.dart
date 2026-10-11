import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Motion tokens (PLAN 3.6).
abstract final class AppMotion {
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 400);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Word reveal rises this far while fading in.
  static const double revealRise = 4;

  /// True when the system asks for no animation (animation scale 0) or the
  /// in-app "reduce motion" setting is on.
  static bool reduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) == true ||
        ReduceMotion.of(context);
  }

  /// [d], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}

/// Carries the in-app "reduce motion" setting down the tree.
class ReduceMotion extends InheritedWidget {
  const ReduceMotion({super.key, required this.enabled, required super.child});

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReduceMotion>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(ReduceMotion oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Haptics (PLAN 3.6), switchable in settings.
abstract final class AppHaptics {
  static bool enabled = true;

  /// Light tick on reveal.
  static Future<void> reveal() async {
    if (enabled) await HapticFeedback.selectionClick();
  }

  /// Medium on mistake mark.
  static Future<void> mistake() async {
    if (enabled) await HapticFeedback.mediumImpact();
  }

  /// Success pattern on session complete: two light taps.
  static Future<void> success() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }
}
