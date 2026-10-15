import 'package:flutter/material.dart';

import '../format.dart';
import '../ornament/ornaments.dart';
import '../theme/app_theme.dart';

/// A word's display state in recall, marking and recitation-check modes.
enum WordState {
  normal,
  hidden,
  firstLetter,
  revealed,
  mistake,
  asrCorrect,
  asrMissing,
  asrSubstituted,

  /// A near miss the recognizer may have got wrong; not a mistake until
  /// the student confirms it (PLAN 11d.1).
  asrDoubt,
}

/// Mistake types (PLAN 7).
enum MistakeMark { forgot, similar, hesitation, pronunciation, added }

/// Color and underline style per mistake type. The underline style differs
/// per type so the meaning never depends on color alone.
extension MistakeStyle on MistakeMark {
  Color color(AppColors c) => switch (this) {
    MistakeMark.forgot => c.mistake,
    MistakeMark.similar => c.mutashabih,
    MistakeMark.hesitation => c.hesitation,
    MistakeMark.pronunciation => c.hint,
    MistakeMark.added => c.mistake,
  };

  TextDecorationStyle get decoration => switch (this) {
    MistakeMark.forgot => TextDecorationStyle.solid,
    MistakeMark.similar => TextDecorationStyle.double,
    MistakeMark.hesitation => TextDecorationStyle.dashed,
    MistakeMark.pronunciation => TextDecorationStyle.dotted,
    MistakeMark.added => TextDecorationStyle.wavy,
  };
}

/// One Quran word. Hidden and first-letter states keep the word's exact
/// width so lines never reflow while reciting from memory.
class WordToken extends StatefulWidget {
  const WordToken({
    super.key,
    required this.word,
    this.state = WordState.normal,
    this.mistakeType,
    this.style,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  final String word;
  final WordState state;

  /// Required for [WordState.mistake].
  final MistakeMark? mistakeType;

  /// Mushaf text style; defaults to the Uthmani mushaf font at 26.
  final TextStyle? style;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  /// The first letter with its marks, in its connected (initial) form:
  /// a zero-width joiner after it keeps Arabic shaping as in the word.
  static String firstLetter(String word) {
    final chars = word.characters;
    if (chars.isEmpty) return '';
    return '${chars.first}‍';
  }

  @override
  State<WordToken> createState() => _WordTokenState();
}

class _WordTokenState extends State<WordToken>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(WordToken old) {
    super.didUpdateWidget(old);
    final became = widget.state != old.state;
    if (!became) return;
    if (widget.state == WordState.revealed) {
      _run(AppMotion.standard);
    } else if (widget.state == WordState.mistake) {
      _run(AppMotion.page);
    }
  }

  void _run(Duration d) {
    final duration = AppMotion.of(context, d);
    if (duration == Duration.zero) {
      _anim.value = 1;
      return;
    }
    _anim
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = widget.style ?? AppTextStyles.mushafWord(c.ink);

    final transparent = base.copyWith(color: base.color!.withValues(alpha: 0));

    Widget word;
    switch (widget.state) {
      case WordState.normal:
        word = Text(widget.word, style: base);
      case WordState.hidden:
        word = Stack(
          children: [
            Text(widget.word, style: transparent),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (base.fontSize ?? 26) * 0.55,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: AppRadius.chipAll,
                    border: Border.all(color: c.hairline),
                  ),
                ),
              ),
            ),
          ],
        );
      case WordState.firstLetter:
        word = Stack(
          children: [
            Text(widget.word, style: transparent),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (base.fontSize ?? 26) * 0.55,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: c.hairline, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              child: Text(
                WordToken.firstLetter(widget.word),
                style: base.copyWith(color: c.hint),
              ),
            ),
          ],
        );
      case WordState.revealed:
        word = AnimatedBuilder(
          animation: _anim,
          builder: (context, child) {
            final v = AppMotion.enter.transform(_anim.value);
            return Opacity(
              opacity: v,
              child: Transform.translate(
                offset: Offset(0, AppMotion.revealRise * (1 - v)),
                child: child,
              ),
            );
          },
          child: Text(widget.word, style: base),
        );
      case WordState.mistake:
        final type = widget.mistakeType ?? MistakeMark.forgot;
        final color = type.color(c);
        word = AnimatedBuilder(
          animation: _anim,
          builder: (context, child) {
            // Soft pulse: a stronger tint that settles to a light one.
            final pulse = 1 - AppMotion.enter.transform(_anim.value);
            return DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12 + 0.18 * pulse),
                borderRadius: AppRadius.chipAll,
              ),
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              widget.word,
              style: base.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: color,
                decorationStyle: type.decoration,
                decorationThickness: 2,
              ),
            ),
          ),
        );
      case WordState.asrCorrect:
        word = Text(widget.word, style: base.copyWith(color: c.correct));
      case WordState.asrMissing:
        word = Text(
          widget.word,
          style: base.copyWith(
            color: c.mistake.withValues(alpha: 0.75),
            decoration: TextDecoration.underline,
            decorationColor: c.mistake,
            decorationStyle: TextDecorationStyle.dotted,
            decorationThickness: 2,
          ),
        );
      case WordState.asrSubstituted:
        word = Text(
          widget.word,
          style: base.copyWith(
            color: c.mistake,
            decoration: TextDecoration.underline,
            decorationColor: c.mistake,
            decorationStyle: TextDecorationStyle.wavy,
            decorationThickness: 1.5,
          ),
        );
      case WordState.asrDoubt:
        word = Text(
          widget.word,
          style: base.copyWith(
            color: c.hesitation,
            decoration: TextDecoration.underline,
            decorationColor: c.hesitation,
            decorationStyle: TextDecorationStyle.dotted,
            decorationThickness: 1.5,
          ),
        );
    }

    final hiddenToReader =
        widget.state == WordState.hidden ||
        widget.state == WordState.firstLetter;
    final interactive = widget.onTap != null || widget.onLongPress != null;

    return Semantics(
      label: widget.semanticLabel ?? (hiddenToReader ? null : widget.word),
      button: interactive,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: word,
      ),
    );
  }
}

/// Frame around a mushaf page: a double hairline border in the accent
/// color like a printed mushaf, the surah and juz in the header, the page
/// number in a small star at the bottom.
class MushafPageFrame extends StatelessWidget {
  const MushafPageFrame({
    super.key,
    required this.child,
    required this.pageNumber,
    this.surahName,
    this.juzLabel,
  });

  final Widget child;
  final int pageNumber;
  final String? surahName;
  final String? juzLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final caption = t.caption.copyWith(color: c.inkMuted, height: 1.4);
    final rule = c.accent.withValues(alpha: 0.55);

    return ColoredBox(
      color: c.background,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s12),
        child: Column(
          children: [
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  if (surahName != null)
                    Text(
                      surahName!,
                      style: caption.copyWith(
                        fontFamily: AppFonts.display,
                        fontSize: 14,
                      ),
                    ),
                  const Spacer(),
                  if (juzLabel != null) Text(juzLabel!, style: caption),
                ],
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: rule, width: 1),
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: Border.all(color: rule, width: 0.6),
                      borderRadius: const BorderRadius.all(Radius.circular(2)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s12,
                        vertical: AppSpace.s8,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(AppSpace.s4),
            SizedBox(
              height: 32,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Ornament(
                    kind: OrnamentKind.star,
                    size: 32,
                    opacity: 0.6,
                    color: c.accent,
                  ),
                  Text(
                    AppNumbers.of(context, pageNumber),
                    style: caption.copyWith(
                      fontSize: 11,
                      color: c.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
