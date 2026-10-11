import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/ayat.dart';
import '../models/settings.dart';
import '../quran_data/quran_text.dart';
import 'database.dart';
import 'hifz_store.dart';

/// Data saved as JSON files before the database: by the upstream app
/// (`ayatsdb.json`, `settings.json`) and by M2 (`review_plan.json`).
@immutable
class LegacyData {
  const LegacyData({
    this.settings = const {},
    this.ayatsDb = const {},
    this.reviewPlan = const {},
  });

  final Map<String, dynamic> settings;
  final Map<String, dynamic> ayatsDb;
  final Map<String, dynamic> reviewPlan;

  bool get isEmpty => settings.isEmpty && ayatsDb.isEmpty && reviewPlan.isEmpty;
}

/// Key of the interim plan state (cursor, today's plan, completed days).
const interimPlanKey = '${HifzStore.internalKeyPrefix}interimPlan';

/// One-time import of the JSON files into the database (PLAN 5.2).
///
/// Runs inside one transaction with the "done" flag, so it either happens
/// completely or not at all. Afterwards the files move to `legacy/`; they
/// are kept, never deleted.
class LegacyImport {
  LegacyImport(this.store, this.dir);

  final HifzStore store;
  final Directory dir;

  static const doneKey = '${HifzStore.internalKeyPrefix}legacyImported';
  static const files = ['settings', 'ayatsdb', 'review_plan'];

  /// Returns true if data was imported.
  Future<bool> runOnce({required DateTime now}) async {
    if (await store.readValue(doneKey) != null) return false;
    final data = LegacyData(
      settings: _read('settings'),
      ayatsDb: _read('ayatsdb'),
      reviewPlan: _read('review_plan'),
    );
    await store.db.transaction(() async {
      await importLegacy(store, data, now: now);
      await store.writeValue(doneKey, now.toIso8601String());
    });
    if (!data.isEmpty) _moveAside();
    return !data.isEmpty;
  }

  /// `name.json`, else the upstream safety copy `name_bck.json`; {} when
  /// missing or unreadable.
  Map<String, dynamic> _read(String name) {
    for (final candidate in ['$name.json', '${name}_bck.json']) {
      final f = File('${dir.path}${Platform.pathSeparator}$candidate');
      if (!f.existsSync()) continue;
      try {
        final j = jsonDecode(f.readAsStringSync());
        if (j is Map<String, dynamic>) return j;
      } catch (e) {
        debugPrint('Skipping unreadable $candidate: $e');
      }
    }
    return {};
  }

  void _moveAside() {
    final legacy = Directory('${dir.path}${Platform.pathSeparator}legacy');
    legacy.createSync(recursive: true);
    for (final name in files) {
      for (final suffix in ['', '_bck', '_new']) {
        final f = File('${dir.path}${Platform.pathSeparator}$name$suffix.json');
        if (!f.existsSync()) continue;
        try {
          f.renameSync(
            '${legacy.path}${Platform.pathSeparator}$name$suffix.json',
          );
        } catch (_) {}
      }
    }
  }
}

/// Writes [data] into [store] (the current profile). Pure apart from the
/// database, so fixtures can test it.
Future<void> importLegacy(
  HifzStore store,
  LegacyData data, {
  required DateTime now,
}) async {
  // Settings: preferences as key/value rows; memorized pages as units.
  final settings = Map<String, dynamic>.of(data.settings);
  final memorized = (settings.remove('memorizedPages') as List?)?.cast<int>();
  if (settings.isNotEmpty) await store.writeSettings(settings);
  if (memorized != null) await store.setMemorizedPages(memorized);

  // Marked words and bookmarks. Word indexes are checked against the text
  // of the mushaf they were marked in, so load it first.
  if (data.ayatsDb.isNotEmpty) {
    QuranText.instance.loadData(legacyMushaf(data.settings));
    final model = ParaAyatModel()..resetfromJson(data.ayatsDb);
    await store.syncMarkedWords([
      for (final a in model.ayahs)
        for (final w in a.markedWords) (ayahIdx: a.ayahIdx, word: w),
    ], now);
    await store.setBookmarks(model.bookmarks, now);
    model.dispose();
  }

  // M2 interim plan: finished pages become review logs (no rating).
  final plan = data.reviewPlan;
  if (plan.isNotEmpty) {
    for (final l in (plan['logs'] as List?) ?? const []) {
      try {
        final m = (l as Map).cast<String, dynamic>();
        await store.addReviewLog(
          page: m['page'] as int,
          at: DateTime.parse(m['at'] as String),
          mode: ReviewMode.interim,
        );
      } catch (_) {
        continue;
      }
    }
    await store.writeValue(interimPlanKey, {
      'cursor': plan['cursor'] ?? 0,
      'plan': plan['plan'],
      'completed': plan['completed'] ?? const [],
    });
  }
}

/// The mushaf a settings file was written for (same rule as [Settings]).
Mushaf legacyMushaf(Map<String, dynamic> settings) {
  final i = settings['mushaf'];
  if (i is int && i >= 0 && i < Mushaf.values.length) return Mushaf.values[i];
  return settings.isEmpty ? defaultMushaf : Mushaf.Indopak16Line;
}
