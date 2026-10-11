import 'package:flutter/foundation.dart';
import 'package:quran_memorization_helper/data/database.dart' show MistakeType;
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/quran_data/quran_text.dart';
import 'dart:async';

import 'package:quran_memorization_helper/quran_data/ayat.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';

/// Represents an item that is shown in main page ayah list
class AyatOrMutashabiha {
  final Ayat? ayat;
  final Mutashabiha? mutashabiha;
  const AyatOrMutashabiha({this.ayat, this.mutashabiha});

  void ensureTextIsLoaded() {
    if (ayat != null) {
      ayat!.text = QuranText.instance.ayahText(ayat!.ayahIdx);
    } else if (mutashabiha != null) {
      mutashabiha!.loadText();
    }
  }
}

class ParaAyatModel extends ChangeNotifier {
  // ignore: constant_identifier_names
  static const int VERSION = 1;
  List<Ayat> _ayats = [];
  List<int> _bookmarks = [];
  final Map<(int, int), MistakeType> _types = {};

  /// The kind of a marked word ([MistakeType.marked] when it has none).
  MistakeType typeOf(int ayahIdx, int word) =>
      _types[(ayahIdx, word)] ?? MistakeType.marked;

  /// Marks a word with a mistake type (PLAN 7): saved as its own row at
  /// once, and highlighted like any marked word.
  Future<void> markWord(int ayahIdx, int word, MistakeType type) async {
    _types[(ayahIdx, word)] = type;
    await store.addMistake(ayahIdx, word, type, DateTime.now());
    addAyahs([
      Ayat("", [word], ayahIdx: ayahIdx),
    ]);
  }

  Timer? timer;

  ParaAyatModel({HifzStore? store}) : _store = store;

  final HifzStore? _store;

  /// Where marks and bookmarks are kept: the device owner's profile, or a
  /// student's (halaqa, M8).
  HifzStore get store => _store ?? HifzStore.instance;

  @override
  void dispose() async {
    if (timer?.isActive ?? false) {
      timer?.cancel();
      await save();
    }
    super.dispose();
  }

  void persist() {
    timer?.cancel();
    timer = Timer(const Duration(seconds: 1), () => save());
  }

  // Only for testing,
  List<Ayat> get ayahs => _ayats;

  List<int> get bookmarks => _bookmarks;

  void addBookmark(int page) {
    if (_bookmarks.contains(page)) {
      return;
    }
    _bookmarks.add(page);
    _bookmarks.sort();
    notifyListeners();
    persist();
  }

  void removeBookmark(int page) {
    if (!_bookmarks.remove(page)) {
      return;
    }
    notifyListeners();
    persist();
  }

  void removeBookmarks(List<int> pages) {
    if (pages.isEmpty) return;
    for (final page in pages) {
      _bookmarks.remove(page);
    }
    _bookmarks.sort();
    notifyListeners();
    persist();
  }

  List<AyatOrMutashabiha> ayahsAndMutashabihatList(
    int paraNumber,
    List<Mutashabiha> allParaMutashabihat,
  ) {
    if (paraNumber < 1 || paraNumber > 30) {
      return [];
    }

    List<AyatOrMutashabiha> list = [];
    int paraIdx = paraNumber - 1;

    final paraAyahs = _ayats.where(
      (a) => ayahBelongsToPara(a.ayahIdx, paraIdx),
    );

    for (final Ayat a in paraAyahs) {
      bool wasMutashabiha = false;
      for (final Mutashabiha m in allParaMutashabihat) {
        // can load multiple for same ayah
        if (m.src.ayahIdx == a.ayahIdx) {
          m.src.markedWords = [...a.markedWords];
          list.add(AyatOrMutashabiha(ayat: null, mutashabiha: m));
          wasMutashabiha = true;
        }
      }
      if (!wasMutashabiha) {
        list.add(AyatOrMutashabiha(ayat: a, mutashabiha: null));
      }
    }
    return list;
  }

  void addAyahs(List<Ayat> newAyahs) {
    if (newAyahs.isEmpty) return;

    Ayat first = newAyahs.first;
    for (final a in _ayats) {
      if (a.ayahIdx == first.ayahIdx) {
        for (final int w in first.markedWords) {
          if (!a.markedWords.contains(w)) {
            a.markedWords.add(w);
          }
        }
        newAyahs.removeAt(0);
        if (newAyahs.isEmpty) {
          break;
        }
        first = newAyahs.first;
      }
    }

    // validate and add
    for (final Ayat a in newAyahs) {
      if (a.ayahIdx < 0 || a.ayahIdx > 6236) continue;
      _ayats.add(a);
    }

    _ayats.sort((Ayat a, Ayat b) {
      return a.ayahIdx - b.ayahIdx;
    });

    notifyListeners();
    persist();
  }

  List<int> markedAyahCountsByPara() {
    final List<int> countByPara = List.filled(30, 0);
    for (final a in _ayats) {
      countByPara[paraForAyah(a.ayahIdx)] += 1;
    }
    return countByPara;
  }

