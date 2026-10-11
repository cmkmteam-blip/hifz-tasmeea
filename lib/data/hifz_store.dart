import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../quran_data/surahs.dart';
import 'database.dart';
import 'legacy_import.dart';
import 'local_backup.dart';

/// (surah, ayah), both from 1.
typedef SurahAyah = ({int surah, int ayah});

SurahAyah surahAyahOf(int absoluteAyah) {
  final s = surahForAyah(absoluteAyah);
  return (surah: s + 1, ayah: toSurahAyahOffset(s, absoluteAyah) + 1);
}

int absoluteAyahOf(int surah, int ayah) =>
    toAbsoluteAyahOffset(surah - 1, ayah - 1);

/// A word the user marked in an ayah (the upstream "marked ayahs").
typedef MarkedWord = ({int ayahIdx, int word});

/// The app's access to [AppDatabase].
///
/// Models keep their data in memory and write through this store. When the
/// store is not open (widget tests that don't need storage) reads return
/// nothing and writes are skipped.
class HifzStore {
  HifzStore._();
  static final HifzStore instance = HifzStore._();

  /// The same database seen as another profile (a student in the halaqa,
  /// M8). Its per-profile values live in `profile_values`, and words it
  /// marks are recorded as the teacher's.
  HifzStore scoped(int profileId) => _ScopedStore(this, profileId);

  /// Who marks words in this store's profile.
  MistakeSource get markSource => MistakeSource.self;

  /// Marks shown as word highlights: the user's own and the teacher's.
  static const _markSources = [MistakeSource.self, MistakeSource.teacher];

  static const fileName = 'hifz.sqlite';

  AppDatabase? _db;
  File? _file;

  /// The profile whose data the app shows (teacher mode adds more, M8).
  int profileId = 1;

  bool get isOpen => _db != null;
  AppDatabase get db => _db!;

  /// The database file, null for in-memory databases.
  File? get file => _file;

  /// Opens the database in the documents folder: recovers from the last
  /// local backup if the file is damaged, imports the upstream JSON once and
  /// takes today's rolling backup.
  Future<void> open({DateTime? now}) async {
    if (isOpen) return;
    final docs = await getApplicationDocumentsDirectory();
    try {
      sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
    } catch (_) {}
    final file = File('${docs.path}${Platform.pathSeparator}$fileName');
    final backups = LocalBackup(
      Directory('${docs.path}${Platform.pathSeparator}backups'),
    );
    await backups.recoverIfDamaged(file);
    _file = file;
    await _attach(AppDatabase(NativeDatabase.createInBackground(file)));
    await LegacyImport(this, docs).runOnce(now: now ?? DateTime.now());
    try {
      await backups.rollIfNeeded(db, now ?? DateTime.now());
    } catch (e) {
      debugPrint('Local backup failed: $e');
    }
  }

  /// Opens an in-memory database (tests).
  @visibleForTesting
  Future<void> openInMemory() async {
    await close();
    await _attach(AppDatabase(NativeDatabase.memory()));
  }

  Future<void> _attach(AppDatabase db) async {
    _db = db;
    await ensureProfile();
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    _file = null;
    profileId = 1;
    await db?.close();
  }

  /// Makes sure the current profile exists (the first launch creates it).
  Future<void> ensureProfile() async {
    final existing =
        await (db.select(db.profiles)
          ..where((p) => p.id.equals(profileId))).getSingleOrNull();
    if (existing != null) return;
    final first =
        await (db.select(db.profiles)
              ..where((p) => p.isTeacherProfile.equals(false))
              ..orderBy([(p) => OrderingTerm.asc(p.id)])
              ..limit(1))
            .getSingleOrNull();
    profileId =
        first?.id ??
        await db
            .into(db.profiles)
            .insert(ProfilesCompanion.insert(createdAt: DateTime.now()));
  }

  // --- Settings (key → JSON value) ---

