import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../data/hifz_store.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/quran_text.dart';
import '../../mutashabihat/groups.dart';
import '../../models/ayat.dart';
import '../../review/recall.dart';
import '../../review/review_context.dart';
import '../../review/scheduler.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../../utils/utils.dart' show getQuranFont;
import '../../widgets/mistake_type_sheet.dart';
import '../../widgets/read_quran.dart';
import '../mutashabihat/drill_view.dart';

/// Today's review (PLAN 6.5, 7): pages in an active-recall mode and weak
/// ayahs, one by one. Long-press a word to mark a mistake; finishing a page
/// shows a summary with the rating, capped by the mistakes (PLAN 6.3).
class ReviewSessionScreen extends StatefulWidget {
  const ReviewSessionScreen({
    super.key,
    required this.items,
    this.initialMode,
    this.practice = false,
    this.reviewer,
    this.turns,
    this.peerOrder,
  });

  /// Which of [turns] recites each item; alternates when null.
  final List<int>? peerOrder;

  /// Whose review this is; the owner's when null.
  final ReviewContext? reviewer;

  /// Peer mode (PLAN 10.6): item i is recited by `turns[i % turns.length]`.
  final List<ReviewContext>? turns;

  /// What is still to do, in order.
  final List<SessionItem> items;

  /// Recall mode to start in; the user's default when null.
  final RecallMode? initialMode;

  /// Practice outside today's plan (the former quiz): ratings are still
  /// saved, logged as practice.
  final bool practice;

