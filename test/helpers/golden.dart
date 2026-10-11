import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

/// One golden variant: language × palette.
class GoldenVariant {
  const GoldenVariant(this.arabic, this.palette);

  final bool arabic;
  final AppPalette palette;

  String get name => '${arabic ? 'ar' : 'en'}_${palette.name}';
  Locale get locale => Locale(arabic ? 'ar' : 'en');

  /// Picks the sample text for this language.
  String t(String ar, String en) => arabic ? ar : en;
}

/// ar/en × light/dark (PLAN 1, 3.7).
const goldenVariants = [
  GoldenVariant(true, AppPalette.paper),
  GoldenVariant(true, AppPalette.night),
  GoldenVariant(false, AppPalette.paper),
  GoldenVariant(false, AppPalette.night),
];

/// Wraps [child] in the app theme and locale of [v].
Widget themed(GoldenVariant v, Widget child, {double textScale = 1}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(v.palette, arabic: v.arabic),
    locale: v.locale,
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: Scaffold(body: child),
    ),
  );
}

/// Pumps [build] for every variant and compares it with
/// `goldens/<name>/<variant>.png` next to the calling test.
///
/// [textScale] 1.3 checks PLAN 4.8 (dynamic text up to 130 %).
void goldenTest(
  String name,
  Widget Function(GoldenVariant v) build, {
  Size size = const Size(400, 600),
  List<GoldenVariant> variants = goldenVariants,
  double textScale = 1,
  bool settle = true,
}) {
  for (final v in variants) {
    final suffix = textScale == 1 ? '' : '_x$textScale';
    testWidgets('$name [${v.name}$suffix]', (tester) async {
      await tester.binding.setSurfaceSize(size);
      tester.view.devicePixelRatio = 1;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(themed(v, build(v), textScale: textScale));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/$name/${v.name}$suffix.png'),
      );
    });
  }
}

/// Lays out specimens in a padded column.
class Specimen extends StatelessWidget {
  const Specimen({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in children)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s16),
              child: c,
            ),
        ],
      ),
    );
  }
}
