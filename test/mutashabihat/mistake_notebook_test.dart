import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/mutashabihat/mistake_notebook.dart';

void main() {
  final t1 = DateTime(2026, 10, 10, 8);
  final t2 = DateTime(2026, 10, 11, 8);
  final t3 = DateTime(2026, 10, 12, 8);

  MistakeEntry e(DateTime at, int group, int ayah, [String note = '']) =>
      MistakeEntry(at: at, groupId: group, ayah: ayah, note: note);

  test('add keeps the old notebook unchanged', () {
    const book = MistakeNotebook();
    final next = book.add(e(t1, 7, 100));
    expect(book.entries, isEmpty);
    expect(next.entries.length, 1);
  });

  test('forGroup lists one group, newest first', () {
    final book = MistakeNotebook([
      e(t1, 7, 100),
      e(t2, 9, 200),
      e(t3, 7, 101, 'swapped the word'),
    ]);
    final g7 = book.forGroup(7);
    expect(g7.map((x) => x.at), [t3, t1]);
    expect(g7.first.note, 'swapped the word');
    expect(book.forGroup(42), isEmpty);
  });

  test('repeat offenders: most mistakes first, single slips hidden', () {
    final book = MistakeNotebook([
      e(t1, 7, 100),
      e(t2, 7, 100),
      e(t3, 7, 100),
      e(t1, 7, 50),
      e(t2, 7, 50),
      e(t3, 7, 300), // one slip only
    ]);
    expect(book.repeatOffenders(), [(100, 3), (50, 2)]);
    expect(book.repeatOffenders(minCount: 1, top: 2), [(100, 3), (50, 2)]);
  });

  test('ties are listed in mushaf order', () {
    final book = MistakeNotebook([
      e(t1, 7, 90),
      e(t2, 7, 90),
      e(t1, 7, 10),
      e(t2, 7, 10),
    ]);
    expect(book.repeatOffenders(), [(10, 2), (90, 2)]);
  });

  test('JSON round trip keeps every field', () {
    final book = MistakeNotebook([e(t1, 7, 100, 'a note'), e(t2, 9, 2)]);
    final back = MistakeNotebook.fromJson(book.toJson());
    expect(back.entries.length, 2);
    expect(back.entries.first.at, t1);
    expect(back.entries.first.groupId, 7);
    expect(back.entries.first.ayah, 100);
    expect(back.entries.first.note, 'a note');
    expect(back.entries.last.note, '');
  });

  test('a malformed row is skipped, the rest are kept', () {
    final back = MistakeNotebook.fromJson([
      {'at': 'not a date', 'g': 7, 'a': 100, 'n': ''},
      {'at': t1.toIso8601String(), 'g': 'seven', 'a': 100},
      'garbage',
      {'at': t2.toIso8601String(), 'g': 9, 'a': 2},
    ]);
    expect(back.entries.length, 1);
    expect(back.entries.single.groupId, 9);
  });

  test('a stored value that is not a list gives an empty notebook', () {
    expect(MistakeNotebook.fromJson(null).entries, isEmpty);
    expect(MistakeNotebook.fromJson('oops').entries, isEmpty);
  });

  test('the wrong word and the group note survive a save', () {
    final book = MistakeNotebook([
      MistakeEntry(at: t1, groupId: 7, ayah: 100, word: 3),
    ]).withGroupNote(7, '  confuses the two endings  ');
    final back = MistakeNotebook.fromJson(book.toJson());
    expect(back.entries.single.word, 3);
    expect(back.noteFor(7), 'confuses the two endings');
    expect(back.withGroupNote(7, '  ').noteFor(7), '');
  });

  test('older books (a plain list) still load', () {
    final old = [
      {'at': t1.toIso8601String(), 'g': 7, 'a': 100, 'n': ''},
    ];
    final book = MistakeNotebook.fromJson(old);
    expect(book.entries.length, 1);
    expect(book.entries.single.word, isNull);
    expect(book.groupNotes, isEmpty);
  });
}
