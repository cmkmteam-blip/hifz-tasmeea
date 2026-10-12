import 'dart:math';

/// The mini games that warm up the memory before a new memorization. Each
/// game asks one small thing about the ayahs of one surah, offline.
enum GameKind {
  reorder,
  fillBlank,
  nextAyah,
  lastWordNext,
  whichAyah,
  openingPick,
}

/// One question of a game.
sealed class GameRound {
  const GameRound(this.kind);

  final GameKind kind;
}

/// Pick one option. [options] are shown in order; [correct] is the index of
/// the right one.
class ChoiceRound extends GameRound {
  const ChoiceRound({
    required GameKind kind,
    required this.prompt,
    required this.options,
    required this.correct,
  }) : super(kind);

  /// Words of the question (already split for display, joined by spaces).
  final String prompt;
  final List<String> options;
  final int correct;

  bool isCorrect(int picked) => picked == correct;
}

/// Put the words back in order. [shuffled] is what the player sees; [words]
/// is the right order.
class ReorderRound extends GameRound {
  const ReorderRound({
    required this.words,
    required this.shuffled,
    required this.ayah,
  }) : super(GameKind.reorder);

  final List<String> words;
  final List<String> shuffled;

  /// Ayah number (1-based) inside the surah.
  final int ayah;

  bool check(List<String> answer) {
    if (answer.length != words.length) return false;
    for (var i = 0; i < words.length; i++) {
      if (answer[i] != words[i]) return false;
    }
    return true;
  }
}

/// The ayah-end marker and its number. The number gives the ayah away in a
/// game, so it is never shown.
final _markers = RegExp('[۝۞۩٠-٩۰-۹]');

/// Splits an ayah into its words (the mushaf joins them with ZWNJ), without
/// the ayah-end markers and numbers.
List<String> wordsOf(String ayah) => [
  for (final w in ayah.split(RegExp('[‌ ]+')))
    if (w.replaceAll(_markers, '').trim().isNotEmpty)
      w.replaceAll(_markers, '').trim(),
];

/// The ayah as the games show it: its words, space-joined, no markers.
String displayOf(String ayah) => wordsOf(ayah).join(' ');

/// The first [n] words of [ayah], space-joined.
String openingOf(String ayah, int n) => wordsOf(ayah).take(n).join(' ');

/// Generates rounds of each game from the ayah texts of one surah, in order
/// (ayah number = index + 1). Pure and seeded, so it is tested.
abstract final class MiniGames {
  /// Games that can be played on [texts]; needs at least three ayahs for the
  /// choice games and four words in some ayah for the reorder game.
  static bool canPlay(GameKind kind, List<String> texts) => switch (kind) {
    GameKind.reorder => texts.any((t) => wordsOf(t).length >= 4),
    GameKind.fillBlank =>
      texts.length >= 2 && texts.any((t) => wordsOf(t).length >= 4),
    GameKind.nextAyah || GameKind.openingPick => texts.length >= 3,
    GameKind.lastWordNext => texts.length >= 3,
    GameKind.whichAyah => texts.length >= 4,
  };

  /// One round of [kind], or null when [texts] cannot give one.
  static GameRound? round(GameKind kind, List<String> texts, {Random? random}) {
    final r = random ?? Random();
    if (!canPlay(kind, texts)) return null;
    return switch (kind) {
      GameKind.reorder => _reorder(texts, r),
      GameKind.fillBlank => _fillBlank(texts, r),
      GameKind.nextAyah => _nextAyah(texts, r),
      GameKind.lastWordNext => _lastWordNext(texts, r),
      GameKind.whichAyah => _whichAyah(texts, r),
      GameKind.openingPick => _openingPick(texts, r),
    };
  }

  /// Options for a choice: the correct text plus [count] - 1 distinct
  /// distractors from [pool], shuffled. Returns the options and the index of
  /// the correct one.
  static (List<String>, int) _options(
    String correct,
    List<String> pool,
    Random r, {
    int count = 3,
  }) {
    final distractors =
        {
            for (final p in pool)
              if (p != correct) p,
          }.toList()
          ..shuffle(r);
    final options = [correct, ...distractors.take(count - 1)]..shuffle(r);
    return (options, options.indexOf(correct));
  }

