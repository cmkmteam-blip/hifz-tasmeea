// Design QA screenshots (PLAN 4.9): every screen, ar/en × light/dark, on a
// 6.1" and a small 5" phone, written to design/screens/.
//
//   flutter test test/screens --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/pages/main_page.dart';
import 'package:quran_memorization_helper/review/interim_plan.dart';
import 'package:quran_memorization_helper/screens/more/more_screen.dart';
import 'package:quran_memorization_helper/screens/onboarding/memorized_selector.dart';
import 'package:quran_memorization_helper/screens/onboarding/onboarding_flow.dart';
import 'package:quran_memorization_helper/screens/settings/settings_screen.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';

import '../helpers/fonts.dart';

/// Sunday 11 October 2026, 08:30.
final _now = DateTime(2026, 10, 11, 8, 30);

class _Device {
  const _Device(this.name, this.size);
  final String name;
  final Size size;
}

const _devices = [
  _Device('6.1in', Size(393, 852)),
  _Device('5in', Size(360, 640)),
];

class _FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  static final Directory dir = Directory.systemTemp.createTempSync(
    'qmh_shots_',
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

/// A user who knows juz 1, 2 and 30, reviews 20 min a day and is learning
/// Surah Al-Mulk.
void _seedUser({bool arabic = true}) {
  Settings.instance.initFromJson({
    'mushaf': Mushaf.Uthmani15Line.index,
    'onboardingDone': true,
    'language': arabic ? 'ar' : 'en',
    'dailyMinutes': 20,
    'learningNew': true,
    'newPosition': 561,
    'newLinesPerDay': 5,
  });
  Settings.instance.memorizedPages = MemorizedPages.forJuz([
    0,
    1,
    29,
  ], Mushaf.Uthmani15Line);
  InterimReviewStore.instance.reset();
}

typedef _ScreenBuilder = Widget Function();

void _shot(
  String name,
  _ScreenBuilder build, {
  void Function()? seed,
  Future<void> Function(WidgetTester t)? after,
  bool settle = true,
  int tab = AppState.tabToday,
}) {
  for (final arabic in [true, false]) {
    for (final palette in [AppPalette.paper, AppPalette.night]) {
      for (final d in _devices) {
        final variant =
            '${arabic ? 'ar' : 'en'}_${palette == AppPalette.paper ? 'light' : 'dark'}_${d.name}';
        testWidgets('$name [$variant]', (tester) async {
          (seed ?? _seedUser)();
          Settings.instance.language = arabic ? 'ar' : 'en';
          await tester.binding.setSurfaceSize(d.size);
          tester.view.devicePixelRatio = 1;
          addTearDown(() => tester.binding.setSurfaceSize(null));
          AppState.clock = () => _now;
          final state = AppState()..tab = tab;
          await tester.runAsync(() => state.loaded);
          await tester.pumpWidget(
            AppScope(
              state: state,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: Locale(arabic ? 'ar' : 'en'),
                supportedLocales: L10n.supportedLocales,
                localizationsDelegates: const [
                  L10n.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: AppTheme.build(palette, arabic: arabic),
                home: build(),
              ),
            ),
          );
          // Data loaded in real async zones delivers its callbacks on the
          // real event loop; let it run before pumping frames.
          for (var i = 0; i < 3; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 30)),
            );
            await tester.pump();
          }
          if (after != null) await after(tester);
          if (settle) {
            await tester.pumpAndSettle();
          } else {
            for (var i = 0; i < 10; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('../../design/screens/$name/$variant.png'),
          );
          // Settings saves are debounced by a timer; don't leave it pending.
          Settings.instance.timer?.cancel();
        });
      }
    }
  }
}

void main() {
  setUpAll(() async {
    PathProviderPlatform.instance = _FakePath();
    _fakeWakelock();
    await loadAppFonts();
  });

  // Onboarding (PLAN 4.3)
  void freshUser() {
    Settings.instance.initFromJson({});
    InterimReviewStore.instance.reset();
  }

  _shot(
    'onboarding_1_welcome',
    () => OnboardingFlow(onFinished: () {}),
    seed: freshUser,
  );
  _shot(
    'onboarding_2_memorized',
    () => OnboardingFlow(onFinished: () {}, initialStep: 1),
    seed: () {
      freshUser();
      Settings.instance.memorizedPages = MemorizedPages.forJuz([
        0,
        1,
        28,
        29,
      ], Mushaf.Uthmani15Line);
    },
  );
  _shot(
    'onboarding_3_time',
    () => OnboardingFlow(onFinished: () {}, initialStep: 2),
    seed: freshUser,
  );
  _shot(
    'onboarding_4_new',
    () => OnboardingFlow(onFinished: () {}, initialStep: 3),
    seed: () {
      freshUser();
      Settings.instance.learningNew = true;
      Settings.instance.newPosition = 561;
    },
  );
  _shot(
    'onboarding_5_ready',
    () => OnboardingFlow(onFinished: () {}, initialSummary: true),
    seed: () {
      _seedUser();
    },
  );

  // Today (PLAN 4.4)
  _shot('today', () => const HomeShell());
  _shot(
    'today_done',
    () => const HomeShell(),
    seed: () {
      _seedUser();
      final s = Settings.instance;
      final plan = InterimReviewStore.instance.today(
        now: _now,
        memorized: s.memorizedPages,
        dailyMinutes: s.dailyMinutes,
      );
      for (final p in plan.pages) {
        InterimReviewStore.instance.markDone(p, _now);
      }
    },
  );
  _shot(
    'today_empty',
    () => const HomeShell(),
    seed: () {
      _seedUser();
      Settings.instance.memorizedPages = const [];
      Settings.instance.learningNew = false;
    },
  );

  _shot('progress', () => const HomeShell(), tab: AppState.tabProgress);
  _shot('more', () => const HomeShell(), tab: AppState.tabMore);
  _shot('settings', () => const SettingsScreen());
  _shot('about', () => const AboutScreen());
  // Data section (M3): backup and restore.
  _shot(
    'settings_data',
    () => const SettingsScreen(),
    after: (t) async {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await t.pump();
    },
  );
  _shot(
    'restore_confirm',
    () => Builder(
      builder: (context) {
        final l = L10n.of(context);
        return Scaffold(
          body: AppDialog(
            title: l.setRestoreConfirmTitle,
            message: l.setRestoreConfirmBody,
            confirmLabel: l.setRestoreConfirm,
            cancelLabel: l.cancel,
            destructive: true,
          ),
        );
      },
    ),
  );

  // Mushaf (PLAN 4.5), chrome visible.
  _shot(
    'mushaf',
    () => Builder(
      builder: (context) {
        final app = AppScope.read(context);
        return MainPage(model: app.model, loaded: app.loaded);
      },
    ),
    seed: () {
      _seedUser();
      Settings.instance.initFromJson({
        ...Settings.instance.toJson(),
        'currentReadingPage': 1,
      });
    },
    settle: false,
  );
}
