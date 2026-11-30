import 'package:quran_memorization_helper/app/l10n.dart';
import 'dart:io';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:quran_memorization_helper/models/routing.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/models/ayat.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/quran_data/hizb_quarters.dart';
import 'package:quran_memorization_helper/quran_data/qcf.dart';
import 'package:quran_memorization_helper/quran_data/quran_text.dart';
import 'package:quran_memorization_helper/quran_data/salasa_nisf_ruba_data.dart';
import 'package:quran_memorization_helper/quran_data/surahs.dart';
import 'package:quran_memorization_helper/quran_data/bundled_translations.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';
import 'package:quran_memorization_helper/quran_data/ayat.dart';
import 'package:quran_memorization_helper/quran_data/rukus.dart';
import 'package:quran_memorization_helper/quran_data/sixteen_line_indopak_layout.dart';
import 'package:quran_memorization_helper/quran_data/fifteen_line_uthmani_layout.dart';
import 'package:quran_memorization_helper/quran_data/fifteen_line_indopak_layout.dart';
import 'package:quran_memorization_helper/quran_data/thirteen_line_indopak_layout.dart';
import 'package:quran_memorization_helper/quran_data/page_layout_types.dart'
    as layout;
import 'package:quran_memorization_helper/utils/utils.dart';
import 'package:quran_memorization_helper/ui/theme/app_icons.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';
import 'package:quran_memorization_helper/widgets/mutashabiha_ayat_list_item.dart';
import 'package:quran_memorization_helper/widgets/mistake_type_sheet.dart';
import 'package:quran_memorization_helper/data/database.dart' show MistakeType;
import 'package:quran_memorization_helper/review/recall.dart';
import 'package:quran_memorization_helper/mutashabihat/groups.dart';
import 'package:quran_memorization_helper/screens/mutashabihat/group_sheet.dart';
import 'package:quran_memorization_helper/ui/components/mushaf.dart'
    show MistakeMark, MistakeStyle;
import 'package:quran_memorization_helper/widgets/tap_and_longpress_gesture_recognizer.dart';
import 'package:quran_memorization_helper/pages/page_constants.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:flutter/gestures.dart';
import 'dart:math';

// Word and ayah marks use the design tokens (lib/ui/theme), so they follow
// the reading palette (paper, sepia, night).
/// A marked word, in the color and underline style of its mistake type.
TextStyle _markedWordStyle(MistakeMark mark, AppColors c) => TextStyle(
  inherit: true,
  backgroundColor: mark.color(c).withValues(alpha: 0.16),
  color: mark.color(c),
  decoration: TextDecoration.underline,
  decorationColor: mark.color(c),
  decorationStyle: mark.decoration,
  decorationThickness: 1.5,
);

/// A word hidden by active recall: invisible ink on a soft veil, so the
/// line keeps its exact width.
TextStyle _veilStyle(AppColors c) => TextStyle(
  inherit: true,
  color: Colors.transparent,
  backgroundColor: c.ink.withValues(alpha: 0.07),
);

/// Arabic combining marks (harakat, Quranic annotation signs).
bool _isMark(int u) =>
    (u >= 0x064B && u <= 0x065F) ||
    u == 0x0670 ||
    (u >= 0x06D6 && u <= 0x06ED) ||
    (u >= 0x08D3 && u <= 0x08FF);

/// The first letter of [w] with its marks, and the rest. Text is shaped
/// separately on each side of a style change, so the letter shows in its
/// isolated form, the usual look of the first-letter technique (NOTES, M5).
(String, String) _splitFirstLetter(String w) {
  var i = 1;
  while (i < w.length && _isMark(w.codeUnitAt(i))) {
    i++;
  }
  return (w.substring(0, i), w.substring(i));
}

TextStyle _markedAyahBGStyle(AppColors c) => TextStyle(
  inherit: true,
  backgroundColor: c.mistake.withValues(alpha: 0.08),
);

TextStyle _highlightStyle(AppColors c) =>
    TextStyle(inherit: true, backgroundColor: c.accent.withValues(alpha: 0.28));

/// Height given to the reader by its parent. When present it replaces the
/// upstream estimate (screen height minus a toolbar), so overlay chrome and
/// the bottom navigation never change the page layout.
class ReaderViewport extends InheritedWidget {
  const ReaderViewport({super.key, required this.height, required super.child});

  final double height;

  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReaderViewport>()?.height;

  @override
  bool updateShouldNotify(ReaderViewport old) => old.height != height;
}

double _availableHeight(BuildContext context) {
  final viewport = ReaderViewport.maybeOf(context);
  if (viewport != null) return max(200, viewport);

  // top,bottom padding, will include notch and stuff
  final mqPadding = MediaQuery.paddingOf(context);
  final viewPadding = View.of(context).viewPadding;
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final double top = (viewPadding.top / dpr) + mqPadding.top;
  final double bottom = (viewPadding.bottom / dpr) + mqPadding.bottom;

  final dualPage = Settings.instance.temporaryState.dualPage;

  final appBarHeight = dualPage ? 0 : kToolbarHeight;
  final padding = top + bottom + appBarHeight;

  // dont go below 200, we will scroll if below
  return max(200, MediaQuery.sizeOf(context).height - (padding));
}

double _heightMultiplier() {
  if (!Settings.instance.reflowMode) return 1.0;

  final fontSize = Settings.instance.fontSize;
  return switch (fontSize) {
    24 => 1.0,
    28 => 1.2,
    30 => 1.4,
    32 => 1.6,
    34 => 1.8,
    36 => 2.0,
    38 => 2.2,
    _ => throw "unsupported font size $fontSize",
  };
}

class Translation {
  /// The filename of translation
  final String fileName;

  /// The translation buffer
  final ByteBuffer transUtf8;

  /// The line offsets into the buffer
  final List<int> transLineOffsets;

  /// Urdu gets its own font. Bundled files are named by language code.
  bool get isUrdu => fileName == "ur" || fileName.startsWith("ur.");

  /// Arabic and Urdu read right to left.
  bool get isRtl => isUrdu || fileName == "ar" || fileName.startsWith("ar.");

  Translation({
    required this.fileName,
    required this.transUtf8,
    required this.transLineOffsets,
  });
}

class TranslationTile extends StatefulWidget {
  final String translation;
  final bool isUrduTranslation;
  final bool isRtl;
  final bool hasNoMutashabihat;
  final int ayahIndex;

  const TranslationTile(
    this.translation,
    this.isUrduTranslation, {
    required this.isRtl,
    required this.hasNoMutashabihat,
    required this.ayahIndex,
    super.key,
  });

  @override
  State<StatefulWidget> createState() => _TranslationTileState();
}

class _TranslationTileState extends State<TranslationTile> {
  @override
  Widget build(BuildContext context) {
    final children = [
      Text(
        widget.translation.trim(),
        textDirection: widget.isRtl ? TextDirection.rtl : null,
        style:
            widget.isUrduTranslation
                ? const TextStyle(
                  fontFamily: "Urdu",
                  fontSize: 22,
                  letterSpacing: 0.0,
                  height: 1.8,
                )
                : null,
      ),
    ];

    if (widget.hasNoMutashabihat) {
      return ListTile(
        title: Column(
          children: [...children, const Divider(indent: 10, endIndent: 10)],
        ),
        subtitle: Text(
          QuranText.instance.spaceSplittedAyahText(widget.ayahIndex),
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: getQuranFont(),
            fontSize: 22,
            wordSpacing: 1,
            letterSpacing: 0,
          ),
        ),
      );
    }

    return ExpansionTile(
      title: Text(context.l10n.translation),
      childrenPadding: EdgeInsets.only(left: 8, right: 8),
      children: children,
    );
  }
}

class LongPressActionSheet extends StatefulWidget {
  final Widget? mutashabihaList;
  final Translation translation;

  /// absoluteAyah index of tapped ayah
  final int tappedAyahIdx;

  const LongPressActionSheet({
    super.key,
    required this.mutashabihaList,
    required this.translation,
    required this.tappedAyahIdx,
  });

  @override
  State<StatefulWidget> createState() => _LongPressActionSheetState();
}

class _LongPressActionSheetState extends State<LongPressActionSheet> {
  late PageController _controller;

