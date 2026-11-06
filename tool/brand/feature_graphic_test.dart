import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/brand/brand_mark.dart';
import 'package:quran_memorization_helper/ui/ornament/ornaments.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../../test/helpers/fonts.dart';

/// Google Play feature graphic, 1024×500 (PLAN 3.9), Arabic and English:
/// the promise on one side, two phones with real app screens on the other.
///
///   STORE_RAW=1 flutter test tool/store_shots --plain-name "mushaf [ar]"
///   (and "today [ar]", "mushaf [en]", "today [en]": the phone screens)
///   flutter test tool/brand/feature_graphic_test.dart --update-goldens
///
/// Output: store/feature-graphic-ar.png, store/feature-graphic-en.png.
void main() {
  setUpAll(loadAppFonts);

  for (final arabic in [true, false]) {
    final lang = arabic ? 'ar' : 'en';
    testWidgets('feature graphic $lang', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 500));
      tester.view.devicePixelRatio = 1;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final screens = [
        for (final name in ['today', 'mushaf'])
          MemoryImage(
            File('store/screens_raw/$lang/$name.png').readAsBytesSync(),
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(AppPalette.paper, arabic: arabic),
          home: Directionality(
            textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            child: _FeatureGraphic(back: screens[0], front: screens[1]),
          ),
        ),
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byType(_FeatureGraphic));
        for (final s in screens) {
          await precacheImage(s, context);
        }
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(_FeatureGraphic),
        matchesGoldenFile('../../store/feature-graphic-$lang.png'),
      );
    });
  }
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.back, required this.front});

  final ImageProvider back;
  final ImageProvider front;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final arabic = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: c.background,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // A deep green field behind the phones, a faint rosette in it.
          PositionedDirectional(
            end: -120,
            top: -140,
            child: Container(
              width: 560,
              height: 780,
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const PositionedDirectional(
            end: 40,
            top: -60,
            child: Ornament(size: 420, opacity: OrnamentOpacity.strong),
          ),
          // The phones bleed off the bottom edge, as if held up to the eye.
          PositionedDirectional(
            end: 36,
            top: 92,
            child: Transform.rotate(
              angle: arabic ? -0.07 : 0.07,
              child: _Phone(image: back, width: 210),
            ),
          ),
          PositionedDirectional(
            end: 210,
            top: 44,
            child: _Phone(image: front, width: 236),
          ),
          // The promise.
          PositionedDirectional(
            start: 64,
            top: 0,
            bottom: 0,
            width: 470,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRSuperellipse(
                      borderRadius: BorderRadius.circular(14),
                      child: const BrandMark(size: 56, layer: BrandLayer.full),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'AI Hifz & Tasmeea',
                      style: t.title.copyWith(
                        fontFamily: AppFonts.ui,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  arabic
                      ? 'احفظ القرآن\nوثبّته كل يوم'
                      : 'Memorize the Quran.\nKeep it every day.',
                  style: t.display.copyWith(
                    fontSize: arabic ? 58 : 46,
                    height: arabic ? 1.45 : 1.15,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 96,
                  child: OrnamentStrip(height: 10, color: c.accent),
                ),
                const SizedBox(height: 18),
                Text(
                  arabic
                      ? 'مراجعة يومية هادئة، وتسميع على هاتفك دون إنترنت،\nمن مصحف المدينة كما تعرفه'
                      : 'Calm daily review. Recite to your phone, offline,\nfrom the Madinah mushaf.',
                  style: t.title.copyWith(
                    fontFamily: AppFonts.ui,
                    fontWeight: FontWeight.w400,
                    fontSize: 19,
                    height: 1.6,
                    color: c.inkMuted,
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

/// A plain dark-bezelled phone showing [image].
class _Phone extends StatelessWidget {
  const _Phone({required this.image, required this.width});

  final ImageProvider image;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2421),
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: Image(
          image: image,
          width: width - 14,
          fit: BoxFit.fitWidth,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
