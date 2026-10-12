import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../games/mini_games.dart';
import '../../models/settings.dart';
import '../../quran_data/quran_text.dart';
import '../../quran_data/surahs.dart';
import '../../ui/components/components.dart';
import '../../utils/utils.dart' show getQuranFont;

/// Rounds in one game.
const _rounds = 5;

/// Mini games (warm-up before memorizing): pick a surah and a game, answer a
/// few short rounds, earn points for each right answer. Nothing is saved and
/// nothing is graded for the memorization record.
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const GamesScreen()),
  );

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  int? _surah;

  /// The game picked, or null for a mix of all of them.
  GameKind? _game;
  bool _empty = false;

  bool _playing = false;
  List<GameRound> _deck = const [];
  int _index = 0;

  /// Right answers, points, the streak of right answers in a row, and the
  /// points the last answer gave (shown as "+N").
  int _correct = 0;
  int _points = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _gained = 0;
  bool _finished = false;

  /// Choice rounds: the option picked. Reorder: the words put in order.
  bool _answered = false;
  int? _picked;
  List<int> _order = [];

  GameRound get _round => _deck[_index];

  void _start() {
    final s = _surah;
    if (s == null) return;
    if (QuranText.instance.ayahCount() == 0) {
      QuranText.instance.loadData(Settings.instance.mushaf);
    }
    final n = surahDataForIdx(s).ayahCount;
    final texts = [
      for (var a = 0; a < n; a++)
        QuranText.instance.ayahText(toAbsoluteAyahOffset(s, a)),
    ];
    final random = Random();
    final playable = [
      for (final k in GameKind.values)
        if (MiniGames.canPlay(k, texts)) k,
    ];
    final kinds =
        _game == null
            ? playable
            : (playable.contains(_game) ? [_game!] : const <GameKind>[]);
    if (kinds.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    final deck = <GameRound>[
      for (var i = 0; i < _rounds; i++)
        if (MiniGames.round(
              kinds[random.nextInt(kinds.length)],
              texts,
              random: random,
            )
            case final GameRound r)
          r,
    ];
    setState(() {
      _empty = false;
      _deck = deck;
      _index = 0;
      _correct = 0;
      _points = 0;
      _streak = 0;
      _bestStreak = 0;
      _finished = false;
      _playing = true;
      _resetRound();
    });
  }

  void _resetRound() {
    _answered = false;
    _picked = null;
    _order = [];
    _gained = 0;
  }

  /// Scores one answer: points and streak move together.
  void _score(bool right) {
    if (right) {
      _gained = GamePoints.award(_streak);
      _points += _gained;
      _streak++;
      _correct++;
      if (_streak > _bestStreak) _bestStreak = _streak;
      AppHaptics.reveal();
    } else {
      _gained = 0;
      _streak = 0;
      AppHaptics.mistake();
    }
  }

  void _pick(int i) {
    if (_answered) return;
    final round = _round as ChoiceRound;
    setState(() {
      _answered = true;
      _picked = i;
      _score(round.isCorrect(i));
    });
  }

  void _check() {
    if (_answered) return;
    final round = _round as ReorderRound;
    final answer = [for (final k in _order) round.shuffled[k]];
    setState(() {
      _answered = true;
      _score(round.check(answer));
    });
  }

  void _next() {
    if (_index + 1 >= _deck.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _resetRound();
    });
  }

  void _backToSetup() {
    setState(() {
      _playing = false;
      _finished = false;
    });
  }

  String _title(L10n l, GameKind k) => switch (k) {
    GameKind.reorder => l.gameReorderTitle,
    GameKind.fillBlank => l.gameFillTitle,
    GameKind.nextAyah => l.gameNextTitle,
    GameKind.lastWordNext => l.gameLastNextTitle,
    GameKind.whichAyah => l.gameWhichTitle,
    GameKind.openingPick => l.gameOpeningTitle,
  };

  String _sub(L10n l, GameKind k) => switch (k) {
    GameKind.reorder => l.gameReorderSub,
    GameKind.fillBlank => l.gameFillSub,
    GameKind.nextAyah => l.gameNextSub,
    GameKind.lastWordNext => l.gameLastNextSub,
    GameKind.whichAyah => l.gameWhichSub,
    GameKind.openingPick => l.gameOpeningSub,
  };

  String _question(L10n l, GameKind k) => switch (k) {
    GameKind.reorder => l.gamesQuestionReorder,
    GameKind.fillBlank => l.gamesQuestionFill,
    GameKind.nextAyah => l.gamesQuestionNext,
    GameKind.lastWordNext => l.gamesQuestionLastNext,
    GameKind.whichAyah => l.gamesQuestionWhich,
    GameKind.openingPick => l.gamesQuestionOpening,
  };

  @override
  Widget build(BuildContext context) {
    if (_finished) return _result(context);
    if (!_playing) return _setup(context);
    return _play(context);
  }

  Widget _setup(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final s = _surah;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.moreGames,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: s == null ? l.practicePickFirst : l.gamesStart,
        icon: AppIcons.play,
        onPressed: s == null ? null : _start,
      ),
      body: ListView(
        padding: AppSpace.screen,
        children: [
          Text(l.gamesIntro, style: t.label.copyWith(color: c.inkMuted)),
          const Gap(AppSpace.s16),
          Text(l.practiceSurah, style: t.label),
          const Gap(AppSpace.s8),
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: s,
              hint: Text(l.practicePickFirst),
              items: [
                for (var i = 0; i < 114; i++)
                  DropdownMenuItem(value: i, child: Text(context.surahName(i))),
              ],
              onChanged:
                  (v) => setState(() {
                    _surah = v;
                    _empty = false;
                  }),
            ),
          ),
          const Gap(AppSpace.s16),
          ListTileRow(
            title: l.gamesMixed,
            trailing:
                _game == null
                    ? AppIcon(AppIcons.check, color: c.primary)
                    : null,
            onTap:
                () => setState(() {
                  _game = null;
                  _empty = false;
                }),
          ),
          for (final k in GameKind.values)
            ListTileRow(
              title: _title(l, k),
              subtitle: _sub(l, k),
              trailing:
                  _game == k ? AppIcon(AppIcons.check, color: c.primary) : null,
              onTap:
                  () => setState(() {
                    _game = k;
                    _empty = false;
                  }),
            ),
          if (_empty) ...[
            const Gap(AppSpace.s12),
            Text(l.gamesEmpty, style: t.label.copyWith(color: c.inkMuted)),
          ],
          const Gap(AppSpace.s12),
          Text(l.gamesRoundsNote, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }

  Widget _play(BuildContext context) {
    final l = context.l10n;
    final round = _round;
    final progress =
        '${context.num(_index + 1)} / ${context.num(_deck.length)}';
    final points = '${l.gamesPoints}: ${context.num(_points)}';
    final last = _index + 1 >= _deck.length;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: _title(l, round.kind),
        subtitle: '$progress · $points',
        onBack: _backToSetup,
        backLabel: l.back,
      ),
      bottomAction: switch (round) {
        ReorderRound() when !_answered => Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: l.gamesReset,
                onPressed:
                    _order.isEmpty ? null : () => setState(() => _order = []),
              ),
            ),
            const Gap(AppSpace.s8),
            Expanded(
              child: PrimaryButton(
                label: l.gamesCheck,
                onPressed:
                    round.shuffled.length == _order.length ? _check : null,
              ),
            ),
          ],
        ),
        _ when _answered => PrimaryButton(
          label: last ? l.gamesResultTitle : l.gamesNextRound,
          onPressed: _next,
        ),
        _ => null,
      },
      body: ListView(
        padding: AppSpace.screen,
        children: switch (round) {
          ChoiceRound() => _choiceBody(context, round),
          ReorderRound() => _reorderBody(context, round),
        },
      ),
    );
  }

  /// Feedback line under the answers: "+N" for a right answer.
  Widget _feedback(BuildContext context, bool right) {
    final l = context.l10n;
    final t = context.text;
    final c = context.colors;
    return Text(
      right ? '${l.gamesCorrect} +${context.num(_gained)}' : l.gamesWrong,
      textAlign: TextAlign.center,
      style: t.title.copyWith(color: right ? c.correct : c.mistake),
    );
  }

  List<Widget> _choiceBody(BuildContext context, ChoiceRound round) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final font = getQuranFont();
    final numericPrompt = round.kind == GameKind.openingPick;
    final picked = _picked;
    final right = picked != null && round.isCorrect(picked);
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _question(l, round.kind),
              style: t.label.copyWith(color: c.inkMuted),
            ),
            const Gap(AppSpace.s12),
            Text(
              numericPrompt
                  ? context.num(int.parse(round.prompt))
                  : round.prompt,
              textAlign: TextAlign.center,
              style: t.title.copyWith(fontFamily: font, height: 1.9),
            ),
          ],
        ),
      ),
      const Gap(AppSpace.s16),
      for (var i = 0; i < round.options.length; i++) ...[
        _OptionTile(
          label: _optionLabel(context, round, i),
          quran: round.kind != GameKind.whichAyah,
          state:
              !_answered
                  ? _OptionState.idle
                  : i == round.correct
                  ? _OptionState.correct
                  : i == picked
                  ? _OptionState.wrong
                  : _OptionState.dimmed,
          onTap: _answered ? null : () => _pick(i),
        ),
        const Gap(AppSpace.s8),
      ],
      if (_answered) ...[const Gap(AppSpace.s8), _feedback(context, right)],
    ];
  }

  String _optionLabel(BuildContext context, ChoiceRound round, int i) {
    final opt = round.options[i];
    return round.kind == GameKind.whichAyah ? context.num(int.parse(opt)) : opt;
  }

  List<Widget> _reorderBody(BuildContext context, ReorderRound round) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final bank = [
      for (var i = 0; i < round.shuffled.length; i++)
        if (!_order.contains(i)) i,
    ];
    final right =
        _answered && round.check([for (final k in _order) round.shuffled[k]]);
    return [
      Text(l.gameReorderHint, style: t.label.copyWith(color: c.inkMuted)),
      const Gap(AppSpace.s16),
      AppCard(
        child: Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          alignment: WrapAlignment.center,
          children: [
            for (final k in _order)
              SecondaryButton(
                label: round.shuffled[k],
                onPressed:
                    _answered ? null : () => setState(() => _order.remove(k)),
              ),
          ],
        ),
      ),
      const Gap(AppSpace.s16),
      Wrap(
        spacing: AppSpace.s8,
        runSpacing: AppSpace.s8,
        alignment: WrapAlignment.center,
        children: [
          for (final i in bank)
            SecondaryButton(
              label: round.shuffled[i],
              onPressed: _answered ? null : () => setState(() => _order.add(i)),
            ),
        ],
      ),
      if (_answered) ...[
        const Gap(AppSpace.s16),
        _feedback(context, right),
        if (!right) ...[
          const Gap(AppSpace.s8),
          Text(
            '${l.gamesCorrectAnswer} ${round.words.join(' ')}',
            textAlign: TextAlign.center,
            style: t.label.copyWith(color: c.inkMuted),
          ),
        ],
      ],
    ];
  }

  Widget _result(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    final c = context.colors;
    final stars = GamePoints.stars(_correct, _deck.length);
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.gamesResultTitle,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: l.gamesPlayAgain,
        icon: AppIcons.play,
        onPressed: _backToSetup,
      ),
      body: Padding(
        padding: AppSpace.screen,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${'★' * stars}${'☆' * (3 - stars)}',
              style: t.display.copyWith(color: c.accent),
            ),
            const Gap(AppSpace.s16),
            Text('${l.gamesPoints}: ${context.num(_points)}', style: t.title),
            const Gap(AppSpace.s8),
            Text(
              '${context.num(_correct)} / ${context.num(_deck.length)}',
              style: t.label.copyWith(color: c.inkMuted),
            ),
            const Gap(AppSpace.s8),
            Text(
              '${l.gamesBestStreak}: ${context.num(_bestStreak)}',
              style: t.label.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

/// One answer of a choice round. Its colour shows the result once answered:
/// green for the right one, red for a wrong pick, the rest fade.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.quran,
    required this.state,
    required this.onTap,
  });

  final String label;

  /// Ayah text (Quran font) or a plain number.
  final bool quran;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final (Color bg, Color border) = switch (state) {
      _OptionState.correct => (c.correct.withValues(alpha: 0.14), c.correct),
      _OptionState.wrong => (c.mistake.withValues(alpha: 0.12), c.mistake),
      _ => (c.surface, c.hairline),
    };
    final text = t.body.copyWith(
      fontFamily: quran ? getQuranFont() : null,
      height: quran ? 1.9 : null,
      color: state == _OptionState.dimmed ? c.inkMuted : null,
    );
    return Opacity(
      opacity: state == _OptionState.dimmed ? 0.5 : 1,
      child: Material(
        color: c.surface.withValues(alpha: 0),
        child: InkWell(
          borderRadius: AppRadius.cardAll,
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.micro),
            padding: const EdgeInsets.all(AppSpace.s16),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadius.cardAll,
              border: Border.all(color: border, width: 1.5),
            ),
            child: Text(label, textAlign: TextAlign.center, style: text),
          ),
        ),
      ),
    );
  }
}
