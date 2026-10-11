import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/brand/brand_mark.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../../test/helpers/fonts.dart';

/// Renders the three app-icon variants for the human to choose from
/// (PLAN 3.9, manual step 4) into design/brand/icon_variants.png.
///
///   flutter test tool/brand/icon_variants_test.dart --update-goldens
void main() {
  setUpAll(loadAppFonts);

  testWidgets('icon variants sheet', (tester) async {
    const c = AppColors.paper;
    const n = AppColors.night;
    const names = {
      BrandVariant.outline: 'A · Outline',
      BrandVariant.solid: 'B · Solid',
      BrandVariant.seal: 'C · Seal',
    };

    Widget icon(
      BrandVariant v,
      ShapeBorder shape, {
      BrandLayer layer = BrandLayer.full,
      Color? mono,
      Color? bg,
    }) {
      return Container(
        width: 120,
        height: 120,
        decoration: ShapeDecoration(shape: shape, color: bg),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: BrandMarkPainter(
            variant: v,
            layer: layer,
            monochromeColor: mono,
          ),
        ),
      );
    }

    final circle = const CircleBorder();
    final squircle = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(38),
    );

    await tester.binding.setSurfaceSize(const Size(1000, 860));
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: c.background,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Hifz & Tasmeea · app icon variants',
                  style: AppTextStyles.build(ink: c.ink, arabic: false).heading,
                ),
                const SizedBox(height: 4),
                Text(
                  'Each row: circle mask · rounded mask · large · themed icon (Android 13) · on a dark home screen',
                  style: AppTextStyles.build(
                    ink: c.inkMuted,
                    arabic: false,
                  ).caption.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: 24),
                for (final v in BrandVariant.values) ...[
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          names[v]!,
                          style:
                              AppTextStyles.build(
                                ink: c.ink,
                                arabic: false,
                              ).bodyStrong,
                        ),
                      ),
                      icon(v, circle),
                      const SizedBox(width: 24),
                      icon(v, squircle),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(44),
                          child: CustomPaint(
                            painter: BrandMarkPainter(variant: v),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      icon(
                        v,
                        circle,
                        layer: BrandLayer.monochrome,
                        mono: const Color(0xFF2C3A35),
                        bg: const Color(0xFFDDE6E1),
                      ),
                      const SizedBox(width: 24),
                      Container(
                        width: 140,
                        height: 140,
                        color: n.background,
                        alignment: Alignment.center,
                        child: icon(v, circle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('../../design/brand/icon_variants.png'),
    );
  });
}