  static GameRound _reorder(List<String> texts, Random r) {
    final candidates = [
      for (var i = 0; i < texts.length; i++)
        if (wordsOf(texts[i]).length >= 4 && wordsOf(texts[i]).length <= 9) i,
    ];
    final pick =
        candidates.isEmpty
            ? [
              for (var i = 0; i < texts.length; i++)
                if (wordsOf(texts[i]).length >= 4) i,
            ]
            : candidates;
    final i = pick[r.nextInt(pick.length)];
    final words = wordsOf(texts[i]);
    final shuffled = [...words];
    // Shuffle until the order differs (a single word repeated can stay put).
    for (var tries = 0; tries < 20 && _same(shuffled, words); tries++) {
      shuffled.shuffle(r);
    }
    return ReorderRound(words: words, shuffled: shuffled, ayah: i + 1);
  }

  static bool _same(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static GameRound? _fillBlank(List<String> texts, Random r) {
    final candidates = [
      for (var i = 0; i < texts.length; i++)
        if (wordsOf(texts[i]).length >= 4) i,
    ];
    final i = candidates[r.nextInt(candidates.length)];
    final words = wordsOf(texts[i]);
    // Never blank the first word, so the ayah still starts the question.
    final blank = 1 + r.nextInt(words.length - 1);
    final answer = words[blank];
    final pool = [for (final t in texts) ...wordsOf(t)];
    final (options, correct) = _options(answer, pool, r);
    final prompt = [
      for (var w = 0; w < words.length; w++) w == blank ? '____' : words[w],
    ].join(' ');
    return ChoiceRound(
      kind: GameKind.fillBlank,
      prompt: prompt,
      options: options,
      correct: correct,
    );
  }

  /// The next ayah, shown in full, then the full text of the one after it.
  static GameRound _nextAyah(List<String> texts, Random r) {
    final i = r.nextInt(texts.length - 1);
    final pool = [
      for (var j = 0; j < texts.length; j++)
        if (j != i + 1) displayOf(texts[j]),
    ];
    final (options, correct) = _options(displayOf(texts[i + 1]), pool, r);
    return ChoiceRound(
      kind: GameKind.nextAyah,
      prompt: displayOf(texts[i]),
      options: options,
      correct: correct,
    );
  }

  /// An ayah shown in full; the player picks the full ayah that came before.
  static GameRound _lastWordNext(List<String> texts, Random r) {
    final i = 1 + r.nextInt(texts.length - 1);
    final pool = [
      for (var j = 0; j < texts.length; j++)
        if (j != i - 1) displayOf(texts[j]),
    ];
    final (options, correct) = _options(displayOf(texts[i - 1]), pool, r);
    return ChoiceRound(
      kind: GameKind.lastWordNext,
      prompt: displayOf(texts[i]),
      options: options,
      correct: correct,
    );
  }

  /// An ayah shown in full; the player picks its number.
  static GameRound _whichAyah(List<String> texts, Random r) {
    final i = r.nextInt(texts.length);
    final numbers = [for (var j = 0; j < texts.length; j++) '${j + 1}'];
    final (options, correct) = _options('${i + 1}', numbers, r, count: 4);
    return ChoiceRound(
      kind: GameKind.whichAyah,
      prompt: displayOf(texts[i]),
      options: options,
      correct: correct,
    );
  }

  /// A number shown; the player picks the full text of that ayah.
  static GameRound _openingPick(List<String> texts, Random r) {
    final i = r.nextInt(texts.length);
    final pool = [
      for (var j = 0; j < texts.length; j++)
        if (j != i) displayOf(texts[j]),
    ];
    final (options, correct) = _options(displayOf(texts[i]), pool, r);
    return ChoiceRound(
      kind: GameKind.openingPick,
      prompt: '${i + 1}',
      options: options,
      correct: correct,
    );
  }
}

/// Points for the game (a plain rule, tested): a correct answer gives
/// [base] points plus [streakStep] for each correct answer in a row before it,
/// up to [maxSteps] steps. A wrong answer gives nothing and ends the streak.
abstract final class GamePoints {
  static const base = 10;
  static const streakStep = 2;
  static const maxSteps = 5;

  /// Points for a correct answer after [streak] correct answers in a row.
  static int award(int streak) => base + streakStep * min(streak, maxSteps);

  /// Stars for a result: 3 when every round is right, 2 for most, else 1.
  static int stars(int correct, int total) {
    if (total == 0) return 0;
    if (correct == total) return 3;
    if (correct * 2 >= total) return 2;
    return 1;
  }
}
