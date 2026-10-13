import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/audio_library.dart';

void main() {
  group('file names', () {
    test('per-ayah names parse, folders ignored', () {
      expect(parseAyahFileName('002255.mp3'), (2, 255));
      expect(parseAyahFileName('ghamdi/114006.MP3'), (114, 6));
      expect(parseAyahFileName(r'a\b\001001.mp3'), (1, 1));
    });

    test('anything else is not an ayah file', () {
      expect(parseAyahFileName('001000.mp3'), isNull, reason: 'basmala');
      expect(parseAyahFileName('115001.mp3'), isNull);
      expect(parseAyahFileName('000001.mp3'), isNull);
      expect(parseAyahFileName('2255.mp3'), isNull);
      expect(parseAyahFileName('002255.ogg'), isNull);
      expect(parseAyahFileName('readme.txt'), isNull);
    });

    test('names are zero-padded', () {
      expect(ayahFileName(2, 255), '002255.mp3');
      expect(ayahFileName(114, 6), '114006.mp3');
    });

    test('reciter ids are folder-safe', () {
      expect(reciterIdFrom('Saad Al-Ghamdi.zip'), 'saad_al_ghamdi');
      expect(reciterIdFrom('/sdcard/Download/ghamdi_ayah.ZIP'), 'ghamdi_ayah');
      expect(reciterIdFrom('سعد.zip'), 'reciter');
    });
  });

  group('library', () {
    late Directory tmp;

    setUp(() => tmp = Directory.systemTemp.createTempSync('audio_lib_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    String zipWith(Map<String, List<int>> files) {
      final archive = Archive();
      for (final e in files.entries) {
        archive.addFile(ArchiveFile.bytes(e.key, e.value));
      }
      final bytes = ZipEncoder().encode(archive);
      final path = '${tmp.path}${Platform.pathSeparator}in.zip';
      File(path).writeAsBytesSync(bytes);
      return path;
    }

    test('a ZIP import keeps only ayah files, in the reciter folder', () {
      final zip = zipWith({
        'ghamdi/001001.mp3': [1, 2, 3],
        'ghamdi/001002.mp3': [4, 5],
        'ghamdi/001000.mp3': [9], // basmala: skipped
        'ghamdi/readme.txt': [7], // not audio: skipped
      });
      final lib = AudioLibrary(
        Directory('${tmp.path}${Platform.pathSeparator}audio'),
      );
      final dir = '${lib.root.path}${Platform.pathSeparator}saad_al_ghamdi';
      expect(extractAyahFiles(zip, dir), 2);
      expect(lib.reciters(), ['saad_al_ghamdi']);
      expect(lib.count('saad_al_ghamdi'), 2);
      expect(lib.has('saad_al_ghamdi', 1, 2), isTrue);
      expect(lib.has('saad_al_ghamdi', 1, 3), isFalse);
      expect(lib.fileFor('saad_al_ghamdi', 1, 1).readAsBytesSync(), [1, 2, 3]);
    });

    test('a folder without ayah files is not a reciter; remove deletes', () {
      final lib = AudioLibrary(
        Directory('${tmp.path}${Platform.pathSeparator}audio'),
      );
      expect(lib.reciters(), isEmpty);
      Directory(
        '${lib.root.path}${Platform.pathSeparator}empty',
      ).createSync(recursive: true);
      expect(lib.reciters(), isEmpty);

      final zip = zipWith({'002255.mp3': [1]});
      extractAyahFiles(zip, '${lib.root.path}${Platform.pathSeparator}x');
      expect(lib.reciters(), ['x']);
      lib.remove('x');
      expect(lib.reciters(), isEmpty);
    });
  });
}
