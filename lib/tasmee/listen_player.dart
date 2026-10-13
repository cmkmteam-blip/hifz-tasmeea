import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'listen_plan.dart';

/// Loads one ayah into the player: an app asset or a file the student
/// imported. Returns the length of the audio, or null when unknown.
typedef LoadAyah = Future<Duration?> Function(AudioPlayer player, int ayah);

/// Plays a [listenPlan] (PLAN 11b): each step is one play of one ayah; after
/// the last repeat of an ayah it waits, so the student can recite it from
/// memory, for the ayah's length times [pauseFactor]. Local audio only.
class ListenPlayer {
  ListenPlayer({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  /// The step playing (or pausing after), null when stopped.
  final ValueNotifier<ListenStep?> current = ValueNotifier(null);

  /// True during the pause after an ayah.
  final ValueNotifier<bool> waiting = ValueNotifier(false);

  /// Bumped by [stop]: a running [play] sees it and ends.
  int _run = 0;

  /// Plays [steps], loading each ayah with [load]. Returns when done or
  /// stopped.
  Future<void> play(List<ListenStep> steps, LoadAyah load,
      {double pauseFactor = 1.0}) async {
    final run = ++_run;
    try {
      for (final step in steps) {
        if (run != _run) return;
        current.value = step;
        waiting.value = false;
        final length = await load(_player, step.ayah);
        if (run != _run) return;
        // play() completes when the ayah ends (or on stop); pause() then
        // clears "playing" so the next play() starts the next ayah.
        await _player.play();
        await _player.pause();
        if (run != _run) return;
        if (step.pauseAfter && pauseFactor > 0 && length != null) {
          waiting.value = true;
          await Future<void>.delayed(length * pauseFactor);
        }
      }
    } finally {
      if (run == _run) {
        current.value = null;
        waiting.value = false;
      }
    }
  }

  Future<void> stop() async {
    _run++;
    current.value = null;
    waiting.value = false;
    await _player.stop();
  }

  Future<void> dispose() async {
    _run++;
    current.dispose();
    waiting.dispose();
    await _player.dispose();
  }
}
