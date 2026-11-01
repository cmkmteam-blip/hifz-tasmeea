// Design QA screenshots (PLAN 4.9): every screen, ar/en × light/dark, on a
// 6.1" and a small 5" phone, written to design/screens/.
//
//   flutter test test/screens --update-goldens
import 'dart:async';
import 'dart:math';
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
import 'package:quran_memorization_helper/data/database.dart'
    show MistakeType, uidRandomForTest;
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/halaqa/halaqa.dart';
import 'package:quran_memorization_helper/review/review_context.dart';
import 'package:quran_memorization_helper/screens/halaqa/halaqa_screen.dart';
import 'package:quran_memorization_helper/screens/halaqa/peer_screen.dart';
import 'package:quran_memorization_helper/screens/halaqa/report_screen.dart';
import 'package:quran_memorization_helper/screens/halaqa/student_screen.dart';
import 'package:quran_memorization_helper/mutashabihat/drills.dart';
import 'package:quran_memorization_helper/mutashabihat/groups.dart';
import 'package:quran_memorization_helper/mutashabihat/word_diff.dart';
import 'package:quran_memorization_helper/review/recall.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/drill_view.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/group_sheet.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/mutashabihat_screen.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/verse_card.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/widgets/mistake_type_sheet.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';
import 'package:quran_memorization_helper/review/session_builder.dart';
import 'package:quran_memorization_helper/quran_data/ayat.dart';
import 'package:quran_memorization_helper/screens/more/more_screen.dart';
import 'package:quran_memorization_helper/screens/onboarding/memorized_selector.dart';
import 'package:quran_memorization_helper/screens/onboarding/onboarding_flow.dart';
import 'package:quran_memorization_helper/screens/review/review_session_screen.dart';
import 'package:quran_memorization_helper/screens/review/surah_test_screen.dart';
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
  ReviewStore.instance.reset();
}

typedef _ScreenBuilder = Widget Function();

