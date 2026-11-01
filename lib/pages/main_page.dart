import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:quran_memorization_helper/app/home_shell.dart' show kNavReserve;
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:quran_memorization_helper/models/appbar.dart';
import 'package:quran_memorization_helper/models/ayat.dart';
import 'package:quran_memorization_helper/models/routing.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/pages/page_constants.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/quran_data/quran_text.dart';
import 'package:quran_memorization_helper/quran_data/surahs.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';
import 'package:quran_memorization_helper/widgets/go_to_surah_ayah_list_view.dart';
import 'package:quran_memorization_helper/widgets/my_orientation_build.dart';
import 'package:quran_memorization_helper/widgets/para_list_view.dart';
import 'package:quran_memorization_helper/widgets/read_quran.dart';
import 'package:quran_memorization_helper/widgets/search_dialog.dart';
import 'package:quran_memorization_helper/widgets/surah_list_view.dart';

/// The Mushaf tab (PLAN 4.5): the page is the hero, full-bleed in the
/// reading palette. A tap shows or hides the chrome (top bar, page pill and
/// the app's bottom navigation); turning a page hides it again.
class MainPage extends StatefulWidget {
  const MainPage({
    super.key,
    required this.model,
    required this.loaded,
    this.onChromeChanged,
    this.pageRequest,
    this.highlight,
  });

  final ParaAyatModel model;

  /// Completes once [model] is loaded.
  final Future<void> loaded;

  /// Tells the shell to show or hide the bottom navigation with the chrome.
  final ValueChanged<bool>? onChromeChanged;

  /// Pages requested by other tabs (e.g. Today's "open").
  final ValueNotifier<int?>? pageRequest;

  /// Ayahs to mark on the page (today's new portion).
  final ValueListenable<List<int>>? highlight;

  @override
  State<MainPage> createState() => MainPageState();
}

