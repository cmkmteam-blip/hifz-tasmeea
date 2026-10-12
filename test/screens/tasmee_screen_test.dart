import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/screens/tasmee/tasmee_screen.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

Widget _app(Widget home, Locale locale) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.build(AppPalette.paper, arabic: locale.languageCode == 'ar'),
  locale: locale,
  supportedLocales: L10n.supportedLocales,
  localizationsDelegates: const [
    L10n.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: home,
);

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('tasmee_screen_'));
  tearDown(() => root.deleteSync(recursive: true));

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('without the model, the screen asks for it [${locale.languageCode}]', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _app(TasmeeScreen(modelRoot: Directory('${root.path}/absent')), locale),
      );
      final l = await tester.runAsync(() async => L10n.delegate.load(locale));
      // Real file and asset reads happen outside the fake clock: wait for them.
      for (var i = 0; i < 1000 && find.text(l!.tasmeeNotInstalledTitle).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump();
      }
      expect(find.text(l!.tasmeeNotInstalledTitle), findsOneWidget);
      expect(find.text(l.tasmeeImportModel), findsOneWidget);
      expect(find.text(l.tasmeeIntro), findsOneWidget);
    });
  }
}
