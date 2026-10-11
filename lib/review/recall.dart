import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../quran_data/quran_text.dart';

/// Active-recall modes for a mushaf page (PLAN 7). [hide] is the default.
enum RecallMode {
  /// Plain reading: everything visible.
  read,

  /// Reveal line by line or ayah by ayah.
  hide,

  /// First letter of each word; the rest of the word keeps its width.
  firstLetter,

  /// Words appear one at a time.
  wordByWord,

  /// One ayah shown; recite the next, then reveal it.
  nextAyah,

  /// Some words blanked out.
  fillGap,

  /// The start of each ayah shown, its ending hidden.
  ayahEnding,

  /// Only the first word of each ayah; a tap reveals the ayah (a hint).
  firstWord;

  /// Modes offered in a review (all but plain reading).
  static const recall = [
    hide,
    firstLetter,
    wordByWord,
    nextAyah,
    fillGap,
    ayahEnding,
    firstWord,
  ];
}

/// What [RecallMode.hide] reveals at a time.
enum HideUnit { line, ayah }

/// How one word is drawn.
enum WordLook { shown, hidden, firstLetter }

typedef _Word = ({int ayah, int word});

/// The reveal state of one page under active recall.
///
/// The page registers its words while it builds (in reading order: ayah,
/// then word), so the controller works on whatever lines the mushaf layout
/// puts on the page, including ayahs that start or end on another page.
class RecallController extends ChangeNotifier {
  RecallController({
    RecallMode mode = RecallMode.hide,
    this.unit = HideUnit.line,
    double gapRatio = 0.2,
    this.seed = 0,
  }) : _mode = mode,
       gapRatio = gapRatio.clamp(0.15, 0.30);

  RecallMode _mode;
  HideUnit unit;

  /// Share of words blanked in [RecallMode.fillGap] (15–30 %).
  double gapRatio;

  /// Makes the blanks of [RecallMode.fillGap] stable for a page.
  int seed;

  final SplayTreeMap<_Word, int> _lineOf = SplayTreeMap(_compare);
  final Set<_Word> _tapped = {};
  final Set<int> _endingsShown = {};
  int _linesShown = 0;
  int _ayahsShown = 0;
  int _wordsShown = 0;

  /// Words revealed one by one in modes where a reveal is a hint
  /// (first letter, fill the gap, ayah ending, first word).
  int hints = 0;

  static int _compare(_Word a, _Word b) =>
      a.ayah != b.ayah ? a.ayah.compareTo(b.ayah) : a.word.compareTo(b.word);

  RecallMode get mode => _mode;
  set mode(RecallMode m) {
    if (m == _mode) return;
    _mode = m;
    _resetReveal();
    notifyListeners();
  }

  void setUnit(HideUnit u) {
    if (u == unit) return;
    unit = u;
    _resetReveal();
    notifyListeners();
  }

  /// Starts a new page.
  void startPage(int seed) {
    this.seed = seed;
    _lineOf.clear();
    hints = 0;
    _resetReveal();
    notifyListeners();
  }

  void _resetReveal() {
    _tapped.clear();
    _endingsShown.clear();
    _linesShown = 0;
    _ayahsShown = _mode == RecallMode.nextAyah ? 1 : 0;
    _wordsShown = 0;
  }

