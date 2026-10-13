import 'package:flutter/material.dart';

import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/pages.dart';
import '../../quran_data/para_bounds.dart';
import '../../quran_data/surahs.dart';
import '../../ui/components/components.dart';

/// Converts juz/surah choices to 0-based mushaf pages for [mushaf].
abstract final class MemorizedPages {
  static List<int> forJuz(Iterable<int> juz, Mushaf mushaf) {
    final out = <int>{};
    for (final j in juz) {
      final start = paraStartPage(j, mushaf);
      final count = pageCountForPara(j, mushaf);
      for (var p = start; p < start + count; p++) {
        out.add(p);
      }
    }
    return out.toList()..sort();
  }

  /// From the surah's first page to the page of its last ayah.
  static List<int> forSurahs(Iterable<int> surahs, Mushaf mushaf) {
    final out = <int>{};
    for (final s in surahs) {
      final first = surahStartPage(s, mushaf);
      final lastAyah = toAbsoluteAyahOffset(
        s,
        surahDataForIdx(s).ayahCount - 1,
      );
      final last = getPageForAyah(lastAyah, mushaf);
      for (var p = first; p <= last; p++) {
        out.add(p);
      }
    }
    return out.toList()..sort();
  }

  /// Juz whose pages are all in [pages].
  static Set<int> fullJuz(List<int> pages, Mushaf mushaf) {
    final set = pages.toSet();
    return {
      for (var j = 0; j < 30; j++)
        if (forJuz([j], mushaf).every(set.contains)) j,
    };
  }

  /// Surahs whose pages are all in [pages].
  static Set<int> fullSurahs(List<int> pages, Mushaf mushaf) {
    final set = pages.toSet();
    return {
      for (var s = 0; s < 114; s++)
        if (forSurahs([s], mushaf).every(set.contains)) s,
    };
  }
}

enum MemorizedMode { juz, surah, page }

/// Chooses memorized portions by juz (30 tiles), by surah (list) or by page
/// (one tile per mushaf page), with a "whole Quran" shortcut (PLAN 4.3 step 2).
class MemorizedSelector extends StatefulWidget {
  const MemorizedSelector({
    super.key,
    required this.initialPages,
    required this.onChanged,
  });

  final List<int> initialPages;
  final ValueChanged<List<int>> onChanged;

  @override
  State<MemorizedSelector> createState() => _MemorizedSelectorState();
}

class _MemorizedSelectorState extends State<MemorizedSelector> {
  MemorizedMode _mode = MemorizedMode.juz;
  late Set<int> _juz;
  late Set<int> _surahs;
  late Set<int> _pages;
  Mushaf get _mushaf => Settings.instance.mushaf;

  @override
  void initState() {
    super.initState();
    _juz = MemorizedPages.fullJuz(widget.initialPages, _mushaf);
    _surahs = MemorizedPages.fullSurahs(widget.initialPages, _mushaf);
    _pages = widget.initialPages.toSet();
  }

  /// The memorized pages for [mode] as the current selection shows them.
  List<int> _pagesFor(MemorizedMode mode) => switch (mode) {
    MemorizedMode.juz => MemorizedPages.forJuz(_juz, _mushaf),
    MemorizedMode.surah => MemorizedPages.forSurahs(_surahs, _mushaf),
    MemorizedMode.page => _pages.toList()..sort(),
  };

  void _emit() => widget.onChanged(_pagesFor(_mode));

  /// Switches the view; the other selections follow the pages chosen so far,
  /// so nothing is lost when going back and forth.
  void _switchMode(MemorizedMode m) {
    final current = _pagesFor(_mode);
    setState(() {
      _pages = current.toSet();
      _juz = MemorizedPages.fullJuz(current, _mushaf);
      _surahs = MemorizedPages.fullSurahs(current, _mushaf);
      _mode = m;
    });
    _emit();
  }

  void _togglePage(int p) {
    AppHaptics.reveal();
    setState(() => _pages.contains(p) ? _pages.remove(p) : _pages.add(p));
    _emit();
  }

  void _toggleJuz(int j) {
    AppHaptics.reveal();
    setState(() => _juz.contains(j) ? _juz.remove(j) : _juz.add(j));
    _emit();
  }

  void _toggleSurah(int s) {
    AppHaptics.reveal();
    setState(() => _surahs.contains(s) ? _surahs.remove(s) : _surahs.add(s));
    _emit();
  }

