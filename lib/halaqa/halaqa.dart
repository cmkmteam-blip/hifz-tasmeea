import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/database.dart' show AppDatabase, Profile;
import '../data/hifz_file.dart';
import '../data/hifz_store.dart';
import '../models/ayat.dart';
import '../models/settings.dart';
import '../review/review_store.dart';
import 'profile_merge.dart';

/// One student of the halaqa (PLAN 10.2): their own profile in the same
/// database, with their own pages, schedule, mistakes and statistics.
class Student extends ChangeNotifier {
  Student(this.profile) : store = HifzStore.instance.scoped(profile.id) {
    reviews = ReviewStore.forStore(store);
    model = ParaAyatModel(store: store);
  }

  Profile profile;
  final HifzStore store;
  late final ReviewStore reviews;

  /// The student's marked words, drawn in the mushaf while they recite.
  late final ParaAyatModel model;

  int get id => profile.id;
  String get name => profile.name;

  List<int> _memorized = const [];
  int _dailyMinutes = 20;
  String _note = '';

  /// 0-based pages the student has memorized.
  List<int> get memorized => _memorized;
  int get dailyMinutes => _dailyMinutes;

  /// The teacher's note, printed on the weekly report.
  String get note => _note;

  static const dailyMinutesKey = 'dailyMinutes';
  static const noteKey = 'note';

  Future<void> load({required DateTime now}) async {
    _memorized = List.unmodifiable(await store.memorizedPages());
    _dailyMinutes = (await store.readValue(dailyMinutesKey) as int?) ?? 20;
    _note = (await store.readValue(noteKey) as String?) ?? '';
    await model.load();
    await reviews.load(now: now);
    notifyListeners();
  }

  Future<void> setMemorized(List<int> pages) async {
    _memorized = List.unmodifiable({...pages}.toList()..sort());
    await store.setMemorizedPages(_memorized);
    notifyListeners();
  }

  Future<void> setDailyMinutes(int minutes) async {
    _dailyMinutes = minutes.clamp(5, 120);
    await store.writeValue(dailyMinutesKey, _dailyMinutes);
    notifyListeners();
  }

  Future<void> setNote(String note) async {
    _note = note.trim();
    await store.writeValue(noteKey, _note);
    notifyListeners();
  }

  TodaySession today(DateTime now) => reviews.today(
    now: now,
    memorized: _memorized,
    dailyMinutes: _dailyMinutes,
  );

  @override
  void dispose() {
    model.dispose();
    reviews.dispose();
    super.dispose();
  }
}

/// Where an imported profile file goes.
sealed class ImportTarget {
  const ImportTarget();
}

/// A student already on this phone (same identity).
class MergeIntoStudent extends ImportTarget {
  const MergeIntoStudent(this.student);
  final Student student;
}

/// The device owner's own record (the file was made from it, or the owner
/// merged a copy into it before).
class MergeIntoSelf extends ImportTarget {
  const MergeIntoSelf();
}

/// Nobody here yet: the user chooses.
class NewProfile extends ImportTarget {
  const NewProfile();
}

/// The halaqa (teacher mode, PLAN 10): students, file exchange.
class Halaqa extends ChangeNotifier {
  Halaqa._();
  static final Halaqa instance = Halaqa._();

  /// Other profiles' identities merged into a profile, so their next file
  /// finds it again. A profile value for students; a setting for the owner.
  static const aliasesKey = '${HifzStore.internalKeyPrefix}aliases';

  final List<Student> _students = [];
  List<Student> get students => List.unmodifiable(_students);
  List<Profile> _archived = const [];
  List<Profile> get archived => _archived;
  bool _loaded = false;
  bool get loaded => _loaded;

  HifzStore get _root => HifzStore.instance;

