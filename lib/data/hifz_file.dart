import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import 'database.dart';
import 'hifz_store.dart';

/// Why a file could not be imported.
enum HifzFileError {
  /// Not a `.hifz` file (nor an upstream backup).
  unknownFormat,

  /// Made by a newer version of the app.
  tooNew,
}

class HifzFileException implements Exception {
  const HifzFileException(this.error);
  final HifzFileError error;

  @override
  String toString() => 'HifzFileException(${error.name})';
}

/// What a picked file contains.
sealed class BackupContents {
  const BackupContents();
}

/// A `.hifz` export.
class HifzContents extends BackupContents {
  const HifzContents(this.json);
  final Map<String, dynamic> json;

  bool get isProfile => json['scope'] == HifzFile.scopeProfile;
}

/// A JSON backup from the upstream app (or its `ayatsdb.json`).
class LegacyContents extends BackupContents {
  const LegacyContents(this.json);
  final Map<String, dynamic> json;
}

/// The `.hifz` file (PLAN 5.4): gzip-compressed JSON with a format name and
/// the database schema version. One file holds either everything
/// ([scopeAll]) or a single profile ([scopeProfile], for teachers, M8).
///
/// ```json
/// {"format": "hifz", "schemaVersion": 1, "scope": "all",
///  "exportedAt": "...", "settings": {...},
///  "profiles": [{"id": 1, "name": "", ..., "memorizedUnits": [...],
///                "reviewLogs": [...], "mistakes": [...], ...}]}
/// ```
abstract final class HifzFile {
  static const format = 'hifz';
  static const extension = 'hifz';
  static const scopeAll = 'all';
  static const scopeProfile = 'profile';

  /// Dates are written as ISO 8601 text so the file reads well.
  static const _serializer = ValueSerializer.defaults(
    serializeDateTimeValuesAsString: true,
  );

