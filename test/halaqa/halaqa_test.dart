import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_file.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/halaqa/halaqa.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';

final _now = DateTime(2026, 10, 11, 8, 30);

void main() {
  final store = HifzStore.instance;
  final halaqa = Halaqa.instance;

  setUp(() async {
    halaqa.reset();
    ReviewStore.instance.reset();
    await store.openInMemory();
    await halaqa.load(now: _now);
  });

  tearDown(() async {
    halaqa.reset();
    await store.close();
  });

  test('students have their own pages, values, marks and reviews', () async {
    final ali = await halaqa.add(' Ali ', now: _now);
    expect(ali.name, 'Ali');
    expect(ali.id, isNot(store.profileId));
    await ali.setMemorized([3, 1, 1]);
    await ali.setDailyMinutes(45);
    await ali.store.addMistake(10, 2, MistakeType.forgot, _now);
    await ali.reviews.ratePage(1, ReviewRating.good, mistakes: 0, now: _now);

    // The owner sees none of it.
    expect(await store.memorizedPages(), isEmpty);
    expect(await store.allMistakes(), isEmpty);
    expect(await store.reviewLogs(), isEmpty);
    expect(await store.readValue(Student.dailyMinutesKey), isNull);

    halaqa.reset();
    await halaqa.load(now: _now);
    final again = halaqa.students.single;
    expect(again.memorized, [1, 3]);
    expect(again.dailyMinutes, 45);
    expect(again.reviews.totalReviewed, 1);
    final m = (await again.store.allMistakes()).single;
    expect(m.source, MistakeSource.teacher);
    expect(again.model.typeOf(10, 2), MistakeType.forgot);
  });

  test('archive hides a student, unarchive brings them back', () async {
    final ali = await halaqa.add('Ali', now: _now);
    await halaqa.archive(ali, now: _now);
    expect(halaqa.students, isEmpty);
    expect(halaqa.archived.single.name, 'Ali');
    await halaqa.unarchive(halaqa.archived.single.id, now: _now);
    expect(halaqa.students.single.name, 'Ali');
  });

  test('export → import on another phone → back merges by identity', () async {
    // Teacher's phone.
    final ali = await halaqa.add('Ali', now: _now);
    await ali.setMemorized([0, 1]);
    await ali.reviews.ratePage(0, ReviewRating.good, mistakes: 0, now: _now);
    final file = await halaqa.exportStudent(ali, now: _now);
    final teacherDb = HifzFile.decode(file) as HifzContents;
    expect(teacherDb.isProfile, isTrue);

    // A second phone (fresh database) adds Ali as a new student.
    halaqa.reset();
    await store.openInMemory();
    await halaqa.load(now: _now);
    expect(await halaqa.targetFor(teacherDb), isA<NewProfile>());
    final copy = await halaqa.importAsNew(teacherDb, now: _now);
    expect(copy.memorized, [0, 1]);
    expect(copy.reviews.totalReviewed, 1);
    // A later review there.
    final later = _now.add(const Duration(days: 3));
    await copy.reviews.ratePage(1, ReviewRating.hard, mistakes: 1, now: later);
    await copy.store.addMistake(5, 0, MistakeType.hesitation, later);
    final back =
        HifzFile.decode(await halaqa.exportStudent(copy, now: later))
            as HifzContents;

    // Importing the same file again finds the same student.
    final target = await halaqa.targetFor(back);
    expect(target, isA<MergeIntoStudent>());
    await halaqa.mergeIntoStudent(
      (target as MergeIntoStudent).student,
      back,
      now: later,
    );
    expect(halaqa.students, hasLength(1));
    final merged = halaqa.students.single;
    expect(merged.reviews.totalReviewed, 2);
    expect((await merged.store.allMistakes()), hasLength(1));
    // Merging the same file twice adds nothing.
    await halaqa.mergeIntoStudent(merged, back, now: later);
    expect(merged.reviews.totalReviewed, 2);
  });

  test('a student merged into the owner is found again next time', () async {
    final ali = await halaqa.add('Ali', now: _now);
    await ali.setMemorized([5]);
    await ali.reviews.ratePage(5, ReviewRating.easy, mistakes: 0, now: _now);
    final file =
        HifzFile.decode(await halaqa.exportStudent(ali, now: _now))
            as HifzContents;
    await halaqa.delete(ali.id, now: _now);
    expect(await halaqa.targetFor(file), isA<NewProfile>());
    await halaqa.mergeIntoSelf(file);
    expect(await store.memorizedPages(), [5]);
    expect(await store.reviewLogs(), hasLength(1));
    expect(await halaqa.targetFor(file), isA<MergeIntoSelf>());
  });

  test('the owner exports themself for a teacher', () async {
    await store.setMemorizedPages([2]);
    final file =
        HifzFile.decode(await halaqa.exportSelf(now: _now)) as HifzContents;
    final p = Halaqa.profileOf(file)!;
    expect(p['uid'], isNotNull);
    expect((p['memorizedUnits'] as List).single['pageNumber'], 3);
    expect(
      (p['profileValues'] as List).any((v) => v['key'] == 'dailyMinutes'),
      isTrue,
    );
  });
}
