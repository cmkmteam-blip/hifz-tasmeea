import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// The King Fahd Complex mushaf fonts (QCF V2): one font per page of the
/// 15-line Madinah mushaf, where every word is a single glyph drawn as in
/// print. The owner chose them for the Madinah mushaf (NOTES.md).
///
/// `assets/qcf/glyphs.txt` (tools/qcf/build_glyphs.py) has one line per
/// ayah; each word, the ayah-end marker last, is `<page>:<glyphs>`, drawn
/// with the font of that page (`assets/qcf/fonts/p<page>.ttf`).
abstract final class Qcf {
  static List<List<(int, String)>>? _words;
  static Future<void>? _loading;
  static final Map<int, Future<void>> _fonts = {};
  static final Set<int> _loadedFonts = {};

  /// The font family of a mushaf page (1-based).
  static String family(int page) => 'QCF_P$page';

  /// The King Fahd surah banner font (`assets/qcf/surah_header.ttf`): one
  /// glyph per surah, the framed «سورة …» title of the printed mushaf.
  static const headerFamily = 'QCF_SurahHeader';

  /// The banner glyph of surah [surahIdx] (0-based).
  static String header(int surahIdx) =>
      String.fromCharCode(_headerCodes[surahIdx]);

  static const _headerCodes = [
    0xFC45,
    0xFC46,
    0xFC47,
    0xFC4A,
    0xFC4B,
    0xFC4E,
    0xFC4F,
    0xFC51,
    0xFC52,
    0xFC53,
    0xFC55,
    0xFC56,
    0xFC58,
    0xFC5A,
    0xFC5B,
    0xFC5C,
    0xFC5D,
    0xFC5E,
    0xFC61,
    0xFC62,
    0xFC64,
    0xFB51,
    0xFB52,
    0xFB54,
    0xFB55,
    0xFB57,
    0xFB58,
    0xFB5A,
    0xFB5B,
    0xFB5D,
    0xFB5E,
    0xFB60,
    0xFB61,
    0xFB63,
    0xFB64,
    0xFB66,
    0xFB67,
    0xFB69,
    0xFB6A,
    0xFB6C,
    0xFB6D,
    0xFB6F,
    0xFB70,
    0xFB72,
    0xFB73,
    0xFB75,
    0xFB76,
    0xFB78,
    0xFB79,
    0xFB7B,
    0xFB7C,
    0xFB7E,
    0xFB7F,
    0xFB81,
    0xFB82,
    0xFB84,
    0xFB85,
    0xFB87,
    0xFB88,
    0xFB8A,
    0xFB8B,
    0xFB8D,
    0xFB8E,
    0xFB90,
    0xFB91,
    0xFB93,
    0xFB94,
    0xFB96,
    0xFB97,
    0xFB99,
    0xFB9A,
    0xFB9C,
    0xFB9D,
    0xFB9F,
    0xFBA0,
    0xFBA2,
    0xFBA3,
    0xFBA5,
    0xFBA6,
    0xFBA8,
    0xFBA9,
    0xFBAB,
    0xFBAC,
    0xFBAE,
    0xFBAF,
    0xFBB1,
    0xFBB2,
    0xFBB4,
    0xFBB5,
    0xFBB7,
    0xFBB8,
    0xFBBA,
    0xFBBB,
    0xFBBD,
    0xFBBE,
    0xFBC0,
    0xFBC1,
    0xFBD3,
    0xFBD4,
    0xFBD6,
    0xFBD7,
    0xFBD9,
    0xFBDA,
    0xFBDC,
    0xFBDD,
    0xFBDF,
    0xFBE0,
    0xFBE2,
    0xFBE3,
    0xFBE5,
    0xFBE6,
    0xFBE8,
    0xFBE9,
    0xFBEB,
  ];

  /// The bismillah as printed: the first four words of Al-Fatiha, drawn
  /// with the page 1 font. Null until the table is loaded.
  static String? get bismillah {
    final words = _words;
    if (words == null) return null;
    return [for (var i = 0; i < 4; i++) words[0][i].$2].join(' ');
  }

  /// Whether the glyph table is loaded.
  static bool get ready => _words != null;

