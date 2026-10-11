// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/data/legacy_import.dart';
import 'package:quran_memorization_helper/models/ayat.dart';
import 'package:quran_memorization_helper/quran_data/ayat.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ParaAyatModel model = ParaAyatModel();
  final store = HifzStore.instance;

  setUpAll(() async {
    await store.openInMemory();
    // The oldest upstream format, imported like a first launch.
    await importLegacy(
      store,
      LegacyData(ayatsDb: jsonDecode(initData)),
      now: DateTime(2026, 10, 11),
    );
    await model.load();
  });

  tearDownAll(() => store.close());

  test("ParaAyatModel initial state", () async {
    expect(model.ayahs.length, 3);
    await model.save();
    expect(await store.markedWords(), [
      (ayahIdx: 9, word: 0),
      (ayahIdx: 141, word: 0),
      (ayahIdx: 144, word: 0),
    ]);
    expect(await store.bookmarks(), isEmpty);
  });

  test('ParaAyatModel test modify model', () async {
    expect(model.ayahs.length, 3);

    model.addAyahs([]);
    expect(model.ayahs.length, 3);

    model.addAyahs([
      Ayat("", [0], ayahIdx: 4),
    ]);
    expect(model.ayahs.length, 4);
    expect(model.timer!.isActive, isTrue);

    expect(model.ayahs.first.ayahIdx, 4);

    // wait one and a half second for save to happen
    await Future.delayed(const Duration(seconds: 1, milliseconds: 500), () {});
    expect((await store.markedWords()).first, (ayahIdx: 4, word: 0));

    model.removeMarkedWordInAyat(4, 0);
    expect(model.ayahs.length, 3);
    expect(model.timer!.isActive, isTrue);

    model.addAyahs([
      Ayat("", [0], ayahIdx: 4),
      Ayat("", [0], ayahIdx: 5),
      Ayat("", [0], ayahIdx: 6),
    ]);
    model.removeAyahs([4, 5, 6]);
    expect(model.ayahs.length, 3);
    expect(model.timer!.isActive, isTrue);

    print("test modify model OK");
  });

  test('ParaAyatModel test add invalid ayah', () async {
    expect(model.ayahs.length, 3);

    model.addAyahs([
      Ayat("", [0], ayahIdx: 9999),
    ]);
    expect(model.ayahs.length, 3);

    print("test add invalid ayah OK");
  });
}

String initData = '''
{
  "1": {
    "ayats": [
      {"idx": 9, "words": [0]},
      {"idx": 141, "words": [0]},
      {"idx": 144, "words": [0]}
    ]
  },
  "currentPara": 3
}
''';
