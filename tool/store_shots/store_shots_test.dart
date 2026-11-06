// Google Play phone screenshots (PLAN 14.2): eight real app screens in a
// device-less frame on paper, with a short caption in the display font.
//
//   for s in today recite mistakes mushaf similar progress halaqa report; do
//     for l in ar en; do
//       flutter test tool/store_shots --update-goldens --plain-name "$s [$l]"
//     done
//   done
//
// One shot per run: the King Fahd page fonts load once per process, and a
// later test in the same run does not see them.
//
// With STORE_RAW=1 the bare app screen is drawn instead (393×852 at 3×, no
// caption or frame), to store/screens_raw/<ar|en>/: the feature graphic
// (tool/brand/feature_graphic_test.dart) puts these in its phones.
//
// Output: store/screenshots/<ar|en>/<n>_<name>.png, 1080×1920.
//
// A test run from tool/, so test-only members are used on purpose.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/data/database.dart'
    show MistakeType, uidRandomForTest;
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/halaqa/halaqa.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/mutashabihat/drills.dart';
import 'package:quran_memorization_helper/mutashabihat/groups.dart';
import 'package:quran_memorization_helper/mutashabihat/word_diff.dart';
import 'package:quran_memorization_helper/pages/main_page.dart';
import 'package:quran_memorization_helper/quran_data/ayat.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';
import 'package:quran_memorization_helper/review/session_builder.dart';
import 'package:quran_memorization_helper/screens/halaqa/report_screen.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/drill_view.dart';
import 'package:quran_memorization_helper/screens/onboarding/memorized_selector.dart';
import 'package:quran_memorization_helper/screens/review/review_session_screen.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';

import '../../test/helpers/fonts.dart';

final _now = DateTime(2026, 10, 11, 8, 30);

/// The app screen inside the frame: a 6.1" phone.
const _screen = Size(393, 852);

/// The canvas: 360×640 logical px at 3× = 1080×1920.
const _canvas = Size(360, 640);

/// Draw the bare app screens for the feature graphic (see the header).
final _raw = Platform.environment['STORE_RAW'] == '1';
final _rawKey = GlobalKey();

