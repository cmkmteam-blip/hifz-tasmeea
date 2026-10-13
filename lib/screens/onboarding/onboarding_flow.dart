import 'package:flutter/material.dart';

import '../../app/l10n.dart';
import '../../app/languages.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/surahs.dart';
import '../../ui/brand/brand_mark.dart';
import '../../ui/components/components.dart';
import 'memorized_selector.dart';

const _minuteChoices = [10, 20, 30, 45, 60];

/// Onboarding (PLAN 4.3): four calm steps, skippable after the first, then
/// a summary. Answers are saved to [Settings] when finished.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.onFinished,
    this.initialStep = 0,
    this.initialSummary = false,
  });

  final VoidCallback onFinished;

  /// Where to open (screenshots and tests).
  final int initialStep;
  final bool initialSummary;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  late int _step = widget.initialStep;
  late bool _summary = widget.initialSummary;
  List<int> _pages = List.of(Settings.instance.memorizedPages);
  int _minutes = Settings.instance.dailyMinutes;
  bool _learningNew = Settings.instance.learningNew;
  int _newPage = Settings.instance.newPosition;
  int _newLines = Settings.instance.newLinesPerDay;

  void _next() {
    if (_step < 3) {
      setState(() {
        // Nothing memorized yet: this user is here to memorize.
        if (_step == 1 && _pages.isEmpty) _learningNew = true;
        _step++;
      });
    } else {
      setState(() => _summary = true);
    }
  }

  void _back() {
    if (_summary) {
      setState(() => _summary = false);
    } else if (_step > 0) {
      setState(() => _step--);
    }
  }

  void _finish() {
    final s = Settings.instance;
    s.memorizedPages = _pages;
    s.dailyMinutes = _minutes;
    s.learningNew = _learningNew;
    s.newPosition = _newPage;
    s.newLinesPerDay = _newLines;
    s.onboardingDone = true;
    AppHaptics.success();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final skip = GhostButton(label: l.skip, onPressed: _summary ? null : _next);
    final Widget page;
    if (_summary) {
      page = _Summary(
        key: const ValueKey('summary'),
        pages: _pages,
        minutes: _minutes,
        learningNew: _learningNew,
        newLines: _newLines,
        onDone: _finish,
      );
    } else {
      page = switch (_step) {
        0 => OnboardingStep(
          key: const ValueKey(0),
          step: 0,
          stepCount: 4,
          ornament: true,
          title: l.onbWelcomeTitle,
          message: l.onbWelcomeBody,
          content: const Align(
            alignment: AlignmentDirectional.topCenter,
            child: _LanguageButton(),
          ),
          action: PrimaryButton(label: l.start, onPressed: _next),
        ),
        1 => OnboardingStep(
          key: const ValueKey(1),
          step: 1,
          stepCount: 4,
          title: l.onbMemorizedTitle,
          message: l.onbMemorizedBody,
          skip: skip,
          content: MemorizedSelector(
            initialPages: _pages,
            onChanged: (p) => setState(() => _pages = p),
          ),
          action: PrimaryButton(
            label: _pages.isEmpty ? l.onbNoneYet : l.next,
            onPressed: _next,
          ),
        ),
        2 => OnboardingStep(
          key: const ValueKey(2),
          step: 2,
          stepCount: 4,
          title: l.onbTimeTitle,
          message: l.onbTimeBody,
          skip: skip,
          content: _MinutesChoice(
            value: _minutes,
            onChanged: (m) => setState(() => _minutes = m),
          ),
          action: PrimaryButton(label: l.next, onPressed: _next),
        ),
        _ => OnboardingStep(
          key: const ValueKey(3),
          step: 3,
          stepCount: 4,
          title: l.onbNewTitle,
          message: l.onbNewBody,
          skip: skip,
          content: _NewMemorization(
            starting: _pages.isEmpty,
            learning: _learningNew,
            page: _newPage,
            lines: _newLines,
            onLearning: (v) => setState(() => _learningNew = v),
            onPage: (p) => setState(() => _newPage = p),
            onLines: (n) => setState(() => _newLines = n),
          ),
          action: PrimaryButton(label: l.next, onPressed: _next),
        ),
      };
    }

    return PopScope(
      canPop: _step == 0 && !_summary,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.standard),
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exit,
            transitionBuilder:
                (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.02),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
            child: page,
          ),
        ),
      ),
    );
  }
}

