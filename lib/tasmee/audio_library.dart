import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';

final _ayahFile = RegExp(r'^(\d{3})(\d{3})\.mp3$', caseSensitive: false);

/// (surah 1-114, ayah from 1) from a per-ayah file name such as
/// `002255.mp3` or `ghamdi/002255.mp3` (folders in a ZIP are ignored), or
/// null for anything else. Ayah 0 (a basmala file in some collections) is
/// not an ayah and is skipped.
(int, int)? parseAyahFileName(String name) {
  final base = name.split(RegExp(r'[/\\]')).last;
  final m = _ayahFile.firstMatch(base);
  if (m == null) return null;
  final surah = int.parse(m.group(1)!);
  final ayah = int.parse(m.group(2)!);
  if (surah < 1 || surah > 114 || ayah < 1) return null;
  return (surah, ayah);
}

/// The file name of an ayah, e.g. 2:255 -> `002255.mp3`.
String ayahFileName(int surah, int ayah) =>
    '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

/// A folder-safe reciter id from any name (a ZIP file name, usually).
String reciterIdFrom(String name) {
  final base = name.split(RegExp(r'[/\\]')).last.replaceAll(
    RegExp(r'\.zip$', caseSensitive: false),
    '',
  );
  final id = base
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return id.isEmpty ? 'reciter' : id;
}

/// Per-ayah recitation files the student imported (PLAN 11b), stored as
/// `<root>/<reciter>/SSSAAA.mp3`. The app never streams or downloads audio.
class AudioLibrary {
  AudioLibrary(this.root);

  final Directory root;

  /// The library in the app's documents folder.
  static Future<AudioLibrary> open() async {
    final docs = await getApplicationDocumentsDirectory();
    return AudioLibrary(Directory('${docs.path}${Platform.pathSeparator}audio'));
  }

  Directory _dir(String reciter) =>
      Directory('${root.path}${Platform.pathSeparator}$reciter');

  /// Reciters with at least one ayah file, sorted by id.
  List<String> reciters() {
    if (!root.existsSync()) return const [];
    final out = <String>[];
    for (final e in root.listSync()) {
      if (e is! Directory) continue;
      final has = e.listSync().any(
        (f) => f is File && parseAyahFileName(f.path) != null,
      );
      if (has) out.add(e.path.split(RegExp(r'[/\\]')).last);
    }
    return out..sort();
  }

  File fileFor(String reciter, int surah, int ayah) => File(
    '${_dir(reciter).path}${Platform.pathSeparator}${ayahFileName(surah, ayah)}',
  );

  bool has(String reciter, int surah, int ayah) =>
      fileFor(reciter, surah, ayah).existsSync();

  /// How many ayah files [reciter] has.
  int count(String reciter) {
    final d = _dir(reciter);
    if (!d.existsSync()) return 0;
    return d
        .listSync()
        .where((f) => f is File && parseAyahFileName(f.path) != null)
        .length;
  }

  /// Copies the per-ayah files in the ZIP at [zipPath] into [reciter]
  /// (other entries are skipped). Runs on a separate isolate: the ZIP may
  /// hold the whole Quran. Returns how many ayah files were written.
  Future<int> importZip(String zipPath, String reciter) {
    final target = _dir(reciter).path;
    return Isolate.run(() => extractAyahFiles(zipPath, target));
  }

  /// Deletes a reciter and its files.
  void remove(String reciter) {
    final d = _dir(reciter);
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
}

/// Extracts the per-ayah MP3 files of a ZIP into [targetDir], streaming
/// (never the whole ZIP in memory). Synchronous; see [AudioLibrary.importZip].
int extractAyahFiles(String zipPath, String targetDir) {
  Directory(targetDir).createSync(recursive: true);
  final input = InputFileStream(zipPath);
  var written = 0;
  try {
    final archive = ZipDecoder().decodeStream(input);
    for (final f in archive) {
      if (!f.isFile) continue;
      final parsed = parseAyahFileName(f.name);
      if (parsed == null) continue;
      final out = OutputFileStream(
        '$targetDir${Platform.pathSeparator}${ayahFileName(parsed.$1, parsed.$2)}',
      );
      try {
        f.writeContent(out);
      } finally {
        out.closeSync();
      }
      written++;
    }
  } finally {
    input.closeSync();
  }
  return written;
}
