import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../data/hifz_store.dart' show absoluteAyahOf;
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/para_bounds.dart' show getPageForAyah;
import '../../quran_data/quran_text.dart';
import '../../review/review_store.dart';
import '../../review/scheduler.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../../utils/utils.dart' show getQuranFont;
import '../../widgets/read_quran.dart';

/// Today's review (PLAN 6.5): pages and weak ayahs one by one, each rated
/// Again / Hard / Good / Easy. Words marked with a long press while a page
/// is open count as its mistakes and cap the rating (PLAN 6.3).
class ReviewSessionScreen extends StatefulWidget {
  const ReviewSessionScreen({super.key, required this.items});

  /// What is still to do today, in order.
  final List<SessionItem> items;

  @override
  State<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends State<ReviewSessionScreen> {
  int _index = 0;
  int _pagesDone = 0;
  bool _finished = false;
  bool _busy = false;
  PageController? _controller;
  final Stopwatch _watch = Stopwatch();

  /// Marked words on the page when it was opened.
  int _marksAtStart = 0;

  SessionItem get _item => widget.items[_index];

  @override
  void initState() {
    super.initState();
    if (widget.items.isEmpty) {
      _finished = true;
    } else {
      _open();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _open() {
    _watch
      ..reset()
      ..start();
    final item = _item;
    if (item is PageItem) {
      final target = mapToDualModePage(item.page);
      if (_controller == null) {
        _controller = PageController(initialPage: target);
      } else if (_controller!.hasClients) {
        _controller!.jumpToPage(target);
      }
      _marksAtStart = _marksOnPage(item.page);
    }
  }

  int _marksOnPage(int page) {
    final mushaf = Settings.instance.mushaf;
    var n = 0;
    for (final a in AppScope.read(context).model.ayahs) {
      if (getPageForAyah(a.ayahIdx, mushaf) == page) n += a.markedWords.length;
    }
    return n;
  }

  Future<void> _rate() async {
    final l = context.l10n;
    final item = _item;
    final now = AppState.clock();
    final store = ReviewStore.instance;
    final mistakes =
        item is PageItem
            ? (_marksOnPage(item.page) - _marksAtStart).clamp(0, 999)
            : 0;
    final preview =
        item is WeakAyahItem
            ? store.previewAyah(item.surah, item.ayah, now)
            : store.preview((item as PageItem).page, now);

    final rating = await AppBottomSheet.show<ReviewRating>(
      context,
      _RatingSheet(
        prompt: item is PageItem ? l.ratePrompt : l.rateAyahPrompt,
        mistakes: mistakes,
        preview: preview,
        showHint: item is PageItem,
      ),
    );
    if (rating == null || !mounted) return;

    setState(() => _busy = true);
    final ms = _watch.elapsedMilliseconds;
    try {
      // Pending marks first, so the page's mistakes are saved with it.
      await AppScope.read(context).model.save();
      if (item is PageItem) {
        await store.ratePage(
          item.page,
          rating,
          mistakes: mistakes,
          now: now,
          durationMs: ms,
        );
        _pagesDone++;
      } else if (item is WeakAyahItem) {
        await store.rateWeakAyah(
          item.surah,
          item.ayah,
          rating,
          now: now,
          durationMs: ms,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (_index + 1 >= widget.items.length) {
      AppHaptics.success();
      setState(() => _finished = true);
      return;
    }
    setState(() => _index++);
    _open();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_finished) return _Finished(pages: _pagesDone);

    final item = _item;
    final total = widget.items.length;
    final subtitle = switch (item) {
      PageItem(:final page, reason: PageReason.recent) =>
        '${l.readerPage(context.num(page + 1))} · ${l.sessionRecent}',
      PageItem(:final page) => l.readerPage(context.num(page + 1)),
      WeakAyahItem(:final surah, :final ayah) => context.surahAyah(
        absoluteAyahOf(surah, ayah),
      ),
    };

    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.sessionItemOf(context.num(_index + 1), context.num(total)),
        subtitle: subtitle,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction:
          item is WeakAyahItem
              ? _WeakAyahActions(
                key: ValueKey(item.key),
                busy: _busy,
                onRate: _rate,
                onFinish: () => Navigator.of(context).pop(),
              )
              : Row(
                children: [
                  GhostButton(
                    label: l.sessionFinish,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Gap(AppSpace.s12),
                  Expanded(
                    child: PrimaryButton(
                      label: l.sessionRate,
                      loading: _busy,
                      onPressed: _busy ? null : _rate,
                    ),
                  ),
                ],
              ),
      body: Column(
        children: [
          LinearProgressIndicator(value: _index / total, minHeight: 2),
          Expanded(
            child: switch (item) {
              PageItem() => _PageView(controller: _controller!),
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

/// The mushaf page under review, in the reading palette.
class _PageView extends StatelessWidget {
  const _PageView({required this.controller});

  final PageController controller;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final reading = AppTheme.build(
      readingPalette(Theme.of(context).brightness),
      arabic: AppNumbers.isArabic(context),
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
                      app.model,
                      pageController: controller,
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
  const _WeakAyahActions({
    super.key,
    required this.busy,
    required this.onRate,
    required this.onFinish,
  });

  final bool busy;
  final VoidCallback onRate;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: _Reveal.shown,
      builder:
          (context, shown, _) => Row(
            children: [
              GhostButton(label: l.sessionFinish, onPressed: onFinish),
              const Gap(AppSpace.s12),
              Expanded(
                child:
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
              ),
            ],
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

  String _label(L10n l, ReviewRating r) => switch (r) {
    ReviewRating.again => l.rateAgain,
    ReviewRating.hard => l.rateHard,
    ReviewRating.good => l.rateGood,
    ReviewRating.easy => l.rateEasy,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final max = RatingCap.maxFor(mistakes);
    final note =
        mistakes > 0
            ? l.rateMistakes(context.mistakes(mistakes), _label(l, max))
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
              for (final r in ReviewRating.values)
                RatingOption(
                  _label(l, r),
                  detail: context.inDays(preview[r] ?? 1),
                  enabled: RatingCap.allows(r, mistakes),
                ),
            ],
            onRate: (i) => Navigator.of(context).pop(ReviewRating.values[i]),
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
