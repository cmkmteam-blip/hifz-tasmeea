import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/bundled_audio.dart';

void main() {
  test('file names are zero-padded surah and ayah', () {
    expect(BundledAudio.fileName(2, 255), '002255.opus');
    expect(BundledAudio.fileName(114, 6), '114006.opus');
  });

  test('the index lists the ayahs present', () async {
    final dir = Directory.systemTemp.createTempSync('ghamdi_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/index.json').writeAsStringSync(
      '{"codec":"opus","ayahs":{"001":[1,2],"002":[255]}}',
    );
    final present = await BundledAudio.load(folder: dir.path);
    expect(BundledAudio.has(present, 1, 2), isTrue);
    expect(BundledAudio.has(present, 2, 255), isTrue);
    expect(BundledAudio.has(present, 2, 254), isFalse);
    expect(BundledAudio.has(present, 3, 1), isFalse);
    expect(BundledAudio.pathFor(2, 255), endsWith('002255.opus'));
  });

  test('without the pack the index is empty', () async {
    final present = await BundledAudio.load(folder: '/nonexistent/pack/ghamdi');
    expect(present, isEmpty);
  });
}
