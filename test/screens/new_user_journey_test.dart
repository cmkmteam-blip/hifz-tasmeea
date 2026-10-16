import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';

class _FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  static final Directory dir = Directory.systemTemp.createTempSync(
    'qmh_journey_',
  );

  @override
  Future<String> getApplicationDocumentsPath() async => dir.path;
}

void _fakeWakelock() {
  const prefix =
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi';
  const codec = StandardMessageCodec();
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMessageHandler(
    '$prefix.toggle',
    (_) async => codec.encodeMessage(<Object?>[null]),
  );
  m.setMockMessageHandler(
    '$prefix.isEnabled',
    (_) async => codec.encodeMessage(<Object?>[false]),
  );
}

/// Lets data loaded in real async zones reach the widgets.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// A new user who has started memorizing but has no review yet: the Today
/// tab says so, and marking today's portion asks first.
void main() {
  setUpAll(() {
    PathProviderPlatform.instance = _FakePath();
    _fakeWakelock();
  });

  testWidgets('new user: no review yet, and marking a portion asks first', (
    tester,
  ) async {
    await tester.runAsync(() => HifzStore.instance.close());
    await tester.runAsync(() async {
      Settings.instance.initFromJson({
        'mushaf': Mushaf.Uthmani15Line.index,
        'onboardingDone': true,
        'language': 'en',
        'learningNew': true,
        'newPosition': 0,
        'newLinesPerDay': 5,
      });
      Settings.instance.memorizedPages = const [];
      ReviewStore.instance.reset();
    });
    await tester.binding.setSurfaceSize(const Size(400, 900));
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final state = AppState()..tab = AppState.tabToday;
    await tester.runAsync(() => state.loaded);
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: L10n.supportedLocales,
          localizationsDelegates: const [
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.build(AppPalette.paper, arabic: false),
          home: const HomeShell(),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('No review yet'), findsOneWidget);
    expect(find.text("Today's review is done"), findsNothing);

    await tester.tap(find.text('Record memorization'));
    await _settle(tester);
    expect(find.text("Did you memorize today's portion?"), findsOneWidget);

    await tester.tap(find.text('Not yet'));
    await _settle(tester);
    expect(find.text("Did you memorize today's portion?"), findsNothing);
    // Nothing was recorded: the portion is still open.
    expect(find.text('Record memorization'), findsOneWidget);
  });
}
