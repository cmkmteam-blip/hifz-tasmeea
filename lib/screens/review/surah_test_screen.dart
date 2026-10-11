import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/quran_text.dart';
import '../../quran_data/surahs.dart';
import '../../review/review_store.dart';
import '../../review/scheduler.dart';
import '../../review/surah_test.dart';
import '../../ui/components/components.dart';
import '../../utils/utils.dart' show getQuranFont;
import '../onboarding/memorized_selector.dart' show MemorizedPages;

/// The random surah test (PLAN 7.8): choose a memorized surah, recite
/// random ayahs from it with a cue, say how each went; the ayahs missed
/// become weak ayahs in the review.
class SurahTestScreen extends StatefulWidget {
  const SurahTestScreen({super.key, this.initialSurah, this.ayahs});

  /// Preselected surah (screenshots).
  final int? initialSurah;

  /// Fixed ayahs instead of a random pick (screenshots, tests).
  final List<int>? ayahs;

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const SurahTestScreen()),
  );

  @override
  State<SurahTestScreen> createState() => _SurahTestScreenState();
}

class _SurahTestScreenState extends State<SurahTestScreen> {
  late int? _surah = widget.initialSurah;
  SurahTestCue _cue = SurahTestCue.firstWord;
  int _count = 10;

  List<int>? _ayahs;
  int _index = 0;
  bool _revealed = false;
  final Map<int, SurahTestAnswer> _answers = {};
  bool _finished = false;

  void _start() {
    final s = _surah;
    if (s == null) return;
    if (QuranText.instance.ayahCount() == 0) {
      QuranText.instance.loadData(Settings.instance.mushaf);
    }
    setState(() {
      _ayahs = widget.ayahs ?? SurahTest.pick(s, _count);
      _index = 0;
      _revealed = false;
      _answers.clear();
    });
  }