  /// Loads the glyph table once.
  static Future<void> load() =>
      _loading ??= rootBundle.loadString('assets/qcf/glyphs.txt').then((s) {
        _words = [
          for (final line in s.split('\n'))
            if (line.isNotEmpty)
              [
                for (final t in line.split(' '))
                  (
                    int.parse(t.substring(0, t.indexOf(':'))),
                    t.substring(t.indexOf(':') + 1),
                  ),
              ],
        ];
      });

  /// Ayahs where the print writes «بعدما» as one word and our text has
  /// «بعد ما» (2:181, 8:6, 13:37): absolute ayah → index of «بعد».
  static const joined = {187: 2, 1165: 3, 1743: 7};

  /// The glyph of word [wordIdx] (the marker counts as the last word) of
  /// absolute ayah [ayah], with its page; null when out of range. In a
  /// [joined] ayah the first word carries the joined glyph and the second
  /// is empty.
  static (int page, String glyphs)? word(int ayah, int wordIdx) {
    final words = _words;
    if (words == null || ayah < 0 || ayah >= words.length) return null;
    final ayahWords = words[ayah];
    final join = joined[ayah];
    var at = wordIdx;
    if (join != null && wordIdx > join) {
      if (wordIdx == join + 1) return (ayahWords[join].$1, '');
      at = wordIdx - 1;
    }
    if (at < 0 || at >= ayahWords.length) return null;
    return ayahWords[at];
  }

  /// Number of words of [ayah], the end marker included.
  static int wordCount(int ayah) => _words?[ayah].length ?? 0;

  /// Whether the font of [page] can be drawn now.
  static bool fontReady(int page) => _loadedFonts.contains(page);

  /// Whether the fonts of every word of [ayahs] are loaded (the glyph table
  /// must be [ready]).
  static bool fontsReady(Iterable<int> ayahs) {
    final words = _words;
    if (words == null) return false;
    for (final a in ayahs) {
      if (a < 0 || a >= words.length) continue;
      for (final w in words[a]) {
        if (!_loadedFonts.contains(w.$1)) return false;
      }
    }
    return true;
  }

  /// Loads the glyph table and the fonts used by [ayahs].
  static Future<void> prepare(Iterable<int> ayahs) async {
    await load();
    final pages = <int>{
      for (final a in ayahs)
        if (a >= 0 && a < _words!.length) ..._words![a].map((w) => w.$1),
    };
    await Future.wait(pages.map(_font));
  }

  static Future<void> _font(int page) => _fonts.putIfAbsent(page, () async {
    final loader = FontLoader(family(page))
      ..addFont(rootBundle.load('assets/qcf/fonts/p$page.ttf'));
    _fontsInFlight++;
    try {
      await loader.load();
    } finally {
      // The engine's "fonts changed" message arrives just after the load;
      // keep it muted until then.
      if (Platform.environment.containsKey('FLUTTER_TEST')) {
        // A pending timer would fail the widget tests.
        _fontsInFlight--;
      } else {
        Future<void>.delayed(
          const Duration(milliseconds: 200),
          () => _fontsInFlight--,
        );
      }
    }
    _loadedFonts.add(page);
  });

  // Mushaf fonts being registered with the engine.
  static int _fontsInFlight = 0;

  /// Every font registered with the engine sends a "fonts changed" system
  /// message, and on it every paragraph of the app is laid out again from
  /// scratch: the pages, the bars, every tab. A mushaf font arrives on most
  /// page turns (one font per page), so each turn stalled for 80 to 130 ms
  /// in the middle of the flip. No text uses a mushaf font before it is
  /// loaded (a page waits for its fonts, see [prepare]), so the message is
  /// dropped while one is loading; any other font change still goes through.
  static void muteFontChangeMessages() {
    SystemChannels.system.setMessageHandler((dynamic message) async {
      if (_fontsInFlight > 0 &&
          message is Map &&
          message['type'] == 'fontsChange') {
        return null;
      }
      // ignore: invalid_use_of_protected_member
      await ServicesBinding.instance.handleSystemMessage(message as Object);
      return null;
    });
  }
}
