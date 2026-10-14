import 'package:flutter/foundation.dart';

import '../data/database.dart' show MistakeType, ReviewLog, ReviewMode;
import '../data/hifz_store.dart';
import '../data/legacy_import.dart' show interimPlanKey;
import '../models/settings.dart';
import '../mutashabihat/groups.dart';
import '../quran_data/pages.dart';
import '../quran_data/para_bounds.dart' show getPageForAyah;
import 'scheduler.dart';
import 'session_builder.dart';

/// Today's review with what is already done.
@immutable
class TodaySession {
  const TodaySession({
    required this.plan,
    required this.done,
    required this.minutesPerPage,
  });

  final SessionPlan plan;
  final Set<String> done;
  final double minutesPerPage;

  List<SessionItem> get items => plan.items;
  List<SessionItem> get remaining => [
    for (final i in plan.items)
      if (!done.contains(i.key)) i,
  ];
  bool get isEmpty => plan.items.isEmpty;
  bool get isComplete => !isEmpty && remaining.isEmpty;
  int get doneCount => plan.items.length - remaining.length;
  double get progress => isEmpty ? 0 : doneCount / plan.items.length;
  int get remainingMinutes =>
      SessionBuilder.estimateMinutes(remaining, minutesPerPage);
  int get pageCount => plan.pageCount;
}

/// The review scheduler's state in memory, written through [HifzStore]
/// (M4; replaces the M2 interim plan).
///
/// Page cards live in `memorized_units`, weak-ayah cards in `weak_ayahs`,
/// every rating in `review_logs`. Today's plan is fixed in the morning
/// (`_today`) so it does not grow while the user works through it.
class ReviewStore extends ChangeNotifier {
  ReviewStore._(this._store);
  static final ReviewStore instance = ReviewStore._(HifzStore.instance);

  /// The review state of another profile (a student, M8).
  ReviewStore.forStore(HifzStore store) : this._(store);

  static const todayKey = '${HifzStore.internalKeyPrefix}today';
  static const completedKey = '${HifzStore.internalKeyPrefix}completedDays';
  static const newDoneKey = '${HifzStore.internalKeyPrefix}newDoneDate';

  final Map<int, PageState> _pages = {};
  final List<WeakAyahState> _weak = [];
  final Map<int, ReviewCard?> _mut = {};
  final List<ReviewLog> _logs = [];
  final Set<String> _completed = {};
  SessionPlan? _plan;
  final Set<String> _done = {};
  String? _newDoneDate;
  bool _loaded = false;

  final HifzStore _store;
  HifzStore get store => _store;

  bool get loaded => _loaded;
  List<ReviewLog> get logs => List.unmodifiable(_logs);
  int get totalReviewed => _logs.length;
  PageState? pageState(int page) => _pages[page];

  ReviewScheduler get scheduler =>
      ReviewScheduler(desiredRetention: Settings.instance.desiredRetention);