  void removeAyahs(List<int> ayahsToRemove) {
    _ayats.removeWhere((ayah) => ayahsToRemove.contains(ayah.ayahIdx));
    notifyListeners();
    persist();
  }

  /// Remove ayats from given para index
  void removeMarkedWordInAyat(int absoluteAyahIndex, int wordIndex) {
    final i = binarySearch(_ayats, absoluteAyahIndex);
    if (i == -1) {
      return;
    }

    final a = _ayats[i];
    assert(a.ayahIdx == absoluteAyahIndex);
    _types.remove((absoluteAyahIndex, wordIndex));
    if (a.markedWords.remove(wordIndex)) {
      if (a.markedWords.isEmpty) {
        _ayats.removeAt(i);
      }
    }

    notifyListeners();
    persist();
  }

  Ayat? getAyahInDB(int ayahIdx) {
    final i = binarySearch(_ayats, ayahIdx);
    return i == -1 ? null : _ayats[i];
  }

  static int binarySearch(List<Ayat> sortedList, int ayahIndex) {
    int min = 0;
    int max = sortedList.length;
    while (min < max) {
      final int mid = min + ((max - min) >> 1);
      final ayah = sortedList[mid];
      final int comp = ayah.ayahIdx - ayahIndex;
      if (comp == 0) {
        return mid;
      }
      if (comp < 0) {
        min = mid + 1;
      } else {
        max = mid;
      }
    }
    return -1;
  }

  void merge(List<Ayat> ayahs) {
    ayahs.sort((a, b) => a.ayahIdx - b.ayahIdx);
    addAyahs(ayahs);
  }

  void resetfromJson(Map<String, dynamic> json) {
    final Map<int, List<Ayat>> paraAyats = {};
    _ayats = [];
    try {
      // first version
      if (json['version'] == null) {
        for (final MapEntry<String, dynamic> entry in json.entries) {
          final int? para = int.tryParse(entry.key);
          if (para == null || para > 30 || para < 1) continue;

          final paraJson = entry.value as Map<String, dynamic>;
          List<Ayat> paraData = [];

          var ayahJsons = paraJson["ayats"] as List<dynamic>?;
          if (ayahJsons != null) {
            for (final a in ayahJsons) {
              try {
                final idx = a['idx'] as int;
                if (!ayahBelongsToPara(idx, para - 1)) {
                  continue;
                }

                final wordIdxes = <int>[
                  for (final w in a['words'] as List<dynamic>) w as int,
                ];
                paraData.add(Ayat("", wordIdxes, ayahIdx: idx));
              } catch (_) {
                continue;
              }
            }
          }

          if (paraData.isEmpty) continue;
          paraData.sort((Ayat a, Ayat b) {
            return a.ayahIdx - b.ayahIdx;
          });

          paraAyats[para] = paraData;
        }

        for (final e in paraAyats.values) {
          _ayats.addAll(e);
        }
      }
      // VERSION 1
      else if (json['version'] == 1) {
        for (final a in (json['ayats'] as List? ?? [])) {
          final idx = a['idx'] as int;
          var wordIdxes = <int>[
            for (final w in a['words'] as List<dynamic>) w as int,
          ];

          // Ensure all word indexes are valid
          for (int i = 0; i < wordIdxes.length; ++i) {
            if (!QuranText.instance.ayahContainsWordIndex(idx, wordIdxes[i])) {
              wordIdxes[i] = 0;
            }
          }

          // De-duplicate
          if (wordIdxes.length > 1) {
            wordIdxes = wordIdxes.toSet().toList();
            wordIdxes.sort();
          }

          _ayats.add(Ayat("", wordIdxes, ayahIdx: idx));
        }
        _bookmarks = [for (final b in json["bookmarks"] ?? []) b];
      }
    } catch (e) {
      rethrow;
    }

    _ayats.sort((a, b) => a.ayahIdx - b.ayahIdx);
    notifyListeners();
  }

  /// Loads marked words and bookmarks from the database.
  Future<(bool, Object?)> load() async {
    try {
      final byAyah = <int, List<int>>{};
      for (final w in await store.markedWords()) {
        (byAyah[w.ayahIdx] ??= []).add(w.word);
      }
      _ayats = [
        for (final e in byAyah.entries)
          Ayat("", e.value.toSet().toList()..sort(), ayahIdx: e.key),
      ]..sort((a, b) => a.ayahIdx - b.ayahIdx);
      _bookmarks = await store.bookmarks();
      _types
        ..clear()
        ..addAll(await store.markedWordTypes());
      notifyListeners();
      return (true, null);
    } catch (e) {
      return (false, e);
    }
  }

  /// Writes marked words and bookmarks to the database (one transaction
  /// each; removed marks are kept as resolved).
  Future<void> save() async {
    timer?.cancel();
    final now = DateTime.now();
    await store.syncMarkedWords([
      for (final a in _ayats)
        for (final w in a.markedWords) (ayahIdx: a.ayahIdx, word: w),
    ], now);
    await store.setBookmarks(_bookmarks, now);
  }
}
