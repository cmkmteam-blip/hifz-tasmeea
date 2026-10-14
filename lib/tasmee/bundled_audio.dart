import 'dart:convert';
import 'dart:io';

import 'asset_packs.dart';

/// The reciter shipped in the audio pack (PLAN 11b): Saad Al-Ghamdi, one Opus
/// file per ayah under `ghamdi/` in the pack, listed in `ghamdi/index.json`.
/// Built by tools/audio/encode_bundle.py; see THIRD_PARTY_NOTICES.md.
abstract final class BundledAudio {
  static const reciterId = 'saad_al_ghamdi';
  static const dirName = 'ghamdi';

  /// The reciter's folder once the pack is installed (set by [load]).
  static String? _folder;

  static String fileName(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return '$s$a.opus';
  }

  /// The file to play for one ayah. Only call it after [load] found the ayah.
  static String pathFor(int surah, int ayah) =>
      '${_folder ?? ''}/${fileName(surah, ayah)}';

  /// Reads the index of the installed pack. Empty when the pack is not
  /// installed, so the feature shows nothing until the student downloads it.
  /// [folder] overrides the pack location (tests).
  static Future<Set<int>> load({String? folder}) async {
    final dir = folder ?? await _installedFolder();
    if (dir == null) return const {};
    _folder = dir;
    final out = <int>{};
    try {
      final raw = await File('$dir/index.json').readAsString();
      final json = jsonDecode(raw) as Map<String, Object?>;
      final ayahs = json['ayahs'] as Map<String, Object?>? ?? const {};
      for (final e in ayahs.entries) {
        final s = int.parse(e.key);
        for (final a in (e.value as List).cast<int>()) {
          out.add(s * 1000 + a);
        }
      }
    } catch (_) {
      // Pack installed but unreadable: treat as missing.
    }
    return out;
  }

  /// Downloads the audio pack through Google Play, then reads its index.
  static Future<Set<int>> download() async {
    await AssetPacks.fetch(AssetPacks.audioPack);
    return load();
  }

  static Future<String?> _installedFolder() async {
    final pack = await AssetPacks.location(AssetPacks.audioPack);
    return pack == null ? null : '$pack/$dirName';
  }

  static bool has(Set<int> present, int surah, int ayah) =>
      present.contains(surah * 1000 + ayah);
}
