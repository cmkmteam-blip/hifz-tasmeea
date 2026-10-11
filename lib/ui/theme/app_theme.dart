import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

export 'app_colors.dart';
export 'app_motion.dart';
export 'app_spacing.dart';
export 'app_typography.dart';

/// Builds the Material theme from the design tokens, so stock widgets that
/// remain (upstream screens, dialogs, pickers) still look like the app.
abstract final class AppTheme {
  static ThemeData build(AppPalette palette, {bool arabic = true}) {
    final c = AppColors.of(palette);
    final t = AppTextStyles.build(ink: c.ink, arabic: arabic);

    final scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.accent,
      onSecondary: c.ink,
      error: c.mistake,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceAlt,
      surfaceContainerHighest: c.surfaceAlt,
      outline: c.hairline,
      outlineVariant: c.hairline,
      scrim: c.scrim,
      shadow: c.ink,
    );

    const buttonShape = RoundedRectangleBorder(
      borderRadius: AppRadius.buttonAll,
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpace.s20,
      vertical: AppSpace.s12,
    );
    const minButton = Size(AppSpace.minTouch, AppSpace.minTouch);

    final textTheme = TextTheme(
      displaySmall: t.display,
      headlineSmall: t.title,
      titleLarge: t.title,
      titleMedium: t.heading,
      titleSmall: t.bodyStrong,
      bodyLarge: t.body,
      bodyMedium: t.body,
      bodySmall: t.caption.copyWith(color: c.inkMuted),
      labelLarge: t.label,
      labelMedium: t.label,
      labelSmall: t.caption,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      fontFamily: AppFonts.ui,
      textTheme: textTheme,
      dividerColor: c.hairline,
      splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
      extensions: [c, t],
      dividerTheme: DividerThemeData(
        color: c.hairline,
        thickness: AppStroke.hairline,
        space: AppStroke.hairline,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t.title,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardAll,
          side: BorderSide(color: c.hairline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          shape: buttonShape,
          padding: buttonPadding,
          minimumSize: minButton,
          textStyle: t.bodyStrong,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          elevation: 0,
          shape: buttonShape,
          padding: buttonPadding,
          minimumSize: minButton,
          textStyle: t.bodyStrong,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          side: BorderSide(color: c.hairline),
          shape: buttonShape,
          padding: buttonPadding,
          minimumSize: minButton,
          textStyle: t.bodyStrong,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          shape: buttonShape,
          padding: buttonPadding,
          minimumSize: minButton,
          textStyle: t.label,
        ),
      ),
      iconTheme: IconThemeData(color: c.ink, size: 24),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.surfaceAlt,
        side: BorderSide(color: c.hairline),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chipAll),
        labelStyle: t.label,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
        showDragHandle: true,
        dragHandleColor: c.hairline,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
        titleTextStyle: t.heading,
        contentTextStyle: t.body,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: t.label.copyWith(color: c.background),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonAll),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.surfaceAlt,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => t.caption.copyWith(
            color: s.contains(WidgetState.selected) ? c.primary : c.inkMuted,
            fontWeight:
                s.contains(WidgetState.selected)
                    ? FontWeight.w600
                    : FontWeight.w400,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.inkMuted,
        textColor: c.ink,
        titleTextStyle: t.body,
        subtitleTextStyle: t.caption.copyWith(color: c.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
        minVerticalPadding: AppSpace.s12,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceAlt,
        ),
        trackOutlineColor: WidgetStatePropertyAll(c.hairline),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceAlt,
        circularTrackColor: c.surfaceAlt,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadius.buttonAll,
          borderSide: BorderSide(color: c.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonAll,
          borderSide: BorderSide(color: c.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonAll,
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
        labelStyle: t.label.copyWith(color: c.inkMuted),
        hintStyle: t.body.copyWith(color: c.inkMuted),
      ),
    );
  }
}

/// Short access to the tokens: `context.colors.primary`, `context.text.body`.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppTextStyles get text => Theme.of(this).extension<AppTextStyles>()!;
}
