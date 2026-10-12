import 'package:flutter/material.dart';

import '../../app/l10n.dart';
import '../../mutashabihat/groups.dart';
import '../../mutashabihat/word_diff.dart';
import '../../quran_data/quran_text.dart';
import '../../ui/components/components.dart';
import '../../utils/utils.dart' show getQuranFont;

/// «البقرة: ٢٥٥» or «البقرة: ٥٣–٥٤» for a span.
String spanPlace(BuildContext context, AyahSpan s) {
  final first = context.surahAyah(s.first);
  if (s.ayahs.length == 1) return first;
  final lastText = context.surahAyah(s.last);
  return '$first–${lastText.split(' ').last}';
}

/// Words of a span in the mushaf font. Words marked in [differs] take the
/// similar-verse color with a quiet underline (PLAN 8.5); with [veil] they
/// are hidden under a soft veil instead, keeping their width.
class VerseText extends StatelessWidget {
  const VerseText({
    super.key,
    required this.words,
    this.differs,
    this.veil = false,
    this.size = 24,
    this.trailingEllipsis = false,
    this.leadingEllipsis = false,
  });

  final List<String> words;
  final List<bool>? differs;
  final bool veil;
  final double size;
  final bool trailingEllipsis;
  final bool leadingEllipsis;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = AppTextStyles.mushafWord(
      c.ink,
      size: size,
      family: getQuranFont(),
    );
    final diff = base.copyWith(
      color: c.mutashabih,
      decoration: TextDecoration.underline,
      decorationColor: c.mutashabih.withValues(alpha: 0.45),
      decorationThickness: 1,
    );
    final veiled = base.copyWith(
      color: Colors.transparent,
      backgroundColor: c.ink.withValues(alpha: 0.07),
    );
    // The mushaf fonts have no ellipsis glyph.
    final dots = context.text.body.copyWith(color: c.inkMuted);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          if (leadingEllipsis) TextSpan(text: '… ', style: dots),
          for (var i = 0; i < words.length; i++) ...[
            TextSpan(
              text: words[i],
              style:
                  (differs != null && i < differs!.length && differs![i])
                      ? (veil ? veiled : diff)
                      : null,
            ),
            if (i < words.length - 1) const TextSpan(text: ' '),
          ],
          if (trailingEllipsis) TextSpan(text: ' …', style: dots),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
  }
}

/// A verse in a card with its place above (PLAN 8.5: stacked cards).
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.span,
    this.differs,
    this.veil = false,
    this.showPlace = true,
    this.eyebrow,
    this.onTap,
  });

  final AyahSpan span;
  final List<bool>? differs;
  final bool veil;
  final bool showPlace;
  final String? eyebrow;

  /// Makes the card tappable, with the usual pressed state.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    if (QuranText.instance.ayahCount() == 0) return const SizedBox.shrink();
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s16,
        AppSpace.s12,
        AppSpace.s16,
        AppSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showPlace || eyebrow != null)
            Text(
              eyebrow ?? spanPlace(context, span),
              style: t.label.copyWith(color: c.inkMuted),
            ),
          const Gap(AppSpace.s4),
          VerseText(words: wordsOfSpan(span), differs: differs, veil: veil),
        ],
      ),
    );
  }
}

/// One answer in a multiple-choice drill, with quiet right/wrong feedback.
enum OptionState { idle, right, wrong, dimmed }

class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.child,
    required this.state,
    this.onTap,
  });

  final Widget child;
  final OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final border = switch (state) {
      OptionState.right => c.correct,
      OptionState.wrong => c.mistake,
      _ => c.hairline,
    };
    return AnimatedOpacity(
      opacity: state == OptionState.dimmed ? 0.5 : 1,
      duration: AppMotion.of(context, AppMotion.standard),
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.standard),
        decoration: BoxDecoration(
          color:
              state == OptionState.right
                  ? c.correct.withValues(alpha: 0.08)
                  : state == OptionState.wrong
                  ? c.mistake.withValues(alpha: 0.06)
                  : c.surface,
          borderRadius: AppRadius.cardAll,
          border: Border.all(
            color: border,
            width: state == OptionState.idle ? 1 : 1.5,
          ),
        ),
        child: Pressable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s16,
              vertical: AppSpace.s12,
            ),
            child: Row(
              children: [
                Expanded(child: child),
                if (state == OptionState.right)
                  AppIcon(AppIcons.checkCircle, color: c.correct, size: 20),
                if (state == OptionState.wrong)
                  AppIcon(AppIcons.close, color: c.mistake, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
