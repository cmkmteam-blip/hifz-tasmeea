import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:core';
import 'package:quran_memorization_helper/app/languages.dart' as langs;
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/utils/utils.dart';
import '../review/session_builder.dart' show ReviewOrder;

// ignore: constant_identifier_names
enum Mushaf { Indopak16Line, Uthmani15Line, Indopak15Line, Indopak13Line }

bool isIndoPak(Mushaf m) {
  return switch (m) {
    Mushaf.Indopak13Line ||
    Mushaf.Indopak15Line ||
    Mushaf.Indopak16Line => true,
    Mushaf.Uthmani15Line => false,
  };
}

const _minFontSize = 24;

/// Default for new installs: Madinah 15-line Uthmani (PLAN 0).
const Mushaf defaultMushaf = Mushaf.Uthmani15Line;

/// Palette of the mushaf page. [auto] follows the app theme.
enum ReadingTheme { auto, paper, sepia, night }

/// How mushaf pages change.
enum PageTransition { slide, turn }

/// Supported app languages. Arabic is the default (PLAN 4.1).
/// Codes of the interface languages (see `lib/app/languages.dart`).
const List<String> appLanguages = ['ar', 'en', 'id', 'ur', 'tr', 'ha'];

class TemporaryState {
  bool dualPage = false;
}

class Settings extends ChangeNotifier {
  static final Settings _instance = Settings._private();
  static Settings get instance => _instance;
  int _currentReadingPage = 0;
  Timer? timer;
  ThemeMode _themeMode = ThemeMode.system;
  Mushaf _mushaf = defaultMushaf;
  String _translationFile = "";
  bool _tapToShowTranslation = false;
  bool _colorMutashabihat = true;
  bool _reflowMode = false;
  TemporaryState temporaryState = TemporaryState();

  // --- AI Hifz & Tasmeea preferences (M2). Persisted in settings.json until
  // the M3 database takes them over. ---
  bool _onboardingDone = false;
  // The first-run guide (lib/app/tour.dart) was finished or skipped.
  bool _tourDone = false;
  // Seconds the app was in the foreground, and whether the Google Play
  // rating request was already shown (once, after 5 minutes of use).
  int _usageSeconds = 0;
  bool _ratingAsked = false;
  // The student picked a language on the first screen (no default is used).
  bool _languageChosen = false;
  String _language = 'ar';
  ReadingTheme _readingTheme = ReadingTheme.auto;
  PageTransition _pageTransition = PageTransition.slide;
  List<int> _memorizedPages = const [];
  int _dailyMinutes = 20;
  bool _learningNew = false;
  int _newPosition = 0;
  int _newLine = 0;
  int _newLinesPerDay = 5;
  double _desiredRetention = 0.90;
  bool _haptics = true;
  bool _reduceMotion = false;
  String? _reminderTime;
  String? _reminderTime2;
  String _reviewOrder = 'weakest';
  String _recallMode = 'hide';
  String _hideUnit = 'line';
  double _gapRatio = 0.2;
  bool _showMistakes = true;
  bool _teacherMode = false;

  bool get onboardingDone => _onboardingDone;
  set onboardingDone(bool v) => _set(() => _onboardingDone = v);

  bool get languageChosen => _languageChosen;
  set languageChosen(bool v) => _set(() => _languageChosen = v);

  bool get tourDone => _tourDone;
  set tourDone(bool v) => _set(() => _tourDone = v);
  int get usageSeconds => _usageSeconds;
  set usageSeconds(int v) {
    _usageSeconds = v;
    persist();
  }

  bool get ratingAsked => _ratingAsked;
  set ratingAsked(bool v) => _set(() => _ratingAsked = v);

  /// One of [appLanguages].
  String get language => _language;
  set language(String v) {
    assert(appLanguages.contains(v));
    _set(() => _language = v);
  }

  ReadingTheme get readingTheme => _readingTheme;
  set readingTheme(ReadingTheme v) => _set(() => _readingTheme = v);

  PageTransition get pageTransition => _pageTransition;
  set pageTransition(PageTransition v) => _set(() => _pageTransition = v);

  /// 0-based page indexes the user has memorized, in the current mushaf.
  List<int> get memorizedPages => _memorizedPages;
  set memorizedPages(List<int> pages) {
    final sorted = {...pages}.toList()..sort();
    _set(() => _memorizedPages = List.unmodifiable(sorted));
  }

