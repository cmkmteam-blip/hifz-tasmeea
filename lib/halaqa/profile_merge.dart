import 'dart:convert';

/// Merges two copies of one profile as written in a `.hifz` file
/// (PLAN 10.4): the newest state wins, logs are unioned.
///
/// Both sides are profile maps from `HifzFile.export` (`memorizedUnits`,
/// `reviewLogs`, `mistakes`, `weakAyahs`, `mutashabihatProgress`,
/// `bookmarks`, `profileValues`). The result keeps [local]'s profile fields
/// (the name the teacher gave, archive state) and has no row ids.
///
/// - Pages, weak ayahs and similar-verse groups: the copy reviewed last
///   wins (a page's last review or the day it was learned; a card's last
///   review). On a tie the local copy stays.
/// - Review logs: the union; the same review (page, time, mode) once.
/// - Mistakes: the union; the same mistake (place, type, time) once, and
///   resolved if either copy resolved it.
/// - Bookmarks: the union.
/// - Values: the newest write wins, except the days whose review was
///   finished ([unionKeys]), which are unioned.
abstract final class ProfileMerge {
  static Map<String, dynamic> merge(
    Map<String, dynamic> local,
    Map<String, dynamic> remote, {
    Set<String> unionKeys = const {},
  }) {
    return {
      for (final e in local.entries)
        if (e.value is! List) e.key: e.value,
      'memorizedUnits': _byKey(
        _rows(local, 'memorizedUnits'),
        _rows(remote, 'memorizedUnits'),
        key: (r) => r['pageNumber'],
        newer: (a, b) => _cmp(_unitTime(a), _unitTime(b)) < 0,
      ),
      'reviewLogs': _union(
        _rows(local, 'reviewLogs'),
        _rows(remote, 'reviewLogs'),
        key: (r) => (r['unitPage'], _time(r['reviewedAt']), r['mode']),
      ),
      'mistakes': _mistakes(
        _rows(local, 'mistakes'),
        _rows(remote, 'mistakes'),
      ),
      'weakAyahs': _byKey(
        _rows(local, 'weakAyahs'),
        _rows(remote, 'weakAyahs'),
        key: (r) => (r['surah'], r['ayah']),
        newer: (a, b) => _cmp(_cardTime(a), _cardTime(b)) < 0,
      ),
      'mutashabihatProgress': _byKey(
        _rows(local, 'mutashabihatProgress'),
        _rows(remote, 'mutashabihatProgress'),
        key: (r) => r['groupId'],
        newer: (a, b) => _cmp(_cardTime(a), _cardTime(b)) < 0,
      ),
      'bookmarks': _union(
        _rows(local, 'bookmarks'),
        _rows(remote, 'bookmarks'),
        key: (r) => r['pageNumber'],
      ),
      'profileValues': _values(
        _rows(local, 'profileValues'),
        _rows(remote, 'profileValues'),
        unionKeys,
      ),
    };
  }

  static List<Map<String, dynamic>> _rows(Map<String, dynamic> p, String k) => [
    for (final r in (p[k] as List?) ?? const [])
      {...(r as Map).cast<String, dynamic>()}..remove('id'),
  ];

  static DateTime? _time(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;

  /// Null is older than any time.
  static int _cmp(DateTime? a, DateTime? b) {
    if (a == null) return b == null ? 0 : -1;
    if (b == null) return 1;
    return a.compareTo(b);
  }

  static DateTime? _latest(DateTime? a, DateTime? b) => _cmp(a, b) >= 0 ? a : b;

  static DateTime? _unitTime(Map<String, dynamic> r) =>
      _latest(_time(r['lastReviewAt']), _time(r['addedAt']));

  static DateTime? _cardTime(Map<String, dynamic> r) {
    final s = r['fsrsState'];
    if (s is! String) return null;
    try {
      return _time((jsonDecode(s) as Map)['lastReview']);
    } catch (_) {
      return null;
    }
  }

  /// Local rows, replaced by remote ones that are [newer], plus remote
  /// rows the local side lacks.
  static List<Map<String, dynamic>> _byKey(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote, {
    required Object? Function(Map<String, dynamic>) key,
    required bool Function(Map<String, dynamic> a, Map<String, dynamic> b)
    newer,
  }) {
    final out = {for (final r in local) key(r): r};
    for (final r in remote) {
      final k = key(r);
      final mine = out[k];
      if (mine == null || newer(mine, r)) out[k] = r;
    }
    return out.values.toList();
  }

  static List<Map<String, dynamic>> _union(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote, {
    required Object? Function(Map<String, dynamic>) key,
  }) {
    final out = {for (final r in local) key(r): r};
    for (final r in remote) {
      out.putIfAbsent(key(r), () => r);
    }
    return out.values.toList();
  }

  static List<Map<String, dynamic>> _mistakes(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
  ) {
    Object key(Map<String, dynamic> r) => (
      r['surah'],
      r['ayah'],
      r['wordIndex'],
      r['type'],
      _time(r['createdAt']),
    );
    final out = {for (final r in local) key(r): r};
    for (final r in remote) {
      final k = key(r);
      final mine = out[k];
      if (mine == null) {
        out[k] = r;
        continue;
      }
      final a = _time(mine['resolvedAt']);
      final b = _time(r['resolvedAt']);
      // Resolved on either phone; the first resolution counts.
      if (a == null && b != null || a != null && b != null && b.isBefore(a)) {
        out[k] = {...mine, 'resolvedAt': r['resolvedAt']};
      }
    }
    return out.values.toList();
  }

  static List<Map<String, dynamic>> _values(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
    Set<String> unionKeys,
  ) {
    final out = {for (final r in local) r['key'] as String: r};
    for (final r in remote) {
      final k = r['key'] as String;
      final mine = out[k];
      if (mine == null) {
        out[k] = r;
      } else if (unionKeys.contains(k)) {
        out[k] = {
          ...mine,
          'value': jsonEncode(
            {
                ...?(_decode(mine['value']) as List?),
                ...?(_decode(r['value']) as List?),
              }.toList()
              ..sort((a, b) => '$a'.compareTo('$b')),
          ),
          'updatedAt':
              _cmp(_time(mine['updatedAt']), _time(r['updatedAt'])) >= 0
                  ? mine['updatedAt']
                  : r['updatedAt'],
        };
      } else if (_cmp(_time(mine['updatedAt']), _time(r['updatedAt'])) < 0) {
        out[k] = r;
      }
    }
    return out.values.toList();
  }

  static Object? _decode(Object? v) {
    if (v is! String) return null;
    try {
      return jsonDecode(v);
    } catch (_) {
      return null;
    }
  }
}
