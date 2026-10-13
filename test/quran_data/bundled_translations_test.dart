import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/quran_data/bundled_translations.dart';

void main() {
  test('every app language has a bundled translation with 6236 ayahs', () {
    for (final entry in bundledTranslationAssets.entries) {
      final file = File(entry.value);
      expect(file.existsSync(), isTrue, reason: entry.value);
      // The first 6236 lines are the ayahs; some files add a footer after them.
      final ayahs = file.readAsLinesSync().take(6236).toList();
      expect(ayahs.length, 6236, reason: entry.value);
      expect(ayahs.every((l) => l.trim().isNotEmpty), isTrue, reason: entry.value);
    }
  });

  test('an unknown language falls back to English', () {
    expect(bundledTranslationAsset('fr'), bundledTranslationAssets['en']);
    expect(bundledTranslationAsset('ar'), bundledTranslationAssets['ar']);
  });
}
