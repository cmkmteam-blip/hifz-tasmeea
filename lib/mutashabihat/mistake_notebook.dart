import 'package:flutter/foundation.dart';

import '../data/hifz_store.dart';

/// One mistake the user logged in a similar-verse group (PLAN 11d.1): the
/// ayah they got wrong, when, and an optional note on what happened.
@immutable
class MistakeEntry {
  const MistakeEntry({
    required this.at,
    required this.groupId,
    required this.ayah,
    this.note = '',
    this.word,
  });

  final DateTime at;

  /// The similar-verse group ([MutGroup.id]).
  final int groupId;

  /// Absolute ayah index (0..6235) where the mistake happened.
  final int ayah;

  /// Free text from the user; may be empty.
  final String note;

  /// The wrong word: its 0-based index in the ayah, or null when not said.
  final int? word;

  Map<String, Object?> toJson() => {
    'at': at.toIso8601String(),
    'g': groupId,
    'a': ayah,
    'n': note,
    if (word != null) 'w': word,
  };

  /// Null for anything malformed, so one bad row never hides the rest.
  static MistakeEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final at = DateTime.tryParse(raw['at'] as String? ?? '');
    final g = raw['g'];
    final a = raw['a'];
    if (at == null || g is! int || a is! int) return null;
    final w = raw['w'];
    return MistakeEntry(
      at: at,
      groupId: g,
      ayah: a,
      note: raw['n'] as String? ?? '',
      word: w is int ? w : null,
    );
  }
}

/// The notebook: every logged mistake, oldest first. Pure; storage is
/// [MistakeNotebookStore].
@immutable
class MistakeNotebook {
  const MistakeNotebook([this.entries = const [], this.groupNotes = const {}]);

  final List<MistakeEntry> entries;

  /// One free-text note per similar-verse group (keyed by group id).
  final Map<int, String> groupNotes;

  /// A new notebook with [entry] added at the end.
  MistakeNotebook add(MistakeEntry entry) =>
      MistakeNotebook([...entries, entry], groupNotes);

  /// The note for [groupId]; empty when there is none.
  String noteFor(int groupId) => groupNotes[groupId] ?? '';

  /// A new notebook with the note of [groupId] set (empty text clears it).
  MistakeNotebook withGroupNote(int groupId, String text) {
    final next = {...groupNotes};
    final t = text.trim();
    if (t.isEmpty) {
      next.remove(groupId);
    } else {
      next[groupId] = t;
    }
    return MistakeNotebook(entries, next);
  }

  /// Mistakes in one group, newest first.
  List<MistakeEntry> forGroup(int groupId) => [
    for (final e in entries.reversed)
      if (e.groupId == groupId) e,
  ];

  /// Ayahs with the most mistakes, most first; ties in mushaf order. Only
  /// ayahs with at least [minCount] mistakes are listed, so one slip is not
  /// reported as a pattern.
  List<(int ayah, int count)> repeatOffenders({int minCount = 2, int top = 5}) {
    final counts = <int, int>{};
    for (final e in entries) {
      counts[e.ayah] = (counts[e.ayah] ?? 0) + 1;
    }
    final list = [
      for (final MapEntry(:key, :value) in counts.entries)
        if (value >= minCount) (key, value),
    ]..sort((a, b) {
      final c = b.$2.compareTo(a.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return list.take(top).toList();
  }

  Map<String, Object?> toJson() => {
    'entries': [for (final e in entries) e.toJson()],
    'notes': {for (final e in groupNotes.entries) '${e.key}': e.value},
  };

  /// Reads a stored value. Older books are a plain list of entries; anything
  /// unreadable gives an empty book.
  static MistakeNotebook fromJson(Object? raw) {
    if (raw is List) return MistakeNotebook(_entries(raw));
    if (raw is! Map) return const MistakeNotebook();
    final notes = <int, String>{};
    final rawNotes = raw['notes'];
    if (rawNotes is Map) {
      for (final e in rawNotes.entries) {
        final g = int.tryParse('${e.key}');
        if (g != null && e.value is String && (e.value as String).isNotEmpty) {
          notes[g] = e.value as String;
        }
      }
    }
    return MistakeNotebook(_entries(raw['entries']), notes);
  }

  static List<MistakeEntry> _entries(Object? raw) => [
    if (raw is List)
      for (final row in raw)
        if (MistakeEntry.fromJson(row) case final e?) e,
  ];
}

/// Saves the notebook through [HifzStore]'s key-value table (no schema
/// change, so existing user data is untouched).
abstract final class MistakeNotebookStore {
  static const key = '${HifzStore.internalKeyPrefix}mistakeNotebook';

  static Future<MistakeNotebook> load(HifzStore store) async =>
      MistakeNotebook.fromJson(await store.readValue(key));

  static Future<void> save(HifzStore store, MistakeNotebook book) =>
      store.writeValue(key, book.toJson());
}