  Future<void> _answer(SurahTestAnswer a) async {
    final ayahs = _ayahs!;
    _answers[ayahs[_index]] = a;
    if (a == SurahTestAnswer.mistake) {
      AppHaptics.mistake();
    } else {
      AppHaptics.reveal();
    }
    if (_index + 1 < ayahs.length) {
      setState(() {
        _index++;
        _revealed = false;
      });
      return;
    }
    await ReviewStore.instance.addWeakAyahs(
      SurahTest.weak(_answers),
      now: AppState.clock(),
    );
    AppHaptics.success();
    if (mounted) setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_finished) return _result(context);
    final ayahs = _ayahs;
    if (ayahs == null) return _setup(context);
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.sessionItemOf(
          context.num(_index + 1),
          context.num(ayahs.length),
        ),
        subtitle: l.moreSurahTest,
        actions: [
          GhostButton(
            label: l.sessionFinish,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      bottomAction:
          _revealed
              ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.surahTestHow, style: context.text.label),
                  const Gap(AppSpace.s8),
                  RatingButtons(
                    ratings: [
                      for (final r in RatingChoices.offered())
                        RatingOption(ratingLabel(l, r)),
                    ],
                    onRate:
                        (i) => _answer(switch (RatingChoices.offered()[i]) {
                          ReviewRating.again => SurahTestAnswer.mistake,
                          ReviewRating.hard => SurahTestAnswer.hint,
                          _ => SurahTestAnswer.mastered,
                        }),
                  ),
                ],
              )
              : SecondaryButton(
                label: l.surahTestReveal,
                icon: AppIcons.eye,
                onPressed: () {
                  AppHaptics.reveal();
                  setState(() => _revealed = true);
                },
              ),
      body: Column(
        children: [
          LinearProgressIndicator(value: _index / ayahs.length, minHeight: 2),
          Expanded(
            child: _AyahCard(
              key: ValueKey(ayahs[_index]),
              ayah: ayahs[_index],
              cue: _cue,
              revealed: _revealed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    final c = context.colors;
    final s = Settings.instance;
    final surahs =
        MemorizedPages.fullSurahs(s.memorizedPages, s.mushaf).toList()..sort();
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.moreSurahTest,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction:
          surahs.isEmpty
              ? null
              : PrimaryButton(
                label: l.surahTestStart,
                icon: AppIcons.play,
                onPressed: _surah == null ? null : _start,
              ),
      body:
          surahs.isEmpty
              ? Padding(
                padding: AppSpace.screen,
                child: EmptyState(message: l.surahTestNone),
              )
              : ListView(
                children: [
                  Padding(
                    padding: AppSpace.screen,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.surahTestCue, style: t.label),
                        const Gap(AppSpace.s8),
                        SegmentedControl<SurahTestCue>(
                          segments: [
                            Segment(SurahTestCue.none, l.surahTestCueNone),
                            Segment(
                              SurahTestCue.firstWord,
                              l.surahTestCueFirstWord,
                            ),
                            Segment(
                              SurahTestCue.previous,
                              l.surahTestCuePrevious,
                            ),
                          ],
                          selected: _cue,
                          onChanged: (v) => setState(() => _cue = v),
                        ),
                        const Gap(AppSpace.s16),
                        Text(l.surahTestCount, style: t.label),
                        const Gap(AppSpace.s8),
                        SegmentedControl<int>(
                          segments: [
                            for (final n in [5, 10, 15])
                              Segment(n, context.num(n)),
                          ],
                          selected: _count,
                          onChanged: (v) => setState(() => _count = v),
                        ),
                      ],
                    ),
                  ),
                  SectionHeader(l.surahTestPick),
                  for (final i in surahs)
                    ListTileRow(
                      title: context.surahName(i),
                      subtitle: context.ayahs(surahDataForIdx(i).ayahCount),
                      trailing:
                          i == _surah
                              ? AppIcon(AppIcons.check, color: c.primary)
                              : null,
                      onTap: () => setState(() => _surah = i),
                    ),
                ],
              ),
    );
  }

  Widget _result(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final total = _answers.length;
    final mastered = SurahTest.mastered(_answers);
    final weak = SurahTest.weak(_answers);
    final value = total == 0 ? 0.0 : mastered / total;
    return AppScaffold(
      bottomAction: PrimaryButton(
        label: l.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProgressRing(
              value: value,
              size: 120,
              stroke: 8,
              label: AppNumbers.percent(context, value),
              color: value >= 0.9 ? c.correct : c.primary,
            ),
            const Gap(AppSpace.s24),
            Semantics(
              header: true,
              child: Text(l.surahTestResultTitle, style: t.display),
            ),
            const Gap(AppSpace.s8),
            Text(
              l.surahTestResultBody(context.num(mastered), context.num(total)),
              style: t.body,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.s4),
            Text(
              weak.isEmpty ? l.surahTestAllGood : l.surahTestWeakNote,
              style: t.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
            if (weak.isNotEmpty) ...[
              const Gap(AppSpace.s16),
              Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                alignment: WrapAlignment.center,
                children: [
                  for (final a in weak)
                    AppChip(
                      label: context.surahAyah(a),
                      dotColor: c.hesitation,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One ayah of the test: where it is, the cue, then the ayah.
class _AyahCard extends StatelessWidget {
  const _AyahCard({
    super.key,
    required this.ayah,
    required this.cue,
    required this.revealed,
  });

  final int ayah;
  final SurahTestCue cue;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final text = QuranText.instance;
    final full = text.spaceSplittedAyahText(ayah);
    final surah = surahForAyah(ayah);
    final first = toSurahAyahOffset(surah, ayah) == 0;
    final quran = AppTextStyles.mushafWord(
      c.ink,
      size: 26,
      family: getQuranFont(),
    );
    String? cueLabel;
    String? cueText;
    switch (cue) {
      case SurahTestCue.none:
        break;
      case SurahTestCue.firstWord:
        cueLabel = l.surahTestStartsWith;
        cueText = full.split(' ').first;
      case SurahTestCue.previous when !first:
        cueLabel = l.surahTestBefore;
        cueText = text.spaceSplittedAyahText(ayah - 1);
      case SurahTestCue.previous:
        cueLabel = l.surahTestStartsWith;
        cueText = full.split(' ').first;
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpace.gutter),
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.surahAyah(ayah), style: t.title),
              const Gap(AppSpace.s4),
              Text(
                l.surahTestRecite,
                style: t.body.copyWith(color: c.inkMuted),
              ),
              if (cueText != null) ...[
                const Gap(AppSpace.s16),
                Text(cueLabel!, style: t.label.copyWith(color: c.inkMuted)),
                const Gap(AppSpace.s4),
                Text(
                  cueText,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: quran.copyWith(color: c.inkMuted),
                ),
              ],
              const Gap(AppSpace.s20),
              AnimatedCrossFade(
                duration: AppMotion.of(context, AppMotion.standard),
                crossFadeState:
                    revealed
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                firstChild: Container(
                  height: 96,
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: AppRadius.cardAll,
                  ),
                  child: const Center(child: Ornament(size: 56, opacity: 0.5)),
                ),
                secondChild: Text(
                  full,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: quran,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