  Student? byId(int id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<void> load({required DateTime now}) async {
    for (final s in _students) {
      s.dispose();
    }
    _students.clear();
    for (final p in await _root.students()) {
      final s = Student(p);
      await s.load(now: now);
      _students.add(s);
    }
    _archived = await _root.students(archived: true);
    _loaded = true;
    notifyListeners();
  }

  Future<Student> add(String name, {required DateTime now}) async {
    final id = await _root.addStudent(name.trim(), now);
    final s = Student((await _root.profile(id))!);
    await s.load(now: now);
    _students.add(s);
    notifyListeners();
    return s;
  }

  Future<void> rename(Student s, String name) async {
    await _root.renameProfile(s.id, name.trim());
    s.profile = s.profile.copyWith(name: name.trim());
    s.notifyListeners();
    notifyListeners();
  }

  Future<void> archive(Student s, {required DateTime now}) async {
    await _root.archiveProfile(s.id, now);
    _students.remove(s);
    s.dispose();
    _archived = await _root.students(archived: true);
    notifyListeners();
  }

  Future<void> unarchive(int id, {required DateTime now}) async {
    await _root.archiveProfile(id, null);
    await load(now: now);
  }

  Future<void> delete(int id, {required DateTime now}) async {
    await _root.deleteProfile(id);
    await load(now: now);
  }

  // --- Files (PLAN 10.4) ---

  /// One student as a `.hifz` profile file.
  Future<List<int>> exportStudent(Student s, {required DateTime now}) async {
    final p = await HifzFile.exportProfile(_root, s.id);
    return HifzFile.encode(_profileFile([p!], now));
  }

  /// The owner's own record as a profile file, for their teacher.
  Future<List<int>> exportSelf({required DateTime now}) async {
    await Settings.instance.save();
    final p = (await HifzFile.exportProfile(_root, _root.profileId))!;
    final completed = await _root.readValue(ReviewStore.completedKey);
    final iso = now.toIso8601String();
    p['profileValues'] = [
      {
        'key': Student.dailyMinutesKey,
        'value': '${Settings.instance.dailyMinutes}',
        'updatedAt': iso,
      },
      if (completed != null)
        {
          'key': ReviewStore.completedKey,
          'value': jsonEncode(completed),
          'updatedAt': iso,
        },
    ];
    return HifzFile.encode(_profileFile([p], now));
  }

  static Map<String, dynamic> _profileFile(
    List<Map<String, dynamic>> profiles,
    DateTime now,
  ) => {
    'format': HifzFile.format,
    'schemaVersion': AppDatabase.version,
    'scope': HifzFile.scopeProfile,
    'exportedAt': now.toIso8601String(),
    'profiles': profiles,
  };

  /// The profile in a profile file (the first one).
  static Map<String, dynamic>? profileOf(HifzContents c) {
    final list = c.json['profiles'];
    if (list is! List || list.isEmpty || list.first is! Map) return null;
    return (list.first as Map).cast<String, dynamic>();
  }

  /// Where [c] would go: a student with the same identity, the owner, or
  /// a new profile.
  Future<ImportTarget> targetFor(HifzContents c) async {
    final uid = profileOf(c)?['uid'];
    if (uid is! String) return const NewProfile();
    final owner = await _root.profile(_root.profileId);
    final ownerAliases =
        ((await _root.readValue(aliasesKey) as List?) ?? const [])
            .cast<String>();
    if (owner?.uid == uid || ownerAliases.contains(uid)) {
      return const MergeIntoSelf();
    }
    for (final s in _students) {
      final aliases =
          ((await s.store.readValue(aliasesKey) as List?) ?? const [])
              .cast<String>();
      if (s.profile.uid == uid || aliases.contains(uid)) {
        return MergeIntoStudent(s);
      }
    }
    // An archived student comes back when their file is imported.
    for (final p in _archived) {
      if (p.uid == uid) {
        await _root.archiveProfile(p.id, null);
        await load(now: DateTime.now());
        return MergeIntoStudent(byId(p.id)!);
      }
    }
    return const NewProfile();
  }

  /// Adds the file's profile as a new student.
  Future<Student> importAsNew(HifzContents c, {required DateTime now}) async {
    final ids = await HifzFile.import(_root, c);
    await load(now: now);
    return byId(ids.first)!;
  }

  /// Merges the file's profile into [s] (newest wins, logs unioned).
  Future<void> mergeIntoStudent(
    Student s,
    HifzContents c, {
    required DateTime now,
  }) async {
    final remote = profileOf(c)!;
    await s.model.save();
    final local = (await HifzFile.exportProfile(_root, s.id))!;
    final merged = ProfileMerge.merge(
      local,
      remote,
      unionKeys: const {ReviewStore.completedKey},
    );
    await HifzFile.replaceProfileRows(_root, s.id, merged);
    await _remember(s.store, s.profile.uid, remote['uid']);
    await s.load(now: now);
    notifyListeners();
  }

  /// Merges the file's profile into the owner's own record. Only the
  /// finished days are taken from its values; the owner's preferences stay.
  /// The caller reloads the app state afterwards.
  Future<void> mergeIntoSelf(HifzContents c) async {
    final remote = profileOf(c)!;
    await Settings.instance.save();
    final id = _root.profileId;
    final local = (await HifzFile.exportProfile(_root, id))!;
    final completed = await _root.readValue(ReviewStore.completedKey);
    local['profileValues'] = [
      if (completed != null)
        {
          'key': ReviewStore.completedKey,
          'value': jsonEncode(completed),
          'updatedAt': DateTime.now().toIso8601String(),
        },
    ];
    final merged = ProfileMerge.merge(
      local,
      remote,
      unionKeys: const {ReviewStore.completedKey},
    );
    final values = (merged['profileValues'] as List).cast<Map>();
    merged['profileValues'] = const [];
    await HifzFile.replaceProfileRows(_root, id, merged);
    for (final v in values) {
      if (v['key'] == ReviewStore.completedKey) {
        await _root.writeValue(
          ReviewStore.completedKey,
          jsonDecode(v['value'] as String),
        );
      }
    }
    final owner = await _root.profile(id);
    await _remember(_root, owner?.uid, remote['uid']);
  }

  Future<void> _remember(HifzStore store, String? own, Object? uid) async {
    if (uid is! String || uid == own) return;
    final list =
        ((await store.readValue(aliasesKey) as List?) ?? const [])
            .cast<String>();
    if (list.contains(uid)) return;
    await store.writeValue(aliasesKey, [...list, uid]);
  }

  /// Clears in-memory state (tests).
  @visibleForTesting
  void reset() {
    for (final s in _students) {
      s.dispose();
    }
    _students.clear();
    _archived = const [];
    _loaded = false;
  }
}