  /// Minutes per day for review; also the daily cap.
  int get dailyMinutes => _dailyMinutes;
  set dailyMinutes(int v) => _set(() => _dailyMinutes = v.clamp(5, 120));

  bool get learningNew => _learningNew;
  set learningNew(bool v) => _set(() => _learningNew = v);

  /// 0-based page where new memorization currently is.
  int get newPosition => _newPosition;
  set newPosition(int v) => _set(() => _newPosition = v);

  /// Lines of [newPosition] already memorized (0 = start of the page).
  int get newLine => _newLine;
  set newLine(int v) => _set(() => _newLine = v < 0 ? 0 : v);

  int get newLinesPerDay => _newLinesPerDay;
  set newLinesPerDay(int v) => _set(() => _newLinesPerDay = v.clamp(1, 60));

  /// FSRS desired retention, 0.85–0.95 (PLAN 6.4).
  double get desiredRetention => _desiredRetention;
  set desiredRetention(double v) =>
      _set(() => _desiredRetention = v.clamp(0.85, 0.95));

  bool get haptics => _haptics;
  set haptics(bool v) => _set(() => _haptics = v);

  bool get reduceMotion => _reduceMotion;
  set reduceMotion(bool v) => _set(() => _reduceMotion = v);

  /// Default active-recall mode (a `RecallMode` name, PLAN 7).
  String get recallMode => _recallMode;
  set recallMode(String v) => _set(() => _recallMode = v);

  /// `line` or `ayah` for the Hide mode.
  String get hideUnit => _hideUnit;
  set hideUnit(String v) => _set(() => _hideUnit = v);

  /// Share of blanked words in "Fill the gap", 0.15–0.30.
  double get gapRatio => _gapRatio;
  set gapRatio(double v) => _set(() => _gapRatio = v.clamp(0.15, 0.30));

  /// Whether marked mistakes are highlighted in the mushaf.
  bool get showMistakes => _showMistakes;
  set showMistakes(bool v) => _set(() => _showMistakes = v);

  /// Halaqa as a top-level tab (PLAN 4.2, 10.1).
  bool get teacherMode => _teacherMode;
  set teacherMode(bool v) => _set(() => _teacherMode = v);

  /// "HH:mm" or null when reminders are off (M7).
  String? get reminderTime => _reminderTime;
  set reminderTime(String? v) => _set(() => _reminderTime = v);

  /// Optional second daily time, "HH:mm" (suggested: after Fajr or Maghrib).
  /// Only set when [reminderTime] is set.
  /// Order of due pages in today's review (PLAN 11d).
  ReviewOrder get reviewOrder => ReviewOrder.fromName(_reviewOrder);
  set reviewOrder(ReviewOrder v) => _set(() => _reviewOrder = v.name);

  String? get reminderTime2 => _reminderTime2;
  set reminderTime2(String? v) => _set(() => _reminderTime2 = v);

  void _set(void Function() change) {
    change();
    notifyListeners();
    persist();
  }

  // constants
  static const double wordSpacing = 1.0;

  // The font size of ayahs if reflow mode is enabled
  int _fontSize = _minFontSize;
  int get fontSize => _reflowMode ? _fontSize : _minFontSize;
  set fontSize(int val) {
    _fontSize = val;
    notifyListeners();
    persist();
  }

  double _fixedLayoutFontSize = 25.0;
  double get fixedLayoutFontSize => _fixedLayoutFontSize;

  void changeFixedLayoutFont(int dir) {
    if (dir > 0) {
      if (_fixedLayoutFontSize > 48) {
        return;
      }
      _fixedLayoutFontSize += 0.4;
    } else {
      if (_fixedLayoutFontSize < 12) {
        return;
      }
      _fixedLayoutFontSize -= 0.4;
    }

    notifyListeners();
    persist();
  }

  void resetFixedLayoutFont() {
    _fixedLayoutFontSize = _defaultTextFontSize();
    notifyListeners();
    persist();
  }