  Future<void> load({required DateTime now}) async {
    // Without storage (widget tests) the in-memory state is all there is.
    if (!_store.isOpen) {
      _loaded = true;
      notifyListeners();
      return;
    }
    try {
      await _store.refreshWeakAyahs(now);
      _pages
        ..clear()
        ..addEntries([
          for (final u in await _store.memorizedUnits())
            MapEntry(
              u.pageNumber - 1,
              PageState(
                u.pageNumber - 1,
                card: ReviewCard.fromJson(u.fsrsState),
                lastReviewAt: u.lastReviewAt,
                addedAt: u.addedAt,
              ),
            ),
        ]);
      _weak
        ..clear()
        ..addAll([
          for (final w in await _store.weakAyahs())
            WeakAyahState(
              w.surah,
              w.ayah,
              card: ReviewCard.fromJson(w.fsrsState),
            ),
        ]);
      _mut
        ..clear()
        ..addAll({
          for (final e in (await _store.mutCards()).entries)
            e.key: ReviewCard.fromJson(e.value),
        });
      _logs
        ..clear()
        ..addAll(await _store.reviewLogs());

      var completed = await _store.readValue(completedKey) as List?;
      if (completed == null) {
        // Days completed in the M2 interim plan keep the streak going.
        final interim = await _store.readValue(interimPlanKey) as Map?;
        completed = (interim?['completed'] as List?) ?? const [];
      }
      _completed
        ..clear()
        ..addAll(completed.cast<String>());

      final today =
          (await _store.readValue(todayKey) as Map?)?.cast<String, dynamic>();
      _plan = null;
      _done.clear();
      if (today != null) {
        _plan = SessionPlan(
          date: today['date'] as String,
          items:
              [
                for (final k in (today['items'] as List).cast<String>())
                  SessionItem.fromKey(k),
              ].whereType<SessionItem>().toList(),
          backlogDays: today['backlogDays'] as int? ?? 0,
          newToday: today['newToday'] as int? ?? 0,
        );
        _done.addAll((today['done'] as List).cast<String>());
      }
      _newDoneDate = await _store.readValue(newDoneKey) as String?;
    } catch (e) {
      debugPrint('Review state not loaded: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  double get minutesPerPage => SessionBuilder.minutesPerPage([
    for (final l in _logs)
      if (l.mode != ReviewMode.weakAyah &&
          l.mode != ReviewMode.mutashabihat &&
          l.durationMs != null)
        l.durationMs!,
  ]);

  /// Today's review, built once per day and rebuilt if the memorized set
  /// no longer contains a page in it.
  /// Order the plan was last built with; a new order rebuilds the plan
  /// (done items are kept).
  ReviewOrder _planOrder = ReviewOrder.weakest;

  TodaySession today({
    required DateTime now,
    required List<int> memorized,
    required int dailyMinutes,
    ReviewOrder order = ReviewOrder.weakest,
  }) {
    final key = dateKey(now);
    final mpp = minutesPerPage;
    final plan = _plan;
    final set = memorized.toSet();
    if (plan != null &&
        plan.date == key &&
        _planOrder == order &&
        plan.items.whereType<PageItem>().every(
          (p) => _done.contains(p.key) || set.contains(p.page),
        )) {
      return TodaySession(plan: plan, done: {..._done}, minutesPerPage: mpp);
    }

    final sameDay = plan != null && plan.date == key;
    final keep = <SessionItem>[
      if (sameDay)
        for (final i in plan.items)
          if (_done.contains(i.key)) i,
    ];
    if (!sameDay) _done.clear();
    final built = SessionBuilder.build(
      now: now,
      pages: [for (final p in memorized) _pages[p] ?? PageState(p)],
      weakAyahs: _weak,
      mutGroups: mutGroups(memorized),
      dailyMinutes: dailyMinutes,
      minutesPerPage: mpp,
      scheduler: scheduler,
      order: order,
    );
    _planOrder = order;
    final keys = {for (final i in keep) i.key};
    _plan = SessionPlan(
      date: key,
      items: [
        ...keep,
        for (final i in built.items)
          if (!keys.contains(i.key)) i,
      ],
      backlogDays: built.backlogDays,
      newToday: built.newToday,
    );
    _done.removeWhere((k) => !keys.contains(k));
    _saveToday();
    return TodaySession(plan: _plan!, done: {..._done}, minutesPerPage: mpp);
  }

  /// Similar-verse groups with at least two members on memorized pages
  /// (needs [MutashabihatIndex.load] first; empty before).
  List<MutGroupState> mutGroups(List<int> memorized) {
    final index = MutashabihatIndex.cached;
    if (index == null) return const [];
    final mushaf = Settings.instance.mushaf;
    final known = memorized.toSet();
    return [
      for (final g in index.groups)
        if (g.members
                .where((m) => known.contains(getPageForAyah(m.first, mushaf)))
                .length >=
            2)
          MutGroupState(g.id, card: _mut[g.id]),
    ];
  }

  ReviewCard? mutCard(int groupId) => _mut[groupId];

  /// Rates a similar-verse drill. A wrong answer records a mistake of type
  /// "similar verse" on [wrongAyah] (PLAN 8.4).
  Future<void> rateMutGroup(
    int groupId,
    ReviewRating rating, {
    required DateTime now,
    int? wrongAyah,
    int? durationMs,
  }) async {
    final group = MutashabihatIndex.cached?.byId(groupId);
    final next = scheduler.rate(
      _mut[groupId] ?? ReviewCard.fresh(1000000 + groupId, now),
      rating,
      now,
      durationMs: durationMs,
    );
    _mut[groupId] = next;
    await _store.saveMutCard(groupId, state: next.toJson(), due: next.due);
    if (wrongAyah != null) {
      await _store.addMistake(wrongAyah, null, MistakeType.mutashabih, now);
    }
    if (group != null) {
      await _store.addReviewLog(
        page: getPageForAyah(
          group.members.first.first,
          Settings.instance.mushaf,
        ),
        at: now,
        mode: ReviewMode.mutashabihat,
        rating: rating.value,
        durationMs: durationMs,
        mistakesCount: wrongAyah == null ? 0 : 1,
      );
    }
    await _reloadLogs();
    _markDone((i) => i is MutGroupItem && i.group == groupId, now);
  }

  /// The surah test (PLAN 7.8): each ayah answered "made a mistake"
  /// records a whole-ayah mistake and becomes a weak ayah, scheduled from
  /// today.
  Future<void> addWeakAyahs(List<int> ayahs, {required DateTime now}) async {
    for (final a in ayahs) {
      final sa = surahAyahOf(a);
      await _store.addMistake(a, null, MistakeType.forgot, now);
      await _store.markWeakAyah(sa.surah, sa.ayah);
      if (_weakState(sa.surah, sa.ayah) == null) {
        _weak.add(WeakAyahState(sa.surah, sa.ayah));
      }
    }
    // Today's plan is fixed in the morning; the new ayahs join tomorrow's,
    // or today's when it is rebuilt.
    notifyListeners();
  }

  /// What a review on [day] would hold with today's cards: (items,
  /// pages, minutes). Used to remind only on days with something due.
  (int, int, int) predict(
    DateTime day, {
    required List<int> memorized,
    required int dailyMinutes,
  }) {
    final plan = SessionBuilder.build(
      now: day,
      pages: [for (final p in memorized) _pages[p] ?? PageState(p)],
      weakAyahs: _weak,
      mutGroups: mutGroups(memorized),
      dailyMinutes: dailyMinutes,
      minutesPerPage: minutesPerPage,
      scheduler: scheduler,
    );
    return (
      plan.items.length,
      plan.pageCount,
      SessionBuilder.estimateMinutes(plan.items, minutesPerPage),
    );
  }

  /// Whether "Easy" is offered for [page]: its last reviews were all
  /// successful (PLAN 6.3).
  bool easyAllowed(int page) => RatingChoices.easyAllowed([
    for (final l in _logs)
      if (l.unitPage == page + 1 &&
          l.mode != ReviewMode.weakAyah &&
          l.mode != ReviewMode.mutashabihat &&
          l.rating != null)
        l.rating,
  ]);

  /// Days until the page would come back for each rating.
  Map<ReviewRating, int> preview(int page, DateTime now) => scheduler.preview(
    _pages[page]?.card ?? ReviewCard.fresh(page + 1, now),
    now,
  );

  Map<ReviewRating, int> previewAyah(int surah, int ayah, DateTime now) =>
      scheduler.preview(
        _weakState(surah, ayah)?.card ??
            ReviewCard.fresh(_ayahId(surah, ayah), now),
        now,
      );

  /// Rates a page. [mistakes] marked on it during the review cap the
  /// rating. Returns the rating that was saved.
  Future<ReviewRating> ratePage(
    int page,
    ReviewRating chosen, {
    required int mistakes,
    required DateTime now,
    int? durationMs,
    String mode = ReviewMode.read,
  }) async {
    final rating = RatingCap.apply(chosen, mistakes);
    final old = _pages[page];
    final next = scheduler.rate(
      old?.card ?? ReviewCard.fresh(page + 1, now),
      rating,
      now,
      durationMs: durationMs,
    );
    _pages[page] = PageState(
      page,
      card: next,
      lastReviewAt: now,
      addedAt: old?.addedAt,
    );
    await _store.savePageCard(
      page,
      state: next.toJson(),
      due: next.due,
      reviewedAt: now,
    );
    await _store.addReviewLog(
      page: page,
      at: now,
      mode: mode,
      rating: rating.value,
      durationMs: durationMs,
      mistakesCount: mistakes,
    );
    await _reloadLogs();
    _markDone((i) => i is PageItem && i.page == page, now);
    return rating;
  }

  Future<void> rateWeakAyah(
    int surah,
    int ayah,
    ReviewRating rating, {
    required DateTime now,
    int? durationMs,
  }) async {
    final old = _weakState(surah, ayah);
    final next = scheduler.rate(
      old?.card ?? ReviewCard.fresh(_ayahId(surah, ayah), now),
      rating,
      now,
      durationMs: durationMs,
    );
    _weak
      ..removeWhere((w) => w.surah == surah && w.ayah == ayah)
      ..add(WeakAyahState(surah, ayah, card: next));
    await _store.saveWeakAyahCard(
      surah,
      ayah,
      state: next.toJson(),
      due: next.due,
    );
    await _store.addReviewLog(
      page: getPageForAyah(
        absoluteAyahOf(surah, ayah),
        Settings.instance.mushaf,
      ),
      at: now,
      mode: ReviewMode.weakAyah,
      rating: rating.value,
      durationMs: durationMs,
    );
    await _reloadLogs();
    _markDone(
      (i) => i is WeakAyahItem && i.surah == surah && i.ayah == ayah,
      now,
    );
  }

  WeakAyahState? _weakState(int surah, int ayah) {
    for (final w in _weak) {
      if (w.surah == surah && w.ayah == ayah) return w;
    }
    return null;
  }

  static int _ayahId(int surah, int ayah) => surah * 1000 + ayah;

  Future<void> _reloadLogs() async {
    _logs
      ..clear()
      ..addAll(await _store.reviewLogs());
  }

  void _markDone(bool Function(SessionItem) match, DateTime now) {
    final plan = _plan;
    if (plan != null && plan.date == dateKey(now)) {
      for (final i in plan.items) {
        if (match(i)) _done.add(i.key);
      }
      final complete =
          plan.items.isNotEmpty &&
          plan.items.every((i) => _done.contains(i.key));
      if (complete && _completed.add(plan.date)) {
        _store
            .writeValue(completedKey, _completed.toList()..sort())
            .catchError((Object e) => debugPrint('Streak not saved: $e'));
      }
      _saveToday();
    }
    notifyListeners();
  }

  void _saveToday() {
    final plan = _plan;
    if (plan == null) return;
    _store
        .writeValue(todayKey, {
          'date': plan.date,
          'items': [for (final i in plan.items) i.key],
          'done': _done.toList(),
          'backlogDays': plan.backlogDays,
          'newToday': plan.newToday,
        })
        .catchError((Object e) => debugPrint('Plan not saved: $e'));
  }

  int streak(DateTime now) => SessionBuilder.streakWithRecovery(_completed, now);

  /// Mean predicted recall over rated memorized pages (PLAN 4.4), or null
  /// before the first rating.
  double? retention(DateTime now, List<int> memorized) {
    final s = scheduler;
    final r = [
      for (final p in memorized)
        if (_pages[p]?.isRated ?? false)
          s.retrievability(_pages[p]!.card!, now),
    ];
    if (r.isEmpty) return null;
    return r.reduce((a, b) => a + b) / r.length;
  }

  /// Predicted recall per page (rated pages only).
  Map<int, double> pageRetention(DateTime now) {
    final s = scheduler;
    return {
      for (final e in _pages.entries)
        if (e.value.isRated) e.key: s.retrievability(e.value.card!, now),
    };
  }

  /// Reviews per page (all modes).
  Map<int, int> reviewCounts() {
    final m = <int, int>{};
    for (final l in _logs) {
      m.update(l.unitPage - 1, (n) => n + 1, ifAbsent: () => 1);
    }
    return m;
  }

  // --- New memorization (PLAN 6.5) ---

  bool newDoneToday(DateTime now) => _newDoneDate == dateKey(now);

  /// Today's new lines are memorized: move the position on. Pages finished
  /// join the memorized set and the daily review for a week. Returns the
  /// pages finished.
  Future<List<int>> completeNewLines(DateTime now) async {
    final s = Settings.instance;
    final perPage = linesPerPage(s.mushaf);
    var page = s.newPosition;
    var line = s.newLine + s.newLinesPerDay;
    final finished = <int>[];
    while (line >= perPage && page < pageCount(s.mushaf)) {
      finished.add(page);
      page++;
      line -= perPage;
    }
    for (final p in finished) {
      await _store.markLearned(p, now);
      _pages[p] = PageState(
        p,
        card: _pages[p]?.card,
        lastReviewAt: _pages[p]?.lastReviewAt,
        addedAt: now,
      );
    }
    if (finished.isNotEmpty) {
      s.memorizedPages = [...s.memorizedPages, ...finished];
    }
    s.newPosition = page.clamp(0, pageCount(s.mushaf) - 1);
    s.newLine = page >= pageCount(s.mushaf) ? 0 : line;
    if (page >= pageCount(s.mushaf)) s.learningNew = false;
    _newDoneDate = dateKey(now);
    await _store.writeValue(newDoneKey, _newDoneDate);
    notifyListeners();
    return finished;
  }

  /// Resets in-memory state (tests).
  @visibleForTesting
  void reset() {
    _pages.clear();
    _weak.clear();
    _mut.clear();
    _logs.clear();
    _completed.clear();
    _plan = null;
    _done.clear();
    _newDoneDate = null;
    _loaded = false;
  }
}
