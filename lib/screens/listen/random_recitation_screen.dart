import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../quran_data/surahs.dart';
import '../../tasmee/audio_library.dart';
import '../../tasmee/bundled_audio.dart';
import '../../tasmee/listen_plan.dart';
import '../../tasmee/listen_player.dart';
import '../../tasmee/random_recitation.dart';
import '../../ui/components/components.dart';
import 'listen_screen.dart';

/// A random surah recited by Saad Al-Ghamdi, one after another (PLAN 11b).
/// Each surah ends with the next random one until the student stops.
class RandomRecitationScreen extends StatefulWidget {
  const RandomRecitationScreen({super.key});

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const RandomRecitationScreen()),
  );

  @override
  State<RandomRecitationScreen> createState() => _RandomRecitationScreenState();
}

class _RandomRecitationScreenState extends State<RandomRecitationScreen> {
  final _player = ListenPlayer();
  final _random = Random();
  Set<int> _present = const {};
  // Set when the bundled pack is not installed: the reciter the student
  // imported from a ZIP (the same files the listen screen plays).
  AudioLibrary? _lib;
  String? _importedReciter;
  bool _loading = true;
  bool _playing = false;
  int? _surah;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _playing = false;
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    var present = await BundledAudio.load();
    AudioLibrary? lib;
    String? imported;
    if (present.isEmpty) {
      // No pack on this phone: fall back to an imported reciter.
      lib = await AudioLibrary.open();
      final reciters = lib.reciters();
      if (reciters.isNotEmpty) {
        imported = reciters.first;
        present = {
          for (var s = 1; s <= 114; s++)
            for (var a = 1; a <= surahDataForIdx(s - 1).ayahCount; a++)
              if (lib.has(imported, s, a)) s * 1000 + a,
        };
      }
    }
    if (!mounted) return;
    setState(() {
      _present = present;
      _lib = imported == null ? null : lib;
      _importedReciter = imported;
      _loading = false;
    });
    if (present.isNotEmpty) _start();
  }

  /// How one ayah of [surah] is loaded: the pack, or the imported file.
  String _pathOf(int surah, int ayah) {
    final lib = _lib;
    final reciter = _importedReciter;
    if (lib != null && reciter != null) {
      return lib.fileFor(reciter, surah, ayah).path;
    }
    return BundledAudio.pathFor(surah, ayah);
  }

  void _start() {
    setState(() => _playing = true);
    _playNext();
  }

  /// Plays one surah, then the next random one, until stopped.
  Future<void> _playNext() async {
    while (_playing && mounted) {
      final surah = RandomRecitation.pickSurah(
        _present,
        random: _random,
        avoid: _surah,
      );
      if (surah == null) break;
      final ayahs = RandomRecitation.ayahsOf(_present, surah);
      setState(() => _surah = surah);
      await _player.play(
        listenPlan(ayahs: ayahs, repeatEach: 1, repeatRange: 1),
        (player, a) => player.setFilePath(_pathOf(surah, a)),
        pauseFactor: 0,
      );
    }
  }

  Future<void> _stop() async {
    setState(() => _playing = false);
    await _player.stop();
  }

  Future<void> _next() async {
    if (!_playing) {
      _start();
      return;
    }
    // Stopping the current surah makes _playNext pick the next one.
    await _player.stop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    final c = context.colors;
    final surah = _surah;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.randomRecitationTitle,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      body: ListView(
        padding: AppSpace.screen,
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_present.isEmpty) ...[
            Text(l.randomRecitationNoAudio, style: t.body),
            const Gap(AppSpace.s16),
            PrimaryButton(
              label: l.randomRecitationOpenListen,
              onPressed: () => Navigator.of(context).push(
                ListenScreen.route(AppScope.read(context)),
              ),
            ),
          ] else ...[
            Text(
              surah == null ? '' : context.surahName(surah - 1),
              style: t.heading,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.s8),
            ValueListenableBuilder<ListenStep?>(
              valueListenable: _player.current,
              builder: (context, step, _) => Text(
                step == null ? '' : context.num(step.ayah),
                style: t.label.copyWith(color: c.inkMuted),
                textAlign: TextAlign.center,
              ),
            ),
            const Gap(AppSpace.s24),
            PrimaryButton(
              label: _playing ? l.randomRecitationStop : l.randomRecitationPlay,
              icon: _playing ? AppIcons.stop : AppIcons.play,
              onPressed: _playing ? _stop : _start,
            ),
            const Gap(AppSpace.s12),
            SecondaryButton(
              label: l.randomRecitationNext,
              onPressed: _next,
            ),
          ],
        ],
      ),
    );
  }
}