  int get currentReadingPage => _currentReadingPage;

  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode m) {
    if (m != _themeMode) {
      _themeMode = m;
      notifyListeners();
      persist();
    }
  }

  Mushaf get mushaf => _mushaf;
  set mushaf(Mushaf m) {
    if (m != _mushaf) {
      _mushaf = m;
      notifyListeners();
      persist();
    }
  }

  String get translationFile => _translationFile;
  set translationFile(String file) {
    if (file != _translationFile) {
      _translationFile = file;
      notifyListeners();
      persist();
    }
  }

  bool get tapToShowTranslation => _tapToShowTranslation;
  set tapToShowTranslation(bool newValue) {
    if (newValue != _tapToShowTranslation) {
      _tapToShowTranslation = newValue;
      notifyListeners();
      persist();
    }
  }

  bool get colorMutashabihat => _colorMutashabihat;
  set colorMutashabihat(bool newValue) {
    if (newValue != _colorMutashabihat) {
      _colorMutashabihat = newValue;
      notifyListeners();
      persist();
    }
  }

  bool get reflowMode => _reflowMode;
  set reflowMode(bool s) {
    if (s != _reflowMode) {
      _reflowMode = s;
      notifyListeners();
      persist();
    }
  }

  factory Settings() {
    return _instance;
  }

  Map<String, dynamic> toJson() {
    return {
      'currentReadingPage': _currentReadingPage,
      'themeMode': _themeMode.index,
      'translationFile': _translationFile,
      'tapToShowTranslation': _tapToShowTranslation,
      'mushaf': _mushaf.index,
      'reflowMode': _reflowMode,
      'fontSize': _fontSize,
      'fixedLayoutFontSize': _fixedLayoutFontSize,
      'colorMutashabihat': _colorMutashabihat,
      'onboardingDone': _onboardingDone,
      'tourDone': _tourDone,
      'usageSeconds': _usageSeconds,
      'ratingAsked': _ratingAsked,
      'languageChosen': _languageChosen,
      'language': _language,
      'readingTheme': _readingTheme.name,
      'pageTransition': _pageTransition.name,
      'memorizedPages': _memorizedPages,
      'dailyMinutes': _dailyMinutes,
      'learningNew': _learningNew,
      'newPosition': _newPosition,
      'newLine': _newLine,
      'newLinesPerDay': _newLinesPerDay,
      'desiredRetention': _desiredRetention,
      'haptics': _haptics,
      'reduceMotion': _reduceMotion,
      'reminderTime': _reminderTime,
      'reminderTime2': _reminderTime2,
      'reviewOrder': _reviewOrder,
      'recallMode': _recallMode,
      'hideUnit': _hideUnit,
      'gapRatio': _gapRatio,
      'showMistakes': _showMistakes,
      'teacherMode': _teacherMode,
    };
  }

  void initFromJson(Map<String, dynamic> json, {bool notify = false}) {
    int? currentReadingPara = json["currentReadingPara"];
    int? oldCurrentReadingPage = json["currentReadingScrollOffset"];

    _themeMode = ThemeMode.values[json["themeMode"] ?? ThemeMode.system.index];
    _translationFile = json["translationFile"] ?? "";
    _tapToShowTranslation = json["tapToShowTranslation"] ?? false;
    // Upstream users keep their mushaf; the upstream default was IndoPak 16.
    _mushaf =
        Mushaf.values[json["mushaf"] ??
            (json.isEmpty ? _freshMushaf() : Mushaf.Indopak16Line).index];
    _colorMutashabihat = json["colorMutashabihat"] ?? true;
    // An upstream user (settings exist, no onboarding flag) still sees
    // onboarding once; their data is kept.
    _onboardingDone = json["onboardingDone"] ?? false;
    // Saves from before the guide existed: users who finished onboarding
    // already know the app, so they do not get the tour after an update.
    _usageSeconds = json["usageSeconds"] ?? 0;
    _ratingAsked = json["ratingAsked"] ?? false;
    _tourDone = json["tourDone"] ?? (json["onboardingDone"] == true);
    // Users who already finished onboarding chose their language before.
    _languageChosen =
        json["languageChosen"] ?? (json["onboardingDone"] == true);
    // A fresh install starts in the device's language when it is one of
    // ours (else Arabic); upstream users and saved choices keep theirs.
    _language =
        appLanguages.contains(json["language"])
            ? json["language"]
            : (json.isEmpty ? _deviceLanguage() : 'ar');
    _readingTheme =
        ReadingTheme.values.asNameMap()[json["readingTheme"]] ??
        ReadingTheme.auto;
    _pageTransition =
        PageTransition.values.asNameMap()[json["pageTransition"]] ??
        PageTransition.slide;
    _memorizedPages = List.unmodifiable(
      ((json["memorizedPages"] as List?) ?? const []).cast<int>(),
    );
    _dailyMinutes = (json["dailyMinutes"] as int? ?? 20).clamp(5, 120);
    _learningNew = json["learningNew"] ?? false;
    _newPosition = json["newPosition"] ?? 0;
    _newLine = json["newLine"] ?? 0;
    _newLinesPerDay = (json["newLinesPerDay"] as int? ?? 5).clamp(1, 60);
    _desiredRetention = ((json["desiredRetention"] as num?)?.toDouble() ?? 0.90)
        .clamp(0.85, 0.95);
    _haptics = json["haptics"] ?? true;
    _reduceMotion = json["reduceMotion"] ?? false;
    _reminderTime = json["reminderTime"];
    _reminderTime2 = json["reminderTime2"];
    _reviewOrder = json['reviewOrder'] as String? ?? 'weakest';
    _recallMode = json["recallMode"] as String? ?? 'hide';
    _hideUnit = json["hideUnit"] as String? ?? 'line';
    _gapRatio = ((json["gapRatio"] as num?)?.toDouble() ?? 0.2).clamp(
      0.15,
      0.30,
    );
    _showMistakes = json["showMistakes"] ?? true;
    _teacherMode = json["teacherMode"] ?? false;
    // The mushaf is always the printed page; flowing text was removed
    // (owner decision, 2026-11-02), so an old saved choice is ignored.
    _reflowMode = false;
    _fontSize = json["fontSize"] ?? _minFontSize;
    if (_fontSize < _minFontSize) {
      _fontSize = _minFontSize;
    }

    _fixedLayoutFontSize =
        json["fixedLayoutFontSize"] ?? _defaultTextFontSize();
    if (_fixedLayoutFontSize < 12) {
      _fixedLayoutFontSize = _defaultTextFontSize();
    } else if (_fixedLayoutFontSize > 48) {
      _defaultTextFontSize();
    }

    if (currentReadingPara != null && oldCurrentReadingPage != null) {
      int start = paraStartPage(currentReadingPara - 1, _mushaf);
      int page = start + oldCurrentReadingPage;
      _currentReadingPage = page;
    } else {
      _currentReadingPage = json["currentReadingPage"] ?? 0;
    }

    if (notify) {
      notifyListeners();
    }
  }

  /// Writes the preferences to the database; memorized pages go to
  /// `memorized_units`.
  Future<void> save() async {
    timer?.cancel();
    final store = HifzStore.instance;
    final json = toJson()..remove('memorizedPages');
    await store.writeSettings(json);
    await store.setMemorizedPages(_memorizedPages);
  }

  Future<void> readSettings() async {
    try {
      final store = HifzStore.instance;
      initFromJson(await store.readSettings());
      _memorizedPages = List.unmodifiable(await store.memorizedPages());
    } catch (e) {
      debugPrint('Settings not read: $e');
    }
  }

  Future<void> saveScrollPosition(int page) async {
    // nothing changed?
    if (page == currentReadingPage) {
      return;
    }
    _currentReadingPage = page;
    await save();
  }

  void saveScrollPositionDelayed(int page) {
    if (page == currentReadingPage) {
      return;
    }
    _currentReadingPage = page;
    persist(seconds: 2);
  }

  void persist({int seconds = 1}) {
    timer?.cancel();
    timer = Timer(Duration(seconds: seconds), save);
  }

  static double _defaultTextFontSize() {
    if (isBigScreen()) {
      if (Settings.instance.mushaf == Mushaf.Uthmani15Line) {
        return 36.0;
      }
      return 34.0;
    } else if (Settings.instance.mushaf == Mushaf.Uthmani15Line) {
      return 28.0;
    } else {
      return 25.0;
    }
  }

  /// A fresh install in a language read on IndoPak mushafs (Urdu) starts
  /// on the IndoPak 15-line layout.
  static Mushaf _freshMushaf() =>
      langs.appLanguage(_deviceLanguage()).indoPak
          ? Mushaf.Indopak15Line
          : defaultMushaf;

  static String _deviceLanguage() {
    try {
      return langs.deviceLanguage();
    } catch (_) {
      return 'ar';
    }
  }

  Settings._private();
}
