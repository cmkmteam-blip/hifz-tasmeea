// ignore_for_file: avoid_print
import "dart:io";

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_memorization_helper/pages/main_page.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/main.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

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

  testWidgets('Ui_Unit_Test', (tester) async {
    await tester.runAsync(() async {
      await tester.binding.setSurfaceSize(Size(600, 800));

      await tester.pumpWidget(const MyApp());

      final mainPageFinder = find.byType(MainPage);
      expect(mainPageFinder, findsOneWidget);

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);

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

      // tap once, should have a mistake
      Offset offset = Offset(200, 200);
      for (int i = 200; i < 500; i++) {
        offset = Offset(i.toDouble(), i.toDouble());
        await tester.tapAt(offset);
        if (state.model.ayahs.isNotEmpty) {
          print("Match at $i");
          break;
        }
      }
      expect(state.model.ayahs, isNotEmpty);

      // tap once more, mistake is removed
      await tester.tapAt(offset);
      expect(state.model.ayahs, isEmpty);

      expect(find.byType(PopupMenuButton<String>), findsOneWidget);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<String>), findsAtLeast(7));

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
