import 'package:flutter/material.dart';

/// The palettes the app can be shown in (PLAN 3.2).
/// Sepia is a reading theme for the mushaf; app chrome stays Paper there.
enum AppPalette { paper, night, sepia }

/// Every color in the app comes from here. Widgets read it with
/// `context.colors` and never create colors of their own.
///
/// Usage rules:
/// - One [primary] action per screen.
/// - [accent] (gold) is for ornaments, streaks and achievements only,
///   never for large fills.
/// - Semantic colors mark words and states. In Paper, [hesitation] is below
///   4.5:1 on paper, so it is used for marks and underlines, never for text.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkMuted,
    required this.hairline,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.correct,
    required this.mistake,
    required this.hesitation,
    required this.mutashabih,
    required this.hint,
    required this.pointer,
    required this.pointerRim,
    required this.mushafFrame,
    required this.scrim,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color inkMuted;
  final Color hairline;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color correct;
  final Color mistake;
  final Color hesitation;
  final Color mutashabih;
  final Color hint;

  /// The first-run guide's marker: the blue dot that shows where to press.
  final Color pointer;

  /// The ring around the pointer dot, so it shows on any background.
  final Color pointerRim;

  /// The Madinah mushaf page furniture: surah banners, ayah markers and the
  /// page header, in the olive green of the printed mushaf.
  final Color mushafFrame;

  /// Behind sheets and dialogs.
  final Color scrim;

  static const AppColors paper = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFF7F3EA),
    surface: Color(0xFFFFFDF8),
    surfaceAlt: Color(0xFFEFE8DA),
    ink: Color(0xFF1E2A26),
    inkMuted: Color(0xFF5E6B66),
    hairline: Color(0xFFE2D9C6),
    primary: Color(0xFF1F5C4F),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFB08D3C),
    correct: Color(0xFF2E7D5B),
    mistake: Color(0xFFB3412E),
    hesitation: Color(0xFFC9852B),
    mutashabih: Color(0xFF5B5FA8),
    hint: Color(0xFF7A6F5A),
    pointer: Color(0xFF1E3A8A),
    pointerRim: Color(0xFFFFFFFF),
    mushafFrame: Color(0xFF5F7A2B),
    scrim: Color(0x661E2A26),
  );

  /// Semantic colors are lightened so each reaches 4.5:1 on [surface].
  static const AppColors night = AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF0F1513),
    surface: Color(0xFF161E1B),
    surfaceAlt: Color(0xFF1D2724),
    ink: Color(0xFFE9E4D8),
    inkMuted: Color(0xFFA3ACA7),
    hairline: Color(0xFF2A3531),
    primary: Color(0xFF5FB39E),
    onPrimary: Color(0xFF0F1513),
    accent: Color(0xFFCDAE63),
    correct: Color(0xFF6CC79C),
    mistake: Color(0xFFF08A76),
    hesitation: Color(0xFFE5AE5F),
    mutashabih: Color(0xFFA9ACF2),
    hint: Color(0xFFBDB29A),
    pointer: Color(0xFF1E3A8A),
    pointerRim: Color(0xFFFFFFFF),
    mushafFrame: Color(0xFFA3BC72),
    scrim: Color(0x99000000),
  );

  /// Warmer paper for long reading sessions.
  static const AppColors sepia = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFF1E6CF),
    surface: Color(0xFFF7EEDB),
    surfaceAlt: Color(0xFFE8DABD),
    ink: Color(0xFF3B2F22),
    inkMuted: Color(0xFF6B5B47),
    hairline: Color(0xFFDCCBA8),
    primary: Color(0xFF1F5C4F),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFA5802F),
    // Darker than Paper's so it stays 4.5:1 on the warmer sepia surface.
    correct: Color(0xFF286F51),
    mistake: Color(0xFFB3412E),
    hesitation: Color(0xFFC9852B),
    mutashabih: Color(0xFF5B5FA8),
    hint: Color(0xFF6E6250),
    pointer: Color(0xFF1E3A8A),
    pointerRim: Color(0xFFFFFFFF),
    mushafFrame: Color(0xFF566F25),
    scrim: Color(0x663B2F22),
  );

  static AppColors of(AppPalette palette) => switch (palette) {
    AppPalette.paper => paper,
    AppPalette.night => night,
    AppPalette.sepia => sepia,
  };

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? inkMuted,
    Color? hairline,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? correct,
    Color? mistake,
    Color? hesitation,
    Color? mutashabih,
    Color? hint,
    Color? pointer,
    Color? pointerRim,
    Color? mushafFrame,
    Color? scrim,
  }) {
    return AppColors(
      brightness: brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      hairline: hairline ?? this.hairline,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      correct: correct ?? this.correct,
      mistake: mistake ?? this.mistake,
      hesitation: hesitation ?? this.hesitation,
      mutashabih: mutashabih ?? this.mutashabih,
      hint: hint ?? this.hint,
      pointer: pointer ?? this.pointer,
      pointerRim: pointerRim ?? this.pointerRim,
      mushafFrame: mushafFrame ?? this.mushafFrame,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      hairline: l(hairline, other.hairline),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      accent: l(accent, other.accent),
      correct: l(correct, other.correct),
      mistake: l(mistake, other.mistake),
      hesitation: l(hesitation, other.hesitation),
      mutashabih: l(mutashabih, other.mutashabih),
      hint: l(hint, other.hint),
      pointer: l(pointer, other.pointer),
      pointerRim: l(pointerRim, other.pointerRim),
      mushafFrame: l(mushafFrame, other.mushafFrame),
      scrim: l(scrim, other.scrim),
    );
  }
}

/// WCAG 2.x contrast ratio between two opaque colors.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
