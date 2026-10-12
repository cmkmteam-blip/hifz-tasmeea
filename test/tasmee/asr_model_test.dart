import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/asr_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  bundledTests();
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('asr_test_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('a file that is not an .onnx model is refused', () async {
    final store = AsrModelStore(Directory('${tmp.path}/model'));
    final wrong = File('${tmp.path}/picture.png')..writeAsBytesSync([1, 2, 3]);
    await expectLater(
      store.installFrom(wrong),
      throwsA(
        isA<AsrModelException>().having(
          (e) => e.error,
          'error',
          AsrModelError.wrongFile,
        ),
      ),
    );
    expect(await store.isInstalled(), isFalse);
  });

  test('an .onnx file with the wrong fingerprint is refused, nothing copied', () async {
    final store = AsrModelStore(Directory('${tmp.path}/model'));
    final fake = File('${tmp.path}/fake.onnx')..writeAsBytesSync([1, 2, 3]);
    await expectLater(
      store.installFrom(fake),
      throwsA(
        isA<AsrModelException>().having(
          (e) => e.error,
          'error',
          AsrModelError.hashMismatch,
        ),
      ),
    );
    expect(store.model.existsSync(), isFalse);
    expect(store.tokens.existsSync(), isFalse);
  });

  test('the approved fingerprint is 64 hex characters', () {
    expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(asrModelSha256), isTrue);
  });
}

void bundledTests() {
  // Needs assets/asr/model.q8.onnx (made by tools/prepare_asr_asset.sh).
  // The real file is 131,801,910 bytes; CI puts an empty placeholder here.
  final assetFile = File('assets/asr/model.q8.onnx');
  final assetReady =
      assetFile.existsSync() && assetFile.lengthSync() == 131801910;
  test(
    'the bundled model is copied in and passes the SHA-256 check',
    () async {
      final tmp = Directory.systemTemp.createTempSync('asr_bundled_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final store = AsrModelStore(Directory('${tmp.path}/m'));
      await store.installBundled();
      expect(await store.isInstalled(), isTrue);
      expect(store.model.lengthSync(), 131801910);
      expect(store.model.existsSync(), isTrue);
      expect(File('${store.model.path}.part').existsSync(), isFalse);
    },
    skip: assetReady ? false : 'assets/asr/model.q8.onnx not copied in',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