  Future<Map<String, dynamic>> readSettings() async {
    if (!isOpen) return {};
    final rows = await db.select(db.settingsTable).get();
    return {
      for (final r in rows)
        if (!r.key.startsWith(internalKeyPrefix)) r.key: jsonDecode(r.value),
    };
  }

  /// Saves [values] in one transaction. Keys not in [values] are kept.
  Future<void> writeSettings(Map<String, dynamic> values) async {
    if (!isOpen) return;
    await db.batch((b) {
      b.insertAllOnConflictUpdate(db.settingsTable, [
        for (final e in values.entries)
          SettingsTableCompanion.insert(key: e.key, value: jsonEncode(e.value)),
      ]);
    });
  }

  /// Keys the app keeps for itself (migration flags, plan state); hidden
  /// from [readSettings].
  static const internalKeyPrefix = '_';

  Future<Object?> readValue(String key) async {
    if (!isOpen) return null;
    final row =
        await (db.select(db.settingsTable)
          ..where((s) => s.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value);
  }

  Future<void> writeValue(String key, Object? value) async {
    if (!isOpen) return;
    await db
        .into(db.settingsTable)
        .insertOnConflictUpdate(
          SettingsTableCompanion.insert(key: key, value: jsonEncode(value)),
        );
  }

  // --- Memorized pages ---

  /// 0-based page indexes with status memorized.
  Future<List<int>> memorizedPages() async {
    if (!isOpen) return const [];
    final rows =
        await (db.select(db.memorizedUnits)
              ..where(
                (u) =>
                    u.profileId.equals(profileId) &
                    u.status.equalsValue(UnitStatus.memorized),
              )
              ..orderBy([(u) => OrderingTerm.asc(u.pageNumber)]))
            .get();
    return [for (final r in rows) r.pageNumber - 1];
  }

  /// Makes exactly [pages] (0-based) memorized. Pages taken out become
  /// [UnitStatus.removed] and keep their scheduling state.
  Future<void> setMemorizedPages(List<int> pages) async {
    if (!isOpen) return;
    final want = {for (final p in pages) p + 1};
    await db.transaction(() async {
      final rows =
          await (db.select(db.memorizedUnits)
            ..where((u) => u.profileId.equals(profileId))).get();
      final have = {for (final r in rows) r.pageNumber: r.status};
      for (final r in rows) {
        final status =
            want.contains(r.pageNumber)
                ? UnitStatus.memorized
                : (r.status == UnitStatus.memorized
                    ? UnitStatus.removed
                    : r.status);
        if (status != r.status) {
          await (db.update(db.memorizedUnits)..where(
            (u) =>
                u.profileId.equals(profileId) &
                u.pageNumber.equals(r.pageNumber),
          )).write(MemorizedUnitsCompanion(status: Value(status)));
        }
      }
      await db.batch((b) {
        b.insertAll(db.memorizedUnits, [
          for (final p in want)
            if (!have.containsKey(p))
              MemorizedUnitsCompanion.insert(
                profileId: profileId,
                pageNumber: p,
                status: UnitStatus.memorized,
              ),
        ]);
      });
    });
  }

  // --- Marked words (upstream marked ayahs) and bookmarks ---

  /// Unresolved mistakes found by the user, as (absolute ayah, word).
  Future<List<MarkedWord>> markedWords() async {
    if (!isOpen) return const [];
    final rows =
        await (db.select(db.mistakes)
              ..where(
                (m) =>
                    m.profileId.equals(profileId) &
                    m.source.isInValues(_markSources) &
                    m.wordIndex.isNotNull() &
                    m.resolvedAt.isNull(),
              )
              ..orderBy([
                (m) => OrderingTerm.asc(m.surah),
                (m) => OrderingTerm.asc(m.ayah),
                (m) => OrderingTerm.asc(m.wordIndex),
              ]))
            .get();
    return [
      for (final r in rows)
        (ayahIdx: absoluteAyahOf(r.surah, r.ayah), word: r.wordIndex ?? 0),
    ];
  }

  /// Brings the user's unresolved marks to exactly [marked]: new words are
  /// added as [MistakeType.marked], words no longer marked are resolved
  /// (kept for history, PLAN 6.2).
  Future<void> syncMarkedWords(
    Iterable<MarkedWord> marked,
    DateTime now,
  ) async {
    if (!isOpen) return;
    final want = marked.toSet();
    await db.transaction(() async {
      final rows =
          await (db.select(db.mistakes)..where(
            (m) =>
                m.profileId.equals(profileId) &
                m.source.isInValues(_markSources) &
                m.wordIndex.isNotNull() &
                m.resolvedAt.isNull(),
          )).get();
      final have = <MarkedWord>{};
      final resolve = <int>[];
      for (final r in rows) {
        final key = (
          ayahIdx: absoluteAyahOf(r.surah, r.ayah),
          word: r.wordIndex ?? 0,
        );
        // A word marked twice counts once.
        if (want.contains(key) && have.add(key)) continue;
        resolve.add(r.id);
      }
      if (resolve.isNotEmpty) {
        await (db.update(db.mistakes)..where(
          (m) => m.id.isIn(resolve),
        )).write(MistakesCompanion(resolvedAt: Value(now)));
      }
      await db.batch((b) {
        b.insertAll(db.mistakes, [
          for (final w in want.difference(have))
            () {
              final sa = surahAyahOf(w.ayahIdx);
              return MistakesCompanion.insert(
                profileId: profileId,
                surah: sa.surah,
                ayah: sa.ayah,
                wordIndex: Value(w.word),
                type: MistakeType.marked,
                source: markSource,
                createdAt: now,
              );
            }(),
        ]);
      });
    });
  }

  /// Type of each unresolved self-marked word (the newest row wins).
  Future<Map<(int, int), MistakeType>> markedWordTypes() async {
    if (!isOpen) return const {};
    final rows =
        await (db.select(db.mistakes)
              ..where(
                (m) =>
                    m.profileId.equals(profileId) &
                    m.source.isInValues(_markSources) &
                    m.wordIndex.isNotNull() &
                    m.resolvedAt.isNull(),
              )
              ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
            .get();
    return {
      for (final r in rows)
        (absoluteAyahOf(r.surah, r.ayah), r.wordIndex ?? 0): r.type,
    };
  }

  /// Records one typed mistake (PLAN 7).
  ///
  /// A null [word] means the whole ayah (e.g. a similar-verse drill
  /// answered wrong); such rows are never shown as word marks.
  Future<void> addMistake(
    int ayahIdx,
    int? word,
    MistakeType type,
    DateTime now, {
    MistakeSource? source,
  }) async {
    if (!isOpen) return;
    final sa = surahAyahOf(ayahIdx);
    await db
        .into(db.mistakes)
        .insert(
          MistakesCompanion.insert(
            profileId: profileId,
            surah: sa.surah,
            ayah: sa.ayah,
            wordIndex: Value(word),
            type: type,
            source: source ?? markSource,
            createdAt: now,
          ),
        );
  }

  /// Mistakes recorded since [since] and still marked, in ayahs
  /// [firstAyah]..[lastAyah] (absolute, inclusive), counted by type.
  Future<Map<MistakeType, int>> mistakeCountsSince(
    DateTime since, {
    required int firstAyah,
    required int lastAyah,
  }) async {
    if (!isOpen) return const {};
    final rows =
        await (db.select(db.mistakes)..where(
          (m) =>
              m.profileId.equals(profileId) &
              m.resolvedAt.isNull() &
              m.createdAt.isBiggerOrEqualValue(since),
        )).get();
    final counts = <MistakeType, int>{};
    for (final r in rows) {
      final a = absoluteAyahOf(r.surah, r.ayah);
      if (a < firstAyah || a > lastAyah) continue;
      counts.update(r.type, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  /// Auto-resolve (PLAN 7): an unresolved mistake in ayahs
  /// [firstAyah]..[lastAyah] is resolved once its page ([page], 0-based)
  /// has been rated Good or Easy [cleanSessions] times after the mistake
  /// was made. Returns how many were resolved.
  static const cleanSessions = 3;

  Future<int> autoResolve(
    int page, {
    required int firstAyah,
    required int lastAyah,
    required DateTime now,
  }) async {
    if (!isOpen) return 0;
    final good =
        await (db.select(db.reviewLogs)..where(
          (r) =>
              r.profileId.equals(profileId) &
              r.unitPage.equals(page + 1) &
              r.rating.isBiggerOrEqualValue(3),
        )).get();
    final open =
        await (db.select(db.mistakes)..where(
          (m) => m.profileId.equals(profileId) & m.resolvedAt.isNull(),
        )).get();
    final resolve = <int>[];
    for (final m in open) {
      final a = absoluteAyahOf(m.surah, m.ayah);
      if (a < firstAyah || a > lastAyah) continue;
      final after = good.where((r) => r.reviewedAt.isAfter(m.createdAt));
      if (after.length >= cleanSessions) resolve.add(m.id);
    }
    if (resolve.isEmpty) return 0;
    await (db.update(db.mistakes)..where(
      (m) => m.id.isIn(resolve),
    )).write(MistakesCompanion(resolvedAt: Value(now)));
    return resolve.length;
  }

  /// Bookmarked pages, 0-based, ascending.
  Future<List<int>> bookmarks() async {
    if (!isOpen) return const [];
    final rows =
        await (db.select(db.bookmarks)
              ..where((b) => b.profileId.equals(profileId))
              ..orderBy([(b) => OrderingTerm.asc(b.pageNumber)]))
            .get();
    return [for (final r in rows) r.pageNumber - 1];
  }

  Future<void> setBookmarks(List<int> pages, DateTime now) async {
    if (!isOpen) return;
    final want = {for (final p in pages) p + 1};
    await db.transaction(() async {
      await (db.delete(db.bookmarks)..where(
        (b) => b.profileId.equals(profileId) & b.pageNumber.isNotIn(want),
      )).go();
      await db.batch((b) {
        b.insertAll(db.bookmarks, [
          for (final p in want)
            BookmarksCompanion.insert(
              profileId: profileId,
              pageNumber: p,
              createdAt: now,
            ),
        ], mode: InsertMode.insertOrIgnore);
      });
    });
  }

  // --- Scheduling state (M4) ---

  /// Rows of memorized pages (status memorized), by page.
  Future<List<MemorizedUnit>> memorizedUnits() async {
    if (!isOpen) return const [];
    return (db.select(db.memorizedUnits)
          ..where(
            (u) =>
                u.profileId.equals(profileId) &
                u.status.equalsValue(UnitStatus.memorized),
          )
          ..orderBy([(u) => OrderingTerm.asc(u.pageNumber)]))
        .get();
  }

  /// Saves a page's scheduler state (0-based [page]).
  Future<void> savePageCard(
    int page, {
    required String state,
    required DateTime due,
    required DateTime reviewedAt,
  }) async {
    if (!isOpen) return;
    await db
        .into(db.memorizedUnits)
        .insert(
          MemorizedUnitsCompanion.insert(
            profileId: profileId,
            pageNumber: page + 1,
            status: UnitStatus.memorized,
            fsrsState: Value(state),
            dueAt: Value(due),
            lastReviewAt: Value(reviewedAt),
          ),
          onConflict: DoUpdate(
            (_) => MemorizedUnitsCompanion(
              fsrsState: Value(state),
              dueAt: Value(due),
              lastReviewAt: Value(reviewedAt),
            ),
          ),
        );
  }

  /// New memorization finished [page]: it joins the memorized set and is
  /// reviewed daily for a week.
  Future<void> markLearned(int page, DateTime now) async {
    if (!isOpen) return;
    await db
        .into(db.memorizedUnits)
        .insert(
          MemorizedUnitsCompanion.insert(
            profileId: profileId,
            pageNumber: page + 1,
            status: UnitStatus.memorized,
            addedAt: Value(now),
          ),
          onConflict: DoUpdate(
            (_) => MemorizedUnitsCompanion(
              status: const Value(UnitStatus.memorized),
              addedAt: Value(now),
            ),
          ),
        );
  }

  Future<List<WeakAyah>> weakAyahs() async {
    if (!isOpen) return const [];
    return (db.select(db.weakAyahs)
          ..where((w) => w.profileId.equals(profileId))
          ..orderBy([
            (w) => OrderingTerm.asc(w.surah),
            (w) => OrderingTerm.asc(w.ayah),
          ]))
        .get();
  }

  Future<void> saveWeakAyahCard(
    int surah,
    int ayah, {
    required String state,
    required DateTime due,
  }) async {
    if (!isOpen) return;
    await (db.update(db.weakAyahs)..where(
      (w) =>
          w.profileId.equals(profileId) &
          w.surah.equals(surah) &
          w.ayah.equals(ayah),
    )).write(WeakAyahsCompanion(fsrsState: Value(state), dueAt: Value(due)));
  }

  /// Weak ayahs (PLAN 6.2): an ayah becomes one when it has
  /// [weakMistakes] or more unresolved mistakes from the last 30 days. It
  /// stops being one when none of its mistakes is unresolved any more.
  static const weakMistakes = 2;
  static const weakWindow = Duration(days: 30);

  Future<void> refreshWeakAyahs(DateTime now) async {
    if (!isOpen) return;
    final open =
        await (db.select(db.mistakes)..where(
          (m) => m.profileId.equals(profileId) & m.resolvedAt.isNull(),
        )).get();
    final since = now.subtract(weakWindow);
    final recentCount = <(int, int), int>{};
    final unresolved = <(int, int)>{};
    for (final m in open) {
      unresolved.add((m.surah, m.ayah));
      if (m.createdAt.isAfter(since)) {
        recentCount.update((m.surah, m.ayah), (n) => n + 1, ifAbsent: () => 1);
      }
    }
    await db.transaction(() async {
      final rows = await weakAyahs();
      final have = {for (final w in rows) (w.surah, w.ayah)};
      for (final w in rows) {
        if (unresolved.contains((w.surah, w.ayah))) continue;
        await (db.delete(db.weakAyahs)..where(
          (x) =>
              x.profileId.equals(profileId) &
              x.surah.equals(w.surah) &
              x.ayah.equals(w.ayah),
        )).go();
      }
      await db.batch((b) {
        b.insertAll(db.weakAyahs, [
          for (final e in recentCount.entries)
            if (e.value >= weakMistakes && !have.contains(e.key))
              WeakAyahsCompanion.insert(
                profileId: profileId,
                surah: e.key.$1,
                ayah: e.key.$2,
              ),
        ]);
      });
    });
  }

  /// Makes an ayah weak at once (the surah test, PLAN 7.8): it gets its
  /// own card and stays weak while it has an unresolved mistake.
  Future<void> markWeakAyah(int surah, int ayah) async {
    if (!isOpen) return;
    await db
        .into(db.weakAyahs)
        .insert(
          WeakAyahsCompanion.insert(
            profileId: profileId,
            surah: surah,
            ayah: ayah,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Every mistake of the current profile (statistics).
  Future<List<Mistake>> allMistakes() async {
    if (!isOpen) return const [];
    return (db.select(db.mistakes)
      ..where((m) => m.profileId.equals(profileId))).get();
  }

  // --- Similar-verse groups (M6) ---

  /// Scheduler state per group id (null = never drilled).
  Future<Map<int, String?>> mutCards() async {
    if (!isOpen) return const {};
    final rows =
        await (db.select(db.mutashabihatProgress)
          ..where((m) => m.profileId.equals(profileId))).get();
    return {for (final r in rows) r.groupId: r.fsrsState};
  }

  Future<void> saveMutCard(
    int groupId, {
    required String state,
    required DateTime due,
  }) async {
    if (!isOpen) return;
    await db
        .into(db.mutashabihatProgress)
        .insertOnConflictUpdate(
          MutashabihatProgressCompanion.insert(
            profileId: profileId,
            groupId: groupId,
            fsrsState: Value(state),
            dueAt: Value(due),
          ),
        );
  }

  // --- Review logs ---

  Future<void> addReviewLog({
    required int page,
    required DateTime at,
    required String mode,
    int? rating,
    int? durationMs,
    int mistakesCount = 0,
  }) async {
    if (!isOpen) return;
    await db
        .into(db.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            profileId: profileId,
            unitPage: page + 1,
            reviewedAt: at,
            mode: mode,
            rating: Value(rating),
            durationMs: Value(durationMs),
            mistakesCount: Value(mistakesCount),
          ),
        );
    await (db.update(db.memorizedUnits)..where(
      (u) => u.profileId.equals(profileId) & u.pageNumber.equals(page + 1),
    )).write(MemorizedUnitsCompanion(lastReviewAt: Value(at)));
  }

  /// All reviews of the current profile, oldest first.
  Future<List<ReviewLog>> reviewLogs() async {
    if (!isOpen) return const [];
    return (db.select(db.reviewLogs)
          ..where((r) => r.profileId.equals(profileId))
          ..orderBy([
            (r) => OrderingTerm.asc(r.reviewedAt),
            (r) => OrderingTerm.asc(r.id),
          ]))
        .get();
  }

  // --- Profiles (halaqa, M8) ---

  /// Students: every profile except the device owner's, oldest first.
  Future<List<Profile>> students({bool archived = false}) async {
    if (!isOpen) return const [];
    final owner = instance.profileId;
    return (db.select(db.profiles)
          ..where(
            (p) =>
                p.id.equals(owner).not() &
                (archived ? p.archivedAt.isNotNull() : p.archivedAt.isNull()),
          )
          ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .get();
  }

  Future<Profile?> profile(int id) async {
    if (!isOpen) return null;
    return (db.select(db.profiles)
      ..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  Future<int> addStudent(String name, DateTime now) async {
    return db
        .into(db.profiles)
        .insert(ProfilesCompanion.insert(name: Value(name), createdAt: now));
  }

  Future<void> renameProfile(int id, String name) async {
    await (db.update(db.profiles)..where(
      (p) => p.id.equals(id),
    )).write(ProfilesCompanion(name: Value(name)));
  }

  /// Archives ([at] set) or brings back ([at] null) a student.
  Future<void> archiveProfile(int id, DateTime? at) async {
    await (db.update(db.profiles)..where(
      (p) => p.id.equals(id),
    )).write(ProfilesCompanion(archivedAt: Value(at)));
  }

  /// Deletes a student and everything recorded for them.
  Future<void> deleteProfile(int id) async {
    assert(id != instance.profileId);
    await (db.delete(db.profiles)..where((p) => p.id.equals(id))).go();
  }
}

/// [HifzStore] for one student: same database, its own profile id.
class _ScopedStore extends HifzStore {
  _ScopedStore(this._root, int id) : super._() {
    profileId = id;
  }

  final HifzStore _root;

  @override
  bool get isOpen => _root.isOpen;

  @override
  AppDatabase get db => _root.db;

  @override
  File? get file => _root.file;

  @override
  MistakeSource get markSource => MistakeSource.teacher;

  @override
  HifzStore scoped(int profileId) => _root.scoped(profileId);

  @override
  Future<void> ensureProfile() async {}

  @override
  Future<Object?> readValue(String key) async {
    if (!isOpen) return null;
    final row =
        await (db.select(db.profileValues)..where(
          (v) => v.profileId.equals(profileId) & v.key.equals(key),
        )).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value);
  }

  @override
  Future<void> writeValue(String key, Object? value) async {
    if (!isOpen) return;
    await db
        .into(db.profileValues)
        .insertOnConflictUpdate(
          ProfileValuesCompanion.insert(
            profileId: profileId,
            key: key,
            value: jsonEncode(value),
            updatedAt: DateTime.now(),
          ),
        );
  }
}
