import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/bundled_audio.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.text);
  final String text;

  @override
  Future<ByteData> load(String key) async => throw UnimplementedError(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async => text;
}

void main() {
  test('asset names are zero-padded surah and ayah', () {
    expect(BundledAudio.assetFor(2, 255), 'assets/audio/ghamdi/002255.opus');
    expect(BundledAudio.assetFor(114, 6), 'assets/audio/ghamdi/114006.opus');
  });

  test('the index lists the ayahs present', () async {
    final present = await BundledAudio.load(
      bundle: _Bundle('{"codec":"opus","ayahs":{"001":[1,2],"002":[255]}}'),
    );
    expect(BundledAudio.has(present, 1, 2), isTrue);
    expect(BundledAudio.has(present, 2, 255), isTrue);
    expect(BundledAudio.has(present, 2, 254), isFalse);
    expect(BundledAudio.has(present, 3, 1), isFalse);
  });
}
