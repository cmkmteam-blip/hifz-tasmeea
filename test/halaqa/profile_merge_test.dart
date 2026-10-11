import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/halaqa/profile_merge.dart';

String _card(String lastReview) => jsonEncode({'lastReview': lastReview});

void main() {
  final local = <String, dynamic>{
    'id': 2,
    'name': 'Ali',
    'uid': 'a',
    'memorizedUnits': [
      {
        'pageNumber': 1,
        'status': 'memorized',
        'lastReviewAt': '2026-10-01T08:00:00.000',
      },
      {
        'pageNumber': 2,
        'status': 'memorized',
        'lastReviewAt': '2026-10-09T08:00:00.000',
      },
      {'pageNumber': 3, 'status': 'memorized', 'lastReviewAt': null},
    ],
    'reviewLogs': [
      {
        'id': 1,
        'unitPage': 1,
        'reviewedAt': '2026-10-01T08:00:00.000',
        'mode': 'hide',
      },
    ],
    'mistakes': [
      {
        'id': 1,
        'surah': 2,
        'ayah': 5,
        'wordIndex': 1,
        'type': 'forgot',
        'createdAt': '2026-10-01T08:00:00.000',
        'resolvedAt': null,
      },
      {
        'id': 2,
        'surah': 2,
        'ayah': 6,
        'wordIndex': 0,
        'type': 'forgot',
        'createdAt': '2026-10-02T08:00:00.000',
        'resolvedAt': '2026-10-05T08:00:00.000',
      },
    ],
    'weakAyahs': [
      {'surah': 2, 'ayah': 5, 'fsrsState': _card('2026-10-03T08:00:00.000Z')},
    ],
    'mutashabihatProgress': [
      {'groupId': 7, 'fsrsState': _card('2026-10-08T08:00:00.000Z')},
    ],
    'bookmarks': [
      {'pageNumber': 9, 'createdAt': '2026-09-01T08:00:00.000'},
    ],
    'profileValues': [
      {
        'key': 'dailyMinutes',
        'value': '20',
        'updatedAt': '2026-10-01T08:00:00.000',
      },
      {
        'key': 'note',
        'value': '"local"',
        'updatedAt': '2026-10-09T08:00:00.000',
      },
      {
        'key': '_completedDays',
        'value': '["2026-10-01"]',
        'updatedAt': '2026-10-01T08:00:00.000',
      },
    ],
  };
  final remote = <String, dynamic>{
    'id': 1,
    'name': 'Ali (phone)',
    'uid': 'a',
    'memorizedUnits': [
      // Reviewed later on the student's phone: wins.
      {
        'pageNumber': 1,
        'status': 'memorized',
        'lastReviewAt': '2026-10-05T08:00:00.000',
      },
      // Older than local: loses.
      {
        'pageNumber': 2,
        'status': 'removed',
        'lastReviewAt': '2026-10-02T08:00:00.000',
      },
      // Learned there: added.
      {
        'pageNumber': 4,
        'status': 'memorized',
        'addedAt': '2026-10-06T08:00:00.000',
      },
    ],
    'reviewLogs': [
      {
        'id': 1,
        'unitPage': 1,
        'reviewedAt': '2026-10-01T08:00:00.000',
        'mode': 'hide',
      },
      {
        'id': 2,
        'unitPage': 1,
        'reviewedAt': '2026-10-05T08:00:00.000',
        'mode': 'hide',
      },
    ],
    'mistakes': [
      {
        'id': 9,
        'surah': 2,
        'ayah': 5,
        'wordIndex': 1,
        'type': 'forgot',
        'createdAt': '2026-10-01T08:00:00.000',
        'resolvedAt': '2026-10-06T08:00:00.000',
      },
      {
        'id': 10,
        'surah': 2,
        'ayah': 6,
        'wordIndex': 0,
        'type': 'forgot',
        'createdAt': '2026-10-02T08:00:00.000',
        'resolvedAt': '2026-10-07T08:00:00.000',
      },
      {
        'id': 11,
        'surah': 3,
        'ayah': 1,
        'wordIndex': null,
        'type': 'mutashabih',
        'createdAt': '2026-10-04T08:00:00.000',
        'resolvedAt': null,
      },
    ],
    'weakAyahs': [
      {'surah': 2, 'ayah': 5, 'fsrsState': _card('2026-10-06T08:00:00.000Z')},
    ],
    'mutashabihatProgress': [
      {'groupId': 7, 'fsrsState': _card('2026-10-01T08:00:00.000Z')},
      {'groupId': 8, 'fsrsState': null},
    ],
    'bookmarks': [
      {'pageNumber': 9, 'createdAt': '2026-09-05T08:00:00.000'},
      {'pageNumber': 10, 'createdAt': '2026-09-05T08:00:00.000'},
    ],
    'profileValues': [
      {
        'key': 'dailyMinutes',
        'value': '30',
        'updatedAt': '2026-10-04T08:00:00.000',
      },
      {
        'key': 'note',
        'value': '"remote"',
        'updatedAt': '2026-10-02T08:00:00.000',
      },
      {
        'key': '_completedDays',
        'value': '["2026-10-03","2026-10-01"]',
        'updatedAt': '2026-10-03T08:00:00.000',
      },
    ],
  };

  final merged = ProfileMerge.merge(
    local,
    remote,
    unionKeys: const {'_completedDays'},
  );

  List<Map> rows(String k) => (merged[k] as List).cast<Map>();
  Map? row(String k, bool Function(Map) test) {
    for (final r in rows(k)) {
      if (test(r)) return r;
    }
    return null;
  }

  test('keeps the local profile fields', () {
    expect(merged['id'], 2);
    expect(merged['name'], 'Ali');
  });

  test('pages: the copy reviewed last wins, new pages are added', () {
    expect(rows('memorizedUnits'), hasLength(4));
    expect(
      row('memorizedUnits', (r) => r['pageNumber'] == 1)!['lastReviewAt'],
      '2026-10-05T08:00:00.000',
    );
    expect(
      row('memorizedUnits', (r) => r['pageNumber'] == 2)!['status'],
      'memorized',
    );
    expect(row('memorizedUnits', (r) => r['pageNumber'] == 4), isNotNull);
  });

  test('review logs are unioned without duplicates or ids', () {
    expect(rows('reviewLogs'), hasLength(2));
    expect(rows('reviewLogs').every((r) => !r.containsKey('id')), isTrue);
  });

  test('mistakes: unioned, resolved on either side, first resolution', () {
    expect(rows('mistakes'), hasLength(3));
    expect(
      row('mistakes', (r) => r['ayah'] == 5)!['resolvedAt'],
      '2026-10-06T08:00:00.000',
    );
    expect(
      row('mistakes', (r) => r['ayah'] == 6)!['resolvedAt'],
      '2026-10-05T08:00:00.000',
    );
  });

  test('cards: the last review wins', () {
    expect(
      row('weakAyahs', (r) => r['ayah'] == 5)!['fsrsState'],
      _card('2026-10-06T08:00:00.000Z'),
    );
    expect(
      row('mutashabihatProgress', (r) => r['groupId'] == 7)!['fsrsState'],
      _card('2026-10-08T08:00:00.000Z'),
    );
    expect(rows('mutashabihatProgress'), hasLength(2));
  });

  test('bookmarks are unioned', () {
    expect(rows('bookmarks').map((r) => r['pageNumber']).toSet(), {9, 10});
  });

  test('values: newest write wins, finished days are unioned', () {
    expect(
      row('profileValues', (r) => r['key'] == 'dailyMinutes')!['value'],
      '30',
    );
    expect(
      row('profileValues', (r) => r['key'] == 'note')!['value'],
      '"local"',
    );
    expect(
      jsonDecode(
        row('profileValues', (r) => r['key'] == '_completedDays')!['value'],
      ),
      ['2026-10-01', '2026-10-03'],
    );
  });

  test('merging twice changes nothing more', () {
    final again = ProfileMerge.merge(
      merged,
      remote,
      unionKeys: const {'_completedDays'},
    );
    for (final k in ['memorizedUnits', 'reviewLogs', 'mistakes', 'bookmarks']) {
      expect((again[k] as List).length, (merged[k] as List).length, reason: k);
    }
  });
}
