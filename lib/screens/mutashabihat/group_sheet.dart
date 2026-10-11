import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../mutashabihat/groups.dart';
import '../../mutashabihat/word_diff.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../review/review_session_screen.dart';
import 'verse_card.dart';

/// The similar verses of an ayah, stacked, with the words that differ
/// from it highlighted (PLAN 8.3, 8.5).
class MutGroupSheet extends StatelessWidget {
  const MutGroupSheet({super.key, required this.group, required this.base});

  final MutGroup group;

  /// The member the user came from; others are compared with it.
  final AyahSpan base;

  /// Opens the sheet for [ayah] if it belongs to a group.
  static Future<void> showForAyah(BuildContext context, int ayah) async {
    final index = MutashabihatIndex.cached;
    final ids = index?.groupsOfAyah(ayah) ?? const [];
    if (index == null || ids.isEmpty) return;
    final g = index.byId(ids.first)!;
    final base = g.members.firstWhere(
      (m) => m.ayahs.contains(ayah),
      orElse: () => g.members.first,
    );
    await AppBottomSheet.show<void>(
      context,
      MutGroupSheet(group: g, base: base),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final baseWords = wordsOfSpan(base);
    final others = [
      for (final m in group.members)
        if (m != base) m,
    ];
    return AppBottomSheet(
      title: l.mutEyebrow,
      subtitle: spanPlace(context, base),
      actions: [
        PrimaryButton(
          label: l.mutPracticeGroup,
          icon: AppIcons.play,
          onPressed: () {
            final app = AppScope.read(context);
            final nav = Navigator.of(context);
            nav.pop();
            nav.push(
              MaterialPageRoute<void>(
                builder:
                    (_) => AppScope(
                      state: app,
                      child: ReviewSessionScreen(
                        items: [MutGroupItem(group.id)],
                        practice: true,
                      ),
                    ),
              ),
            );
          },
        ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.55,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            VerseCard(span: base),
            for (final m in others) ...[
              const Gap(AppSpace.s8),
              VerseCard(
                span: m,
                differs: diffWords(baseWords, wordsOfSpan(m)).$2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
