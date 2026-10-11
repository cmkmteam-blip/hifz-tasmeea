import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/brand/brand_mark.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../../test/helpers/fonts.dart';

/// Writes every launcher, splash and store icon PNG from [BrandMarkPainter]
/// (PLAN 3.9). After the human picks a variant:
///
///   flutter test tool/brand/render_android_test.dart
///
/// Renders [kBrandVariant] unless overridden, e.g.
/// `--dart-define=BRAND_VARIANT=seal` (outline = A, solid = B, seal = C).
const _variantName = String.fromEnvironment('BRAND_VARIANT');

const _res = 'android/app/src/main/res';

/// Density buckets and their scale relative to mdpi.
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

Future<void> _png(String path, int w, int h, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void _mark(
  Canvas canvas,
  double size,
  BrandVariant v, {
  BrandLayer layer = BrandLayer.full,
  AppColors colors = AppColors.paper,
  Color? mono,
  double markScale = 1,
}) {
  BrandMarkPainter(
    variant: v,
    layer: layer,
    colors: colors,
    monochromeColor: mono,
    markScale: markScale,
  ).paint(canvas, Size.square(size));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  test('render Android launcher, splash and store icons', () async {
    final v =
        _variantName.isEmpty
            ? kBrandVariant
            : BrandVariant.values.byName(_variantName);

    for (final d in _densities.entries) {
      final dir = '$_res/mipmap-${d.key}';
      final layer = (108 * d.value).round();
      final legacy = (48 * d.value).round();

      // Adaptive icon layers (API 26+), themed icon (API 33+).
      await _png(
        '$dir/ic_launcher_foreground.png',
        layer,
        layer,
        (c) => _mark(c, layer.toDouble(), v, layer: BrandLayer.foreground),
      );
      await _png(
        '$dir/ic_launcher_background.png',
        layer,
        layer,
        (c) => _mark(c, layer.toDouble(), v, layer: BrandLayer.background),
      );
      await _png(
        '$dir/ic_launcher_monochrome.png',
        layer,
        layer,
        (c) => _mark(
          c,
          layer.toDouble(),
          v,
          layer: BrandLayer.monochrome,
          mono: Colors.white,
        ),
      );

      // Notification small icon (M7): the monochrome mark, white on
      // transparent, filling the 24 dp status-bar square.
      final stat = (24 * d.value).round();
      await _png('$_res/drawable-${d.key}/ic_stat_hifz.png', stat, stat, (c) {
        final s = stat.toDouble();
        c.translate(-s * 0.16, -s * 0.16);
        _mark(c, s * 1.32, v, layer: BrandLayer.monochrome, mono: Colors.white);
      });

      // Legacy icons (API 24–25): the full mark cropped to the inner 72 of
      // the 108 grid, as a rounded square and as a circle.
      for (final round in [false, true]) {
        await _png(
          '$dir/ic_launcher${round ? '_round' : ''}.png',
          legacy,
          legacy,
          (c) {
            final s = legacy.toDouble();
            final shape =
                round
                    ? (Path()..addOval(Rect.fromLTWH(0, 0, s, s)))
                    : (Path()..addRRect(
                      RRect.fromRectAndRadius(
                        Rect.fromLTWH(s * 0.04, s * 0.04, s * 0.92, s * 0.92),
                        Radius.circular(s * 0.2),
                      ),
                    ));
            c.clipPath(shape);
            // Crop to the mark: scale 1.32 around the center, leaving a margin
            // outside the gold ring.
            c.translate(s / 2, s / 2);
            c.scale(1.32);
            c.translate(-s / 2, -s / 2);
            _mark(c, s, v);
          },
        );
      }
    }

    // Android 12+ splash icon. Without a field: 288 dp canvas, mark inside
    // the 192 dp circle. With a field (B): 240 dp canvas inside a 160 dp
    // circle filled with windowSplashScreenIconBackgroundColor (green), so
    // the mark keeps its own colors in light and dark.
    // Rendered once at xxxhdpi; Android scales it down.
    final splash = (v.hasField ? 240 : 288) * 4;
    for (final night in [false, true]) {
      await _png(
        '$_res/drawable${night ? '-night' : ''}-xxxhdpi/splash_icon.png',
        splash,
        splash,
        (c) => _mark(
          c,
          splash.toDouble(),
          v,
          layer: BrandLayer.foreground,
          colors: v.hasField || !night ? AppColors.paper : AppColors.night,
          markScale: v.hasField ? 0.9 : 0.95,
        ),
      );
    }

    // Splash before Android 12: the full icon in a 160 dp disc.
    const legacySplash = 160 * 4;
    await _png(
      '$_res/drawable-xxxhdpi/splash_legacy.png',
      legacySplash,
      legacySplash,
      (c) {
        const s = legacySplash * 1.0;
        c.clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, s, s)));
        // Scale 1.32: the mark and its gold ring fill the disc with a margin.
        c.translate(s / 2, s / 2);
        c.scale(1.32);
        c.translate(-s / 2, -s / 2);
        _mark(c, s, v);
      },
    );

    // Splash branding image (200×80 dp): the app name in the display font.
    for (final arabic in [false, true]) {
      for (final night in [false, true]) {
        final colors = night ? AppColors.night : AppColors.paper;
        final style = AppTextStyles.build(ink: colors.inkMuted, arabic: arabic);
        final text = TextPainter(
          text: TextSpan(
            text: arabic ? 'الحفظ والتسميع الذكي' : 'AI Hifz & Tasmeea',
            style: (arabic ? style.title : style.heading).copyWith(
              color: colors.inkMuted,
              fontSize: arabic ? 26 * 4 : 20 * 4,
              height: 1.4,
            ),
          ),
          textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          textAlign: TextAlign.center,
          maxLines: 1,
        )..layout(maxWidth: 200 * 4);
        final q = [if (arabic) 'ar', if (night) 'night', 'xxxhdpi'].join('-');
        await _png('$_res/drawable-$q/splash_branding.png', 200 * 4, 80 * 4, (
          c,
        ) {
          text.paint(
            c,
            Offset((200 * 4 - text.width) / 2, (80 * 4 - text.height) / 2),
          );
        });
      }
    }

    // Google Play store icon, 512 px, full square (Play applies the mask).
    await _png('store/icon-512.png', 512, 512, (c) => _mark(c, 512, v));
  });
}
