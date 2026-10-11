import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../review/session_builder.dart' show dateKey;
import 'database.dart';

/// Rolling local backup (PLAN 5.1): one consistent copy of the database per
/// day in `backups/`, the newest [keep] kept. If the database file cannot
/// be read at launch, the newest backup replaces it.
///
/// The copies stay in the app's private folder; they protect against a
/// damaged file, not against losing the phone (that is what `.hifz`
/// export is for).
class LocalBackup {
  LocalBackup(this.dir, {this.keep = 7});

  final Directory dir;
  final int keep;

  static const _prefix = 'hifz-';
  static const _suffix = '.sqlite';

  /// Backups, newest first.
  List<File> list() {
    if (!dir.existsSync()) return [];
    final files = [
      for (final e in dir.listSync())
        if (e is File &&
            _name(e).startsWith(_prefix) &&
            e.path.endsWith(_suffix))
          e,
    ]..sort((a, b) => _name(b).compareTo(_name(a)));
    return files;
  }

  static String _name(File f) => f.uri.pathSegments.last;

  File _fileFor(DateTime day) => File(
    '${dir.path}${Platform.pathSeparator}$_prefix${dateKey(day)}$_suffix',
  );

  /// Writes today's copy unless it exists, then prunes old copies.
  Future<void> rollIfNeeded(AppDatabase db, DateTime now) async {
    final target = _fileFor(now);
    if (target.existsSync()) return;
    dir.createSync(recursive: true);
    final tmp = File('${target.path}.tmp');
    if (tmp.existsSync()) tmp.deleteSync();
    // VACUUM INTO writes a consistent, compact copy without closing the db.
    final path = tmp.path.replaceAll("'", "''");
    await db.customStatement("VACUUM INTO '$path'");
    tmp.renameSync(target.path);
    for (final old in list().skip(keep)) {
      try {
        old.deleteSync();
      } catch (_) {}
    }
  }

  /// If [db] exists but is not a readable database, moves it aside and
  /// restores the newest backup. Returns true when a backup was restored.
  Future<bool> recoverIfDamaged(File db) async {
    if (!db.existsSync() || isHealthy(db)) return false;
    final aside = File(
      '${db.path}.damaged-${DateTime.now().millisecondsSinceEpoch}',
    );
    db.renameSync(aside.path);
    for (final backup in list()) {
      if (!isHealthy(backup)) continue;
      backup.copySync(db.path);
      debugPrint('Database restored from ${_name(backup)}');
      return true;
    }
    return false;
  }

  /// Whether SQLite can open [f] and its quick check passes.
  static bool isHealthy(File f) {
    try {
      final d = sqlite3.open(f.path);
      try {
        final r = d.select('PRAGMA quick_check');
        return r.isNotEmpty && r.first.values.first == 'ok';
      } finally {
        d.close();
      }
    } catch (_) {
      return false;
    }
  }
}
