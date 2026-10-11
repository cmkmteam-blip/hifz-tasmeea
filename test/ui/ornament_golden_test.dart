import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/ornament/ornaments.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../helpers/fonts.dart';
import '../helpers/golden.dart';

void main() {
  setUpAll(loadAppFonts);

  // Full opacity so the geometry can be reviewed; real use is 4–8 %.
  goldenTest(
    'ornaments',
    (v) => Builder(
      builder:
          (context) => Specimen(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Ornament(kind: OrnamentKind.star, size: 120, opacity: 1),
                  Ornament(kind: OrnamentKind.rosette, size: 160, opacity: 1),
                ],
              ),
              const OrnamentStrip(height: 14, opacity: 1),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.cardAll,
                  border: Border.all(color: context.colors.hairline),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    const PositionedDirectional(
                      end: -50,
                      top: -50,
                      child: Ornament(
                        size: 220,
                        opacity: OrnamentOpacity.strong,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpace.s20),
                      child: Text(
                        v.t('في الاستعمال: 8 ٪', 'In use: 8 %'),
                        style: context.text.heading,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
    ),
    size: const Size(400, 520),
  );
}
