import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/dates.dart';
import '../../app/l10n.dart';
import '../../mutashabihat/groups.dart';
import '../../mutashabihat/mistake_notebook.dart';
import '../../mutashabihat/word_diff.dart';
import '../../review/review_store.dart';
import '../../quran_data/quran_text.dart';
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
            const Gap(AppSpace.s16),
            _MistakeLog(groupId: group.id, ayah: base.ayahs.first),
          ],
        ),
      ),
    );
  }
}

/// The user's own mistakes in this group (PLAN 11d.1): log one for the
/// ayah shown, and see the last few with their dates.
class _MistakeLog extends StatefulWidget {
  const _MistakeLog({required this.groupId, required this.ayah});

  final int groupId;
  final int ayah;

  @override
  State<_MistakeLog> createState() => _MistakeLogState();
}

class _MistakeLogState extends State<_MistakeLog> {
  MistakeNotebook? _book;
  int? _word;
  late final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final book = await MistakeNotebookStore.load(ReviewStore.instance.store);
    if (!mounted) return;
    setState(() => _book = book);
    _noteCtrl.text = book.noteFor(widget.groupId);
  }

  Future<void> _saveNote() async {
    final current = _book ?? const MistakeNotebook();
    final next = current.withGroupNote(widget.groupId, _noteCtrl.text);
    setState(() => _book = next);
    await MistakeNotebookStore.save(ReviewStore.instance.store, next);
  }

  Future<void> _log() async {
    final current = _book ?? const MistakeNotebook();
    final next = current.add(
      MistakeEntry(
        at: AppState.clock(),
        groupId: widget.groupId,
        ayah: widget.ayah,
        word: _word,
      ),
    );
    setState(() {
      _book = next;
      _word = null;
    });
    AppHaptics.reveal();
    await MistakeNotebookStore.save(ReviewStore.instance.store, next);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final mine = (_book ?? const MistakeNotebook()).forGroup(widget.groupId);
    final words = wordsOfText(QuranText.instance.ayahText(widget.ayah));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.mistakeLogTitle, style: t.bodyStrong),
        const Gap(AppSpace.s8),
        DropdownButtonFormField<int?>(
          initialValue: _word,
          decoration: InputDecoration(labelText: l.mistakeWordLabel),
          items: [
            DropdownMenuItem<int?>(value: null, child: Text(l.mistakeWordNone)),
            for (var i = 0; i < words.length; i++)
              DropdownMenuItem<int?>(value: i, child: Text(words[i])),
          ],
          onChanged: (v) => setState(() => _word = v),
        ),
        const Gap(AppSpace.s8),
        if (mine.isEmpty)
          Text(
            l.mistakeLogEmpty,
            style: t.caption.copyWith(color: c.inkMuted),
          )
        else
          for (final e in mine.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s4),
              child: Text(
                '${AppDates.gregorian(context, e.at)} · ${l.mistakeLogAyah(context.num(e.ayah + 1))}${e.word != null && e.word! < words.length ? ' · ${words[e.word!]}' : ''}',
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ),
        const Gap(AppSpace.s8),
        SecondaryButton(label: l.mistakeLogAction, onPressed: _log),
        const Gap(AppSpace.s16),
        TextField(
          controller: _noteCtrl,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(labelText: l.mistakeGroupNote),
          onEditingComplete: _saveNote,
          onTapOutside: (_) => _saveNote(),
        ),
      ],
    );
  }
}
