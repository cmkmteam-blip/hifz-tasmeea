import 'dart:convert';

import 'package:flutter/services.dart';

/// The reciter shipped inside the app (PLAN 11b): Saad Al-Ghamdi, one Opus
/// file per ayah under `assets/audio/ghamdi/`, listed in `index.json`.
/// Built by tools/audio/encode_bundle.py; see THIRD_PARTY_NOTICES.md.
abstract final class BundledAudio {
  static const reciterId = 'saad_al_ghamdi';
  static const dir = 'assets/audio/ghamdi';

  static Set<int>? _present; // keys: surah * 1000 + ayah

  static String assetFor(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return '$dir/$s$a.opus';
  }

  /// Reads the index once. Empty when the bundle is missing (a build
  /// without the audio, such as CI), so the feature simply shows nothing.
  static Future<Set<int>> load({AssetBundle? bundle}) async {
    final cached = _present;
    if (cached != null) return cached;
    final out = <int>{};
    try {
      final raw = await (bundle ?? rootBundle).loadString('$dir/index.json');
      final json = jsonDecode(raw) as Map<String, Object?>;
      final ayahs = json['ayahs'] as Map<String, Object?>? ?? const {};
      for (final e in ayahs.entries) {
        final s = int.parse(e.key);
        for (final a in (e.value as List).cast<int>()) {
          out.add(s * 1000 + a);
        }
      }
    } catch (_) {
      // No bundle in this build.
    }
    _present = out;
    return out;
  }

  static bool has(Set<int> present, int surah, int ayah) =>
      present.contains(surah * 1000 + ayah);
}