  @override
  void initState() {
    int currentAyah = widget.tappedAyahIdx;
    _controller = PageController(initialPage: currentAyah);

    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      reverse: true,
      itemCount: QuranText.instance.ayahCount(),
      controller: _controller,
      itemBuilder: (context, index) {
        final int ayah = index;
        final int s = widget.translation.transLineOffsets[ayah];
        final int e = widget.translation.transLineOffsets[ayah + 1];
        String translation = utf8.decode(
          widget.translation.transUtf8.asUint8List(s, e - s),
        );
        String metadata = context.surahAyah(ayah);

        // if mutashabiha is null, we always show translation
        bool dontShowMutashabih =
            (widget.mutashabihaList == null) ||
            // else if user has swiped, then we expand
            (widget.mutashabihaList != null && widget.tappedAyahIdx != ayah);
        final translationWidget = TranslationTile(
          translation,
          widget.translation.isUrdu,
          isRtl: widget.translation.isRtl,
          ayahIndex: ayah,
          hasNoMutashabihat: dontShowMutashabih,
        );

        // The app has no network access: show the reference, not a link.
        final ayahReference = Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(metadata),
        );

        const animDuration = Duration(milliseconds: 150);
        const curve = Curves.easeIn;
        final nextPageButton = FilledButton(
          child: const Icon(AppIcons.quranNextPage),
          onPressed: () {
            _controller.nextPage(duration: animDuration, curve: curve);
          },
        );
        final prevPageButton = FilledButton(
          child: const Icon(AppIcons.quranPrevPage),
          onPressed: () {
            _controller.previousPage(duration: animDuration, curve: curve);
          },
        );

        List<Widget> listChildren;

        if (widget.tappedAyahIdx == ayah && widget.mutashabihaList != null) {
          listChildren = [
            ayahReference,
            translationWidget,
            const Divider(),
            widget.mutashabihaList!,
          ];
        } else {
          listChildren = [ayahReference, translationWidget];
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(child: ListView(children: listChildren)),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [nextPageButton, const Spacer(), prevPageButton],
              ),
            ),
          ],
        );
      },
    );
  }
}

class LineAyah {
  final int ayahIndex;
  final String text;
  const LineAyah(this.ayahIndex, this.text);
}

class Line {
  final List<LineAyah> lineAyahs;
  const Line(this.lineAyahs);
}

class Page {
  final int pageNum;
  final List<Line> lines;
  const Page(this.pageNum, this.lines);
}

class ReadQuranWidget extends StatefulWidget {
  final ParaAyatModel model;
  final PageController pageController;
  final VoidCallback verticalScrollResetFn;
  final Function(int) pageChangedCallback;
  final Orientation orientation;
  final List<int> ayahsToHighlight;

  /// Plain taps (on words or the page). When set, a tap no longer marks a
  /// word; marking moves to long press (unless long press shows details).
  final VoidCallback? onTap;

  /// Live listening (halaqa, PLAN 10.3): a tap on a word marks it forgotten
  /// (or unmarks it), a long press asks for the kind of mistake.
  final bool tapMarksForgot;

  const ReadQuranWidget(
    this.model, {
    required this.pageController,
    super.key,
    required this.verticalScrollResetFn,
    required this.pageChangedCallback,
    required this.orientation,
    this.ayahsToHighlight = const [],
    this.onTap,
    this.tapMarksForgot = false,
  });

  @override
  State<StatefulWidget> createState() => _ReadQuranWidget();
}

