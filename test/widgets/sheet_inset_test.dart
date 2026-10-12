import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';
import 'package:quran_memorization_helper/widgets/mistake_type_sheet.dart';

void main() {
  testWidgets('the last mistake type stays above the Android navigation bar', (
    tester,
  ) async {
    const navBar = 48.0;
    await tester.binding.setSurfaceSize(const Size(400, 800));
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: navBar);
    tester.view.padding = const FakeViewPadding(bottom: navBar);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: const [
          L10n.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.build(AppPalette.paper, arabic: true),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: MistakeTypeSheet(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final lastLabel = tester.getRect(find.text('زيادة'));
    final lastHint = tester.getRect(find.textContaining('متموّج'));
    final limit = 800 - navBar;
    expect(lastLabel.bottom, lessThanOrEqualTo(limit));
    expect(lastHint.bottom, lessThanOrEqualTo(limit));
  });
}
