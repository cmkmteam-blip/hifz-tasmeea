import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

part 'database.g.dart';

/// The on-device database (PLAN 5). Everything the user creates lives here;
/// nothing leaves the phone except through an explicit `.hifz` export.
///
/// Numbering in the database is the one people read: page numbers, surah
/// and ayah numbers start at 1. The app's 0-based indexes are converted in
/// [HifzStore].
///
/// Regenerate after editing: `dart run build_runner build`.

/// A memorized page's state.
enum UnitStatus {
  /// Memorized and reviewed.
  memorized,

  /// Currently being memorized (new portion).
  learning,

  /// No longer in the memorized set. The row keeps its scheduling state in
  /// case the page is added back.
  removed,
}

/// Who found a mistake.
enum MistakeSource { self, teacher, asr }

/// Kind of mistake (PLAN 7). [marked] is a word marked without a type, as
/// the upstream app did.
enum MistakeType {
  marked,
  forgot,
  mutashabih,
  hesitation,
  pronunciation,
  addedWord,
}

/// How a review was done. Stored as text so later modes need no migration.
abstract final class ReviewMode {
  /// A page finished in the interim plan (M2), before ratings existed.
  static const interim = 'interim';

  /// A page read and rated in today's review (M4).
  static const read = 'read';

  /// A weak ayah drilled in today's review (logged with its page).
  static const weakAyah = 'weak_ayah';

  /// A similar-verse drill (logged with its first member's page).
  static const mutashabihat = 'mutashabihat';
}

@DataClassName('Profile')
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withDefault(const Constant(''))();
  BoolColumn get isTeacherProfile =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  /// Stable identity across phones (schema 3): a student exported from the
  /// teacher's phone and imported again merges into the same profile.
  TextColumn get uid => text().nullable().clientDefault(newProfileUid)();

  /// Archived students are hidden from the halaqa list (schema 3).
  DateTimeColumn get archivedAt => dateTime().nullable()();
}

/// Source of profile uids; screenshot tests set a seeded one so the
/// avatars (coloured from the uid) are the same on every run.
@visibleForTesting
Random? uidRandomForTest;

/// 128 random bits as hex.
String newProfileUid() {
  final r = uidRandomForTest ?? Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// Per-profile values (schema 3): a student's study preferences (daily
/// minutes, the teacher's note) and plan state. The device owner's
/// preferences stay in `settings`.
@DataClassName('ProfileValue')
class ProfileValues extends Table {
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get key => text()();

  /// JSON.
  TextColumn get value => text()();

  /// Newest wins when two copies of a student are merged.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {profileId, key};
}

@DataClassName('MemorizedUnit')
@TableIndex(name: 'memorized_units_due', columns: {#profileId, #dueAt})
class MemorizedUnits extends Table {
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// Page number in the current mushaf, from 1.
  IntColumn get pageNumber => integer()();
  TextColumn get status => textEnum<UnitStatus>()();

  /// Scheduler state as JSON (M4); null until the first rated review.
  TextColumn get fsrsState => text().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  DateTimeColumn get lastReviewAt => dateTime().nullable()();

  /// When new memorization finished this page (schema 2). Null for pages
  /// that were already memorized when the user set up the app.
  DateTimeColumn get addedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {profileId, pageNumber};
}

@DataClassName('ReviewLog')
@TableIndex(name: 'review_logs_time', columns: {#profileId, #reviewedAt})
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// Page number, from 1.
  IntColumn get unitPage => integer()();
  DateTimeColumn get reviewedAt => dateTime()();

  /// 1 Again, 2 Hard, 3 Good, 4 Easy. Null for interim reviews (no rating).
  IntColumn get rating => integer().nullable()();
  TextColumn get mode => text()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get mistakesCount => integer().withDefault(const Constant(0))();
}

@DataClassName('Mistake')
@TableIndex(name: 'mistakes_ayah', columns: {#profileId, #surah, #ayah})
class Mistakes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();

  /// Word index inside the ayah (the upstream numbering, from 0); null when
  /// the whole ayah is meant.
  IntColumn get wordIndex => integer().nullable()();
  TextColumn get type => textEnum<MistakeType>()();
  TextColumn get source => textEnum<MistakeSource>()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

@DataClassName('WeakAyah')
class WeakAyahs extends Table {
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get fsrsState => text().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {profileId, surah, ayah};
}

@DataClassName('MutashabihatProgressRow')
class MutashabihatProgress extends Table {
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get groupId => integer()();
  TextColumn get fsrsState => text().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {profileId, groupId};
}

/// Bookmarked pages. Not in the PLAN 5.3 list; the upstream app has
/// bookmarks and they belong to a profile (NOTES.md, M3).
@DataClassName('Bookmark')
class Bookmarks extends Table {
  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// Page number, from 1.
  IntColumn get pageNumber => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {profileId, pageNumber};
}

/// App preferences, one JSON value per key.
@DataClassName('SettingRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Profiles,
    MemorizedUnits,
    ReviewLogs,
    Mistakes,
    WeakAyahs,
    MutashabihatProgress,
    Bookmarks,
    SettingsTable,
    ProfileValues,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump with a migration step whenever the schema changes; `.hifz` files
  /// carry this number.
  static const int version = 3;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(memorizedUnits, memorizedUnits.addedAt);
      }
      if (from < 3) {
        await m.addColumn(profiles, profiles.uid);
        await m.addColumn(profiles, profiles.archivedAt);
        await customStatement(
          'UPDATE profiles SET uid = lower(hex(randomblob(16))) '
          'WHERE uid IS NULL',
        );
        await m.createTable(profileValues);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