/// Daily minutes as large selectable rows.
class _MinutesChoice extends StatelessWidget {
  const _MinutesChoice({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (final m in _minuteChoices)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s8),
            child: Semantics(
              selected: m == value,
              inMutuallyExclusiveGroup: true,
              child: AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.micro),
                decoration: BoxDecoration(
                  color:
                      m == value
                          ? c.primary.withValues(alpha: 0.08)
                          : c.surface,
                  borderRadius: AppRadius.buttonAll,
                  border: Border.all(
                    color: m == value ? c.primary : c.hairline,
                    width: m == value ? 1.5 : 1,
                  ),
                ),
                child: Pressable(
                  borderRadius: AppRadius.buttonAll,
                  onTap: () => onChanged(m),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s16,
                      vertical: AppSpace.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.minutes(m),
                            style: t.bodyStrong.copyWith(
                              color: m == value ? c.primary : c.ink,
                            ),
                          ),
                        ),
                        Text(
                          // About how many pages fit.
                          context.pages((m / 2.5).floor()),
                          style: t.caption.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NewMemorization extends StatelessWidget {
  const _NewMemorization({
    required this.starting,
    required this.learning,
    required this.page,
    required this.lines,
    required this.onLearning,
    required this.onPage,
    required this.onLines,
  });

  /// Nothing memorized yet: ask where to start, not where they are.
  final bool starting;
  final bool learning;
  final int page;
  final int lines;
  final ValueChanged<bool> onLearning;
  final ValueChanged<int> onPage;
  final ValueChanged<int> onLines;

  void _pickSurah(BuildContext context) async {
    final mushaf = Settings.instance.mushaf;
    final arabic = AppNumbers.isArabicScript(context);
    final picked = await AppBottomSheet.show<int>(
      context,
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: AppBottomSheet(
          title: context.l10n.onbNewWhere,
          child: ListView.builder(
            itemCount: 114,
            itemBuilder:
                (context, s) => ListTileRow(
                  title:
                      '${context.num(s + 1)}. ${surahDataForIdx(s, arabic: arabic).name}',
                  onTap: () => Navigator.of(context).pop(s),
                ),
          ),
        ),
      ),
    );
    if (picked != null) onPage(surahStartPage(picked, mushaf));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final mushaf = Settings.instance.mushaf;
    final arabic = AppNumbers.isArabicScript(context);
    final surah = surahForPage(page, mushaf);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SegmentedControl<bool>(
          segments: [Segment(false, l.onbNewNo), Segment(true, l.onbNewYes)],
          selected: learning,
          onChanged: onLearning,
        ),
        AnimatedSize(
          duration: AppMotion.of(context, AppMotion.standard),
          curve: AppMotion.enter,
          child:
              !learning
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          starting ? l.onbNewWhereStart : l.onbNewWhere,
                          style: t.label.copyWith(color: c.inkMuted),
                        ),
                        const Gap(AppSpace.s8),
                        AppCard(
                          onTap: () => _pickSurah(context),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.s16,
                            vertical: AppSpace.s12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.surahLabel(
                                    surahDataForIdx(surah, arabic: arabic).name,
                                  ),
                                  style: t.bodyStrong,
                                ),
                              ),
                              Text(
                                l.readerPage(context.num(page + 1)),
                                style: t.caption.copyWith(color: c.inkMuted),
                              ),
                              const Gap(AppSpace.s8),
                              AppIcon(
                                AppIcons.chevronEnd,
                                size: 18,
                                color: c.inkMuted,
                              ),
                            ],
                          ),
                        ),
                        const Gap(AppSpace.s20),
                        Text(
                          l.onbNewPerDay,
                          style: t.label.copyWith(color: c.inkMuted),
                        ),
                        const Gap(AppSpace.s8),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.s8,
                            vertical: AppSpace.s4,
                          ),
                          child: Row(
                            children: [
                              IconButtonRound(
                                icon: AppIcons.remove,
                                semanticLabel: l.a11yDecrease,
                                onPressed:
                                    lines > 1 ? () => onLines(lines - 1) : null,
                              ),
                              Expanded(
                                child: Text(
                                  context.lines(lines),
                                  textAlign: TextAlign.center,
                                  style: t.bodyStrong,
                                ),
                              ),
                              IconButtonRound(
                                icon: AppIcons.add,
                                semanticLabel: l.a11yIncrease,
                                onPressed:
                                    lines < 60
                                        ? () => onLines(lines + 1)
                                        : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
        ),
      ],
    );
  }
}

