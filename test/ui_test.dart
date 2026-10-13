// ignore_for_file: avoid_print
import "dart:io";

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_memorization_helper/pages/main_page.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/main.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/data/database.dart' show MistakeType;
import 'package:quran_memorization_helper/ui/components/components.dart'
    show ListTileRow;
import 'package:quran_memorization_helper/widgets/mistake_type_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    PathProviderPlatform.instance = FakePath();
    FakePath.deleteFiles();
    fakeWakelock();
  });

  tearDownAll(() {
    FakePath.deleteFiles();
  });

  defaultMushafTests();

  testWidgets('Ui_Unit_Test', (tester) async {
    await tester.runAsync(() async {
      await tester.binding.setSurfaceSize(Size(600, 800));

      // An existing (upstream-style) user: IndoPak 16 lines, English UI,
      // onboarding done. The app opens on Today; go to the Mushaf tab.
      Settings.instance.initFromJson({
        'mushaf': Mushaf.Indopak16Line.index,
        'onboardingDone': true,
        'language': 'en',
      });
      await tester.pumpWidget(MyApp());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HomeShell), findsOneWidget);
      // The nav shows a label only on the selected tab; tap by its semantics.
      await tester.tap(find.bySemanticsLabel('Mushaf'));
      await tester.pump(const Duration(milliseconds: 300));

      final mainPageFinder = find.byType(MainPage);
      expect(mainPageFinder, findsOneWidget);

      // Page buttons in the floating pill (labels for TalkBack).
      expect(find.byTooltip('Next page'), findsOneWidget);
      expect(find.byTooltip('Previous page'), findsOneWidget);

      final state = tester.state<MainPageState>(mainPageFinder);
      print("Start await");
      await state.initialLoadFuture;
      print("End await");

      expect(state.model.bookmarks, isEmpty);
      expect(state.model.ayahs, isEmpty);
      expect(Settings.instance.mushaf, equals(Mushaf.Indopak16Line));

      await tester.pumpAndSettle();

      expect(Settings.instance.temporaryState.dualPage, equals(false));

      final pageViewFinder = find.byType(PageView);
      expect(pageViewFinder, findsOneWidget);
      final pageView = tester.widget<PageView>(pageViewFinder);
      expect(pageView.controller, isNotNull);
      expect(pageView.controller!.page!.floor(), equals(0));

      const double speed = 8800;
      const double distance = 200;

      // swipe page
      print("Swipe forward 2 pages");
      await tester.fling(pageViewFinder, Offset((distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(1));

      await tester.fling(pageViewFinder, Offset((distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(2));

      print("Swipe back now");

      // swipe back
      print("swipe back to page 0");
      await tester.fling(pageViewFinder, Offset(-(distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(1));

      await tester.fling(pageViewFinder, Offset(-(distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(0));

      print("swipe back, go to last page");
      await tester.fling(pageViewFinder, Offset(-(distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(547));

      print("swipe forward again, go to page 0");
      await tester.fling(pageViewFinder, Offset((distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(0));

      print("Swipe forward 2 pages, test taping");
      await tester.fling(pageViewFinder, Offset((distance), 0), speed);
      await tester.pumpAndSettle();
      await tester.fling(pageViewFinder, Offset((distance), 0), speed);
      await tester.pumpAndSettle();
      expect(pageView.controller!.page!.floor(), equals(2));

      // Turning pages hides the chrome; a tap on the page shows it again.
      expect(state.chromeVisible, isFalse);
      await tester.tapAt(const Offset(300, 400));
      await tester.pumpAndSettle();
      expect(state.chromeVisible, isTrue);
      expect(state.model.ayahs, isEmpty, reason: 'a tap must not mark');

      // Long press marks a word as a mistake (M2 interaction). Inside
      // runAsync the recognizer's 500 ms deadline is a real timer, so hold
      // the press in real time.
      Future<void> longPressAt(Offset at) async {
        final g = await tester.startGesture(at);
        await Future<void>.delayed(const Duration(milliseconds: 650));
        await g.up();
        await tester.pump();
      }

      // M5: a long press asks for the mistake type first.
      Offset offset = Offset(200, 200);
      for (int i = 200; i < 500; i++) {
        offset = Offset(i.toDouble(), i.toDouble());
        await longPressAt(offset);
        await tester.pumpAndSettle();
        if (find.byType(MistakeTypeSheet).evaluate().isNotEmpty) {
          print("Match at $i");
          break;
        }
      }
      expect(find.byType(MistakeTypeSheet), findsOneWidget);
      await tester.tap(find.byType(ListTileRow).at(2)); // hesitation
      await tester.pumpAndSettle();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
      expect(state.model.ayahs, isNotEmpty);
      final marked = state.model.ayahs.first;
      expect(
        state.model.typeOf(marked.ayahIdx, marked.markedWords.first),
        MistakeType.hesitation,
      );

      // Long press again removes the mark.
      await longPressAt(offset);
      expect(state.model.ayahs, isEmpty);

      pageView.controller!.jumpToPage(0);
      await tester.pumpAndSettle();

      print("Scroll through all pages");
      for (int i = 0; i < pageCount(Mushaf.Indopak16Line); ++i) {
        pageView.controller!.jumpToPage(i);
        await tester.pumpAndSettle();
        expect(pageView.controller!.page!.floor(), i);
      }

      await tester.binding.setSurfaceSize(Size(800, 500));
      await tester.pumpAndSettle();
      expect(Settings.instance.temporaryState.dualPage, equals(true));

      print("Ui_Unit_Test Ok");
    });
  });
}

/// Fresh installs default to the Madinah 15-line mushaf (PLAN 0); a saved
/// upstream settings file keeps its own mushaf.
void defaultMushafTests() {
  test('fresh install uses the Madinah 15-line mushaf', () {
    final d = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    addTearDown(d.clearLocalesTestValue);
    // A phone in a language the app doesn't have starts in Arabic.
    d.localesTestValue = const [Locale('fr')];
    Settings.instance.initFromJson({});
    expect(Settings.instance.mushaf, Mushaf.Uthmani15Line);
    expect(Settings.instance.onboardingDone, isFalse);
    expect(Settings.instance.language, 'ar');
  });
  test('fresh install follows the phone language (M13)', () {
    final d = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    addTearDown(d.clearLocalesTestValue);
    d.localesTestValue = const [Locale('tr', 'TR')];
    Settings.instance.initFromJson({});
    expect(Settings.instance.language, 'tr');
    expect(Settings.instance.mushaf, Mushaf.Uthmani15Line);
    // Urdu readers learn on an IndoPak mushaf.
    d.localesTestValue = const [Locale('ur', 'PK')];
    Settings.instance.initFromJson({});
    expect(Settings.instance.language, 'ur');
    expect(Settings.instance.mushaf, Mushaf.Indopak15Line);
  });
  test('upstream settings keep their mushaf', () {
    Settings.instance.initFromJson({'currentReadingPage': 3});
    expect(Settings.instance.mushaf, Mushaf.Indopak16Line);
  });
}

/// The reader keeps the screen on through wakelock_plus, which has no
/// platform side in widget tests. Answer its Pigeon channels with "ok".
void fakeWakelock() {
  const prefix =
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi';
  const codec = StandardMessageCodec();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMessageHandler(
    '$prefix.toggle',
    (_) async => codec.encodeMessage(<Object?>[null]),
  );
  messenger.setMockMessageHandler(
    '$prefix.isEnabled',
    (_) async => codec.encodeMessage(<Object?>[false]),
  );
}

class FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  // A private folder per test file, so files that run in parallel do not
  // overwrite each other's ayatsdb*.json.
  static final Directory dir = Directory.systemTemp.createTempSync('qmh_test_');

  @override
  Future<String> getApplicationDocumentsPath() async {
    return dir.path;
  }

  static void deleteFiles() {
    final basePath = "${dir.path}${Platform.pathSeparator}";
    void deleteFile(String path) {
      try {
        if (File(path).existsSync()) {
          File(path).deleteSync();
        }
      } on FileSystemException {
        // Windows cannot delete a file the app's delayed save still holds
        // open. It lives in this test's own temp folder, so leaving it is safe.
      }
    }

    print(basePath);
    deleteFile("${basePath}ayatsdb.json");
    deleteFile("${basePath}ayatsdb_new.json");
    deleteFile("${basePath}ayatsdb_bck.json");
  }
}