  @override
  State<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends State<ReviewSessionScreen> {
  int _index = 0;
  int _pagesDone = 0;
  bool _finished = false;
  bool _busy = false;
  PageController? _controller;
  late final RecallController _recall;

  /// Time on the current item, and on the whole session (shown).
  final Stopwatch _watch = Stopwatch();
  final DateTime _sessionStart = AppState.clock();
  Timer? _tick;

  /// When the current page was opened: mistakes after this are its own.
  DateTime _openedAt = DateTime.now();

  /// Drag-to-reveal progress.
  double _drag = 0;
  double _fade = 1;

  SessionItem get _item => widget.items[_index];

  late final ReviewContext _owner = ReviewContext.owner(
    AppScope.read(context).model,
  );

  /// Who recites the current item.
  ReviewContext get _ctx {
    final turns = widget.turns;
    if (turns != null && turns.isNotEmpty) {
      final order = widget.peerOrder;
      return turns[order != null && _index < order.length
          ? order[_index]
          : _index % turns.length];
    }
    return widget.reviewer ?? _owner;
  }

  @override
  void initState() {
    super.initState();
    final s = Settings.instance;
    final listening =
        widget.reviewer?.listening == true || widget.turns != null;
    _recall = RecallController(
      mode:
          widget.initialMode ??
          (listening ? RecallMode.read : null) ??
          RecallMode.values.asNameMap()[s.recallMode] ??
          RecallMode.hide,
      unit: s.hideUnit == 'ayah' ? HideUnit.ayah : HideUnit.line,
      gapRatio: s.gapRatio,
    )..addListener(_onRecall);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    if (widget.items.isEmpty) {
      _finished = true;
    } else {
      _open();
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _recall
      ..removeListener(_onRecall)
      ..dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _onRecall() {
    if (mounted) setState(() {});
  }

  void _open() {
    _watch
      ..reset()
      ..start();
    _openedAt = AppState.clock();
    _drag = 0;
    final item = _item;
    if (item is PageItem) {
      final target = mapToDualModePage(item.page);
      if (widget.turns != null && _controller != null) {
        // Another reciter: a fresh page view with their marks.
        final old = _controller!;
        _controller = PageController(initialPage: target);
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      } else if (_controller == null) {
        _controller = PageController(initialPage: target);
      } else if (_controller!.hasClients) {
        _controller!.jumpToPage(target);
      }
      _recall.startPage(item.page);
    }
    // The next reciter's marks (peer mode).
    if (widget.turns != null) setState(() {});
  }

  /// Changes mode with a short cross-fade (PLAN 7).
  Future<void> _setMode(RecallMode m) async {
    if (m == _recall.mode) return;
    final d = AppMotion.of(context, AppMotion.micro);
    setState(() => _fade = 0);
    await Future<void>.delayed(d);
    if (!mounted) return;
    _recall.mode = m;
    setState(() => _fade = 1);
  }

  void _toggleUnit() {
    _recall.setUnit(
      _recall.unit == HideUnit.line ? HideUnit.ayah : HideUnit.line,
    );
  }

  void _onDrag(DragUpdateDetails d) {
    _drag += d.delta.dy;
    const step = 44.0;
    while (_drag >= step) {
      _drag -= step;
      if (!_recall.allShown) {
        AppHaptics.reveal();
        _recall.revealNext();
      }
    }
    if (_drag < 0) _drag = 0;
  }

  Future<void> _finishPage() async {
    final item = _item as PageItem;
    final l = context.l10n;
    final c = context.colors;
    final ctx = _ctx;
    final store = ctx.reviews;
    final now = AppState.clock();
    _recall.revealAll();
    // Pending marks first, so the page's mistakes are counted and saved.
    await ctx.model.save();
    final (first, last) = ayahRangeOfPage(item.page, Settings.instance.mushaf);
    final counts = await ctx.store.mistakeCountsSince(
      _openedAt,
      firstAyah: first,
      lastAyah: last,
    );
    if (!mounted) return;
    final mistakes = counts.values.fold(0, (a, b) => a + b);
    final words = _recall.wordCountOnPage;
    final hints = _recall.hints;
    final accuracy =
        words == 0
            ? 1.0
            : (1 - (mistakes + hints * 0.5) / words).clamp(0.0, 1.0);
    final preview = store.preview(item.page, now);
    final max = RatingCap.maxFor(mistakes);
    final offered = RatingChoices.offered(easy: store.easyAllowed(item.page));

    final rating = await AppBottomSheet.show<ReviewRating>(
      context,
      AppBottomSheet(
        child: Builder(
          builder:
              (context) => ResultSummary(
                title: l.readerPage(context.num(item.page + 1)),
                accuracy: accuracy,
                counts: [
                  if (mistakes == 0)
                    ResultCount(l.resultClean, 0, c.correct)
                  else
                    for (final e in counts.entries)
                      ResultCount(e.key.label(l), e.value, e.key.color(c)),
                  if (hints > 0) ResultCount(l.resultHints, hints, c.hint),
                ],
                ratingPrompt: l.ratePrompt,
                ratings: [
                  for (final r in offered)
                    RatingOption(
                      _ratingLabel(l, r),
                      detail: context.inDays(preview[r] ?? 1),
                      enabled: RatingCap.allows(r, mistakes),
                    ),
                ],
                onRate: (i) => Navigator.of(context).pop(offered[i]),
                note:
                    mistakes > 0
                        ? l.rateMistakes(
                          context.mistakes(mistakes),
                          _ratingLabel(l, max),
                        )
                        : l.rateNoMistakes,
              ),
        ),
      ),
    );
    if (rating == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await store.ratePage(
        item.page,
        rating,
        mistakes: mistakes,
        now: now,
        durationMs: _watch.elapsedMilliseconds,
        mode: widget.practice ? 'practice' : _recall.mode.name,
      );
      final cleared = await ctx.store.autoResolve(
        item.page,
        firstAyah: first,
        lastAyah: last,
        now: now,
      );
      if (cleared > 0) {
        await ctx.model.load();
        if (mounted) {
          AppToast.show(context, l.mistakesCleared(context.mistakes(cleared)));
        }
      }
      _pagesDone++;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    _next();
  }

  /// Weak ayahs keep the rating sheet (no mistakes to count).
  Future<void> _rateAyah() async {
    final item = _item as WeakAyahItem;
    final l = context.l10n;
    final now = AppState.clock();
    final rating = await AppBottomSheet.show<ReviewRating>(
      context,
      _RatingSheet(
        prompt: l.rateAyahPrompt,
        mistakes: 0,
        preview: _ctx.reviews.previewAyah(item.surah, item.ayah, now),
        showHint: false,
      ),
    );
    if (rating == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await _ctx.reviews.rateWeakAyah(
        item.surah,
        item.ayah,
        rating,
        now: now,
        durationMs: _watch.elapsedMilliseconds,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    _next();
  }

  Future<void> _rateMut(
    MutGroupItem item,
    ReviewRating rating,
    int? wrongAyah,
  ) async {
    setState(() => _busy = true);
    try {
      await _ctx.reviews.rateMutGroup(
        item.group,
        rating,
        now: AppState.clock(),
        wrongAyah: wrongAyah,
        durationMs: _watch.elapsedMilliseconds,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    _next();
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= widget.items.length) {
      AppHaptics.success();
      setState(() => _finished = true);
      return;
    }
    setState(() => _index++);
    _open();
  }

  String _elapsed(BuildContext context) {
    final s = AppState.clock().difference(_sessionStart).inSeconds;
    String two(int n) => n.toString().padLeft(2, '0');
    return AppNumbers.digits(
      '${two(s ~/ 60)}:${two(s % 60)}',
      arabic: AppNumbers.isArabic(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_finished) return _Finished(pages: _pagesDone);

    final item = _item;
    final total = widget.items.length;
    final where = switch (item) {
      PageItem(:final page, reason: PageReason.recent) =>
        '${l.readerPage(context.num(page + 1))} · ${l.sessionRecent}',
      PageItem(:final page) =>
        '${l.readerPage(context.num(page + 1))} · ${l.sessionOlder}',
      WeakAyahItem(:final surah, :final ayah) => context.surahAyah(
        absoluteAyahOf(surah, ayah),
      ),
      MutGroupItem() => l.mutEyebrow,
    };
    final group =
        item is MutGroupItem
            ? MutashabihatIndex.cached?.byId(item.group)
            : null;

    final ctx = _ctx;
    final itemOf = l.sessionItemOf(context.num(_index + 1), context.num(total));
    final who = ctx.name;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title:
            who == null
                ? itemOf
                : widget.turns != null
                ? l.peerTurn(who)
                : l.listenTitle(who),
        subtitle:
            who == null
                ? '$where · ${_elapsed(context)}'
                : '$itemOf · $where · ${_elapsed(context)}',
        actions: [
          GhostButton(
            label: l.sessionFinish,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      bottomAction:
          item is MutGroupItem
              ? (group == null
                  ? PrimaryButton(label: l.mutNext, onPressed: _next)
                  : null)
              : item is WeakAyahItem
              ? _WeakAyahActions(
                key: ValueKey(item.key),
                busy: _busy,
                onRate: _rateAyah,
              )
              : Row(
                children: [
                  if (!_recall.allShown) ...[
                    Expanded(
                      child: SecondaryButton(
                        label: l.recallReveal,
                        icon: AppIcons.eye,
                        onPressed: () {
                          AppHaptics.reveal();
                          _recall.revealNext();
                        },
                      ),
                    ),
                    const Gap(AppSpace.s12),
                  ],
                  Expanded(
                    child: PrimaryButton(
                      label: l.sessionDonePage,
                      loading: _busy,
                      onPressed: _busy ? null : _finishPage,
                    ),
                  ),
                ],
              ),
      body: Column(
        children: [
          LinearProgressIndicator(value: _index / total, minHeight: 2),
          if (item is PageItem)
            _ModeBar(
              mode: _recall.mode,
              unit: _recall.unit,
              onMode: _setMode,
              onUnit: _toggleUnit,
              withRead: ctx.listening,
            ),
          if (item is PageItem && ctx.listening && _index == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.gutter,
                0,
                AppSpace.gutter,
                AppSpace.s8,
              ),
              child: Text(
                l.listenHint,
                style: context.text.caption.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
            ),
          Expanded(
            child: switch (item) {
              PageItem() => GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: _onDrag,
                onVerticalDragEnd: (_) => _drag = 0,
                child: AnimatedOpacity(
                  opacity: _fade,
                  duration: AppMotion.of(context, AppMotion.micro),
                  child: RecallScope(
                    controller: _recall,
                    child: _PageView(
                      key: ObjectKey(_controller),
                      controller: _controller!,
                      model: _ctx.model,
                      listening: _ctx.listening,
                    ),
                  ),
                ),
              ),
              MutGroupItem() =>
                group == null
                    ? const SizedBox.shrink()
                    : MutDrillView(
                      key: ValueKey(item.key),
                      drill: drillForToday(group, AppState.clock()),
                      busy: _busy,
                      onDone: (rating, wrong) => _rateMut(item, rating, wrong),
                    ),
              WeakAyahItem() => _WeakAyahView(
                key: ValueKey(item.key),
                item: item,
              ),
            },
          ),
        ],
      ),
    );
  }
}

String _ratingLabel(L10n l, ReviewRating r) => ratingLabel(l, r);

/// The six recall modes as chips, with the Hide unit next to Hide.
class _ModeBar extends StatelessWidget {
  const _ModeBar({
    required this.mode,
    required this.unit,
    required this.onMode,
    required this.onUnit,
    this.withRead = false,
  });

  final RecallMode mode;
  final HideUnit unit;
  final ValueChanged<RecallMode> onMode;
  final VoidCallback onUnit;

  /// Offers plain reading first (the listener follows the full text).
  final bool withRead;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.gutter,
          vertical: AppSpace.s8,
        ),
        children: [
          for (final m in [
            if (withRead) RecallMode.read,
            ...RecallMode.recall,
          ]) ...[
            AppChip(
              label: recallModeLabel(l, m),
              selected: m == mode,
              onTap: () => onMode(m),
            ),
            if (m == RecallMode.hide && mode == RecallMode.hide) ...[
              const Gap(AppSpace.s4),
              AppChip(
                label: unit == HideUnit.line ? l.hideByLine : l.hideByAyah,
                icon: AppIcons.refresh,
                onTap: onUnit,
              ),
            ],
            const Gap(AppSpace.s8),
          ],
        ],
      ),
    );
  }
}

String recallModeLabel(L10n l, RecallMode m) => switch (m) {
  RecallMode.read => l.modeRead,
  RecallMode.hide => l.modeHide,
  RecallMode.firstLetter => l.modeFirstLetter,
  RecallMode.wordByWord => l.modeWordByWord,
  RecallMode.nextAyah => l.modeNextAyah,
  RecallMode.fillGap => l.modeFillGap,
  RecallMode.ayahEnding => l.modeAyahEnding,
  RecallMode.firstWord => l.modeFirstWord,
};

/// The mushaf page under review, in the reading palette.
class _PageView extends StatelessWidget {
  const _PageView({
    super.key,
    required this.controller,
    required this.model,
    required this.listening,
  });

  final PageController controller;
  final ParaAyatModel model;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final reading = AppTheme.build(
      readingPalette(Theme.of(context).brightness),
      arabic: AppNumbers.isArabicScript(context),
    );
    return Theme(
      data: reading,
      child: ColoredBox(
        color: reading.scaffoldBackgroundColor,
        child: FutureBuilder<void>(
          future: app.loaded,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox.shrink();
            }
            return LayoutBuilder(
              builder:
                  (context, constraints) => ReaderViewport(
                    height: constraints.maxHeight,
                    child: ReadQuranWidget(
                      model,
                      pageController: controller,
                      tapMarksForgot: listening,
                      verticalScrollResetFn: () {},
                      pageChangedCallback: (_) {},
                      orientation: Orientation.portrait,
                      onTap: () {},
                    ),
                  ),
            );
          },
        ),
      ),
    );
  }
}

/// Reveal state of the weak ayah on screen, shared by view and actions.
class _Reveal {
  static final ValueNotifier<bool> shown = ValueNotifier(false);
}

/// A weak ayah: recite it from memory, then reveal and rate (PLAN 6.2).
class _WeakAyahView extends StatefulWidget {
  const _WeakAyahView({super.key, required this.item});

