import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/mutashabihat/drills.dart';
import 'package:quran_memorization_helper/mutashabihat/groups.dart';
import 'package:quran_memorization_helper/mutashabihat/word_diff.dart';
import 'package:quran_memorization_helper/quran_data/quran_text.dart';

void main() {
  late MutashabihatIndex index;

  setUpAll(() {
    QuranText.instance.loadData(Mushaf.Uthmani15Line);
    index = MutashabihatIndex.fromJson(
      jsonDecode(File('assets/mutashabiha_data.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  group('groups', () {
    test('linked spans form one group', () {
      // Juz 1 links 2:3 (absolute 9) with 1162, 3161 and 3472.
      final ids = index.groupsOfAyah(9);
      expect(ids, hasLength(1));
      final g = index.byId(ids.single)!;
      expect(g.members.map((m) => m.first), containsAll([9, 1162, 3161, 3472]));
      for (final a in [1162, 3161, 3472]) {
        expect(index.groupsOfAyah(a), contains(g.id));
      }
    });

    test('ids are unique, members ordered, at least two each', () {
      expect(index.groups.length, greaterThan(300));
      expect(index.groups.map((g) => g.id).toSet().length, index.groups.length);
      for (final g in index.groups) {
        expect(g.members.length, greaterThanOrEqualTo(2));
        for (var i = 1; i < g.members.length; i++) {
          expect(
            g.members[i].first,
            greaterThanOrEqualTo(g.members[i - 1].first),
          );
        }
      }
    });

    test('multi-ayah spans and the context flag survive', () {
      final g = index.byId(index.groupsOfAyah(53).first)!;
      expect(g.members, contains(const AyahSpan([53, 54])));
      expect(g.context, isTrue);
    });

    test('a toy file', () {
      final i = MutashabihatIndex.fromJson({
        '1': [
          {
            'src': {'ayah': 5},
            'muts': [
              {'ayah': 50},
            ],
          },
          {
            'src': {'ayah': 50},
            'muts': [
              {'ayah': 500},
            ],
          },
          {
            'src': {'ayah': 7},
            'muts': <Object>[],
          },
        ],
      });
      expect(i.groups, hasLength(1));
      expect(i.groups.single.members.map((m) => m.first), [5, 50, 500]);
      expect(i.groups.single.id, 5 * 16);
      expect(i.groupsOfAyah(7), isEmpty);
    });
  });

  group('word diff', () {
    test('marks the words outside the common subsequence', () {
      final (a, b) = diffWords(
        ['وَمَا', 'ٱللَّهُ', 'بِغَٰفِلٍ', 'عَمَّا', 'تَعۡمَلُونَ'],
        ['وَمَا', 'ٱللَّهُ', 'بِغَٰفِلٍ', 'عَمَّا', 'يَعۡمَلُونَ'],
      );
      expect(a, [false, false, false, false, true]);
      expect(b, [false, false, false, false, true]);
    });

    test('vowel marks alone are no difference', () {
      expect(normalizeWord('بِغَٰفِلٍ'), normalizeWord('بغفل'));
      final (a, b) = diffWords(['قُلۡ', 'هُوَ'], ['قل', 'هو']);
      expect([...a, ...b], everyElement(isFalse));
    });

    test('insertions', () {
      final (a, b) = diffWords(['x', 'y', 'z'], ['x', 'q', 'y', 'z']);
      expect(a, [false, false, false]);
      expect(b, [false, true, false, false]);
      expect(commonPrefix(['x', 'y'], ['x', 'q']), 1);
    });
  });

  group('drills', () {
    final g = MutGroup(1, const [
      AyahSpan([10]),
      AyahSpan([20]),
      AyahSpan([30]),
    ]);
    final text = {
      10: ['a', 'b', 'c', 'd'],
      20: ['a', 'b', 'x', 'd'],
      30: ['a', 'b', 'y', 'z'],
    };
    final f = DrillFactory(words: (s) => text[s.first]!);

    test('kinds rotate with the round', () {
      expect(f.build(g, round: 0).kind, DrillKind.where);
      expect(f.build(g, round: 1).kind, DrillKind.difference);
      expect(f.build(g, round: 2).kind, DrillKind.complete);
      expect(f.build(g, round: 3).kind, DrillKind.where);
    });

    test('where: the shown span is among the options', () {
      final d = f.build(g, round: 0) as WhereDrill;
      expect(d.options, contains(d.shown));
      expect(d.options.toSet().length, d.options.length);
    });

    test('complete: shared start, distinct continuations', () {
      final d = f.build(g, round: 2) as CompleteDrill;
      expect(d.prefix, ['a', 'b']);
      expect(d.options.map((o) => o.$2.first).toSet(), {'c', 'x', 'y'});
      expect(d.options.map((o) => o.$1), contains(d.target));
    });

    test('identical spans fall back to another drill', () {
      final same = MutGroup(2, const [
        AyahSpan([1]),
        AyahSpan([2]),
      ]);
      final f2 = DrillFactory(words: (_) => ['a', 'b']);
      expect(f2.build(same, round: 1).kind, isNot(DrillKind.difference));
      expect(f2.build(same, round: 2).kind, isNot(DrillKind.complete));
    });

    test('real data: every group yields a drill', () {
      final real = DrillFactory(words: wordsOfSpan);
      for (final g in index.groups) {
        for (var r = 0; r < 3; r++) {
          final d = real.build(g, round: r);
          expect(d.group, g);
        }
      }
    });
  });
}