  /// Called by the page for every word it draws. Never notifies while the
  /// page builds; once its words arrive, listeners (the session's buttons)
  /// hear about it after the frame.
  void register(int line, int ayah, int word) {
    if (_lineOf.isEmpty && !_announcePending) {
      _announcePending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _announcePending = false;
        if (hasListeners) notifyListeners();
      });
    }
    _lineOf[(ayah: ayah, word: word)] = line;
  }

  bool _announcePending = false;

  List<int> get _lines => (_lineOf.values.toSet().toList()..sort());
  List<int> get _ayahs =>
      (_lineOf.keys.map((w) => w.ayah).toSet().toList()..sort());

  WordLook look(int line, int ayah, int word) {
    final w = (ayah: ayah, word: word);
    if (_tapped.contains(w)) return WordLook.shown;
    switch (_mode) {
      case RecallMode.read:
        return WordLook.shown;
      case RecallMode.hide:
        if (unit == HideUnit.line) {
          final lines = _lines;
          final shown = lines.take(_linesShown).toSet();
          return shown.contains(line) ? WordLook.shown : WordLook.hidden;
        }
        return _ayahShown(ayah) ? WordLook.shown : WordLook.hidden;
      case RecallMode.nextAyah:
        return _ayahShown(ayah) ? WordLook.shown : WordLook.hidden;
      case RecallMode.firstLetter:
        return WordLook.firstLetter;
      case RecallMode.wordByWord:
        final i = _indexOf(w);
        return i >= 0 && i < _wordsShown ? WordLook.shown : WordLook.hidden;
      case RecallMode.fillGap:
        return isGap(ayah, word) ? WordLook.hidden : WordLook.shown;
      case RecallMode.ayahEnding:
        return !_endingsShown.contains(ayah) && word >= endingStart(ayah)
            ? WordLook.hidden
            : WordLook.shown;
      case RecallMode.firstWord:
        return _endingsShown.contains(ayah) || word == _firstWordOnPage(ayah)
            ? WordLook.shown
            : WordLook.hidden;
    }
  }

  /// The ayah's first word on this page (word 0, or the first word drawn
  /// here when the ayah began on the previous page).
  int _firstWordOnPage(int ayah) {
    final first = _lineOf.firstKeyAfter((ayah: ayah, word: -1));
    return first != null && first.ayah == ayah ? first.word : 0;
  }

  bool _ayahShown(int ayah) {
    final i = _ayahs.indexOf(ayah);
    return i >= 0 && i < _ayahsShown;
  }

  int _indexOf(_Word w) {
    var i = 0;
    for (final k in _lineOf.keys) {
      if (k == w) return i;
      i++;
    }
    return -1;
  }

  /// Whether [RecallMode.fillGap] blanks this word: a stable pseudo-random
  /// choice per page, about [gapRatio] of the words.
  bool isGap(int ayah, int word) {
    // A fixed integer mix: Object.hash differs from run to run.
    var h = (seed * 73856093) ^ (ayah * 19349663) ^ (word * 83492791);
    h = (h ^ (h >> 13)) * 0x5bd1e995;
    h = (h ^ (h >> 15)) & 0x7fffffff;
    return (h % 1000) < (gapRatio * 1000);
  }

  /// First hidden word of the ending: the last 40 % of the ayah's words
  /// (at least one).
  static int endingStart(int ayah) {
    final n = wordCount(ayah);
    return math.max(1, (n * 0.6).ceil()).clamp(0, math.max(0, n - 1));
  }

  /// Words of an ayah in the mushaf text, without the ayah-end sign.
  static int wordCount(int ayah) {
    final text = QuranText.instance;
    if (ayah < 0 || ayah >= text.ayahCount()) return 1;
    return text
        .ayahText(ayah)
        .split('‌')
        .where((w) => w.isNotEmpty && !w.contains('۝'))
        .length;
  }

  /// True when nothing is hidden any more.
  bool get allShown {
    for (final e in _lineOf.entries) {
      if (look(e.value, e.key.ayah, e.key.word) != WordLook.shown) {
        return false;
      }
    }
    return true;
  }

  /// The main reveal action of the mode (the "Reveal" button, a drag step).
  void revealNext() {
    switch (_mode) {
      case RecallMode.read:
        return;
      case RecallMode.hide when unit == HideUnit.line:
        _linesShown = math.min(_linesShown + 1, _lines.length);
      case RecallMode.hide || RecallMode.nextAyah:
        _ayahsShown = math.min(_ayahsShown + 1, _ayahs.length);
      case RecallMode.wordByWord:
        _wordsShown = math.min(_wordsShown + 1, _lineOf.length);
      case RecallMode.firstLetter || RecallMode.fillGap:
        // Reveal the next hidden word in reading order, as a hint.
        for (final e in _lineOf.entries) {
          if (look(e.value, e.key.ayah, e.key.word) != WordLook.shown) {
            _tapped.add(e.key);
            hints++;
            break;
          }
        }
      case RecallMode.ayahEnding || RecallMode.firstWord:
        for (final a in _ayahs) {
          if (!_endingsShown.contains(a)) {
            _endingsShown.add(a);
            hints++;
            break;
          }
        }
    }
    notifyListeners();
  }

  /// Everything visible (finishing the page).
  void revealAll() {
    _linesShown = _lines.length;
    _ayahsShown = _ayahs.length;
    _wordsShown = _lineOf.length;
    _endingsShown.addAll(_ayahs);
    _tapped.addAll(_lineOf.keys);
    notifyListeners();
  }

  /// A tap on a word. Returns true when it revealed something.
  bool onWordTap(int line, int ayah, int word) {
    if (look(line, ayah, word) == WordLook.shown) return false;
    switch (_mode) {
      case RecallMode.read:
        return false;
      case RecallMode.hide when unit == HideUnit.line:
        _linesShown = _lines.indexOf(line) + 1;
      case RecallMode.hide || RecallMode.nextAyah:
        _ayahsShown = _ayahs.indexOf(ayah) + 1;
      case RecallMode.wordByWord:
        _wordsShown = math.min(_wordsShown + 1, _lineOf.length);
      case RecallMode.firstLetter || RecallMode.fillGap:
        _tapped.add((ayah: ayah, word: word));
        hints++;
      case RecallMode.ayahEnding || RecallMode.firstWord:
        _endingsShown.add(ayah);
        hints++;
    }
    notifyListeners();
    return true;
  }

  /// Number of words on the page (for the accuracy estimate).
  int get wordCountOnPage => _lineOf.length;
}

/// Puts a [RecallController] above a page; the page draws its words
/// through it.
class RecallScope extends InheritedNotifier<RecallController> {
  const RecallScope({
    super.key,
    required RecallController controller,
    required super.child,
  }) : super(notifier: controller);

  static RecallController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RecallScope>()?.notifier;
}