  final WeakAyahItem item;

  @override
  State<_WeakAyahView> createState() => _WeakAyahViewState();
}

class _WeakAyahViewState extends State<_WeakAyahView> {
  @override
  void initState() {
    super.initState();
    _Reveal.shown.value = false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    final abs = absoluteAyahOf(widget.item.surah, widget.item.ayah);
    if (QuranText.instance.ayahCount() == 0) {
      QuranText.instance.loadData(Settings.instance.mushaf);
    }
    final text = QuranText.instance.spaceSplittedAyahText(abs);
    return ListView(
      padding: const EdgeInsets.all(AppSpace.gutter),
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppIcon(AppIcons.target, color: c.hesitation, size: 20),
                  const Gap(AppSpace.s8),
                  Expanded(
                    child: Text(
                      l.weakAyahEyebrow,
                      style: t.label.copyWith(color: c.inkMuted),
                    ),
                  ),
                ],
              ),
              const Gap(AppSpace.s8),
              Text(context.surahAyah(abs), style: t.title),
              const Gap(AppSpace.s4),
              Text(l.weakAyahBody, style: t.body.copyWith(color: c.inkMuted)),
              const Gap(AppSpace.s20),
              ValueListenableBuilder<bool>(
                valueListenable: _Reveal.shown,
                builder:
                    (context, shown, _) => AnimatedCrossFade(
                      duration: AppMotion.of(context, AppMotion.standard),
                      crossFadeState:
                          shown
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                      firstChild: Container(
                        height: 96,
                        decoration: BoxDecoration(
                          color: c.surfaceAlt,
                          borderRadius: AppRadius.cardAll,
                        ),
                        child: Center(child: Ornament(size: 56, opacity: 0.5)),
                      ),
                      secondChild: Text(
                        text,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.mushafWord(
                          c.ink,
                          size: 26,
                          family: getQuranFont(),
                        ),
                      ),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeakAyahActions extends StatelessWidget {
  const _WeakAyahActions({super.key, required this.busy, required this.onRate});

  final bool busy;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: _Reveal.shown,
      builder:
          (context, shown, _) =>
              shown
                  ? PrimaryButton(
                    label: l.sessionRateAyah,
                    loading: busy,
                    onPressed: busy ? null : onRate,
                  )
                  : SecondaryButton(
                    label: l.weakAyahReveal,
                    icon: AppIcons.eye,
                    onPressed: () {
                      AppHaptics.reveal();
                      _Reveal.shown.value = true;
                    },
                  ),
    );
  }
}

/// The rating sheet: four answers with when the item comes back, and the
/// mistake cap explained.
class _RatingSheet extends StatelessWidget {
  const _RatingSheet({
    required this.prompt,
    required this.mistakes,
    required this.preview,
    required this.showHint,
  });