class _ReadQuranWidget extends State<ReadQuranWidget>
    with SingleTickerProviderStateMixin {
  List<layout.Page> _pages = [];
  List<(int, int)> _dualPages = [];
  List<Mutashabiha> _mutashabihat = [];
  Translation? _translation;
  final _repaintNotifier = StreamController<int>.broadcast();

  @override
  void initState() {
    widget.model.addListener(onModelChanged);
    Settings.instance.addListener(clearCachedTranslation);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Future.delayed(const Duration(milliseconds: 100), () {
    //     _fwdPgs();
    //   });
    // });
    super.initState();
    WakelockPlus.enable(); // disable auto screen turn off
  }

  /* Test code to scroll through all pages */
  // void _fwdPgs() {
  //   if (widget.pageController.positions.isEmpty) {
  //     Future.delayed(const Duration(milliseconds: 10), () {
  //       _fwdPgs();
  //     });
  //     return;
  //   }
  //
  //   if (widget.pageController.page == null) {
  //     return;
  //   }
  //   if (widget.pageController.page!.toInt() + 1 < _pages.length) {
  //     widget.pageController.jumpToPage(widget.pageController.page!.toInt() + 1);
  //     Future.delayed(const Duration(milliseconds: 30), () {
  //       // print("Next! ${widget.pageController.page!.toInt()} ${_pages.length}");
  //       _fwdPgs();
  //     });
  //   }
  // }

  @override
  void dispose() {
    widget.model.removeListener(onModelChanged);
    Settings.instance.removeListener(clearCachedTranslation);
    _warmTimer?.cancel();
    super.dispose();
    WakelockPlus.disable();
  }

  void clearCachedTranslation() {
    // rebuild as reflow mode or other setting might have changed
    _pageCache.clear();
    _warmed.clear();
    setState(() {
      _translation = null;
    });
  }

  void onModelChanged() {
    _repaintNotifier.add(0);
  }

  List<layout.Page> _getPageLayoutList() {
    return switch (Settings.instance.mushaf) {
      Mushaf.Indopak16Line => pages16Indopak,
      Mushaf.Uthmani15Line => pages15Uthmani,
      Mushaf.Indopak15Line => pages15Indopak,
      Mushaf.Indopak13Line => pages13Indopak,
    };
  }

  // The layout is loaded once and reused across rebuilds; recreating the
  // future on every build tore down the PageView (and its scroll position)
  // whenever a parent rebuilt, e.g. when the reader chrome hides on a page
  // turn.
  Future<Object>? _layout;
  Mushaf? _layoutMushaf;
  bool? _layoutDual;

  Future<Object> _layoutFuture() {
    final mushaf = Settings.instance.mushaf;
    final dual = Settings.instance.temporaryState.dualPage;
    if (_layout == null || _layoutMushaf != mushaf || _layoutDual != dual) {
      _layoutMushaf = mushaf;
      _layoutDual = dual;
      _layout = doload();
    }
    return _layout!;
  }

  Future<Object> doload() async {
    // we lazy load the mutashabiha ayat text
    _pages = _getPageLayoutList();
    _pageCache.clear();
    _warmed.clear();
    _prefetched.clear();
    _mutashabihat = await importAllMutashabihat();

    _dualPages = [];
    if (Settings.instance.temporaryState.dualPage) {
      int i = 0;
      for (; i + 2 < _pages.length; i += 2) {
        _dualPages.add((i + 1, i));
      }

      if (i < _pages.length) {
        _dualPages.add((i + 1, i));
      }
      return _dualPages;
    }

    return _pages;
  }

  bool _isMutashabihaAyat(int surahAyahIdx, int surahIdx) {
    // _mutashabihat is sorted
    final it = _mutashabihat
        .skipWhile((m) => m.src.surahIdx < surahIdx)
        .takeWhile(
          (m) =>
              m.src.surahIdx == surahIdx &&
              m.src.surahAyahIndexes.first <= surahAyahIdx,
        );
    for (final m in it) {
      if (m.src.surahAyahIndexes.contains(surahAyahIdx)) {
        return true;
      }
    }
    return false;
  }

  List<Mutashabiha> _getMutashabihaAyat(int surahAyahIdx, int surahIdx) {
    List<Mutashabiha> ret = [];
    for (final m in _mutashabihat) {
      if (m.src.surahIdx == surahIdx &&
          m.src.surahAyahIndexes.contains(surahAyahIdx)) {
        ret.add(m);
      }
    }
    return ret;
  }

  Ayat? _getAyatInDB(int ayahIdx) {
    return widget.model.getAyahInDB(ayahIdx);
  }

  static Future<Translation> _loadTranslation() async {
    ByteBuffer transUtf8;
    final userFile = Settings.instance.translationFile;
    // No file chosen: the bundled translation of the app language.
    final fileName = userFile.isEmpty ? Settings.instance.language : userFile;
    if (userFile.isEmpty) {
      final asset = bundledTranslationAsset(Settings.instance.language);
      transUtf8 = (await rootBundle.load(asset)).buffer;
    } else {
      final data = File(userFile).readAsBytesSync();
      transUtf8 = data.buffer;
    }

    List<int> transLineOffsets = [];
    transLineOffsets.add(0);
    int start = 0;
    final utf = transUtf8.asUint8List();
    int next = utf.indexOf(10);
    while (next != -1) {
      transLineOffsets.add(next);

      start = next + 1;
      next = utf.indexOf(10, start);
    }

    return Translation(
      fileName: fileName,
      transUtf8: transUtf8,
      transLineOffsets: transLineOffsets,
    );
  }

  void _onAyahLongPressed(int ayahIdx) async {
    int surahIdx = surahForAyah(ayahIdx);
    int surahAyah = toSurahAyahOffset(surahIdx, ayahIdx);
    List<Mutashabiha> mutashabihat = _getMutashabihaAyat(surahAyah, surahIdx);

    _translation ??= await _loadTranslation();

    for (int i = 0; i < mutashabihat.length; ++i) {
      mutashabihat[i].loadText();
    }

    Widget? mutashabihaWidget;
    if (mutashabihat.isNotEmpty) {
      mutashabihaWidget = ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        separatorBuilder: (ctx, index) => const Divider(height: 1),
        itemCount: mutashabihat.length,
        itemBuilder: (ctx, index) {
          return MutashabihaAyatListItem(
            mutashabiha: mutashabihat[index],
            onGotoMutashabiha: (int ayah) {
              final page = getPageForAyah(ayah, Settings.instance.mushaf);
              Navigator.of(context).pushNamed(
                goToPageModal,
                arguments: ReadOnlyQuranPageArgs(widget.model, page),
              );
            },
          );
        },
      );
    }

    if (!mounted) return;

    return await showModalBottomSheet(
      context: context,
      scrollControlDisabledMaxHeightRatio:
          Settings.instance.temporaryState.dualPage ? 0.8 : 0.6,
      builder: (context) {
        return SizedBox(
          width: MediaQuery.sizeOf(context).width,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: LongPressActionSheet(
              mutashabihaList: mutashabihaWidget,
              translation: _translation!,
              tappedAyahIdx: ayahIdx,
            ),
          ),
        );
      },
    );
  }

  void _onAyahTapped(int ayahIdx, int wordIdx, bool longPress) async {
    if (widget.tapMarksForgot) {
      if (longPress) {
        _markWord(ayahIdx, wordIdx);
      } else {
        _toggleForgot(ayahIdx, wordIdx);
      }
      return;
    }
    if (widget.onTap != null) {
      // AI Hifz & Tasmeea: a tap toggles the reader chrome through the
      // page's own tap handler (toggling here too would undo it); long
      // press marks the word, or shows translation and similar verses when
      // the "long press shows details" setting is on.
      if (!longPress) {
        return;
      } else if (Settings.instance.tapToShowTranslation) {
        _onAyahLongPressed(ayahIdx);
      } else {
        _markWord(ayahIdx, wordIdx);
      }
      return;
    }
    bool tapToShowBottomSheet = Settings.instance.tapToShowTranslation;
    if ((longPress && !tapToShowBottomSheet) ||
        (!longPress && tapToShowBottomSheet)) {
      _onAyahLongPressed(ayahIdx);
      return;
    }

    _toggleMarkedWord(ayahIdx, wordIdx);
  }

  /// Long press (PLAN 7): unmark a marked word, or ask what kind of
  /// mistake it was and mark it.
  Future<void> _markWord(int ayahIdx, int wordIdx) async {
    final ayatInDb = _getAyatInDB(ayahIdx);
    if (ayatInDb != null && ayatInDb.markedWords.contains(wordIdx)) {
      AppHaptics.reveal();
      widget.model.removeMarkedWordInAyat(ayahIdx, wordIdx);
      return;
    }
    final surah = surahForAyah(ayahIdx);
    final type = await MistakeTypeSheet.show(
      context,
      surah: surah + 1,
      ayah: toSurahAyahOffset(surah, ayahIdx) + 1,
    );
    if (type == null || !mounted) return;
    await widget.model.markWord(ayahIdx, wordIdx, type);
  }

  Future<void> _toggleForgot(int ayahIdx, int wordIdx) async {
    final ayatInDb = _getAyatInDB(ayahIdx);
    if (ayatInDb != null && ayatInDb.markedWords.contains(wordIdx)) {
      AppHaptics.reveal();
      widget.model.removeMarkedWordInAyat(ayahIdx, wordIdx);
      return;
    }
    AppHaptics.mistake();
    await widget.model.markWord(ayahIdx, wordIdx, MistakeType.forgot);
  }

  void _toggleMarkedWord(int ayahIdx, int wordIdx) {
    Ayat? ayatInDb = _getAyatInDB(ayahIdx);
    // otherwise we add/remove ayah
    if (ayatInDb != null && ayatInDb.markedWords.contains(wordIdx)) {
      // remove
      widget.model.removeMarkedWordInAyat(ayahIdx, wordIdx);
    } else {
      // add
      Ayat ayat = Ayat("", [wordIdx], ayahIdx: ayahIdx);
      widget.model.addAyahs([ayat]);
    }
  }

  static List<Line> _linesForPage(List<layout.Page> pages, int pageIndex) {
    final page = pages[pageIndex];
    final List<Line> pageLines = List.filled(
      page.lines.length,
      Line(const []),
      growable: false,
    );
    int currentLine = 0;

    for (
      int lineIdx = 0;
      lineIdx < page.lines.length;
      ++lineIdx, ++currentLine
    ) {
      final l = page.lines[lineIdx];
      final ayah = l.ayahIdx;
      final start = l.wordStartInAyahIdx;

      if (ayah < 0) {
        pageLines[currentLine] = Line([
          LineAyah(start == -999 ? start : start - 1, ""),
        ]);
        continue;
      }

      int? nextAyah;
      int? nextAyahStart;
      if (lineIdx + 1 < page.lines.length) {
        if (page.lines[lineIdx + 1].ayahIdx >= 0) {
          final nextLine = page.lines[lineIdx + 1];
          nextAyah = nextLine.ayahIdx;
          nextAyahStart = nextLine.wordStartInAyahIdx;
        } else {
          // find next valid ayah
          for (int j = lineIdx + 1; j < page.lines.length; ++j) {
            if (page.lines[j].ayahIdx >= 0) {
              nextAyah = page.lines[j].ayahIdx;
              nextAyahStart = 0;
              break;
            } else if (page.lines[j].ayahIdx < 0) {
              // we are at the end of surah. Check if there are any ayahs left
              int surah = surahForAyah(ayah);
              assert(surah >= 0);
              int surahAyah = toSurahAyahOffset(surah, ayah);
              final surahData = surahDataForIdx(surah);
              if (surahAyah + 1 < surahData.ayahCount) {
                // go to the end of surah
                nextAyah = toAbsoluteAyahOffset(surah, surahData.ayahCount);
                nextAyahStart = 0;
              }
            }
          }
        }
      } else if (pageIndex + 1 < pages.length) {
        final nextPage = pages[pageIndex + 1];
        if (nextPage.lines.first.ayahIdx >= 0) {
          final nextPageFirstLine = nextPage.lines.first;
          nextAyah = nextPageFirstLine.ayahIdx;
          nextAyahStart = nextPageFirstLine.wordStartInAyahIdx;
        } else {
          // find next valid ayah
          for (int j = 0; j < nextPage.lines.length; ++j) {
            if (nextPage.lines[j].ayahIdx >= 0) {
              nextAyah = nextPage.lines[j].ayahIdx;
              nextAyahStart = 0;
              break;
            }
          }
        }
      }
      // last page, second last ayah
      else if (pageIndex + 1 == pages.length &&
          ayah == 6234 &&
          lineIdx + 1 >= page.lines.length) {
        // Do a +1 so that it adds the whole last ayah
        // ayahsForRanges adds all ayahs (ayah, nextAyah]
        // and for the nextAyah it adds upto nextAyahStart
        nextAyah = 6235 + 1;
        nextAyahStart = 0;
      }

      final ayahsForRanges = QuranText.instance.ayahsForRanges(
        ayah,
        start,
        nextAyah,
        nextAyahStart,
      );
      List<LineAyah> lineAyahs = ayahsForRanges
          .map((a) => LineAyah(a.$1, a.$2))
          .toList(growable: false);
      pageLines[currentLine] = Line(lineAyahs);
    }
    return pageLines;
  }

  // The built pages, kept so that a rebuild of the reader (the bars hiding
  // on a page turn, say) hands the framework the very same widget and the
  // pages, hundreds of words each, are not rebuilt in the middle of a flip.
  // Dropped whenever what they show changes.
  final Map<int, PageWidget> _pageCache = {};
  List<int>? _cachedHighlight;

  Widget _getPageWidget(int index) {
    if (index >= _pages.length || index < 0) {
      return const SizedBox.shrink();
    }
    if (!listEquals(_cachedHighlight, widget.ayahsToHighlight)) {
      _pageCache.clear();
      _warmed.clear();
      _cachedHighlight = List.of(widget.ayahsToHighlight);
    }
    if (_prefetched.isEmpty) {
      scheduleMicrotask(() => _prefetchAround(index));
      _warmTimer?.cancel();
      _warmTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) _scheduleWarm();
      });
    }
    return _pageCache.putIfAbsent(index, () => _buildPageWidget(index));
  }

  // Pages whose fonts are being loaded ahead of the reader.
  final Set<int> _prefetched = {};

  /// Loads the fonts of the pages around [index], so that a page drawn
  /// after a flip is ready at once instead of drawing twice.
  void _prefetchAround(int index, {int span = 25}) {
    if (Settings.instance.mushaf != Mushaf.Uthmani15Line) return;
    for (var i = index - span; i <= index + span; i++) {
      if (i < 0 || i >= _pages.length || !_prefetched.add(i)) continue;
      Qcf.prepare(_qcfAyahs(_linesForPage(_pages, i))).catchError((_) {});
    }
  }

  // Pages two flips away are built once, unseen, while the reader rests, so
  // that the measuring of their lines is done before the flip needs them.
  // The page a drag started on: a slow drag is judged against it.
  int? _flipStart;
  Timer? _warmTimer;
  Widget? _warming;
  final Set<int> _warmed = {};

  void _scheduleWarm({int delayMs = 220}) {
    _warmTimer?.cancel();
    if (Settings.instance.mushaf != Mushaf.Uthmani15Line) return;
    if (!widget.pageController.hasClients) return;
    final at = widget.pageController.page?.round();
    if (at == null) return;
    // Fonts are loaded in big batches, only while at rest: loading one in
    // the middle of a flip makes the engine drop its text caches and the
    // flip stalls.
    for (var i = at - 10; i <= at + 10; i++) {
      if (i >= 0 && i < _pages.length && !_prefetched.contains(i)) {
        _prefetchAround(at);
        break;
      }
    }
    final todo = [
      for (final i in [
        for (var d = 1; d <= 14; d++) ...[at + d, at - d],
      ])
        if (i >= 0 && i < _pages.length && !_warmed.contains(i)) i,
    ];
    if (todo.isEmpty) return;
    _warmTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      // Never in the middle of a swipe: try again once it is over.
      if (widget.pageController.hasClients &&
          widget.pageController.position.isScrollingNotifier.value) {
        _scheduleWarm();
        return;
      }
      final i = todo.first;
      if (!Qcf.ready || !Qcf.fontsReady(_qcfAyahs(_linesForPage(_pages, i)))) {
        _prefetchAround(at);
        _warmTimer = Timer(const Duration(milliseconds: 400), _scheduleWarm);
        return;
      }
      _warmed.add(i);
      setState(
        () =>
            _warming = KeyedSubtree(
              key: ValueKey(i),
              child: _buildPageWidget(i),
            ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scheduleWarm(delayMs: 40);
      });
    });
  }

  PageWidget _buildPageWidget(int index) {
    // Every marked ayah, not only those that start a line: an ayah that
    // began on the previous line is still part of the marked portion.
    final List<int>? ayahsToHighlight =
        widget.ayahsToHighlight.isEmpty ? null : widget.ayahsToHighlight;

    return PageWidget(
      index,
      _pages[index].pageNum,
      _linesForPage(_pages, index),
      getAyatInDB: _getAyatInDB,
      markTypeOf: widget.model.typeOf,
      onAyahTapped: _onAyahTapped,
      isMutashabihaAyat: _isMutashabihaAyat,
      repaintStream: _repaintNotifier.stream,
      isBookmarked: () => widget.model.bookmarks.contains(index),
      onToggleBookmark: () {
        if (widget.model.bookmarks.contains(index)) {
          widget.model.removeBookmark(index);
        } else {
          widget.model.addBookmark(index);
        }
      },
      ayahsToHighlight: ayahsToHighlight,
      isCurrent: () {
        final c = widget.pageController;
        if (!c.hasClients || !c.position.hasPixels) return true;
        return (c.page?.round() ?? index) == index;
      },
    );
  }

  /// Optional page-turn effect: the moving page rotates about the edge it
  /// shares with its neighbour (pages advance to the left).
  Widget _pageTransition(int index, Widget page) {
    if (Settings.instance.pageTransition != PageTransition.turn ||
        AppMotion.reduced(context)) {
      return page;
    }
    return AnimatedBuilder(
      animation: widget.pageController,
      child: page,
      builder: (context, child) {
        final controller = widget.pageController;
        double delta = 0;
        if (controller.hasClients &&
            controller.position.hasContentDimensions &&
            controller.page != null) {
          delta = (controller.page! - index).clamp(-1.0, 1.0);
        }
        if (delta == 0) return child!;
        final angle = delta * pi / 2.6;
        return Transform(
          alignment: delta > 0 ? Alignment.centerLeft : Alignment.centerRight,
          transform:
              Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(-angle),
          child: Opacity(
            opacity: (1 - delta.abs() * 0.35).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // set to true when swiping to load next para
    return FutureBuilder(
      future: _layoutFuture(),
      builder: (context, snapshot) {
        if (_pages.isEmpty ||
            snapshot.connectionState != ConnectionState.done) {
          return SizedBox.shrink();
        }
        final bool isDualPage = snapshot.data is List<(int, int)>;

        return SizedBox(
          height: _availableHeight(context) * _heightMultiplier(),
          child: NotificationListener<OverscrollNotification>(
            onNotification: (noti) {
              if (noti.depth == 0) {
                int dir = noti.overscroll >= 0 ? 1 : -1;
                bool lastpage = dir < 0;
                if (lastpage) {
                  widget.pageController.jumpToPage(_pages.length - 1);
                } else {
                  widget.pageController.jumpToPage(0);
                }
              }
              return false;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.onTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (n.depth != 0) return false;
                        if (n is ScrollStartNotification) {
                          _flipStart =
                              widget.pageController.hasClients
                                  ? widget.pageController.page?.round()
                                  : null;
                        } else if (n is ScrollEndNotification) {
                          _scheduleWarm();
                        }
                        return false;
                      },
                      child: PageView.builder(
                        onPageChanged: (newPage) {
                          // reset vertical scroll only if in reflow mode
                          // because otherwise its annoying as we usually
                          // have vertical scroll of 1 line and the user
                          // keeps scrolling that 1 line again and again
                          if (Settings.instance.reflowMode) {
                            widget.verticalScrollResetFn();
                          }
                          widget.pageChangedCallback(newPage);
                        },
                        controller: widget.pageController,
                        // PageView puts its own snapping physics in front of any
                        // given ones, so the snapping is switched off for ours.
                        pageSnapping: false,
                        // Build the neighbouring pages (and load their fonts) while
                        // at rest, not in the middle of the flip.
                        allowImplicitScrolling: true,
                        physics: _OneFlipPhysics(startPage: () => _flipStart),
                        // Page 1 sits on the right in every language. Inside an
                        // RTL layout the scroll already runs right to left, so the
                        // flip is only needed in LTR (English), and undone in RTL.
                        reverse:
                            Directionality.of(context) != TextDirection.rtl,
                        itemCount:
                            isDualPage ? _dualPages.length : _pages.length,
                        scrollBehavior:
                            const ScrollBehavior()..copyWith(overscroll: false),
                        itemBuilder: (ctx, index) {
                          if (isDualPage) {
                            final (first, second) = _dualPages[index];
                            return SizedBox(
                              width: MediaQuery.widthOf(context),
                              child: Row(
                                children: [
                                  Expanded(child: _getPageWidget(first)),
                                  Expanded(child: _getPageWidget(second)),
                                ],
                              ),
                            );
                          } else {
                            return _pageTransition(
                              index,
                              ExcludeSemantics(child: _getPageWidget(index)),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  if (_warming != null)
                    Positioned(
                      left: -100000,
                      top: 0,
                      width: MediaQuery.widthOf(context),
                      height: _availableHeight(context) * _heightMultiplier(),
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: Opacity(opacity: 0, child: _warming),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The ayahs whose glyphs (and fonts) a page of lines draws.
List<int> _qcfAyahs(List<Line> lines) => [
  for (final l in lines)
    for (final a in l.lineAyahs)
      if (a.ayahIndex >= 0) a.ayahIndex,
  // The bismillah line is drawn with Al-Fatiha's first ayah.
  if (lines.any((l) => l.lineAyahs.first.ayahIndex == -999)) 0,
];

class PageWidget extends StatefulWidget {
  final int pageIndex;
  final int pageNumber;
  final List<Line> _pageLines;
  final bool Function(int ayahIdx, int surahIdx) isMutashabihaAyat;
  final Ayat? Function(int ayahIdx) getAyatInDB;
  final MistakeType Function(int ayahIdx, int wordIdx)? markTypeOf;
  final void Function(int ayahIdx, int wordIdx, bool longPress) onAyahTapped;
  final Stream<int> repaintStream;
  final bool Function() isBookmarked;
  final void Function() onToggleBookmark;
  final List<int>? ayahsToHighlight;

  const PageWidget(
    this.pageIndex,
    this.pageNumber,
    this._pageLines, {
    required this.isMutashabihaAyat,
    required this.getAyatInDB,
    this.markTypeOf,
    required this.onAyahTapped,
    required this.repaintStream,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.ayahsToHighlight,
    this.isCurrent,
    super.key,
  });

  /// Whether this page is the one on screen when its state is created: a
  /// page built ahead of the reader fills in a few lines per frame.
  final bool Function()? isCurrent;

  @override
  State<StatefulWidget> createState() => _PageWidgetState();
}

class _PageWidgetState extends State<PageWidget> {
  StreamSubscription<int>? _subscription;

  // These variables are used to optimize ayah portion lookup in the
  // full ayah text
  int _lastAyahIdx = -1;
  int _lastRenderedWordIdx = -1;

  /// The King Fahd glyphs and fonts of this page are loaded (Madinah mushaf).
  bool _qcfReady = false;

  /// Measured line widths per page: (signature, widths, widest).
  static final Map<int, (String, Map<int, double>, double)> _metricCache = {};

  // Lines drawn so far. A page built ahead (one flip away, unseen) lays its
  // lines out a few per frame: all of them at once stalled the flip that
  // brought the next page in (about 3 ms a line, 12 lines in one frame).
  int _shownLines = 1 << 20;
  bool _rampScheduled = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.repaintStream.listen(_triggerRepaint);
    if (!(widget.isCurrent?.call() ?? true)) _shownLines = 3;
    _prepareQcf();
  }

  void _prepareQcf() {
    if (Settings.instance.mushaf != Mushaf.Uthmani15Line) return;
    final ayahs = _qcfAyahs(widget._pageLines);
    // Fonts the reader loaded ahead: draw the page right away, once.
    if (Qcf.ready && Qcf.fontsReady(ayahs)) {
      _qcfReady = true;
      return;
    }
    Qcf.prepare(ayahs).then((_) {
      if (mounted) setState(() => _qcfReady = true);
    }, onError: (_) {});
  }

  void _triggerRepaint(v) {
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    _subscription?.cancel();
  }

  /// Surah header and bismillah band: a soft gold tint with a gold hairline,
  /// like the frames of a printed mushaf.
  BoxDecoration _headerDecoration(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>() ?? AppColors.paper;
    return BoxDecoration(
      color: c.accent.withValues(alpha: 0.10),
      border: Border.all(color: c.accent.withValues(alpha: 0.55), width: 1),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
    );
  }

  bool get _madinah => Settings.instance.mushaf == Mushaf.Uthmani15Line;

  /// The font size of the fixed page's text, once [_pageLines] measured it.
  double? _pageFontSize;

  /// The ayah-end markers built for the page being laid out.
  final Set<TextSpan> _markerSpans = Set.identity();

  /// The Madinah bismillah, as printed: no frame, in the page font.
  Widget _madinahBism(TextStyle style, double rowHeight) {
    final glyphs = _qcfReady ? Qcf.bismillah : null;
    return SizedBox(
      height: rowHeight,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            glyphs ?? String.fromCharCode(0xFDFD),
            textDirection: TextDirection.rtl,
            style: style.copyWith(
              fontFamily: glyphs != null ? Qcf.family(1) : "Bismillah",
              fontSize: _pageFontSize ?? style.fontSize,
              height: 1.6,
            ),
          ),
        ),
      ),
    );
  }

  /// The Madinah surah banner: the King Fahd framed title, across the page.
  Widget _madinahSurahHeader(int surahIdx, double rowHeight) {
    final c = context.colors;
    return SizedBox(
      height: rowHeight,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: rowHeight * 0.04),
          child: FittedBox(
            fit: BoxFit.contain,
            child: Text(
              Qcf.header(surahIdx),
              textDirection: TextDirection.rtl,
              semanticsLabel: surahDataForIdx(surahIdx, arabic: true).name,
              style: TextStyle(
                fontFamily: Qcf.headerFamily,
                color: c.mushafFrame,
                // The banner's ink is 0.42 em tall; a tighter line box lets
                // it fill the width of the page.
                height: 0.42,
                leadingDistribution: TextLeadingDistribution.even,
                fontSize: 100,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _getBism(TextStyle style, double rowHeight) {
    if (_madinah) return _madinahBism(style, rowHeight);
    return Container(
      height: rowHeight,
      width: MediaQuery.sizeOf(context).width,
      decoration: _headerDecoration(context),
      // Scaled down on short pages so the band never clips it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          String.fromCharCode(0xFDFD),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: style.copyWith(
            fontFamily: "Bismillah",
            fontSize: Theme.of(context).textTheme.headlineLarge?.fontSize,
          ),
        ),
      ),
    );
  }

  Widget _getSurahHeaddress(
    int surahIdx,
    TextStyle style,
    double rowHeight, {
    bool includeBismillah = false,
  }) {
    if (_madinah) return _madinahSurahHeader(surahIdx, rowHeight);
    SurahData surahData = surahDataForIdx(surahIdx, arabic: true);
    final isSurahTawba = surahIdx == 8;
    return Container(
      padding: const EdgeInsets.only(left: 2, right: 2),
      height: rowHeight,
      decoration: _headerDecoration(context),
      // The mushaf header reads right to left in every interface language.
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            const SizedBox(width: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                "آياتها",
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: style.copyWith(fontFamily: "Al Mushaf"),
              ),
            ),
            const SizedBox(width: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              // The UI font: Arabic-Indic digits in the app's own style.
              child: Text(
                toArabicNumber(surahData.ayahCount),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: context.text.bodyStrong.copyWith(color: style.color),
              ),
            ),
            if (includeBismillah && !isSurahTawba) const Spacer(),
            if (includeBismillah && !isSurahTawba)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isSurahTawba ? "-" : String.fromCharCode(0xFDFD),
                  textDirection: TextDirection.rtl,
                  style: style.copyWith(
                    fontFamily: "Bismillah",
                    fontSize:
                        Theme.of(context).textTheme.headlineLarge?.fontSize,
                  ),
                ),
              ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.contain,
              child: Text(
                String.fromCharCodes([surahGlyphCode(surahIdx), 0xe903]),
                textDirection: TextDirection.rtl,
                style: style.copyWith(fontFamily: "SurahNames"),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  void _onRukuTapped(int ayahIndex) async {
    final rukuData = getRukuData(ayahIndex)!;
    await showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text(context.l10n.ruku),
          children: [
            ListTile(
              title: Text(
                context.l10n.rukuInPara(context.num(rukuData.paraRuku + 1)),
              ),
            ),
            ListTile(
              title: Text(
                context.l10n.rukuInSurah(context.num(rukuData.surahRuku + 1)),
              ),
            ),
          ],
        );
      },
    );
  }

  // Finds the correct position of the first word of the line
  // in the full ayah text
  static int getFirstWordIndex(
    String fullAyah,
    String currentLine,
    int startSearchAt,
  ) {
    // Find the position of currentLine in full Ayah
    int match = fullAyah.indexOf(currentLine, startSearchAt);
    if (match == -1) {
      throw "Didn't find anything, bug!\n$currentLine\n$fullAyah";
    }

    // Find the index of first word
    int s = fullAyah.indexOf("\u200c");
    int wordIndex = 0;
    while (true) {
      if (s >= match) break;
      s = fullAyah.indexOf("\u200c", s + 1);
      wordIndex++;
    }
    return wordIndex;
  }

  List<TextSpan> _buildLineSpans(
    Line line,
    int lineIdx,
    List<(int ayahIndex, int, int, Ayat?, bool, String)> ayahData,
    ThemeData themeData, {
    required bool reflowMode,
  }) {
    List<TextSpan> spans = [];
    final isIndoPk = isIndoPak(Settings.instance.mushaf);
    final c = themeData.extension<AppColors>() ?? AppColors.paper;
    final recall = RecallScope.maybeOf(context);
    final showMarks = Settings.instance.showMistakes || recall != null;
    // The printed-page glyphs (King Fahd fonts) of the Madinah mushaf, on
    // the page and in flowing text. The recall modes (which split words
    // into letters) keep the text font.
    final qcf =
        _qcfReady &&
        recall == null &&
        Settings.instance.mushaf == Mushaf.Uthmani15Line;

    for (final a in line.lineAyahs) {
      // Another ayah follows on this line (the marker then needs a gap).
      final moreOnLine = !identical(a, line.lineAyahs.last);
      final (
        _,
        int surahIdx,
        int surahAyahIdx,
        Ayat? ayahInDb,
        bool isMutashabihaAyat,
        String fullAyahText,
      ) = ayahData.firstWhere(
        (data) {
          return data.$1 == a.ayahIndex;
        },
        orElse: () {
          throw "Unexpected unable to find the index for given ayahIdx: ${a.ayahIndex}";
        },
      );

      String text = a.text;

      int startSearchAt = 0;
      if (_lastAyahIdx == a.ayahIndex) {
        // start search in the full ayah text after the
        // last rendered word
        startSearchAt = _lastRenderedWordIdx;
      }
      _lastAyahIdx = a.ayahIndex;

      List<String> words = text.split('\u200c'); // zwj
      int i = getFirstWordIndex(fullAyahText, text, startSearchAt);

      int lastWordInLineIndex = words.length - 1;
      if (words.last.isEmpty) {
        lastWordInLineIndex -= 1;
      }

      for (final (idx, w) in words.indexed) {
        if (w.isEmpty) {
          i++;
          continue;
        }

        int wordIdx = i;
        final ayahIndex = a.ayahIndex;
        final glyph = qcf ? Qcf.word(ayahIndex, wordIdx) : null;
        final shown = glyph?.$2 ?? w;
        final glyphFont =
            glyph == null ? null : TextStyle(fontFamily: Qcf.family(glyph.$1));
        // «ما» joined into the glyph of «بعد» before it (Qcf.joined).
        if (glyph != null && shown.isEmpty) {
          i++;
          continue;
        }
        final tapHandler = TapAndLongPressGestureRecognizer(
          onTap: () {
            // Active recall: a tap on a hidden word reveals it.
            if (recall != null &&
                recall.onWordTap(lineIdx, ayahIndex, wordIdx)) {
              return;
            }
            widget.onAyahTapped(ayahIndex, wordIdx, false);
          },
          onLongPress: () => widget.onAyahTapped(ayahIndex, wordIdx, true),
        );

        TextStyle? style;

        if (w.contains("\u06dd")) {
          if (isIndoPk) {
            final kind = isPortion(a.ayahIndex);
            if (kind != PortionKind.none) {
              glyphForPortionKind(kind);
              spans.add(
                TextSpan(
                  text: glyphForPortionKind(kind),
                  style: TextStyle(
                    backgroundColor: c.correct.withValues(alpha: 0.25),
                  ),
                ),
              );
            }
          }

          final ruku = isIndoPk ? getRukuData(a.ayahIndex) : null;
          final hasRukuMarker = ruku != null;
          // Similar verses (PLAN 8.3): the ayah number takes the
          // similar-verse color and opens the group. Not during recall.
          final ayahForMarker = a.ayahIndex;
          final hasSimilar =
              recall == null &&
              !hasRukuMarker &&
              (MutashabihatIndex.cached
                      ?.groupsOfAyah(ayahForMarker)
                      .isNotEmpty ??
                  false);
          final marker = TextSpan(
            text: hasRukuMarker ? " $w" : shown,
            semanticsLabel: hasSimilar ? context.l10n.mutMarkerLabel : null,
            recognizer:
                hasRukuMarker
                    ? (TapGestureRecognizer()
                      ..onTap = () => _onRukuTapped(a.ayahIndex))
                    : hasSimilar
                    ? (TapGestureRecognizer()
                      ..onTap =
                          () =>
                              MutGroupSheet.showForAyah(context, ayahForMarker))
                    : null,
            style: TextStyle(
              inherit: true,
              fontFamily: glyphFont?.fontFamily,
              // The printed marker is an olive-green rosette.
              color:
                  qcf ? c.mushafFrame : themeData.textTheme.bodyMedium?.color,
              backgroundColor:
                  hasRukuMarker ? c.accent.withValues(alpha: 0.22) : null,
            ),
          );
          _markerSpans.add(marker);
          spans.add(marker);
          // The marker keeps a space on both sides, as in a printed mushaf.
          // It ends its ayah's part of the line, so the space after it is
          // needed whenever the next ayah follows on the same line. The
          // ornament is drawn a little wider than it advances, so a thin
          // space is added.
          if (reflowMode || idx != lastWordInLineIndex || moreOnLine) {
            if (!qcf) spans.add(const TextSpan(text: ' '));
            spans.add(const TextSpan(text: ' '));
          }
          i++;
          continue;
        }

        // Active recall decides whether the word is seen at all.
        final look =
            recall == null
                ? WordLook.shown
                : (recall..register(lineIdx, a.ayahIndex, wordIdx)).look(
                  lineIdx,
                  a.ayahIndex,
                  wordIdx,
                );
        if (look == WordLook.hidden) {
          spans.add(
            TextSpan(recognizer: tapHandler, text: w, style: _veilStyle(c)),
          );
          if (reflowMode || idx != lastWordInLineIndex) {
            spans.add(const TextSpan(text: ' '));
          }
          i++;
          continue;
        }
        if (look == WordLook.firstLetter) {
          final (first, rest) = _splitFirstLetter(w);
          spans.add(
            TextSpan(
              recognizer: tapHandler,
              children: [
                TextSpan(text: first),
                TextSpan(text: rest, style: _veilStyle(c)),
              ],
            ),
          );
          if (reflowMode || idx != lastWordInLineIndex) {
            spans.add(const TextSpan(text: ' '));
          }
          i++;
          continue;
        }

        if (ayahInDb != null && showMarks) {
          if (ayahInDb.markedWords.contains(wordIdx)) {
            style = _markedWordStyle(
              (widget.markTypeOf?.call(a.ayahIndex, wordIdx) ??
                      MistakeType.marked)
                  .mark,
              c,
            );
          } else {
            style = _markedAyahBGStyle(c);
          }
        }

        if (widget.ayahsToHighlight?.contains(a.ayahIndex) ?? false) {
          if (style != null) {
            style = style.merge(_highlightStyle(c));
          } else {
            style = _highlightStyle(c);
          }
        }

        // word
        spans.add(
          TextSpan(
            recognizer: tapHandler,
            text: shown,
            style:
                glyphFont == null
                    ? style
                    : (style ?? glyphFont).merge(glyphFont),
          ),
        );
        // space
        if (reflowMode || idx != lastWordInLineIndex) {
          spans.add(TextSpan(text: ' ', style: style));
        }

        i++;
      }

      _lastRenderedWordIdx = i;
    }
    return spans;
  }

  TextStyle _getQuranTextStyle(double fontSize, {double wordSpacing = 1.0}) {
    return TextStyle(
      color: Theme.of(context).textTheme.bodyMedium?.color,
      fontFamily: getQuranFont(),
      fontSize: fontSize,
      letterSpacing: 0,
      wordSpacing: wordSpacing,
    );
  }

  int _getLastLineAyah() {
    for (final line in widget._pageLines.reversed) {
      for (final a in line.lineAyahs) {
        if (a.ayahIndex >= 0) {
          return a.ayahIndex;
        }
      }
    }
    throw "Did not find any ayahs!!";
  }

  /// The Madinah page header, as in print: the surah with its ayah count,
  /// the page number in the middle, the juz and its eighth (hizb quarter).
  Widget _madinahTopBorder(double height) {
    final c = context.colors;
    final surahIdx = surahForAyah(_getLastLineAyah());
    final surah = surahDataForIdx(surahIdx, arabic: true);
    var firstAyah = 0;
    for (final l in widget._pageLines) {
      final a = l.lineAyahs.first.ayahIndex;
      if (a >= 0) {
        firstAyah = a;
        break;
      }
    }
    final quarter = hizbQuarterForAyah(firstAyah);
    String n(int v) => toArabicNumber(v);
    final style = context.text.body.copyWith(
      color: c.mushafFrame,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dashed,
      decorationColor: c.mushafFrame.withValues(alpha: 0.6),
    );
    return SizedBox(
      height: height,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            const SizedBox(width: 6),
            if (widget.isBookmarked()) ...[
              Icon(AppIcons.bookmarkFill, size: 16, color: c.mushafFrame),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${n(surahIdx + 1)} ${surah.name} (${n(surah.ayahCount)})',
                  style: style,
                ),
              ),
            ),
            InkWell(
              onTap: widget.onToggleBookmark,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(n(widget.pageNumber + 1), style: style),
              ),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  // The mushaf header is Arabic in every language.
                  'الجزء ${n(quarter ~/ 8 + 1)} '
                  '(${n(8)}/${n(quarter % 8 + 1)})',
                  style: style,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  Widget _pageTopBorder(double height) {
    if (_madinah) return _madinahTopBorder(height);
    final fontSize = Theme.of(context).textTheme.bodySmall?.fontSize;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          const SizedBox(width: 4),
          Text(
            surahDataForIdx(
              surahForAyah(_getLastLineAyah()),
              arabic: true,
            ).name,
            style: TextStyle(
              fontFamily: getQuranFont(),
              letterSpacing: 0,
              fontSize: fontSize,
            ),
          ),
          Expanded(
            child:
                widget.isBookmarked()
                    ? Icon(
                      AppIcons.bookmarkFill,
                      size: 18,
                      color: Theme.of(context).extension<AppColors>()?.accent,
                    )
                    : Container(),
          ),
          InkWell(
            onTap: widget.onToggleBookmark,
            child: Text(
              context.num(widget.pageNumber + 1),
              textAlign: TextAlign.center,
              style: context.text.caption.copyWith(color: context.colors.ink),
            ),
          ),
          const Spacer(),
          // The UI font: the mushaf fonts have no Latin digits.
          Text(
            context.juzName(
              paraForPage(widget.pageIndex, Settings.instance.mushaf) + 1,
            ),
            style: context.text.caption.copyWith(color: context.colors.ink),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  List<Widget> _buildSurahHeaddress(int lineIdx, Line line, double rowHeight) {
    List<Widget> widgets = [];
    final style = TextStyle(
      color: Theme.of(context).textTheme.bodyMedium?.color,
      fontFamily: getQuranFont(),
      fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
      letterSpacing: 0.0,
      wordSpacing: 0,
    );
    final isIndoPk = isIndoPak(Settings.instance.mushaf);
    if (line.lineAyahs.first.ayahIndex == -999) {
      widgets.add(_getBism(style, rowHeight));
    } else {
      bool drawBismillah =
          isIndoPk &&
          lineIdx + 1 < widget._pageLines.length &&
          widget._pageLines[lineIdx + 1].lineAyahs.first.ayahIndex >= 0;
      widgets.add(
        _getSurahHeaddress(
          -(line.lineAyahs.first.ayahIndex + 1),
          style,
          rowHeight,
          includeBismillah: drawBismillah,
        ),
      );
    }
    return widgets;
  }

  List<Widget> _reflowModeText(
    double rowHeight,
    List<(int, int, int, Ayat?, bool, String)> ayahData,
    ThemeData themeData,
  ) {
    List<Widget> widgets = [];
    List<TextSpan> spans = [];
    for (final (lineIdx, line) in widget._pageLines.indexed) {
      if (line.lineAyahs.first.ayahIndex < 0) {
        if (spans.isNotEmpty) {
          widgets.add(
            Text.rich(
              TextSpan(children: spans),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              softWrap: true,
              style: _getQuranTextStyle(Settings.instance.fontSize.toDouble()),
            ),
          );
          spans = [];
        }

        widgets.addAll(_buildSurahHeaddress(lineIdx, line, rowHeight));
        continue;
      }

      spans.addAll(
        _buildLineSpans(line, lineIdx, ayahData, themeData, reflowMode: true),
      );
    }
    if (spans.isNotEmpty) {
      widgets.add(
        Text.rich(
          TextSpan(children: spans),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          softWrap: true,
          style: _getQuranTextStyle(Settings.instance.fontSize.toDouble()),
        ),
      );
      spans = [];
    }
    return widgets;
  }

  static double _textFontSize() {
    // print("_textFontSize: ${Settings.instance.fixedLayoutFontSize}");
    return Settings.instance.fixedLayoutFontSize;
  }

  List<Widget> _pageLines(double rowHeight, double rowWidth) {
    int lastAyah = -1;
    List<(int, int, int, Ayat?, bool, String)> ayahData = [];
    ayahData.length = 0;
    final colorMutashabihat = Settings.instance.colorMutashabihat;

    for (final l in widget._pageLines) {
      if (l.lineAyahs.first.ayahIndex < 0) {
        continue; // bismillah
      }
      for (final a in l.lineAyahs) {
        if (lastAyah == a.ayahIndex) {
          continue;
        } else {
          lastAyah = a.ayahIndex;
          final int surahIdx = surahForAyah(a.ayahIndex);
          final int surahAyahIdx = toSurahAyahOffset(surahIdx, a.ayahIndex);
          final Ayat? ayahInDb = widget.getAyatInDB(a.ayahIndex);
          final text = QuranText.instance.ayahText(a.ayahIndex);
          final bool isMutashabihaAyat =
              colorMutashabihat
                  ? widget.isMutashabihaAyat(surahAyahIdx, surahIdx)
                  : false;

          ayahData.add((
            a.ayahIndex,
            surahIdx,
            surahAyahIdx,
            ayahInDb,
            isMutashabihaAyat,
            text,
          ));
        }
      }
    }

    final themeData = Theme.of(context);

    // reset cached values before page renders
    _lastAyahIdx = -1;
    _lastRenderedWordIdx = -1;

    if (Settings.instance.reflowMode) {
      return _reflowModeText(rowHeight, ayahData, themeData);
    }

    List<Widget> widgets = [];
    final divider = Divider(
      color: themeData.extension<AppColors>()?.hairline,
      height: 1,
    );
    final baseStyle = _getQuranTextStyle(_textFontSize());

    final mushaf = Settings.instance.mushaf;
    final isIndoPk = isIndoPak(mushaf);
    final leftRightBorder = BoxDecoration(
      border: Border.symmetric(
        vertical: BorderSide(color: themeData.dividerColor, width: 1),
      ),
    );
    const double padding = 4;
    // Inside the line box: its padding and the two 1px side borders.
    final lineWidth = rowWidth - (2 * padding) - 2;

    // Spans of every text line, built in page order (building them tracks
    // the word position from one line to the next).
    _markerSpans.clear();
    final lineSpans = <int, List<TextSpan>>{};
    for (final (idx, l) in widget._pageLines.indexed) {
      if (l.lineAyahs.first.ayahIndex < 0) continue;
      lineSpans[idx] = _buildLineSpans(
        l,
        idx,
        ayahData,
        themeData,
        reflowMode: false,
      );
    }

    // In print a line never opens with an ayah marker: it closes the line
    // before. The layout sometimes starts a line with it; move it back.
    if (_madinah) {
      for (final idx in lineSpans.keys.toList()) {
        final line = lineSpans[idx]!;
        final prev = lineSpans[idx - 1];
        if (prev == null || line.isEmpty) continue;
        if (!_markerSpans.contains(line.first)) continue;
        final marker = line.removeAt(0);
        while (line.isNotEmpty && line.first.text?.trim() == '') {
          line.removeAt(0);
        }
        prev.addAll([const TextSpan(text: ' '), marker]);
      }
    }

    // One font size for the whole page, as in a printed mushaf: the widest
    // line fills the width, and no line is taller than its row. Lines are
    // then justified with word spacing, never scaled one by one.
    // The natural widths only depend on the page, the mushaf and the base
    // size, so a page measured once (while the reader rests) is not
    // measured again when it is drawn in the middle of a flip.
    final sig =
        '${mushaf.index}|${baseStyle.fontSize}|${lineSpans.length}|$_qcfReady';
    final cachedMetrics = _metricCache[widget.pageNumber];
    var natural = <int, double>{};
    var widest = 0.0;
    if (cachedMetrics != null && cachedMetrics.$1 == sig) {
      natural = cachedMetrics.$2;
      widest = cachedMetrics.$3;
    } else {
      for (final MapEntry(key: idx, value: spans) in lineSpans.entries) {
        final painter = TextPainter(
          text: TextSpan(
            children: spans,
            style: baseStyle.copyWith(wordSpacing: 0),
          ),
          textDirection: TextDirection.rtl,
          maxLines: 1,
        )..layout();
        natural[idx] = painter.width;
        widest = max(widest, painter.width);
        painter.dispose();
      }
      if (!_madinah || _qcfReady) {
        _metricCache[widget.pageNumber] = (sig, natural, widest);
      }
    }
    // The opening pages (Al-Fatiha, the start of Al-Baqarah) are centered.
    final firstJustifiedPage = isIndoPk ? 3 : 2;
    final opening = widget.pageNumber < firstJustifiedPage;
    // The printed Madinah opening pages set their lines inside a narrower
    // column.
    final textWidth = opening && _madinah ? lineWidth * 0.82 : lineWidth;
    var scale = widest > 0 ? textWidth / widest : 1.0;
    // The mushaf fonts report a very tall line box, so the row limit uses a
    // fixed line height instead: the font never grows past what its row
    // holds, and lines keep air between them.
    // The King Fahd glyphs sit closer to their box: they get a larger size
    // for the same row, as in print.
    final lineHeight = _madinah && _qcfReady ? 1.35 : 1.6;
    scale = min(scale, rowHeight * 0.95 / lineHeight / baseStyle.fontSize!);
    final pageStyle = baseStyle.copyWith(
      fontSize: baseStyle.fontSize! * scale,
      height: lineHeight,
    );
    _pageFontSize = pageStyle.fontSize;

    for (final (idx, l) in widget._pageLines.indexed) {
      if (l.lineAyahs.first.ayahIndex < 0) {
        widgets.addAll(_buildSurahHeaddress(idx, l, rowHeight));
        continue;
      }

      // The IndoPak mushaf rules its lines; the Madinah page is plain text,
      // as in print.
      if (isIndoPk) widgets.add(divider);

      final spans = lineSpans[idx]!;
      final spaces = spans.where((s) => s.text == ' ').length;
      final justify =
          widget.pageNumber >= firstJustifiedPage &&
          !isSurahLastLine(widget.pageIndex, idx, mushaf) &&
          spaces > 0;
      final wordSpacing =
          justify
              ? max(0.0, (lineWidth - natural[idx]! * scale) / spaces)
              : 1.0;

      widgets.add(
        Container(
          height: rowHeight,
          width: double.infinity,
          padding: const EdgeInsets.only(left: padding, right: padding),
          decoration: isIndoPk ? leftRightBorder : null,
          // Rounding can leave a line a pixel too wide; scaleDown absorbs it.
          child:
              idx >= _shownLines
                  ? null
                  : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(children: spans),
                      textDirection: TextDirection.rtl,
                      softWrap: false,
                      maxLines: 1,
                      style: pageStyle.copyWith(wordSpacing: wordSpacing),
                    ),
                  ),
        ),
      );
    }
    if (isIndoPk) widgets.add(divider);

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final numPageLines = switch (Settings.instance.mushaf) {
      Mushaf.Indopak16Line => 16,
      Mushaf.Indopak15Line || Mushaf.Uthmani15Line => 15,
      Mushaf.Indopak13Line => 13,
    };

    final double topBorderHeight = 26.0;

    final double height =
        _availableHeight(context) -
        ( /*divider between lines(1px)*/ numPageLines +
            2 + // some extra space
            /*topborder=*/ topBorderHeight);

    if (_shownLines < widget._pageLines.length && !_rampScheduled) {
      _rampScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _rampScheduled = false;
        if (mounted) setState(() => _shownLines += 3);
      });
    }
    final double rowWidth = MediaQuery.sizeOf(context).width;
    final double rowHeight = max((height / numPageLines), 10.0);
    const double padding = 4;
    return Padding(
      padding: const EdgeInsets.only(left: padding, right: padding),
      child: ListView(
        physics: const ClampingScrollPhysics(),
        children: [
          // Top border
          _pageTopBorder(topBorderHeight),
          // Divider
          if (Settings.instance.reflowMode)
            Divider(
              color: Theme.of(context).extension<AppColors>()?.hairline,
              height: 1,
            ),
          // The printed Madinah opening pages sit in the middle of the page.
          if (_madinah &&
              !Settings.instance.reflowMode &&
              widget.pageNumber < 2)
            SizedBox(
              height:
                  max(0, numPageLines - widget._pageLines.length) *
                  rowHeight /
                  2,
            ),
          // The actual page text
          ..._pageLines(rowHeight, rowWidth - (2 * padding)),
        ],
      ),
    );
  }
}

/// One swipe, one page: a short drag or a light flick turns the whole page
/// (the stock physics needs half a page of drag or a hard fling, so people
/// swiped twice), and the turn settles in a calm, unhurried spring.
class _OneFlipPhysics extends PageScrollPhysics {
  const _OneFlipPhysics({super.parent, this.startPage});

  /// The page the current drag started on.
  final int? Function()? startPage;

  @override
  _OneFlipPhysics applyTo(ScrollPhysics? ancestor) =>
      _OneFlipPhysics(parent: buildParent(ancestor), startPage: startPage);

  @override
  SpringDescription get spring =>
      const SpringDescription(mass: 1, stiffness: 90, damping: 20);

  @override
  double get minFlingVelocity => 40;

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final page = position.pixels / position.viewportDimension;
    final start = (startPage?.call() ?? page.round()).toDouble();
    final moved = page - start;
    // Only a real flick decides by its direction: the small backward
    // twitch of a finger lifting after a slow drag must not cancel it.
    // Otherwise the distance dragged decides, a twentieth of a page is enough.
    double target;
    if (velocity > 150) {
      target = moved < 0 ? start : start + 1;
    } else if (velocity < -150) {
      target = moved > 0 ? start : start - 1;
    } else {
      target =
          moved > 0.05
              ? start + 1
              : moved < -0.05
              ? start - 1
              : start;
    }
    final pixels = (target * position.viewportDimension).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((pixels - position.pixels).abs() < toleranceFor(position).distance) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      pixels,
      // A hard fling must not carry the page past its stop.
      velocity.clamp(-position.viewportDimension, position.viewportDimension),
      tolerance: toleranceFor(position),
    );
  }
}
