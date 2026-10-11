import 'package:flutter/widgets.dart';

/// 4-pt grid (PLAN 3.4). Use only these values for padding and gaps.
abstract final class AppSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;

  /// Side gutter of every screen.
  static const double gutter = s20;

  /// Minimum touch target (PLAN 4.8).
  static const double minTouch = 48;

  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: gutter);
}

/// Vertical or horizontal gap that follows the 4-pt grid.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// Corner radii (PLAN 3.4). Use these only.
abstract final class AppRadius {
  static const double card = 16;
  static const double button = 14;
  static const double chip = 10;
  static const double sheet = 24;

  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius buttonAll = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius chipAll = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Hairline width for separating flat surfaces.
abstract final class AppStroke {
  static const double hairline = 1;
}