  final String prompt;
  final int mistakes;
  final Map<ReviewRating, int> preview;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final max = RatingCap.maxFor(mistakes);
    final note =
        mistakes > 0
            ? l.rateMistakes(context.mistakes(mistakes), _ratingLabel(l, max))
            : showHint
            ? l.rateNoMistakes
            : null;
    return AppBottomSheet(
      title: prompt,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RatingButtons(
            ratings: [
              for (final r in RatingChoices.offered())
                RatingOption(
                  _ratingLabel(l, r),
                  detail: context.inDays(preview[r] ?? 1),
                  enabled: RatingCap.allows(r, mistakes),
                ),
            ],
            onRate:
                (i) => Navigator.of(context).pop(RatingChoices.offered()[i]),
          ),
          if (note != null) ...[
            const Gap(AppSpace.s12),
            Text(
              note,
              style: t.caption.copyWith(
                color: mistakes > 0 ? c.ink : c.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.pages});

  final int pages;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return AppScaffold(
      bottomAction: PrimaryButton(
        label: l.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: AppMotion.of(context, AppMotion.page),
              curve: AppMotion.enter,
              builder:
                  (context, v, child) => Opacity(
                    opacity: ((v - 0.8) / 0.2).clamp(0.0, 1.0),
                    child: Transform.scale(scale: v, child: child),
                  ),
              child: Ornament(size: 140, opacity: 0.9, color: c.accent),
            ),
            const Gap(AppSpace.s24),
            Semantics(
              header: true,
              child: Text(l.sessionFinishedTitle, style: t.display),
            ),
            if (pages > 0) ...[
              const Gap(AppSpace.s8),
              Text(
                l.sessionFinishedBody(context.pages(pages)),
                style: t.body.copyWith(color: c.inkMuted),
                textAlign: TextAlign.center,
              ),
            ],
            const Gap(AppSpace.s4),
            Text(
              l.todayDoneBlessing,
              style: t.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
