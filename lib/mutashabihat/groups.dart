import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// One or more consecutive ayahs (absolute indexes) that read alike with
/// another span elsewhere.
@immutable
class AyahSpan {
  const AyahSpan(this.ayahs);

  final List<int> ayahs;
  int get first => ayahs.first;
  int get last => ayahs.last;

  @override
  bool operator ==(Object other) =>
      other is AyahSpan && listEquals(other.ayahs, ayahs);

  @override
  int get hashCode => Object.hashAll(ayahs);

  @override
  String toString() => 'AyahSpan($ayahs)';
}

/// A group of similar verses (PLAN 8.1): every span that the data links,
/// directly or through another span.
@immutable
class MutGroup {
  const MutGroup(this.id, this.members, {this.context = false});

  /// Stable while the data does not change: built from the first member.
  final int id;

  /// In mushaf order.
  final List<AyahSpan> members;

  /// The upstream data asks to show the start of the next ayah, because
  /// the difference is only there.
  final bool context;

  Iterable<int> get ayahs => members.expand((m) => m.ayahs);
}

/// All groups, normalized from the upstream `mutashabiha_data.json`
/// (per juz: a source span and the spans similar to it).
class MutashabihatIndex {
  MutashabihatIndex._(this.groups)
    : _byId = {for (final g in groups) g.id: g},
      _byAyah = _indexAyahs(groups);

  final List<MutGroup> groups;
  final Map<int, MutGroup> _byId;
  final Map<int, List<int>> _byAyah;

  static MutashabihatIndex? _cached;

  /// The index once [load] has run (null before).
  static MutashabihatIndex? get cached => _cached;

  static Future<MutashabihatIndex> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    final text = await rootBundle.loadString('assets/mutashabiha_data.json');
    return _cached = fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  @visibleForTesting
  static set cachedForTest(MutashabihatIndex? i) => _cached = i;

  MutGroup? byId(int id) => _byId[id];

  /// Groups an ayah belongs to (usually one).
  List<int> groupsOfAyah(int ayah) => _byAyah[ayah] ?? const [];

  static Map<int, List<int>> _indexAyahs(List<MutGroup> groups) {
    final m = <int, List<int>>{};
    for (final g in groups) {
      for (final a in g.ayahs) {
        (m[a] ??= []).add(g.id);
      }
    }
    return m;
  }

  /// Joins linked spans with union-find; pure, for tests.
  static MutashabihatIndex fromJson(Map<String, dynamic> json) {
    final parent = <AyahSpan, AyahSpan>{};
    final context = <AyahSpan>{};

    AyahSpan find(AyahSpan s) {
      var r = s;
      while (parent[r] != r) {
        r = parent[r]!;
      }
      // Path compression.
      var x = s;
      while (parent[x] != r) {
        final next = parent[x]!;
        parent[x] = r;
        x = next;
      }
      return r;
    }

    void add(AyahSpan s) => parent.putIfAbsent(s, () => s);
    void union(AyahSpan a, AyahSpan b) {
      final ra = find(a), rb = find(b);
      if (ra != rb) parent[rb] = ra;
    }

    AyahSpan? span(Object? j) {
      final a = (j as Map?)?['ayah'];
      if (a is int) return AyahSpan([a]);
      if (a is List && a.isNotEmpty) return AyahSpan(a.cast<int>());
      return null;
    }

    for (final juz in json.values) {
      for (final e in (juz as List?) ?? const []) {
        if (e is! Map) continue;
        final src = span(e['src']);
        if (src == null) continue;
        add(src);
        final ctx = (e['ctx'] as int? ?? 0) != 0;
        if (ctx) context.add(src);
        for (final m in (e['muts'] as List?) ?? const []) {
          final s = span(m);
          if (s == null) continue;
          add(s);
          if (ctx) context.add(s);
          union(src, s);
        }
      }
    }

    final byRoot = <AyahSpan, List<AyahSpan>>{};
    for (final s in parent.keys) {
      (byRoot[find(s)] ??= []).add(s);
    }
    int compare(AyahSpan a, AyahSpan b) =>
        a.first != b.first ? a.first - b.first : a.last - b.last;
    final groups = [
      for (final members in byRoot.values)
        if (members.length >= 2)
          () {
            members.sort(compare);
            final f = members.first;
            return MutGroup(
              f.first * 16 + (f.last - f.first).clamp(0, 15),
              List.unmodifiable(members),
              context: members.any(context.contains),
            );
          }(),
    ]..sort((a, b) => compare(a.members.first, b.members.first));
    return MutashabihatIndex._(groups);
  }
}
