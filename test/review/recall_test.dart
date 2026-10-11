import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/quran_data/quran_text.dart';
import 'package:quran_memorization_helper/review/recall.dart';

/// A small page: line 0 = 1:2 words 0–1, line 1 = 1:2 word 2–3 and 1:3
/// word 0, line 2 = 1:3 words 1–2. (Absolute ayahs 1 and 2.)
RecallController page(RecallMode mode, {HideUnit unit = HideUnit.line}) {
  final c = RecallController(mode: mode, unit: unit)..startPage(1);
  for (final (line, ayah, word) in const [
    (0, 1, 0),
    (0, 1, 1),
    (1, 1, 2),
    (1, 1, 3),
    (1, 2, 0),
    (2, 2, 1),
    (2, 2, 2),
  ]) {
    c.register(line, ayah, word);
  }
  return c;
}

List<String> looks(RecallController c) => [
  for (final (line, ayah, word) in const [
    (0, 1, 0),
    (0, 1, 1),
    (1, 1, 2),
    (1, 1, 3),
    (1, 2, 0),
    (2, 2, 1),
    (2, 2, 2),
  ])
    switch (c.look(line, ayah, word)) {
      WordLook.shown => 'S',
      WordLook.hidden => '_',
      WordLook.firstLetter => 'f',
    },
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => QuranText.instance.loadData(Mushaf.Uthmani15Line));

  test('hide, line by line; a tap reveals down to its line', () {
    final c = page(RecallMode.hide);
    expect(looks(c).join(), '_______');
    c.revealNext();
    expect(looks(c).join(), 'SS_____');
    expect(c.onWordTap(2, 2, 2), isTrue);
    expect(looks(c).join(), 'SSSSSSS');
    expect(c.allShown, isTrue);
    expect(c.onWordTap(0, 1, 0), isFalse, reason: 'already visible');
    expect(c.hints, 0);
  });

  test('hide, ayah by ayah', () {
    final c = page(RecallMode.hide, unit: HideUnit.ayah);
    c.revealNext();
    expect(looks(c).join(), 'SSSS___');
    c.setUnit(HideUnit.line);
    expect(looks(c).join(), '_______', reason: 'changing unit starts over');
  });

  test('next ayah starts with the first ayah shown', () {
    final c = page(RecallMode.nextAyah);
    expect(looks(c).join(), 'SSSS___');
    c.revealNext();
    expect(c.allShown, isTrue);
  });

  test('first letter: a tap shows the word and counts a hint', () {
    final c = page(RecallMode.firstLetter);
    expect(looks(c).join(), 'fffffff');
    c.onWordTap(1, 1, 2);
    expect(looks(c).join(), 'ffSffff');
    c.revealNext();
    expect(looks(c).join(), 'SfSffff');
    expect(c.hints, 2);
  });

  test('word by word in reading order', () {
    final c = page(RecallMode.wordByWord);
    for (var i = 0; i < 3; i++) {
      c.revealNext();
    }
    expect(looks(c).join(), 'SSS____');
    c.onWordTap(2, 2, 2);
    expect(looks(c).join(), 'SSSS___', reason: 'a tap is one more word');
  });

  test('fill the gap blanks about the chosen share, stably', () {
    final c = RecallController(mode: RecallMode.fillGap)..startPage(42);
    for (var w = 0; w < 1000; w++) {
      c.register(w ~/ 10, 100 + w ~/ 20, w % 20);
    }
    var hidden = 0;
    for (var w = 0; w < 1000; w++) {
      if (c.look(w ~/ 10, 100 + w ~/ 20, w % 20) == WordLook.hidden) hidden++;
    }
    expect(hidden, inInclusiveRange(150, 250));
    final again = RecallController(mode: RecallMode.fillGap)..startPage(42);
    expect(again.isGap(105, 3), c.isGap(105, 3));
    c.gapRatio = 0.3;
    var more = 0;
    for (var w = 0; w < 1000; w++) {
      if (c.isGap(100 + w ~/ 20, w % 20)) more++;
    }
    expect(more, greaterThan(hidden));
  });

  test('ayah ending hides the last 40 % of each ayah', () {
    // 1:2 has four words: the last one is hidden.
    expect(RecallController.wordCount(1), 4);
    expect(RecallController.endingStart(1), 3);
    final c = page(RecallMode.ayahEnding);
    expect(looks(c)[3], '_');
    expect(looks(c).take(3).join(), 'SSS');
    c.revealNext();
    expect(looks(c).take(4).join(), 'SSSS');
    expect(c.hints, 1);
  });

  test(
    'first word: only the first word of each ayah; a tap reveals the ayah',
    () {
      final c = page(RecallMode.firstWord);
      expect(looks(c), ['S', '_', '_', '_', 'S', '_', '_']);
      expect(c.onWordTap(2, 2, 2), isTrue);
      expect(looks(c), ['S', '_', '_', '_', 'S', 'S', 'S']);
      expect(c.hints, 1);
      c.revealNext();
      expect(c.allShown, isTrue);
      expect(c.hints, 2);
    },
  );

  test('first word: an ayah that began on the previous page', () {
    final c = RecallController(mode: RecallMode.firstWord)..startPage(2);
    c.register(0, 5, 4);
    c.register(0, 5, 5);
    expect(c.look(0, 5, 4), WordLook.shown);
    expect(c.look(0, 5, 5), WordLook.hidden);
  });

  test('changing mode or page starts over', () {
    final c = page(RecallMode.hide)..revealAll();
    expect(c.allShown, isTrue);
    c.mode = RecallMode.wordByWord;
    expect(c.allShown, isFalse);
    c.startPage(2);
    expect(c.wordCountOnPage, 0);
  });
}
