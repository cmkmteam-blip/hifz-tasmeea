import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// Lets real file and asset reads finish (they run outside the fake clock).
Future<void> _until(
  WidgetTester tester,
  Finder finder, {
  Duration limit = const Duration(seconds: 60),
}) async {
  final end = DateTime.now().add(limit);
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(end)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('tasmee_screen_'));
  tearDown(() => root.deleteSync(recursive: true));

  testWidgets('an installed model opens straight to the checker, in Arabic and English', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final name in ['model.q8.sherpa.onnx', 'tokens.txt', 'LICENSE-NPL-1.1.txt']) {
      File('${root.path}/$name').writeAsStringSync('x');
    }
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await tester.pumpWidget(
        _app(TasmeeScreen(key: ValueKey(locale), modelRoot: root), locale),
      );
      final l = await tester.runAsync(() async => L10n.delegate.load(locale));
      await _until(tester, find.text(l!.tasmeeRecord));
      expect(find.text(l.tasmeeRecord), findsOneWidget, reason: locale.languageCode);
      // The manual import button is not offered in this build.
      expect(find.text(l.tasmeeImportModel), findsNothing);
    }
  });
}