  static String fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'hifz-${now.year}-${two(now.month)}-${two(now.day)}.$extension';
  }

  static List<int> encode(Map<String, dynamic> json) =>
      gzip.encode(utf8.encode(jsonEncode(json)));

  /// Reads a picked file: a `.hifz` (gzip) or a plain JSON backup.
  static BackupContents decode(List<int> bytes) {
    Object? json;
    try {
      final isGzip = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
      json = jsonDecode(utf8.decode(isGzip ? gzip.decode(bytes) : bytes));
    } catch (_) {
      throw const HifzFileException(HifzFileError.unknownFormat);
    }
    if (json is! Map<String, dynamic>) {
      throw const HifzFileException(HifzFileError.unknownFormat);
    }
    if (json['format'] == format) {
      final v = json['schemaVersion'];
      if (v is! int || v < 1) {
        throw const HifzFileException(HifzFileError.unknownFormat);
      }
      if (v > AppDatabase.version) {
        throw const HifzFileException(HifzFileError.tooNew);
      }
      return HifzContents(json);
    }
    // Upstream: {"db": {...}, "settings": {...}} or a bare ayatsdb.json.
    if (json.containsKey('db') || json.containsKey('ayats')) {
      return LegacyContents(json);
    }
    throw const HifzFileException(HifzFileError.unknownFormat);
  }

  /// Everything, or only [profileId] when given.
  static Future<Map<String, dynamic>> export(
    HifzStore store, {
    int? profileId,
    required DateTime now,
  }) async {
    final db = store.db;
    final profiles =
        await (db.select(db.profiles)
              ..where(
                (p) =>
                    profileId == null
                        ? const Constant(true)
                        : p.id.equals(profileId),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    final settings = await db.select(db.settingsTable).get();
    return {
      'format': format,
      'schemaVersion': AppDatabase.version,
      'scope': profileId == null ? scopeAll : scopeProfile,
      'exportedAt': now.toIso8601String(),
      if (profileId == null)
        'settings': {
          for (final s in settings)
            // Migration flags describe this phone, not the data.
            if (s.key != _legacyFlag) s.key: jsonDecode(s.value),
        },
      'profiles': [for (final p in profiles) await _exportProfile(db, p)],
    };
  }

  static const _legacyFlag = '${HifzStore.internalKeyPrefix}legacyImported';

  static Future<Map<String, dynamic>> _exportProfile(
    AppDatabase db,
    Profile p,
  ) async {
    List<Map<String, dynamic>> rows<D extends DataClass>(List<D> list) => [
      for (final r in list)
        r.toJson(serializer: _serializer)..remove('profileId'),
    ];
    return {
      ...p.toJson(serializer: _serializer),
      'memorizedUnits': rows(
        await (db.select(db.memorizedUnits)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'reviewLogs': rows(
        await (db.select(db.reviewLogs)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'mistakes': rows(
        await (db.select(db.mistakes)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'weakAyahs': rows(
        await (db.select(db.weakAyahs)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'mutashabihatProgress': rows(
        await (db.select(db.mutashabihatProgress)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'bookmarks': rows(
        await (db.select(db.bookmarks)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
      'profileValues': rows(
        await (db.select(db.profileValues)
          ..where((t) => t.profileId.equals(p.id))).get(),
      ),
    };
  }

  /// One profile as a file map (the `profiles` entry of [export]).
  static Future<Map<String, dynamic>?> exportProfile(
    HifzStore store,
    int profileId,
  ) async {
    final db = store.db;
    final p =
        await (db.select(db.profiles)
          ..where((t) => t.id.equals(profileId))).getSingleOrNull();
    return p == null ? null : _exportProfile(db, p);
  }

  /// Replaces everything recorded for [profileId] with the rows of [pj]
  /// (a profile map), in one transaction. The profile row itself stays.
  static Future<void> replaceProfileRows(
    HifzStore store,
    int profileId,
    Map<String, dynamic> pj,
  ) async {
    final db = store.db;
    await db.transaction(() async {
      final id = profileId;
      await (db.delete(db.memorizedUnits)
        ..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.reviewLogs)
        ..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.mistakes)..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.weakAyahs)
        ..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.mutashabihatProgress)
        ..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.bookmarks)
        ..where((t) => t.profileId.equals(id))).go();
      await (db.delete(db.profileValues)
        ..where((t) => t.profileId.equals(id))).go();
      await _importRows(db, pj, profileId);
    });
  }

  /// Imports [contents] in one transaction.
  ///
  /// A full file replaces all data on the phone. A profile file is added as
  /// a new profile (the halaqa merges into an existing one instead, see
  /// `HalaqaStore.importStudent`). Returns the ids of the profiles written.
  static Future<List<int>> import(
    HifzStore store,
    HifzContents contents,
  ) async {
    final db = store.db;
    final json = contents.json;
    final replace = !contents.isProfile;
    final ids = <int>[];
    await db.transaction(() async {
      if (replace) {
        // Children go with their profile (ON DELETE CASCADE).
        await db.delete(db.profiles).go();
        await (db.delete(db.settingsTable)
          ..where((s) => s.key.equals(_legacyFlag).not())).go();
        final settings = (json['settings'] as Map?) ?? const {};
        await db.batch((b) {
          b.insertAllOnConflictUpdate(db.settingsTable, [
            for (final e in settings.entries)
              SettingsTableCompanion.insert(
                key: e.key as String,
                value: jsonEncode(e.value),
              ),
          ]);
        });
      }
      for (final raw in (json['profiles'] as List?) ?? const []) {
        final pj = (raw as Map).cast<String, dynamic>();
        final p = Profile.fromJson(pj, serializer: _serializer);
        final id = await db
            .into(db.profiles)
            .insert(
              ProfilesCompanion.insert(
                id: replace ? Value(p.id) : const Value.absent(),
                name: Value(p.name),
                isTeacherProfile: Value(p.isTeacherProfile),
                createdAt: p.createdAt,
                uid: Value(p.uid ?? newProfileUid()),
                archivedAt: Value(p.archivedAt),
              ),
            );
        ids.add(id);
        await _importRows(db, pj, id);
      }
    });
    if (replace) {
      store.profileId = ids.isEmpty ? 1 : ids.first;
      await store.ensureProfile();
    }
    return ids;
  }

  static Future<void> _importRows(
    AppDatabase db,
    Map<String, dynamic> pj,
    int profileId,
  ) async {
    Iterable<Map<String, dynamic>> rows(String key) sync* {
      for (final r in (pj[key] as List?) ?? const []) {
        // Merged rows carry no id; a new one is assigned anyway.
        yield {
          'id': 0,
          ...(r as Map).cast<String, dynamic>(),
          'profileId': profileId,
        };
      }
    }

    final s = _serializer;
    await db.batch((b) {
      b.insertAll(db.memorizedUnits, [
        for (final r in rows('memorizedUnits'))
          MemorizedUnit.fromJson(r, serializer: s),
      ]);
      b.insertAll(db.reviewLogs, [
        for (final r in rows('reviewLogs'))
          ReviewLog.fromJson(
            r,
            serializer: s,
          ).toCompanion(false).copyWith(id: const Value.absent()),
      ]);
      b.insertAll(db.mistakes, [
        for (final r in rows('mistakes'))
          Mistake.fromJson(
            r,
            serializer: s,
          ).toCompanion(false).copyWith(id: const Value.absent()),
      ]);
      b.insertAll(db.weakAyahs, [
        for (final r in rows('weakAyahs')) WeakAyah.fromJson(r, serializer: s),
      ]);
      b.insertAll(db.mutashabihatProgress, [
        for (final r in rows('mutashabihatProgress'))
          MutashabihatProgressRow.fromJson(r, serializer: s),
      ]);
      b.insertAll(db.bookmarks, [
        for (final r in rows('bookmarks')) Bookmark.fromJson(r, serializer: s),
      ]);
      b.insertAll(db.profileValues, [
        for (final r in rows('profileValues'))
          ProfileValue.fromJson(r, serializer: s),
      ]);
    });
  }
}
