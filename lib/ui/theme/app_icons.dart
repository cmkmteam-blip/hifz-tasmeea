import 'package:flutter/widgets.dart';

/// One icon family only: Phosphor Icons 2.1 (MIT), "regular" for UI and
/// "fill" for selected states (PLAN 3.5). The two fonts are bundled in
/// `fonts/icons/`; code points come from phosphor_flutter 2.1.0 (MIT),
/// whose Dart package no longer compiles on current Flutter.
///
/// Only directional icons mirror in right-to-left.
abstract final class AppIcons {
  static const _r = 'PhosphorRegular';
  static const _f = 'PhosphorFill';

  // Navigation
  static const today = IconData(0xe472, fontFamily: _r);
  static const todayFill = IconData(0xe472, fontFamily: _f);
  static const mushaf = IconData(0xe0e6, fontFamily: _r);
  static const mushafFill = IconData(0xe0e6, fontFamily: _f);
  static const progress = IconData(0xe156, fontFamily: _r);
  static const progressFill = IconData(0xe156, fontFamily: _f);
  static const more = IconData(0xe200, fontFamily: _r);
  static const moreFill = IconData(0xe200, fontFamily: _f);
  static const halaqa = IconData(0xe68e, fontFamily: _r);
  static const halaqaFill = IconData(0xe68e, fontFamily: _f);

  // Directional: mirrored in RTL.
  static const back = IconData(
    0xe058,
    fontFamily: _r,
    matchTextDirection: true,
  );
  static const forward = IconData(
    0xe06c,
    fontFamily: _r,
    matchTextDirection: true,
  );
  static const chevronStart = IconData(
    0xe138,
    fontFamily: _r,
    matchTextDirection: true,
  );
  static const chevronEnd = IconData(
    0xe13a,
    fontFamily: _r,
    matchTextDirection: true,
  );

  // Mushaf page direction: fixed, whatever the UI language, because
  // Quran pages always advance to the left.
  static const quranNextPage = IconData(0xe058, fontFamily: _r);
  static const quranPrevPage = IconData(0xe06c, fontFamily: _r);

  // Actions
  static const close = IconData(0xe4f6, fontFamily: _r);
  static const check = IconData(0xe182, fontFamily: _r);
  static const checkCircle = IconData(0xe184, fontFamily: _f);
  static const add = IconData(0xe3d4, fontFamily: _r);
  static const remove = IconData(0xe32a, fontFamily: _r);
  static const delete = IconData(0xe4a6, fontFamily: _r);
  static const selectAll = IconData(0xe53a, fontFamily: _r);
  static const search = IconData(0xe30c, fontFamily: _r);
  static const settings = IconData(0xe272, fontFamily: _r);
  static const copy = IconData(0xe1ca, fontFamily: _r);
  static const share = IconData(0xe408, fontFamily: _r);
  static const export = IconData(0xeaf0, fontFamily: _r);
  static const import = IconData(0xe20c, fontFamily: _r);
  static const play = IconData(0xe3d0, fontFamily: _r);
  static const eye = IconData(0xe220, fontFamily: _r);
  static const eyeSlash = IconData(0xe224, fontFamily: _r);
  static const refresh = IconData(0xe038, fontFamily: _r);

  // Recitation
  static const microphone = IconData(0xe326, fontFamily: _r);
  static const microphoneFill = IconData(0xe326, fontFamily: _f);
  static const stop = IconData(0xe46c, fontFamily: _f);

  // Topics
  static const streak = IconData(0xe624, fontFamily: _r);
  static const streakFill = IconData(0xe624, fontFamily: _f);
  static const clock = IconData(0xe19a, fontFamily: _r);
  static const target = IconData(0xe47c, fontFamily: _r);
  static const mistake = IconData(0xe4e2, fontFamily: _r);
  static const similar = IconData(0xe27c, fontFamily: _r);
  static const bookmark = IconData(0xe0ea, fontFamily: _r);
  static const bookmarkFill = IconData(0xe0ea, fontFamily: _f);
  static const bell = IconData(0xe0ce, fontFamily: _r);
  static const moon = IconData(0xe330, fontFamily: _r);
  static const palette = IconData(0xe6c8, fontFamily: _r);
  static const textSize = IconData(0xe6ee, fontFamily: _r);
  static const language = IconData(0xe4a2, fontFamily: _r);
  static const info = IconData(0xe2ce, fontFamily: _r);
  static const license = IconData(0xeb7a, fontFamily: _r);
  static const code = IconData(0xe1bc, fontFamily: _r);
  static const vibrate = IconData(0xe4d8, fontFamily: _r);
  static const shield = IconData(0xe40c, fontFamily: _r);
  static const student = IconData(0xe73e, fontFamily: _r);
}

/// An icon from [AppIcons]. Kept as the single entry point for icons so
/// sizing and semantics stay consistent.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
}