@visibleForTesting
class MainPageState extends State<MainPage> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  late final AppBarModel _appBarModel;
  PageController _pageController = PageController(initialPage: 0);
  Mushaf _currentFontStyle = Mushaf.Indopak16Line;
  late final Future<void> _initialLoadFuture;

  /// Current page index (0-based, single-page numbering).
  final ValueNotifier<int> _page = ValueNotifier(0);
  bool _chrome = true;

  ParaAyatModel get model => widget.model;
  Future<void> get initialLoadFuture => _initialLoadFuture;
  bool get chromeVisible => _chrome;

  @override
  void initState() {
    super.initState();
    _currentFontStyle = Settings.instance.mushaf;
    QuranText.instance.loadData(_currentFontStyle);
    _appBarModel = AppBarModel(widget.model, _goToPage);
    _initialLoadFuture = widget.loaded.then((_) {
      final page = Settings.instance.currentReadingPage;
      _page.value = page;
      _pageController = PageController(initialPage: mapToDualModePage(page));
    });
    Settings.instance.addListener(_onSettingsChanged);
    widget.pageRequest?.addListener(_onPageRequest);
    // The reader is built on the first visit to the Mushaf tab, after the
    // request was made (opening a bookmark first): serve it now, or the
    // reader opens at the last page read instead.
    _onPageRequest();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Settings.instance.removeListener(_onSettingsChanged);
    widget.pageRequest?.removeListener(_onPageRequest);
    _scrollController.dispose();
    _pageController.dispose();
    _page.dispose();
    super.dispose();
  }

  void _onSettingsChanged() {
    if (_currentFontStyle != Settings.instance.mushaf) {
      setState(() {
        _currentFontStyle = Settings.instance.mushaf;
        QuranText.instance.loadData(_currentFontStyle);
      });
    }
  }

  void _onPageRequest() {
    final page = widget.pageRequest?.value;
    if (page == null) return;
    widget.pageRequest!.value = null;
    _initialLoadFuture.then((_) {
      if (!mounted) return;
      if (_pageController.hasClients) {
        _goToPage(page, animate: false);
      } else {
        _pageController.dispose();
        _pageController = PageController(initialPage: mapToDualModePage(page));
        _page.value = page;
        setState(() {});
      }
      _setChrome(true);
    });
  }

  void _setChrome(bool visible) {
    if (_chrome == visible) return;
    setState(() => _chrome = visible);
    widget.onChromeChanged?.call(visible);
  }

  void _toggleChrome() => _setChrome(!_chrome);

  void _onPageChanged(int page) {
    page = Settings.instance.temporaryState.dualPage ? page * 2 : page;
    _page.value = page;
    Settings.instance.saveScrollPositionDelayed(page);
    _setChrome(false);
  }

  void _resetVerticalScrollToZero() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0.0);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      if (!_pageController.hasClients) return;
      int page = _pageController.page?.floor() ?? 0;
      page = Settings.instance.temporaryState.dualPage ? page * 2 : page;
      await Settings.instance.saveScrollPosition(page);
    }
  }

  Future<void> _goToPage(int page, {required bool animate}) async {
    page = mapToDualModePage(page);
    try {
      if (animate) {
        await _pageController.animateToPage(
          page,
          duration: AppMotion.of(context, AppMotion.micro),
          curve: AppMotion.enter,
        );
      } else {
        _pageController.jumpToPage(page);
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.show(context, context.l10n.errorWithDetail('$e'), icon: null);
    }
  }

  int get _currentPage =>
      _pageController.hasClients
          ? (_pageController.page?.round() ?? 0)
          : _page.value;

  // --- Chrome actions ---

  void _openSearch() async {
    final SearchDialogResult? result = await showDialog(
      context: context,
      builder: (context) => const SearchDialog(),
    );
    if (result == null || !mounted || result.term.isEmpty) return;
    Navigator.pushNamed(
      context,
      openSearchPage,
      arguments: QuranSearchPageArgs(
        searchTerm: result.term,
        model: widget.model,
        wholeWord: result.wholeWord,
      ),
    );
  }

  void _openIndex() {
    AppBottomSheet.show<void>(
      context,
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: _ReaderIndex(
          model: widget.model,
          currentPage: _page.value,
          onPage: (page) {
            Navigator.of(context).pop();
            _goToPage(page, animate: false);
          },
        ),
      ),
    );
  }

  /// Flowing-text sizes, smallest first (the sizes Settings supports).
  static const _fontSteps = [24, 28, 30, 32, 34, 36, 38];

  /// One size up or down. Up from the mushaf page turns on flowing text;
  /// down from the smallest size returns to the page.
  void _stepFont(int dir) {
    final s = Settings.instance;
    if (!s.reflowMode) {
      if (dir > 0) {
        s.fontSize = _fontSteps[1];
        s.reflowMode = true;
      }
      return;
    }
    final at = _fontSteps.indexOf(s.fontSize).clamp(0, _fontSteps.length - 1);
    final next = at + dir;
    if (next < 0) {
      s.reflowMode = false;
    } else if (next < _fontSteps.length) {
      s.fontSize = _fontSteps[next];
    }
  }

  void _openTextSize() {
    final l = context.l10n;
    AppBottomSheet.show<void>(
      context,
      AppBottomSheet(
        title: l.setFontSize,
        // The mushaf page keeps its printed layout, so its text cannot grow.
        // A larger size switches to flowing text; the reset returns to the
        // page (PLAN 4.4).
        child: ListenableBuilder(
          listenable: Settings.instance,
          builder: (context, _) {
            final s = Settings.instance;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.reflowMode ? context.num(s.fontSize) : l.readerFontReset,
                  style: context.text.bodyStrong,
                ),
                const Gap(AppSpace.s12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButtonRound(
                      icon: AppIcons.textSize,
                      semanticLabel: l.readerFontSmaller,
                      filled: true,
                      onPressed: s.reflowMode ? () => _stepFont(-1) : null,
                    ),
                    GhostButton(
                      label: l.readerFontReset,
                      onPressed:
                          s.reflowMode ? () => s.reflowMode = false : null,
                    ),
                    IconButtonRound(
                      icon: AppIcons.add,
                      semanticLabel: l.readerFontLarger,
                      filled: true,
                      onPressed:
                          s.reflowMode && s.fontSize >= _fontSteps.last
                              ? null
                              : () => _stepFont(1),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<ShortcutActivator, VoidCallback> _shortcutBindings() {
    return <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.arrowLeft):
          () => _appBarModel.nextPage(_currentPage),
      const SingleActivator(LogicalKeyboardKey.arrowRight):
          () => _appBarModel.previousPage(_currentPage),
      const SingleActivator(LogicalKeyboardKey.pageDown):
          () => _appBarModel.nextPage(_currentPage),
      const SingleActivator(LogicalKeyboardKey.pageUp):
          () => _appBarModel.previousPage(_currentPage),
      const SingleActivator(LogicalKeyboardKey.home):
          () => _goToPage(0, animate: false),
      const SingleActivator(LogicalKeyboardKey.arrowLeft, control: true):
          () => _appBarModel.nextPara(_currentPage),
      const SingleActivator(LogicalKeyboardKey.arrowRight, control: true):
          () => _appBarModel.previousPara(_currentPage),
    };
  }

  void reinitPageController() {
    _pageController.dispose();
    int page = Settings.instance.currentReadingPage;
    if (Settings.instance.temporaryState.dualPage) {
      page = mapToDualModePage(Settings.instance.currentReadingPage);
    }
    _pageController = PageController(initialPage: page);
  }

  @override
  Widget build(BuildContext context) {
    final appBrightness = Theme.of(context).brightness;
    final readingTheme = AppTheme.build(
      readingPalette(appBrightness),
      arabic: AppNumbers.isArabicScript(context),
    );
    return Theme(
      data: readingTheme,
      child: MyOrientationBuilder(
        builder: (context, orientation) {
          final oldWasDualPage = Settings.instance.temporaryState.dualPage;
          Settings.instance.temporaryState.dualPage =
              orientation == Orientation.landscape;
          if (oldWasDualPage != Settings.instance.temporaryState.dualPage) {
            reinitPageController();
          }
          return Scaffold(
            backgroundColor: context.colors.background,
            body: Stack(
              children: [
                Positioned.fill(
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder:
                          (context, constraints) => ReaderViewport(
                            height: constraints.maxHeight,
                            child: buildQuranWidget(),
                          ),
                    ),
                  ),
                ),
                _ReaderTopBar(
                  visible: _chrome,
                  page: _page,
                  isBookmarked: (p) => widget.model.bookmarks.contains(p),
                  model: widget.model,
                  onIndex: _openIndex,
                  onBookmark: () => _appBarModel.toggleBookmark(_currentPage),
                  // Also in flowing text: the sheet is the way back to the
                  // page.
                  onTextSize: _openTextSize,
                  onSearch: _openSearch,
                ),
                _PagePill(
                  visible: _chrome,
                  page: _page,
                  onNext: () => _appBarModel.nextPage(_currentPage),
                  onPrevious: () => _appBarModel.previousPage(_currentPage),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildQuranWidget() {
    return FutureBuilder<void>(
      future: _initialLoadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _ReaderSkeleton();
        }
        return CallbackShortcuts(
          bindings: _shortcutBindings(),
          child: Focus(
            autofocus: true,
            child: ValueListenableBuilder<List<int>>(
              valueListenable: widget.highlight ?? _noHighlight,
              builder:
                  (context, marked, _) => ReadQuranWidget(
                    widget.model,
                    pageController: _pageController,
                    verticalScrollResetFn: _resetVerticalScrollToZero,
                    pageChangedCallback: _onPageChanged,
                    orientation: Orientation.landscape,
                    onTap: _toggleChrome,
                    ayahsToHighlight: marked,
                  ),
            ),
          ),
        );
      },
    );
  }
}

/// Header shown over the page: surah, juz and page, and the page actions.
class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.visible,
    required this.page,
    required this.isBookmarked,
    required this.model,
    required this.onIndex,
    required this.onBookmark,
    required this.onSearch,
    this.onTextSize,
  });

  final bool visible;
  final ValueNotifier<int> page;
  final bool Function(int page) isBookmarked;
  final ParaAyatModel model;
  final VoidCallback onIndex;
  final VoidCallback onBookmark;
  final VoidCallback onSearch;
  final VoidCallback? onTextSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    final arabic = AppNumbers.isArabicScript(context);
    final mushaf = Settings.instance.mushaf;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, -1),
          duration: AppMotion.of(context, AppMotion.standard),
          curve: visible ? AppMotion.enter : AppMotion.exit,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.background,
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpace.gutter,
                  end: AppSpace.s8,
                  top: AppSpace.s4,
                  bottom: AppSpace.s4,
                ),
                child: ListenableBuilder(
                  listenable: Listenable.merge([page, model]),
                  builder: (context, _) {
                    final p = page.value;
                    final surah = surahForPage(p, mushaf);
                    final surahName =
                        arabic
                            ? surahDataForIdx(surah, arabic: true).name
                            : surahNameForIdx(surah);
                    final juz = paraForPage(p, mushaf) + 1;
                    final juzText =
                        isIndoPak(mushaf) && !arabic
                            ? l.paraN(context.num(juz))
                            : l.juzN(context.num(juz));
                    final marked = isBookmarked(p);
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                surahName,
                                style: t.heading.copyWith(
                                  fontFamily: arabic ? AppFonts.display : null,
                                  height: 1.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$juzText · ${l.readerPage(context.num(p + 1))}',
                                style: t.caption.copyWith(
                                  color: c.inkMuted,
                                  height: 1.3,
                                ),
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        IconButtonRound(
                          icon: AppIcons.search,
                          semanticLabel: l.searchTitle,
                          onPressed: onSearch,
                        ),
                        if (onTextSize != null)
                          IconButtonRound(
                            icon: AppIcons.textSize,
                            semanticLabel: l.setFontSize,
                            onPressed: onTextSize,
                          ),
                        IconButtonRound(
                          icon:
                              marked
                                  ? AppIcons.bookmarkFill
                                  : AppIcons.bookmark,
                          semanticLabel: l.readerBookmark,
                          selected: marked,
                          onPressed: onBookmark,
                        ),
                        IconButtonRound(
                          icon: AppIcons.mushaf,
                          semanticLabel: l.readerIndex,
                          onPressed: onIndex,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating page control above the navigation: next (left), the page
/// number, previous (right). Mushaf direction is fixed in every language.
class _PagePill extends StatelessWidget {
  const _PagePill({
    required this.visible,
    required this.page,
    required this.onNext,
    required this.onPrevious,
  });

  final bool visible;
  final ValueNotifier<int> page;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    // Sits above the floating bottom navigation and the system inset.
    final bottom =
        kNavReserve + AppSpace.s8 + MediaQuery.paddingOf(context).bottom;
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: AppMotion.of(context, AppMotion.standard),
          child: Center(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: const BorderRadius.all(Radius.circular(28)),
                  border: Border.all(color: c.hairline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButtonRound(
                      icon: AppIcons.quranNextPage,
                      semanticLabel: l.readerNextPage,
                      onPressed: onNext,
                    ),
                    ValueListenableBuilder(
                      valueListenable: page,
                      builder:
                          (context, p, _) => ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 64),
                            child: Text(
                              context.num(p + 1),
                              textAlign: TextAlign.center,
                              style: t.numeric.copyWith(fontSize: 15),
                            ),
                          ),
                    ),
                    IconButtonRound(
                      icon: AppIcons.quranPrevPage,
                      semanticLabel: l.readerPrevPage,
                      onPressed: onPrevious,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick jump sheet: juz, surah, ayah.
class _ReaderIndex extends StatefulWidget {
  const _ReaderIndex({
    required this.model,
    required this.currentPage,
    required this.onPage,
  });

  final ParaAyatModel model;
  final int currentPage;
  final ValueChanged<int> onPage;

  @override
  State<_ReaderIndex> createState() => _ReaderIndexState();
}

class _ReaderIndexState extends State<_ReaderIndex> {
  int _tab = 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mushaf = Settings.instance.mushaf;
    final current = paraForPage(widget.currentPage, mushaf);
    return Column(
      children: [
        Padding(
          padding: AppSpace.screen,
          child: SegmentedControl<int>(
            segments: [
              Segment(0, l.tocJuz),
              Segment(1, l.tocSurah),
              Segment(2, l.tocAyah),
            ],
            selected: _tab,
            onChanged: (v) => setState(() => _tab = v),
          ),
        ),
        const Gap(AppSpace.s12),
        Expanded(
          child: switch (_tab) {
            0 => ParaListView(
              model: widget.model,
              currentParaIdx: current,
              onParaTapped: (idx) => widget.onPage(paraStartPage(idx, mushaf)),
            ),
            1 => SurahListView(
              currentPage: widget.currentPage,
              onSurahTapped:
                  (idx) => widget.onPage(surahStartPage(idx, mushaf)),
            ),
            _ => GotoSurahAyahListView(
              currentPage: widget.currentPage,
              onGoToAyah:
                  (ayahIdx) => widget.onPage(getPageForAyah(ayahIdx, mushaf)),
            ),
          },
        ),
      ],
    );
  }
}

/// Loading state (PLAN 4.7): faint page lines instead of a spinner.
class _ReaderSkeleton extends StatelessWidget {
  const _ReaderSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: context.l10n.loading,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s20,
          vertical: AppSpace.s48,
        ),
        child: Column(
          children: [
            for (var i = 0; i < 15; i++) ...[
              FractionallySizedBox(
                widthFactor: i % 5 == 4 ? 0.6 : 1,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: AppRadius.chipAll,
                  ),
                ),
              ),
              const Gap(AppSpace.s20),
            ],
          ],
        ),
      ),
    );
  }
}

/// No ayahs to mark (a reader opened without a highlight source).
final ValueListenable<List<int>> _noHighlight = ValueNotifier(const []);
