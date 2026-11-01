import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/quran_data/qcf.dart';
import 'package:quran_memorization_helper/quran_data/text_uthmani.dart';

/// The King Fahd glyph table must give every word of the Madinah text its
/// own glyph: same ayahs, same number of words (end marker included), and
/// a font for every page it names.
void main() {
  final lines =
      File(
        'assets/qcf/glyphs.txt',
      ).readAsLinesSync().where((l) => l.isNotEmpty).toList();

  test('one line per ayah', () {
    expect(lines.length, 6236);
    expect(ayahs15Line.length, 6236);
  });

  test('every ayah has as many glyphs as words', () {
    final wrong = <int>[];
    for (var a = 0; a < 6236; a++) {
      final words = ayahs15Line[a].split('‌').where((w) => w.isNotEmpty).length;
      // «بعد ما» is one word in print (Qcf.joined).
      final glyphs =
          lines[a].split(' ').length + (Qcf.joined[a] != null ? 1 : 0);
      if (glyphs != words) wrong.add(a);
    }
    expect(wrong, isEmpty);
  });

  test('every glyph names a bundled page font', () {
    final pages = <int>{
      for (final l in lines)
        for (final t in l.split(' ')) int.parse(t.substring(0, t.indexOf(':'))),
    };
    expect(pages.length, 604);
    // The fonts are not in git (tools/qcf/fetch_fonts.sh); CI checks the
    // table only.
    if (!File('assets/qcf/fonts/p1.ttf').existsSync()) return;
    for (final p in pages) {
      expect(File('assets/qcf/fonts/p$p.ttf').existsSync(), isTrue);
    }
  });
}
