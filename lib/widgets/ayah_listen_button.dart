import 'package:flutter/material.dart';

import '../app/l10n.dart';
import '../tasmee/bundled_audio.dart';
import '../tasmee/listen_plan.dart';
import '../tasmee/listen_player.dart';
import '../ui/components/components.dart';

/// Plays one ayah of the bundled reciter, once, from a sheet (PLAN 11b).
/// Shows nothing in a build without the audio. Tapping again stops it.
class AyahListenButton extends StatefulWidget {
  const AyahListenButton({super.key, required this.surah, required this.ayah});

  /// Both 1-based, as in the Quran.
  final int surah;
  final int ayah;

  @override
  State<AyahListenButton> createState() => _AyahListenButtonState();
}

class _AyahListenButtonState extends State<AyahListenButton> {
  final _player = ListenPlayer();
  Set<int> _bundled = const {};

  @override
  void initState() {
    super.initState();
    BundledAudio.load().then((set) {
      if (mounted) setState(() => _bundled = set);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  bool get _playing => _player.current.value?.ayah == widget.ayah;

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      return;
    }
    final surah = widget.surah;
    await _player.play(
      listenPlan(ayahs: [widget.ayah], repeatEach: 1, repeatRange: 1),
      (player, a) => player.setFilePath(BundledAudio.pathFor(surah, a)),
      pauseFactor: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!BundledAudio.has(_bundled, widget.surah, widget.ayah)) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    return ListenableBuilder(
      listenable: _player.current,
      builder: (context, _) {
        return SecondaryButton(
          label: _playing ? l.listenStop : l.mushafListenAyah,
          icon: _playing ? AppIcons.stop : AppIcons.play,
          onPressed: _toggle,
        );
      },
    );
  }
}
