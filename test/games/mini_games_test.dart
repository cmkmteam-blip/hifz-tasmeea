import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/games/mini_games.dart';

const _z = '‌';

/// Six short ayahs, words joined by ZWNJ like the mushaf text.
final _texts = [
  ['الحمد', 'لله', 'رب', 'العالمين'].join(_z),
  ['الرحمن', 'الرحيم', 'ملك', 'يوم', 'الدين'].join(_z),
  ['اياك', 'نعبد', 'واياك', 'نستعين'].join(_z),
  ['اهدنا', 'الصراط', 'المستقيم'].join(_z),
  ['صراط', 'الذين', 'انعمت', 'عليهم'].join(_z),
  ['غير', 'المغضوب', 'عليهم', 'ولا', 'الضالين'].join(_z),
];

void main() {
  test('words split on ZWNJ and spaces, empty pieces dropped', () {
    expect(wordsOf('الحمد$_z لله  رب'), ['الحمد', 'لله', 'رب']);
    expect(openingOf(_texts[1], 2), 'الرحمن الرحيم');
  });

  test('reorder: the shuffled words are the ayah words, in another order', () {
    for (var seed = 0; seed < 30; seed++) {
      final round =
          MiniGames.round(GameKind.reorder, _texts, random: Random(seed))!
              as ReorderRound;
      expect(round.shuffled.toSet(), round.words.toSet());
      expect(round.words.length, greaterThanOrEqualTo(4));
      expect(round.check(round.words), isTrue);
      expect(round.check([...round.words.reversed]), isFalse);
    }
  });

  test('reorder: a wrong order is refused', () {
    final round =
        MiniGames.round(GameKind.reorder, _texts, random: Random(3))!
            as ReorderRound;
    expect(round.check([...round.words.reversed]), isFalse);
    expect(round.check(round.words.sublist(1)), isFalse);
  });

  test(
    'fill blank: the answer is in the options, once, and the blank shows',
    () {
      for (var seed = 0; seed < 30; seed++) {
        final round =
            MiniGames.round(GameKind.fillBlank, _texts, random: Random(seed))!
                as ChoiceRound;
        expect(round.options.length, 3);
        expect(round.options.toSet().length, 3, reason: 'no repeated option');
        expect(round.prompt, contains('____'));
        expect(round.correct, inInclusiveRange(0, 2));
      }
    },
  );

  test(
    'next ayah: the correct option is the full ayah after the shown one',
    () {
      for (var seed = 0; seed < 30; seed++) {
        final round =
            MiniGames.round(GameKind.nextAyah, _texts, random: Random(seed))!
                as ChoiceRound;
        final shown = [
          for (final t in _texts) displayOf(t),
        ].indexOf(round.prompt);
        expect(shown, isNonNegative);
        expect(round.options[round.correct], displayOf(_texts[shown + 1]));
      }
    },
  );

  test(
    'previous ayah: the correct option is the full ayah before the shown one',
    () {
      for (var seed = 0; seed < 30; seed++) {
        final round =
            MiniGames.round(
                  GameKind.lastWordNext,
                  _texts,
                  random: Random(seed),
                )!
                as ChoiceRound;
        final shown = [
          for (final t in _texts) displayOf(t),
        ].indexOf(round.prompt);
        expect(shown, greaterThan(0));
        expect(round.options[round.correct], displayOf(_texts[shown - 1]));
        expect(round.options.toSet().length, 3);
      }
    },
  );

  test('which ayah: the number shown matches the opening shown', () {
    for (var seed = 0; seed < 30; seed++) {
      final round =
          MiniGames.round(GameKind.whichAyah, _texts, random: Random(seed))!
              as ChoiceRound;
      expect(round.options.length, 4);
      final n = int.parse(round.options[round.correct]);
      expect(displayOf(_texts[n - 1]), round.prompt);
    }
  });

  test('opening pick: the correct option is how the shown ayah begins', () {
    for (var seed = 0; seed < 30; seed++) {
      final round =
          MiniGames.round(GameKind.openingPick, _texts, random: Random(seed))!
              as ChoiceRound;
      final n = int.parse(round.prompt);
      expect(round.options[round.correct], displayOf(_texts[n - 1]));
    }
  });

  test('too little text gives no round', () {
    final short = [_texts[0], _texts[1]];
    expect(MiniGames.round(GameKind.nextAyah, short), isNull);
    expect(MiniGames.round(GameKind.whichAyah, short), isNull);
    expect(MiniGames.canPlay(GameKind.reorder, const ['الله']), isFalse);
  });

  test('points: base plus streak steps, capped', () {
    expect(GamePoints.award(0), 10);
    expect(GamePoints.award(1), 12);
    expect(GamePoints.award(5), 20);
    expect(GamePoints.award(99), 20);
  });

  test('stars: three when all right, two for most, one otherwise', () {
    expect(GamePoints.stars(5, 5), 3);
    expect(GamePoints.stars(3, 5), 2);
    expect(GamePoints.stars(2, 5), 1);
    expect(GamePoints.stars(0, 0), 0);
  });

  test('ayah-end markers and numbers never reach the screen', () {
    const marked = 'الله‌لا‌اله‌الا‌هو ۝٢١';
    expect(displayOf(marked), 'الله لا اله الا هو');
    expect(wordsOf('۝٢١'), isEmpty);
    expect(
      wordsOf(marked).any((w) => w.contains(RegExp('[0-9٠-٩۝]'))),
      isFalse,
    );
  });
}
