import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/asr_model.dart';

void main() {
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