class _FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  static final Directory dir = Directory.systemTemp.createTempSync(
    'qmh_store_',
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

/// A user who knows juz 1, 2, 29 and 30, with a month of reviews.
Future<void> _seed({bool teacher = false}) async {
  // Same uids, so the same avatar colours, on every run.
  uidRandomForTest = Random(7);
  await HifzStore.instance.openInMemory();
  Settings.instance.initFromJson({
    'mushaf': Mushaf.Uthmani15Line.index,
    'onboardingDone': true,
    'dailyMinutes': 20,
    'teacherMode': teacher,
    'currentReadingPage': 561,
  });
  Settings.instance.memorizedPages = MemorizedPages.forJuz([
    0,
    1,
    28,
    29,
  ], Mushaf.Uthmani15Line);
  ReviewStore.instance.reset();
  Halaqa.instance.reset();
  final s = Settings.instance;
  final pages = s.memorizedPages;
  var p = 0;
  for (var d = 29; d >= 1; d--) {
    if (d % 7 == 3) continue;
    final day = _now.subtract(Duration(days: d));
    for (var i = 0; i < 4 + (d * 7) % 5; i++) {
      await ReviewStore.instance.ratePage(
        pages[p++ % pages.length],
        d % 5 == 0 ? ReviewRating.hard : ReviewRating.good,
        mistakes: 0,
        now: day,
        durationMs: 150000,
      );
    }
  }
  for (final (d, ayah) in [(2, 261), (5, 261), (9, 261), (12, 8), (20, 40)]) {
    await HifzStore.instance.addMistake(
      ayah,
      1,
      MistakeType.forgot,
      _now.subtract(Duration(days: d)),
    );
  }
  // Twelve finished days in a row before today.
  await HifzStore.instance.writeValue(ReviewStore.completedKey, [
    for (var d = 12; d >= 1; d--) dateKey(_now.subtract(Duration(days: d))),
  ]);
  if (!teacher) return;
  final h = Halaqa.instance;
  final juz30 = MemorizedPages.forJuz([29], Mushaf.Uthmani15Line);
  final abdullah = await h.add('عبد الله', now: _now);
  await abdullah.setMemorized(juz30);
  final maryam = await h.add('مريم', now: _now);
  await maryam.setMemorized(
    MemorizedPages.forJuz([28, 29], Mushaf.Uthmani15Line),
  );
  await maryam.setNote('أحسنتِ في سورة الملك، راجعي أواخر سورة القلم.');
  final yusuf = await h.add('يوسف', now: _now);
  await yusuf.setMemorized(juz30.take(8).toList());
  var q = 0;
  for (var d = 6; d >= 0; d--) {
    for (var i = 0; i < 3 + d % 3; i++) {
      await maryam.reviews.ratePage(
        maryam.memorized[q++ % maryam.memorized.length],
        ReviewRating.good,
        mistakes: 0,
        now: _now.subtract(Duration(days: d, hours: 1)),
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
  ]) {
    await maryam.store.addMistake(
      absoluteAyahOf(surah, ayah),
      1,
      MistakeType.forgot,
      _now.subtract(Duration(days: d)),
    );
  }
}

class _Shot {
  const _Shot(
    this.name,
    this.ar,
    this.en,
    this.build, {
    this.teacher = false,
    this.tab = AppState.tabToday,
    this.after,
  });

  final String name;
  final String ar;
  final String en;
  final Widget Function() build;
  final bool teacher;
  final int tab;
  final Future<void> Function(WidgetTester t)? after;
}

MutGroup _group9() =>
    MutashabihatIndex.cached!.byId(
      MutashabihatIndex.cached!.groupsOfAyah(9).first,
    )!;

final _shots = <_Shot>[
  _Shot(
    'today',
    'مراجعتك اليوم جاهزة',
    "Today's review, ready for you",
    () => const HomeShell(),
  ),
  _Shot(
    'recite',
    'سمّع من حفظك',
    'Recite from memory',
    () => const ReviewSessionScreen(items: [PageItem(1, PageReason.due)]),
    after: (t) async {
      for (var i = 0; i < 4; i++) {
        await t.tap(find.byType(SecondaryButton));
        await t.pump();
      }
    },
  ),
  _Shot(
    'mistakes',
    'أخطاؤك توجّه مراجعتك',
    'Your mistakes shape your review',
    () => const ReviewSessionScreen(items: [PageItem(0, PageReason.due)]),
    after: (t) async {
      final app = AppScope.read(t.element(find.byType(ReviewSessionScreen)));
      app.model.addAyahs([
        Ayat('', const [0, 1], ayahIdx: 1),
      ]);
      app.model.timer?.cancel();
      await t.tap(find.byType(PrimaryButton));
      await t.pumpAndSettle();
    },
  ),
  _Shot(
    'mushaf',
    'مصحف المدينة كما تعرفه',
    'The Madinah mushaf you know',
    () => Builder(
      builder: (context) {
        final app = AppScope.read(context);
        return MainPage(model: app.model, loaded: app.loaded);
      },
    ),
    // The King Fahd page fonts load on the real event loop.
    after: (t) async {
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
      await t.pump();
      // A tap on the text hides the bars: the whole printed page shows.
      await t.tapAt(t.getCenter(find.byType(MainPage)));
      await t.pump(const Duration(milliseconds: 600));
    },
  ),
  _Shot(
    'similar',
    'فرّق بين المتشابهات',
    'Tell similar verses apart',
    () => AppScaffold(
      padded: false,
      body: MutDrillView(
        drill: DrillFactory(words: wordsOfSpan).build(_group9(), round: 1),
        onDone: (_, _) {},
      ),
    ),
    after: (t) async {
      await t.tap(find.byType(SecondaryButton));
      await t.pumpAndSettle();
    },
  ),
  _Shot(
    'progress',
    'اعرف قوة حفظك في كل جزء',
    'See how firm each juz is',
    () => const HomeShell(),
    tab: AppState.tabProgress,
  ),
  _Shot(
    'halaqa',
    'تابع طلاب حلقتك',
    'Follow your halaqa',
    () => const HomeShell(),
    teacher: true,
    tab: AppState.tabHalaqa,
  ),
  _Shot(
    'report',
    'تقرير أسبوعي لكل طالب',
    'A weekly report for each student',
    () => Builder(
      builder:
          (_) => ReportScreen(
            student: Halaqa.instance.students.firstWhere(
              (s) => s.name == 'مريم',
            ),
          ),
    ),
    teacher: true,
  ),
];

/// Paper, a faint rosette, the caption, the screen in a rounded frame.
class _Frame extends StatelessWidget {
  const _Frame({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Material(
      color: c.background,
      child: Stack(
        children: [
          const PositionedDirectional(
            top: -60,
            end: -80,
            child: Ornament(size: 260, opacity: OrnamentOpacity.strong),
          ),
          Column(
            children: [
              const SizedBox(height: 44),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: t.display.copyWith(fontSize: 28, height: 1.4),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 96,
                child: OrnamentStrip(height: 10, color: c.accent),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(28),
                        ),
                        border: Border.all(color: c.hairline, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter,
                        child: SizedBox.fromSize(size: _screen, child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    PathProviderPlatform.instance = _FakePath();
    _fakeWakelock();
    await loadAppFonts();
  });

  for (final arabic in [true, false]) {
    for (final (i, shot) in _shots.indexed) {
      final lang = arabic ? 'ar' : 'en';
      testWidgets('store ${i + 1} ${shot.name} [$lang]', (tester) async {
        await tester.runAsync(() => HifzStore.instance.close());
        await tester.runAsync(() => _seed(teacher: shot.teacher));
        Settings.instance.language = lang;
        // The bare screen is laid out as the phone itself (the mushaf page
        // measures its lines against the window) and drawn at 3× below.
        await tester.binding.setSurfaceSize(_raw ? _screen : _canvas * 3);
        tester.view.devicePixelRatio = 1;
        if (_raw) tester.view.physicalSize = _screen;
        addTearDown(() {
          tester.binding.setSurfaceSize(null);
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });
        AppState.clock = () => _now;
        final state = AppState()..tab = shot.tab;
        await tester.runAsync(() => state.loaded);
        final theme = AppTheme.build(AppPalette.paper, arabic: arabic);
        await tester.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: Locale(lang),
              supportedLocales: L10n.supportedLocales,
              localizationsDelegates: const [
                L10n.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: theme,
              // Laid out at 360×640 and scaled 3× (vector text stays sharp).
              home: FittedBox(
                child: SizedBox.fromSize(
                  size: _raw ? _screen : _canvas,
                  child:
                      _raw
                          ? RepaintBoundary(
                            key: _rawKey,
                            child: Navigator(
                              onGenerateRoute:
                                  (_) => MaterialPageRoute<void>(
                                    builder: (_) => shot.build(),
                                  ),
                            ),
                          )
                          : Builder(
                            builder:
                                (context) => _Frame(
                                  caption: arabic ? shot.ar : shot.en,
                                  // The app screen gets its own navigator and media
                                  // query, sized like a phone.
                                  child: MediaQuery(
                                    data: MediaQuery.of(context).copyWith(
                                      size: _screen,
                                      padding: EdgeInsets.zero,
                                      viewPadding: EdgeInsets.zero,
                                    ),
                                    child: Navigator(
                                      onGenerateRoute:
                                          (_) => MaterialPageRoute<void>(
                                            builder: (_) => shot.build(),
                                          ),
                                    ),
                                  ),
                                ),
                          ),
                ),
              ),
            ),
          ),
        );
        for (var k = 0; k < 3; k++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump();
        }
        if (shot.after != null) await shot.after!(tester);
        for (var k = 0; k < 10; k++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        if (_raw) {
          final box = tester.renderObject(find.byKey(_rawKey));
          final layer = box.debugLayer! as OffsetLayer;
          await tester.runAsync(() async {
            final image = await layer.toImage(box.paintBounds, pixelRatio: 3);
            final png = await image.toByteData(format: ImageByteFormat.png);
            final file = File('store/screens_raw/$lang/${shot.name}.png');
            file.parent.createSync(recursive: true);
            file.writeAsBytesSync(png!.buffer.asUint8List());
          });
        } else {
          await expectLater(
            find.byType(FittedBox).first,
            matchesGoldenFile(
              '../../store/screenshots/$lang/${i + 1}_${shot.name}.png',
            ),
          );
        }
        Settings.instance.timer?.cancel();
      });
    }
  }
}
