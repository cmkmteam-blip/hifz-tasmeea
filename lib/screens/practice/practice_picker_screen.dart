import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/para_bounds.dart';
import '../../quran_data/surahs.dart';
import '../../review/recall.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../review/review_session_screen.dart';
import '../review/surah_test_screen.dart';

/// The kinds of test offered for a chosen surah and ayah range.
enum PracticeTest { nextAyah, ayahEnding, mix, surah }

/// Practice (quick test and extra review): choose a surah and an ayah range,
/// then a test. Page tests cover the mushaf pages that hold the ayahs; the
/// surah test asks only the chosen ayahs.
class PracticePickerScreen extends StatefulWidget {
  const PracticePickerScreen({super.key});

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const PracticePickerScreen()),
  );

  /// Up to [count] of [pages] (sorted), memorized ones first when there are
  /// any. Pure; tested.
  static List<int> practicePages(
    List<int> pages, {
    required List<int> memorized,
    int count = 10,
    Random? random,
  }) {
    final known = memorized.toSet();
    final pool = pages.where(known.contains).toList();
    final pick =
        (pool.isEmpty ? [...pages] : pool)..shuffle(random ?? Random());
    return pick.take(count).toList()..sort();
  }

  /// The distinct mushaf pages holding [absAyahs] (absolute ayah indexes).
  static List<int> pagesForAyahs(List<int> absAyahs, Mushaf mushaf) =>
      {
          for (final a in absAyahs)
            if (getPageForAyah(a, mushaf) >= 0) getPageForAyah(a, mushaf),
        }.toList()
        ..sort();

  @override
  State<PracticePickerScreen> createState() => _PracticePickerScreenState();
}

class _PracticePickerScreenState extends State<PracticePickerScreen> {
  int? _surah;
  int _from = 1;
  int _to = 1;
  PracticeTest _test = PracticeTest.nextAyah;

  int get _count => _surah == null ? 0 : surahDataForIdx(_surah!).ayahCount;

  void _pickSurah(int? s) {
    if (s == null) return;
    setState(() {
      _surah = s;
      _from = 1;
      _to = surahDataForIdx(s).ayahCount;
    });
  }

  void _setFrom(int v) {
    setState(() {
      _from = v;
      if (_to < _from) _to = _from;
    });
  }

  void _setTo(int v) {
    setState(() {
      _to = v;
      if (_from > _to) _from = _to;
    });
  }

  String _label(L10n l, PracticeTest t) => switch (t) {
    PracticeTest.nextAyah => l.quizModeNext,
    PracticeTest.ayahEnding => l.quizModeEnd,
    PracticeTest.mix => l.quizModeMix,
    PracticeTest.surah => l.moreSurahTest,
  };

  void _start() {
    final s = _surah;
    if (s == null) return;
    final app = AppScope.read(context);
    final nav = Navigator.of(context);
    final ayahs = [
      for (var a = _from; a <= _to; a++) toAbsoluteAyahOffset(s, a - 1),
    ];
    if (_test == PracticeTest.surah) {
      nav.push(
        MaterialPageRoute<void>(
          builder:
              (_) => AppScope(
                state: app,
                child: SurahTestScreen(initialSurah: s, ayahs: ayahs),
              ),
        ),
      );
      return;
    }
    final settings = Settings.instance;
    final pages = PracticePickerScreen.practicePages(
      PracticePickerScreen.pagesForAyahs(ayahs, settings.mushaf),
      memorized: settings.memorizedPages,
    );
    final mode = switch (_test) {
      PracticeTest.ayahEnding => RecallMode.ayahEnding,
      PracticeTest.nextAyah => RecallMode.nextAyah,
      _ => Random().nextBool() ? RecallMode.nextAyah : RecallMode.ayahEnding,
    };
    nav.push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(
                items: [for (final p in pages) PageItem(p, PageReason.due)],
                initialMode: mode,
                practice: true,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final s = _surah;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.quizSelectTitle,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: s == null ? l.practicePickFirst : l.quizStart,
        icon: AppIcons.play,
        onPressed: s == null ? null : _start,
      ),
      body: ListView(
        padding: AppSpace.screen,
        children: [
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
              onChanged: _pickSurah,
            ),
          ),
          if (s != null) ...[
            const Gap(AppSpace.s16),
            Row(
              children: [
                Expanded(
                  child: _AyahPicker(
                    label: l.practiceFrom,
                    value: _from,
                    count: _count,
                    onChanged: _setFrom,
                  ),
                ),
                const Gap(AppSpace.s12),
                Expanded(
                  child: _AyahPicker(
                    label: l.practiceTo,
                    value: _to,
                    count: _count,
                    onChanged: _setTo,
                  ),
                ),
              ],
            ),
          ],
          const Gap(AppSpace.s24),
          Text(l.quizMode, style: t.label),
          const Gap(AppSpace.s8),
          for (final test in PracticeTest.values)
            ListTileRow(
              title: _label(l, test),
              trailing:
                  test == _test
                      ? AppIcon(AppIcons.check, color: c.primary)
                      : null,
              onTap: () => setState(() => _test = test),
            ),
          const Gap(AppSpace.s12),
          Text(l.practiceNote, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}

class _AyahPicker extends StatelessWidget {
  const _AyahPicker({
    required this.label,
    required this.value,
    required this.count,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: t.label),
        const Gap(AppSpace.s4),
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            isExpanded: true,
            value: value,
            items: [
              for (var n = 1; n <= count; n++)
                DropdownMenuItem(value: n, child: Text(context.num(n))),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}