void _shot(
  String name,
  _ScreenBuilder build, {
  FutureOr<void> Function()? seed,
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
          // No storage unless a scene opens it.
          await tester.runAsync(() => HifzStore.instance.close());
          await tester.runAsync(() async => (seed ?? _seedUser)());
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
    ReviewStore.instance.reset();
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
    seed: () async {
      _seedUser();
      final s = Settings.instance;
      final store = ReviewStore.instance;
      final session = store.today(
        now: _now,
        memorized: s.memorizedPages,
        dailyMinutes: s.dailyMinutes,
      );
      for (final i in session.items.whereType<PageItem>()) {
        await store.ratePage(i.page, ReviewRating.good, mistakes: 0, now: _now);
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

  _shot(
    'today_backlog',
    () => const HomeShell(),
    seed: () async {
      _seedUser();
      // Thirty pages last reviewed ten days ago: all due at once.
      final s = Settings.instance;
      for (final p in s.memorizedPages.take(30)) {
        await ReviewStore.instance.ratePage(
          p,
          ReviewRating.good,
          mistakes: 0,
          now: _now.subtract(const Duration(days: 10)),
        );
      }
    },
  );

  // Today's review (M4): the rating sheet, with and without mistakes.
  Future<void> openRating(WidgetTester t, {int marks = 0}) async {
    if (marks > 0) {
      final app = AppScope.read(t.element(find.byType(ReviewSessionScreen)));
      // Words of Al-Fatihah 1:2 and 1:3 (page 1).
      app.model.addAyahs([
        Ayat('', [for (var w = 0; w < marks; w++) w], ayahIdx: 1),
      ]);
      app.model.timer?.cancel();
    }
    await t.tap(find.byType(PrimaryButton));
    await t.pumpAndSettle();
  }

  _shot(
    'review_rate',
    () => const ReviewSessionScreen(items: [PageItem(0, PageReason.due)]),
    after: (t) => openRating(t),
  );
  _shot(
    'review_rate_capped',
    seed: () async {
      _seedUser();
      // Mistakes are counted from the database.
      await HifzStore.instance.openInMemory();
    },
    () => const ReviewSessionScreen(items: [PageItem(0, PageReason.due)]),
    after: (t) => openRating(t, marks: 2),
  );
  _shot(
    'review_weak_ayah',
    () => const ReviewSessionScreen(
      items: [WeakAyahItem(2, 255), PageItem(0, PageReason.due)],
    ),
    after: (t) async {
      await t.tap(find.byType(SecondaryButton));
      await t.pumpAndSettle();
    },
  );

  // Active-recall modes (M5) on the first page of Al-Baqarah.
  const baqarah = [PageItem(1, PageReason.due)];
  _shot(
    'review_mode_hide',
    () => const ReviewSessionScreen(items: baqarah),
    after: (t) async {
      for (var i = 0; i < 3; i++) {
        await t.tap(find.byType(SecondaryButton));
        await t.pump();
      }
    },
  );
  _shot(
    'review_mode_first_letter',
    () => const ReviewSessionScreen(
      items: baqarah,
      initialMode: RecallMode.firstLetter,
    ),
  );
  _shot(
    'review_mode_fill_gap',
    () => const ReviewSessionScreen(
      items: baqarah,
      initialMode: RecallMode.fillGap,
    ),
  );
  _shot(
    'review_mode_ayah_ending',
    () => const ReviewSessionScreen(
      items: baqarah,
      initialMode: RecallMode.ayahEnding,
    ),
  );
  _shot(
    'review_mode_first_word',
    () => const ReviewSessionScreen(
      items: baqarah,
      initialMode: RecallMode.firstWord,
    ),
  );
  // Surah test (PLAN 7.8): Al-Mulk is memorized (juz 29).
  _shot('surah_test_setup', () => const SurahTestScreen(initialSurah: 66));
  _shot(
    'surah_test_ayah',
    () => SurahTestScreen(
      initialSurah: 66,
      ayahs: [absoluteAyahOf(67, 3), absoluteAyahOf(67, 4)],
    ),
    after: (t) async {
      await t.tap(find.byType(SecondaryButton));
      await t.pumpAndSettle();
    },
  );
  _shot(
    'mistake_sheet',
    () => const Scaffold(
      body: Align(alignment: Alignment.bottomCenter, child: MistakeTypeSheet()),
    ),
  );

  // Similar verses (M6): the group of 2:3 (absolute ayah 9).
  MutGroup group9() =>
      MutashabihatIndex.cached!.byId(
        MutashabihatIndex.cached!.groupsOfAyah(9).first,
      )!;
  Widget drill(int round) => Builder(
    builder:
        (context) => AppScaffold(
          padded: false,
          body: MutDrillView(
            drill: DrillFactory(
              words: wordsOfSpan,
            ).build(group9(), round: round),
            onDone: (_, _) {},
          ),
        ),
  );
  _shot('mut_where', () => drill(0));
  _shot(
    'mut_where_wrong',
    () => drill(0),
    after: (t) async {
      final options = find.byType(AnswerOption);
      final drillState = t.widget<MutDrillView>(find.byType(MutDrillView));
      final shown = (drillState.drill as WhereDrill).shown;
      final opts = (drillState.drill as WhereDrill).options;
      await t.tap(options.at(opts.indexWhere((o) => o != shown)));
      await t.pumpAndSettle();
    },
  );
  _shot(
    'mut_difference',
    () => drill(1),
    after: (t) async {
      await t.tap(find.byType(SecondaryButton));
      await t.pumpAndSettle();
    },
  );
  _shot('mut_complete', () => drill(2));
  _shot(
    'mut_group_sheet',
    () => Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: MutGroupSheet(group: group9(), base: group9().members.first),
      ),
    ),
  );
  _shot('mut_hub', () => const MutashabihatScreen());

  _shot('progress', () => const HomeShell(), tab: AppState.tabProgress);
  // A month of use (M7): pages most days, some mistakes.
  _shot(
    'progress_active',
    () => const HomeShell(),
    tab: AppState.tabProgress,
    seed: () async {
      _seedUser();
      await HifzStore.instance.openInMemory();
      final s = Settings.instance;
      final pages = s.memorizedPages;
      var p = 0;
      for (var d = 29; d >= 0; d--) {
        if (d % 7 == 3) continue; // a rest day each week
        final day = _now.subtract(Duration(days: d));
        for (var i = 0; i < 4 + (d * 7) % 5; i++) {
          await ReviewStore.instance.ratePage(
            pages[p++ % pages.length],
            ReviewRating.good,
            mistakes: 0,
            now: day,
            durationMs: 150000,
          );
        }
      }
      for (final (d, ayah) in [
        (2, 261),
        (5, 261),
        (9, 261),
        (12, 8),
        (20, 8),
        (25, 40),
        (40, 300),
      ]) {
        await HifzStore.instance.addMistake(
          ayah,
          1,
          MistakeType.forgot,
          _now.subtract(Duration(days: d)),
        );
      }
    },
  );
  _shot(
    'progress_active_trends',
    () => const HomeShell(),
    tab: AppState.tabProgress,
    after: (t) async {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -1200));
      await t.pump();
    },
    seed: () async {
      _seedUser();
      await HifzStore.instance.openInMemory();
      final s = Settings.instance;
      final pages = s.memorizedPages;
      var p = 0;
      for (var d = 29; d >= 0; d--) {
        if (d % 7 == 3) continue; // a rest day each week
        final day = _now.subtract(Duration(days: d));
        for (var i = 0; i < 4 + (d * 7) % 5; i++) {
          await ReviewStore.instance.ratePage(
            pages[p++ % pages.length],
            ReviewRating.good,
            mistakes: 0,
            now: day,
            durationMs: 150000,
          );
        }
      }
      for (final (d, ayah) in [
        (2, 261),
        (5, 261),
        (9, 261),
        (12, 8),
        (20, 8),
        (25, 40),
        (40, 300),
      ]) {
        await HifzStore.instance.addMistake(
          ayah,
          1,
          MistakeType.forgot,
          _now.subtract(Duration(days: d)),
        );
      }
    },
  );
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
    // The King Fahd page fonts load on the real event loop.
    after: (t) async {
      // The page measures its lines against the window width.
      t.view.physicalSize = t.binding.renderView.size;
      addTearDown(t.view.resetPhysicalSize);
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
      await t.pump();
    },
    settle: false,
  );

  // Halaqa (M8). Three students on the teacher's phone.
  Future<void> halaqa() async {
    _seedUser();
    Settings.instance.teacherMode = true;
    // Same uids, so the same avatar colours, on every run.
    uidRandomForTest = Random(7);
    await HifzStore.instance.openInMemory();
    final h = Halaqa.instance..reset();
    final juz30 = MemorizedPages.forJuz([29], Mushaf.Uthmani15Line);
    final abdullah = await h.add('عبد الله', now: _now);
    await abdullah.setMemorized(juz30);
    final maryam = await h.add('مريم', now: _now);
    await maryam.setMemorized(
      MemorizedPages.forJuz([28, 29], Mushaf.Uthmani15Line),
    );
    await maryam.setNote('أحسنتِ في سورة الملك، راجعي أواخر سورة القلم.');
    await h.add('يوسف', now: _now);
    // A week of Maryam's reviews and a few mistakes.
    var p = 0;
    for (var d = 6; d >= 0; d--) {
      final day = _now.subtract(Duration(days: d, hours: 1));
      for (var i = 0; i < 3 + d % 3; i++) {
        await maryam.reviews.ratePage(
          maryam.memorized[p++ % maryam.memorized.length],
          ReviewRating.good,
          mistakes: 0,
          now: day,
          durationMs: 150000,
        );
      }
    }
    for (final (d, surah, ayah) in [
      (1, 68, 51),
      (2, 68, 51),
      (3, 67, 13),
      (12, 78, 2),
      (20, 78, 2),
      (30, 68, 3),
    ]) {
      await maryam.store.addMistake(
        absoluteAyahOf(surah, ayah),
        1,
        MistakeType.forgot,
        _now.subtract(Duration(days: d)),
      );
    }
    // Abdullah forgot a word of An-Naba 78:2 earlier today.
    await abdullah.store.addMistake(
      absoluteAyahOf(78, 2),
      1,
      MistakeType.forgot,
      _now.subtract(const Duration(minutes: 5)),
    );
  }

  Student student(String name) =>
      Halaqa.instance.students.firstWhere((s) => s.name == name);

  _shot('halaqa_intro', () => const HalaqaScreen(), seed: () => _seedUser());
  _shot(
    'halaqa_list',
    () => const HomeShell(),
    tab: AppState.tabHalaqa,
    seed: halaqa,
  );
  _shot(
    'halaqa_empty',
    () => const HomeShell(),
    tab: AppState.tabHalaqa,
    seed: () async {
      _seedUser();
      Settings.instance.teacherMode = true;
      await HifzStore.instance.openInMemory();
    },
  );
  _shot(
    'halaqa_student',
    () => Builder(builder: (_) => StudentScreen(student: student('مريم'))),
    seed: halaqa,
  );
  _shot(
    'halaqa_listen',
    () => Builder(
      builder: (context) {
        final s = student('عبد الله');
        return ReviewSessionScreen(
          items: const [PageItem(581, PageReason.due)],
          reviewer: ReviewContext(
            store: s.store,
            reviews: s.reviews,
            model: s.model,
            name: s.name,
            listening: true,
          ),
        );
      },
    ),
    seed: halaqa,
  );
  _shot(
    'halaqa_report',
    () => Builder(builder: (_) => ReportScreen(student: student('مريم'))),
    seed: halaqa,
  );
  _shot(
    'halaqa_peer',
    () => const PeerScreen(),
    seed: halaqa,
    after: (t) async {
      await t.tap(find.byType(AppChip).at(0));
      await t.tap(find.byType(AppChip).at(5));
      await t.pump();
    },
  );

  // The testers' notes on the mushaf (closed test, 2026-11): the bars hide
  // on a tap on the text, the text-size buttons work, and a bookmark opens
  // its page on the first visit to the Mushaf tab.
  group('mushaf reader', () {
    Future<MainPageState> openReader(
      WidgetTester tester, {
      ValueNotifier<int?>? request,
    }) async {
      await tester.runAsync(() => HifzStore.instance.close());
      _seedUser();
      await tester.binding.setSurfaceSize(const Size(393, 852));
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.view.resetPhysicalSize);
      AppState.clock = () => _now;
      final state = AppState()..tab = AppState.tabMushaf;
      await tester.runAsync(() => state.loaded);
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.build(AppPalette.paper, arabic: false),
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: const [
              L10n.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) {
                final app = AppScope.read(context);
                return MainPage(
                  model: app.model,
                  loaded: app.loaded,
                  pageRequest: request,
                );
              },
            ),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();
      }
      return tester.state<MainPageState>(find.byType(MainPage));
    }

    tearDown(() => Settings.instance.timer?.cancel());

    testWidgets('a tap on the words hides the bars, a second shows them', (
      tester,
    ) async {
      final reader = await openReader(tester);
      final before = reader.chromeVisible;
      // The middle of the page is text on a full page.
      await tester.tapAt(const Offset(196, 450));
      await tester.pump(const Duration(milliseconds: 600));
      expect(reader.chromeVisible, !before);
      await tester.tapAt(const Offset(150, 500));
      await tester.pump(const Duration(milliseconds: 600));
      expect(reader.chromeVisible, before);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('the text-size buttons change the size', (tester) async {
      final reader = await openReader(tester);
      if (!reader.chromeVisible) {
        await tester.tapAt(const Offset(196, 450));
        await tester.pump(const Duration(milliseconds: 600));
      }
      expect(Settings.instance.reflowMode, isFalse);
      await tester.tap(find.bySemanticsLabel('Font size'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Larger text'));
      await tester.pump();
      expect(Settings.instance.reflowMode, isTrue);
      final first = Settings.instance.fontSize;
      await tester.tap(find.bySemanticsLabel('Larger text'));
      await tester.pump();
      expect(Settings.instance.fontSize, greaterThan(first));
      await tester.tap(find.bySemanticsLabel('Smaller text'));
      await tester.pump();
      expect(Settings.instance.fontSize, first);
      // The sheet opens again from flowing text.
      await tester.tapAt(const Offset(200, 120));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Font size'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Font size'));
      await tester.pumpAndSettle();
      // Down past the smallest size returns to the mushaf page.
      for (var i = 0; i < 3 && Settings.instance.reflowMode; i++) {
        await tester.tap(find.bySemanticsLabel('Smaller text'));
        await tester.pump();
      }
      expect(Settings.instance.reflowMode, isFalse);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('a bookmark opens its page on the first visit', (tester) async {
      // Luqman starts on page 411; the last page read is 2.
      final request = ValueNotifier<int?>(410);
      await openReader(tester, request: request);
      expect(request.value, isNull);
      expect(find.textContaining('411'), findsWidgets);
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
