import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/app/languages.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/screens/halaqa/halaqa_screen.dart';
import 'package:quran_memorization_helper/screens/onboarding/memorized_selector.dart';
import 'package:quran_memorization_helper/screens/onboarding/onboarding_flow.dart';
import 'package:quran_memorization_helper/screens/settings/settings_screen.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

import '../helpers/fonts.dart';

class _FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  static final Directory dir = Directory.systemTemp.createTempSync('qmh_l10n_');
  @override
  Future<String> getApplicationDocumentsPath() async => dir.path;
}

void main() {
  setUpAll(() async {
    PathProviderPlatform.instance = _FakePath();
    const prefix =
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi';
    const codec = StandardMessageCodec();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final c in ['toggle', 'isEnabled']) {
      m.setMockMessageHandler(
        '$prefix.$c',
        (_) async =>
            codec.encodeMessage(<Object?>[c == 'toggle' ? null : false]),
      );
    }
    await loadAppFonts();
  });

  test('every language is a supported locale', () {
    expect(L10n.supportedLocales.map((l) => l.languageCode).toSet(), {
      for (final l in appLanguageList) l.code,
    });
    expect(appLanguages, [for (final l in appLanguageList) l.code]);
  });

  for (final lang in appLanguageList) {
    for (final (name, build, tab) in <(String, Widget Function(), int)>[
      ('today', () => const HomeShell(), AppState.tabToday),
      ('progress', () => const HomeShell(), AppState.tabProgress),
      ('more', () => const HomeShell(), AppState.tabMore),
      ('settings', () => const SettingsScreen(), AppState.tabToday),
      ('halaqa', () => const HalaqaScreen(), AppState.tabToday),
      (
        'onboarding',
        () => OnboardingFlow(onFinished: () {}),
        AppState.tabToday,
      ),
    ]) {
      testWidgets('${lang.code}: $name builds without errors', (t) async {
        Settings.instance.initFromJson({
          'mushaf': Mushaf.Uthmani15Line.index,
          'onboardingDone': true,
          'language': lang.code,
        });
        Settings.instance.memorizedPages = MemorizedPages.forJuz([
          0,
          29,
        ], Mushaf.Uthmani15Line);
        ReviewStore.instance.reset();
        await t.binding.setSurfaceSize(const Size(360, 640));
        t.view.devicePixelRatio = 1;
        addTearDown(() => t.binding.setSurfaceSize(null));
        AppState.clock = () => DateTime(2026, 10, 11, 8, 30);
        final state = AppState()..tab = tab;
        await t.runAsync(() => state.loaded);
        await t.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: Locale(lang.code),
              supportedLocales: L10n.supportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              theme: AppTheme.build(
                AppPalette.paper,
                arabic: lang.arabicScript,
              ),
              home: build(),
            ),
          ),
        );
        for (var i = 0; i < 3; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump();
        }
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
        final dir = Directionality.of(t.element(find.byType(Scaffold).first));
        expect(dir, lang.rtl ? TextDirection.rtl : TextDirection.ltr);
        // Design QA for the new languages (M13): design/screens/l10n/.
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../../design/screens/l10n/${lang.code}_$name.png'),
        );
        Settings.instance.timer?.cancel();
      });
    }
  }
}
