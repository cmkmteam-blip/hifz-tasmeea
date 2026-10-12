import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Font families (all bundled, OFL 1.1). See NOTES.md for the display choice.
abstract final class AppFonts {
  /// UI text, Arabic and Latin.
  static const String ui = 'IBMPlexSansArabic';

  /// Display/headings in Arabic, used sparingly: screen titles, surah
  /// names, onboarding. Chosen over Noto Naskh Arabic in M1
  /// (design/font_choice/display_fonts.png).
  static const String display = 'Amiri';

  /// Latin letters IBM Plex Sans Arabic lacks (Turkish ğ ş İ, Hausa ɓ ɗ ƙ):
  /// Noto Sans Latin Extended, used only for those glyphs.
  static const List<String> fallback = ['NotoSansLatinExt'];

  /// Upstream mushaf fonts stay untouched.
  static const String mushafUthmani = 'Uthmanic';
}

/// The type scale (PLAN 3.3), in logical pixels (sp):
/// display 32/40, title 22/30, heading 18/26, body 16/26, label 14/20,
/// caption 12/18. In Arabic every line height is at least 1.6x the size so
/// diacritics never clip.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
    required this.numeric,
  });

  final TextStyle display;
  final TextStyle title;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle label;
  final TextStyle caption;

  /// Statistics: tabular figures so digits line up and do not jump.
  final TextStyle numeric;

  static const double minArabicLineHeight = 1.6;

  /// A Quran word in the Uthmani mushaf font, outside the page layout
  /// engine (recall cards, mutashabihat drills, results).
  static TextStyle mushafWord(
    Color ink, {
    double size = 26,
    String family = AppFonts.mushafUthmani,
  }) => TextStyle(fontFamily: family, fontSize: size, height: 2, color: ink);

  factory AppTextStyles.build({required Color ink, required bool arabic}) {
    double h(double size, double lineHeight) {
      final ratio = lineHeight / size;
      return arabic ? math.max(ratio, minArabicLineHeight) : ratio;
    }

    TextStyle ui(double size, double lh, FontWeight weight) => TextStyle(
      fontFamily: AppFonts.ui,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: size,
      height: h(size, lh),
      fontWeight: weight,
      color: ink,
      leadingDistribution: TextLeadingDistribution.even,
    );

    // Amiri only has Arabic-script personality; for English headings the
    // UI family keeps the Latin consistent.
    TextStyle display(double size, double lh) => TextStyle(
      fontFamily: arabic ? AppFonts.display : AppFonts.ui,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: size,
      height: h(size, lh),
      fontWeight: arabic ? FontWeight.w700 : FontWeight.w600,
      color: ink,
      leadingDistribution: TextLeadingDistribution.even,
    );

    return AppTextStyles(
      display: display(32, 40),
      title: display(22, 30),
      heading: ui(18, 26, FontWeight.w600),
      body: ui(16, 26, FontWeight.w400),
      bodyStrong: ui(16, 26, FontWeight.w600),
      label: ui(14, 20, FontWeight.w500),
      caption: ui(12, 18, FontWeight.w400),
      numeric: ui(
        16,
        26,
        FontWeight.w600,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }

  @override
  AppTextStyles copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? numeric,
  }) {
    return AppTextStyles(
      display: display ?? this.display,
      title: title ?? this.title,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      numeric: numeric ?? this.numeric,
    );
  }

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTextStyles(
      display: l(display, other.display),
      title: l(title, other.title),
      heading: l(heading, other.heading),
      body: l(body, other.body),
      bodyStrong: l(bodyStrong, other.bodyStrong),
      label: l(label, other.label),
      caption: l(caption, other.caption),
      numeric: l(numeric, other.numeric),
    );
  }
}
