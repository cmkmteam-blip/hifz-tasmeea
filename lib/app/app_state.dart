import 'dart:async';

import 'package:flutter/material.dart';

import '../halaqa/halaqa.dart';
import '../models/ayat.dart';
import '../models/settings.dart';
import '../mutashabihat/groups.dart';
import '../quran_data/quran_text.dart';
import '../review/review_store.dart';
import '../ui/theme/app_theme.dart';
import 'reminders.dart';

/// App-wide state shared by the tabs: the upstream marked-ayah/bookmark
/// model (loaded once) and navigation requests between tabs.
class AppState extends ChangeNotifier {
  AppState({ParaAyatModel? model}) : model = model ?? ParaAyatModel();

  final ParaAyatModel model;

  /// The app's clock; screenshots and tests pin it.
  static DateTime Function() clock = DateTime.now;

  late final Future<void> loaded = _load();

  /// Error text from loading the upstream data, if any.
  String? loadError;

  /// Reschedules reminders shortly after anything that changes them.
  Timer? _reminderTimer;

  void _watchReminders() {
    if (!Reminders.supported) return;
    void later() {
      _reminderTimer?.cancel();
      _reminderTimer = Timer(const Duration(seconds: 2), scheduleReminders);
    }

    Settings.instance.addListener(later);
    ReviewStore.instance.addListener(later);
    scheduleReminders();
  }

  /// Reminders for the next days with something due (PLAN 9.2).
  Future<void> scheduleReminders() async {
    final s = Settings.instance;
    final store = ReviewStore.instance;
    final now = clock();
    final planned = ReminderPlanner.plan(
      now: now,
      time: s.reminderTime,
      time2: s.reminderTime2,
      todayComplete:
          store
              .today(
                now: now,
                memorized: s.memorizedPages,
                dailyMinutes: s.dailyMinutes,
                order: s.reviewOrder,
              )
              .isComplete,
      predict:
          (day) => store.predict(
            day,
            memorized: s.memorizedPages,
            dailyMinutes: s.dailyMinutes,
          ),
    );
    await Reminders.instance.schedule(planned, language: s.language);
  }

  Future<void> _load() async {
    // The review session shows pages before the Mushaf tab is ever opened.
    QuranText.instance.loadData(Settings.instance.mushaf);
    final (ok, error) = await model.load();
    if (!ok) loadError = '$error';
    try {
      await MutashabihatIndex.load();
    } catch (e) {
      debugPrint('Similar verses not loaded: $e');
    }
    await ReviewStore.instance.load(now: clock());
    try {
      await Halaqa.instance.load(now: clock());
    } catch (e) {
      debugPrint('Halaqa not loaded: $e');
    }
    _watchReminders();
  }

  /// Re-reads everything from the database (after a restore).
  Future<void> reloadFromStore() async {
    await Settings.instance.readSettings();
    Settings.instance.notifyListeners();
    final (ok, error) = await model.load();
    loadError = ok ? null : '$error';
    await ReviewStore.instance.load(now: clock());
    await Halaqa.instance.load(now: clock());
    notifyListeners();
  }

  // --- Navigation between tabs ---

  static const int tabToday = 0;
  static const int tabMushaf = 1;
  static const int tabProgress = 2;

  /// In teacher mode the halaqa takes the Progress slot (PLAN 4.2).
  static const int tabHalaqa = 2;
  static const int tabMore = 3;

  int _tab = tabToday;
  int get tab => _tab;
  set tab(int value) {
    if (value == _tab) return;
    _tab = value;
    notifyListeners();
  }

  /// A page the reader should show next (0-based); consumed by the reader.
  final ValueNotifier<int?> pageRequest = ValueNotifier(null);

  /// Ayahs the reader marks (today's new portion); empty for none.
  final ValueNotifier<List<int>> highlightAyahs = ValueNotifier(const []);

  /// Opens the Mushaf tab at [page], marking [highlight] (absolute ayahs).
  void openMushafAt(int page, {List<int> highlight = const []}) {
    highlightAyahs.value = highlight;
    pageRequest.value = page;
    tab = tabMushaf;
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    pageRequest.dispose();
    highlightAyahs.dispose();
    super.dispose();
  }
}

/// Provides [AppState] to the tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Without listening for changes.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

/// The palette of the mushaf page: the reading theme, or the app theme's
/// palette when it is set to follow the app.
AppPalette readingPalette(Brightness appBrightness) {
  return switch (Settings.instance.readingTheme) {
    ReadingTheme.paper => AppPalette.paper,
    ReadingTheme.sepia => AppPalette.sepia,
    ReadingTheme.night => AppPalette.night,
    ReadingTheme.auto =>
      appBrightness == Brightness.dark ? AppPalette.night : AppPalette.paper,
  };
}
