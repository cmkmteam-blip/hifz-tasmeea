import 'package:flutter/material.dart';

import '../app/l10n.dart';
import '../data/database.dart' show MistakeType;
import '../ui/components/components.dart';
import 'ayah_listen_button.dart';

/// Labels and colors of mistake types (PLAN 7).
extension MistakeTypeLook on MistakeType {
  String label(L10n l) => switch (this) {
    MistakeType.forgot => l.mistakeForgot,
    MistakeType.mutashabih => l.mistakeMutashabih,
    MistakeType.hesitation => l.mistakeHesitation,
    MistakeType.pronunciation => l.mistakePronunciation,
    MistakeType.addedWord => l.mistakeAdded,
    MistakeType.marked => l.mistakeMarked,
  };

  /// What the type means, and which line is drawn under the word.
  String hint(L10n l) => switch (this) {
    MistakeType.forgot || MistakeType.marked => l.mistakeForgotHint,
    MistakeType.mutashabih => l.mistakeMutashabihHint,
    MistakeType.hesitation => l.mistakeHesitationHint,
    MistakeType.pronunciation => l.mistakePronunciationHint,
    MistakeType.addedWord => l.mistakeAddedHint,
  };

  /// How it is drawn: color and underline style (PLAN 3; never color
  /// alone). A word marked without a type looks like "forgot".
  MistakeMark get mark => switch (this) {
    MistakeType.forgot || MistakeType.marked => MistakeMark.forgot,
    MistakeType.mutashabih => MistakeMark.similar,
    MistakeType.hesitation => MistakeMark.hesitation,
    MistakeType.pronunciation => MistakeMark.pronunciation,
    MistakeType.addedWord => MistakeMark.added,
  };

  Color color(AppColors c) => mark.color(c);

  /// The types offered when marking a word, in this order.
  static const choices = [
    MistakeType.forgot,
    MistakeType.mutashabih,
    MistakeType.hesitation,
    MistakeType.pronunciation,
    MistakeType.addedWord,
  ];
}

/// Long-press a word → what kind of mistake was it?
class MistakeTypeSheet extends StatelessWidget {
  const MistakeTypeSheet({super.key, this.word, this.surah, this.ayah});

  /// The word, shown in the mushaf font above the choices.
  final Widget? word;

  /// The ayah of the word (1-based), to offer listening to it.
  final int? surah;
  final int? ayah;

  static Future<MistakeType?> show(
    BuildContext context, {
    Widget? word,
    int? surah,
    int? ayah,
  }) => AppBottomSheet.show<MistakeType>(
    context,
    MistakeTypeSheet(word: word, surah: surah, ayah: ayah),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return AppBottomSheet(
      title: l.mistakeSheetTitle,
      subtitle: l.mistakeSheetBody,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (word != null) ...[Center(child: word!), const Gap(AppSpace.s8)],
            if (surah != null && ayah != null) ...[
              AyahListenButton(surah: surah!, ayah: ayah!),
              const Gap(AppSpace.s8),
            ],
            for (final t in MistakeTypeLook.choices)
              ListTileRow(
                title: t.label(l),
                subtitle: t.hint(l),
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: t.color(c),
                    shape: BoxShape.circle,
                  ),
                ),
                onTap: () {
                  AppHaptics.mistake();
                  Navigator.of(context).pop(t);
                },
              ),
          ],
        ),
      ),
    );
  }
}
