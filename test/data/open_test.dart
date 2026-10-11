import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';

class _FakePath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  static final Directory dir = Directory.systemTemp.createTempSync(
    'hifz_open_',
  );

  @override
  Future<String> getApplicationDocumentsPath() async => dir.path;

  @override
  Future<String> getTemporaryPath() async => dir.path;
}

/// The first launch after updating from the upstream app (or M2).
void main() {
  final store = HifzStore.instance;
  final docs = _FakePath.dir;
  String at(String name) => '${docs.path}${Platform.pathSeparator}$name';

  setUpAll(() {
    PathProviderPlatform.instance = _FakePath();
    for (final name in ['settings', 'ayatsdb', 'review_plan']) {
      File('test/fixtures/legacy/$name.json').copySync(at('$name.json'));
    }
  });
  tearDownAll(() async {
    await store.close();
    try {
      docs.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('open() imports the JSON files and takes the first backup', () async {
    await store.open(now: DateTime(2026, 10, 11, 8));
    expect(File(at(HifzStore.fileName)).existsSync(), isTrue);
    expect(await store.memorizedPages(), [0, 1, 2, 580, 581]);
    expect((await store.markedWords()).length, 5);
    expect((await store.reviewLogs()).length, 4);
    expect(File(at('legacy/ayatsdb.json')).existsSync(), isTrue);
    expect(File(at('backups/hifz-2026-10-11.sqlite')).existsSync(), isTrue);

    // Next launch: same data, no second import.
    await store.close();
    await store.open(now: DateTime(2026, 10, 12, 8));
    expect((await store.markedWords()).length, 5);
    expect(File(at('backups/hifz-2026-10-12.sqlite')).existsSync(), isTrue);
  });
}
