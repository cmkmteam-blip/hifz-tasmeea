import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/brand/brand_mark.dart';
import 'package:quran_memorization_helper/ui/ornament/ornaments.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../../test/helpers/fonts.dart';

/// Google Play feature graphic, 1024×500 (PLAN 3.9), Arabic and English:
///
///   flutter test tool/brand/feature_graphic_test.dart --update-goldens
///
/// Output: store/feature-graphic-ar.png, store/feature-graphic-en.png.
void main() {
  setUpAll(loadAppFonts);

  for (final arabic in [true, false]) {
    testWidgets('feature graphic ${arabic ? 'ar' : 'en'}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 500));
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(AppPalette.paper, arabic: arabic),
          home: Directionality(
            textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            child: const _FeatureGraphic(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(_FeatureGraphic),
        matchesGoldenFile(
          '../../store/feature-graphic-${arabic ? 'ar' : 'en'}.png',
        ),
      );
    });
  }
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final arabic = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: c.background,
      child: Stack(
        children: [
          // Large faint rosette behind the mark, bleeding off the edge;
          // never behind the text.
          const PositionedDirectional(
            start: -170,
            top: -90,
            child: Ornament(size: 680, opacity: OrnamentOpacity.strong),
          ),
          const Positioned(
            left: 48,
            right: 48,
            top: 28,
            child: OrnamentStrip(height: 14, opacity: 0.55),
          ),
          const Positioned(
            left: 48,
            right: 48,
            bottom: 28,
            child: OrnamentStrip(height: 14, opacity: 0.55),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 88, end: 64),
            child: Row(
              children: [
                // The chosen icon as on a home screen (B carries its own
                // green field).
                SizedBox.square(
                  dimension: 260,
                  child:
                      kBrandVariant.hasField
                          ? ClipRSuperellipse(
                            borderRadius: BorderRadius.circular(64),
                            child: const BrandMark(
                              size: 260,
                              layer: BrandLayer.full,
                            ),
                          )
                          : const BrandMark(
                            size: 260,
                            layer: BrandLayer.foreground,
                          ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        arabic ? 'الحفظ والتسميع الذكي' : 'AI Hifz & Tasmeea',
                        style: t.display.copyWith(
                          fontSize: arabic ? 64 : 54,
                          height: arabic ? 1.5 : 1.15,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        arabic
                            ? 'مراجعة يومية هادئة، وتسميع على هاتفك دون إنترنت'
                            : 'Calm daily review. Recite to your phone, offline.',
                        style: t.title.copyWith(
                          fontFamily: AppFonts.ui,
                          fontWeight: FontWeight.w400,
                          fontSize: 26,
                          height: 1.5,
                          color: c.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