/// "Today's review is ready" (end of PLAN 4.3).
class _Summary extends StatelessWidget {
  const _Summary({
    super.key,
    required this.pages,
    required this.minutes,
    required this.learningNew,
    required this.newLines,
    required this.onDone,
  });

  final List<int> pages;
  final int minutes;
  final bool learningNew;
  final int newLines;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final juz = MemorizedPages.fullJuz(pages, Settings.instance.mushaf).length;
    final memorized = juz > 0 ? context.juz(juz) : context.pages(pages.length);
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: t.label.copyWith(color: c.inkMuted)),
          ),
          Text(value, style: t.bodyStrong),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.gutter,
        AppSpace.s48,
        AppSpace.gutter,
        AppSpace.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.all(Radius.circular(30)),
              child: BrandMark(size: 112, layer: BrandLayer.full),
            ),
          ),
          const Gap(AppSpace.s32),
          Semantics(
            header: true,
            child: Text(
              pages.isEmpty ? l.onbReadyEmptyTitle : l.onbReadyTitle,
              style: t.display,
              textAlign: TextAlign.center,
            ),
          ),
          const Gap(AppSpace.s8),
          Text(
            pages.isEmpty
                ? (learningNew ? l.onbReadyStartBody : l.onbReadyEmptyBody)
                : l.onbReadyBody,
            style: t.body.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.s24),
          AppCard(
            child: Column(
              children: [
                row(
                  l.onbSummaryMemorized,
                  pages.isEmpty ? l.onbSummaryNone : memorized,
                ),
                const Divider(),
                row(l.onbSummaryTime, l.onbPerDay(context.minutes(minutes))),
                const Divider(),
                row(
                  l.onbSummaryNew,
                  learningNew
                      ? l.onbPerDay(context.lines(newLines))
                      : l.onbSummaryNone,
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label:
                pages.isEmpty
                    ? (learningNew ? l.onbStartMemorizing : l.onbGoTodayTab)
                    : l.onbGoToday,
            onPressed: onDone,
          ),
        ],
      ),
    );
  }
}

/// Edit what is memorized after onboarding (Today empty state, Settings).
class MemorizedEditorScreen extends StatefulWidget {
  const MemorizedEditorScreen({super.key, this.initial, this.onSave});

  /// Pages to start from; the user's own when null.
  final List<int>? initial;

  /// Saves the pages; the user's own when null (a student's in the halaqa).
  final ValueChanged<List<int>>? onSave;

  @override
  State<MemorizedEditorScreen> createState() => _MemorizedEditorScreenState();
}

class _MemorizedEditorScreenState extends State<MemorizedEditorScreen> {
  late List<int> _pages = List.of(
    widget.initial ?? Settings.instance.memorizedPages,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      topBar: TopBar(
        title: l.setMemorized,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: l.save,
        onPressed: () {
          final save = widget.onSave;
          if (save != null) {
            save(_pages);
          } else {
            Settings.instance.memorizedPages = _pages;
          }
          Navigator.of(context).pop();
        },
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: AppSpace.s8),
        child: MemorizedSelector(
          initialPages: _pages,
          onChanged: (p) => _pages = p,
        ),
      ),
    );
  }
}

/// The interface language on the welcome step (M13). A first choice of a
/// language read on IndoPak mushafs (Urdu) also picks that layout.
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  Future<void> _pick(BuildContext context) async {
    final s = Settings.instance;
    final code = await AppBottomSheet.show<String>(
      context,
      AppBottomSheet(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final lang in appLanguageList)
              Builder(
                builder:
                    (context) => ListTileRow(
                      title: lang.nativeName,
                      trailing:
                          lang.code == s.language
                              ? AppIcon(
                                AppIcons.check,
                                color: context.colors.primary,
                              )
                              : null,
                      onTap: () => Navigator.of(context).pop(lang.code),
                    ),
              ),
          ],
        ),
      ),
    );
    if (code == null || code == s.language) return;
    s.language = code;
    if (s.memorizedPages.isEmpty) {
      s.mushaf =
          appLanguage(code).indoPak ? Mushaf.Indopak15Line : defaultMushaf;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GhostButton(
      label: appLanguage(Settings.instance.language).nativeName,
      icon: AppIcons.language,
      onPressed: () => _pick(context),
    );
  }
}