  void _all() {
    final total = pageCount(_mushaf);
    setState(() {
      final everything = switch (_mode) {
        MemorizedMode.juz => _juz.length == 30,
        MemorizedMode.surah => _surahs.length == 114,
        MemorizedMode.page => _pages.length == total,
      };
      if (everything) {
        _juz.clear();
        _surahs.clear();
        _pages.clear();
      } else {
        _juz = {for (var j = 0; j < 30; j++) j};
        _surahs = {for (var s = 0; s < 114; s++) s};
        _pages = {for (var p = 0; p < total; p++) p};
      }
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final allSelected = switch (_mode) {
      MemorizedMode.juz => _juz.length == 30,
      MemorizedMode.surah => _surahs.length == 114,
      MemorizedMode.page => _pages.length == pageCount(_mushaf),
    };
    final amount = switch (_mode) {
      MemorizedMode.juz => context.juz(_juz.length),
      MemorizedMode.surah => context.surahs(_surahs.length),
      MemorizedMode.page => context.pages(_pages.length),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl<MemorizedMode>(
          segments: [
            Segment(MemorizedMode.juz, l.onbByJuz),
            Segment(MemorizedMode.surah, l.onbBySurah),
            Segment(MemorizedMode.page, l.onbByPage),
          ],
          selected: _mode,
          onChanged: _switchMode,
        ),
        const Gap(AppSpace.s12),
        Row(
          children: [
            Expanded(
              child: Text(
                l.onbSelected(amount),
                style: t.label.copyWith(color: c.inkMuted),
              ),
            ),
            AppChip(
              label: allSelected ? l.onbClear : l.onbAll,
              selected: allSelected,
              onTap: _all,
            ),
          ],
        ),
        const Gap(AppSpace.s12),
        Expanded(
          child: switch (_mode) {
            MemorizedMode.juz => _JuzGrid(selected: _juz, onTap: _toggleJuz),
            MemorizedMode.surah => _SurahList(
              selected: _surahs,
              onTap: _toggleSurah,
            ),
            MemorizedMode.page => _PageGrid(
              selected: _pages,
              count: pageCount(_mushaf),
              onTap: _togglePage,
            ),
          },
        ),
      ],
    );
  }
}

class _JuzGrid extends StatelessWidget {
  const _JuzGrid({required this.selected, required this.onTap});

  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: AppSpace.s8,
        crossAxisSpacing: AppSpace.s8,
      ),
      itemCount: 30,
      itemBuilder: (context, j) {
        final on = selected.contains(j);
        return Semantics(
          selected: on,
          button: true,
          label:
              on
                  ? l.progressJuzMemorized(context.num(j + 1))
                  : l.progressJuzNotMemorized(context.num(j + 1)),
          excludeSemantics: true,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.micro),
            decoration: BoxDecoration(
              color: on ? c.primary : c.surface,
              borderRadius: AppRadius.chipAll,
              border: Border.all(color: on ? c.primary : c.hairline),
            ),
            child: Pressable(
              borderRadius: AppRadius.chipAll,
              onTap: () => onTap(j),
              child: Center(
                child: Text(
                  context.num(j + 1),
                  style: t.bodyStrong.copyWith(
                    color: on ? c.onPrimary : c.ink,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({required this.selected, required this.onTap});

  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final arabic = AppNumbers.isArabicScript(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: c.hairline),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardAll,
        child: ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: 114,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, s) {
            final data = surahDataForIdx(s, arabic: arabic);
            final on = selected.contains(s);
            return Semantics(
              selected: on,
              child: ListTileRow(
                title: '${context.num(s + 1)}. ${data.name}',
                onTap: () => onTap(s),
                leading: SizedBox(
                  width: 24,
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.micro),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: on ? c.primary : c.surface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(6),
                        ),
                        border: Border.all(
                          color: on ? c.primary : c.inkMuted,
                          width: 1.5,
                        ),
                      ),
                      child:
                          on
                              ? AppIcon(
                                AppIcons.check,
                                size: 14,
                                color: c.onPrimary,
                              )
                              : null,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One tile per mushaf page: tap to mark the page as memorized.
class _PageGrid extends StatelessWidget {
  const _PageGrid({
    required this.selected,
    required this.count,
    required this.onTap,
  });

  final Set<int> selected;
  final int count;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: AppSpace.s8,
        crossAxisSpacing: AppSpace.s8,
      ),
      itemCount: count,
      itemBuilder: (context, p) {
        final on = selected.contains(p);
        return Semantics(
          selected: on,
          button: true,
          label: context.num(p + 1),
          excludeSemantics: true,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.micro),
            decoration: BoxDecoration(
              color: on ? c.primary : c.surface,
              borderRadius: AppRadius.chipAll,
              border: Border.all(color: on ? c.primary : c.hairline),
            ),
            child: Pressable(
              borderRadius: AppRadius.chipAll,
              onTap: () => onTap(p),
              child: Center(
                child: Text(
                  context.num(p + 1),
                  style: t.label.copyWith(
                    color: on ? c.onPrimary : c.ink,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
