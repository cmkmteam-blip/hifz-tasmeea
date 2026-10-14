import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../quran_data/surahs.dart';
import '../../tasmee/audio_library.dart';
import '../../tasmee/bundled_audio.dart';
import '../../tasmee/listen_plan.dart';
import '../../tasmee/listen_player.dart';
import '../../ui/components/components.dart';

/// Listen and repeat (PLAN 11b): hear each ayah of a range repeated, with a
/// pause after it to recite from memory. The reciter in the app comes with
/// it; a student can also import another reciter's per-ayah files (a ZIP).
/// Local audio only; nothing is streamed.
class ListenScreen extends StatefulWidget {
  const ListenScreen({super.key});

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const ListenScreen()),
  );

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen> {
  AudioLibrary? _lib;
  Set<int> _bundled = const {};
  List<String> _reciters = const [];
  String? _reciter;
  int _surah = 0;
  int _from = 1;
  int _to = 1;
  int _each = 3;
  int _range = 1;
  bool _busy = false;
  final _player = ListenPlayer();

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<String> _listReciters(AudioLibrary lib) => [
    if (_bundled.isNotEmpty) BundledAudio.reciterId,
    ...lib.reciters().where((r) => r != BundledAudio.reciterId),
  ];

  Future<void> _load() async {
    final lib = await AudioLibrary.open();
    final bundled = await BundledAudio.load();
    if (!mounted) return;
    setState(() {
      _lib = lib;
      _bundled = bundled;
      _reciters = _listReciters(lib);
      _reciter = _reciters.isEmpty ? null : _reciters.first;
    });
  }

  int get _ayahCount => surahDataForIdx(_surah).ayahCount;

  bool _has(int ayah) {
    final r = _reciter;
    if (r == null) return false;
    if (r == BundledAudio.reciterId) {
      return BundledAudio.has(_bundled, _surah + 1, ayah);
    }
    return _lib?.has(r, _surah + 1, ayah) ?? false;
  }

  /// How one ayah is loaded into the player.
  LoadAyah get _loader {
    final r = _reciter!;
    final s = _surah + 1;
    if (r == BundledAudio.reciterId) {
      return (player, a) => player.setFilePath(BundledAudio.pathFor(s, a));
    }
    final lib = _lib!;
    return (player, a) => player.setFilePath(lib.fileFor(r, s, a).path);
  }

  /// The ayahs of the range that exist for this reciter.
  List<int> get _ayahs => [
    for (var a = _from; a <= _to; a++)
      if (_has(a)) a,
  ];

  /// Downloads the bundled reciter's pack through Google Play (PLAN 11b),
  /// only when the student asks.
  Future<void> _downloadBundled() async {
    final lib = _lib;
    if (lib == null) return;
    setState(() => _busy = true);
    Set<int> bundled = const {};
    try {
      bundled = await BundledAudio.download();
    } catch (_) {
      // Play could not deliver the pack; the message below stays as it is.
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _bundled = bundled;
      _reciters = _listReciters(lib);
      _reciter = _reciters.isEmpty ? null : _reciters.first;
    });
  }

  Future<void> _import() async {
    final lib = _lib;
    if (lib == null) return;
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
      withData: false,
    );
    final path = picked?.files.single.path;
    if (path == null || !mounted) return;
    setState(() => _busy = true);
    final name = reciterIdFrom(picked!.files.single.name);
    final written = await lib.importZip(path, name);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _reciters = _listReciters(lib);
      _reciter = name;
    });
    if (written == 0) {
      AppToast.show(context, context.l10n.listenImportEmpty, icon: AppIcons.microphone);
    }
  }

  Future<void> _play() async {
    final ayahs = _ayahs;
    if (_reciter == null || ayahs.isEmpty) return;
    final steps = listenPlan(
      ayahs: ayahs,
      repeatEach: _each,
      repeatRange: _range,
    );
    await _player.play(steps, _loader);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final hasAudio = _reciter != null;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.audioListenTitle,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      body: ListView(
        padding: AppSpace.screen,
        children: [
          Text(l.listenIntro, style: t.label.copyWith(color: c.inkMuted)),
          const Gap(AppSpace.s16),
          if (!hasAudio) ...[
            Text(l.listenNoAudio, style: t.body),
            const Gap(AppSpace.s12),
            PrimaryButton(
              label: l.listenDownloadAudio,
              onPressed: _busy ? null : _downloadBundled,
            ),
            const Gap(AppSpace.s12),
            PrimaryButton(
              label: l.listenImport,
              icon: AppIcons.add,
              onPressed: _busy ? null : _import,
            ),
          ] else ...[
            Text(l.listenReciter, style: t.label),
            const Gap(AppSpace.s8),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _reciter,
                items: [
                  for (final r in _reciters)
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (v) => setState(() => _reciter = v),
              ),
            ),
            const Gap(AppSpace.s12),
            Text(l.practiceSurah, style: t.label),
            const Gap(AppSpace.s8),
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: _surah,
                items: [
                  for (var i = 0; i < 114; i++)
                    DropdownMenuItem(value: i, child: Text(context.surahName(i))),
                ],
                onChanged:
                    (v) => setState(() {
                      _surah = v ?? 0;
                      _from = 1;
                      _to = 1;
                    }),
              ),
            ),
            const Gap(AppSpace.s12),
            Row(
              children: [
                Expanded(
                  child: _NumberField(
                    label: l.listenFrom,
                    value: _from,
                    max: _ayahCount,
                    onChanged: (v) => setState(() {
                      _from = v;
                      if (_to < v) _to = v;
                    }),
                  ),
                ),
                const Gap(AppSpace.s12),
                Expanded(
                  child: _NumberField(
                    label: l.listenTo,
                    value: _to,
                    max: _ayahCount,
                    onChanged: (v) => setState(() {
                      _to = v;
                      if (_from > v) _from = v;
                    }),
                  ),
                ),
              ],
            ),
            const Gap(AppSpace.s12),
            _Choice(
              label: l.listenEach,
              options: ListenOptions.eachRepeats,
              value: _each,
              onSelected: (v) => setState(() => _each = v),
            ),
            const Gap(AppSpace.s12),
            _Choice(
              label: l.listenRange,
              options: ListenOptions.rangeRepeats,
              value: _range,
              onSelected: (v) => setState(() => _range = v),
            ),
            const Gap(AppSpace.s16),
            ListenableBuilder(
              listenable: Listenable.merge([_player.current, _player.waiting]),
              builder: (context, _) {
                final step = _player.current.value;
                final playing = step != null;
                final ayahs = _ayahs;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (playing)
                      Text(
                        _player.waiting.value
                            ? l.listenRecite(context.num(step.ayah))
                            : l.listenNow(context.num(step.ayah)),
                        style: t.bodyStrong,
                      ),
                    const Gap(AppSpace.s8),
                    if (ayahs.length != _to - _from + 1)
                      Text(
                        l.listenMissing,
                        style: t.caption.copyWith(color: c.mistake),
                      ),
                    const Gap(AppSpace.s12),
                    PrimaryButton(
                      label: playing ? l.listenStop : l.listenPlay,
                      icon: playing ? AppIcons.stop : AppIcons.play,
                      onPressed:
                          ayahs.isEmpty
                              ? null
                              : () => playing ? _player.stop() : _play(),
                    ),
                    const Gap(AppSpace.s16),
                    Text(
                      l.listenCredit,
                      style: t.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                );
              },
            ),
          ],
          if (_busy) ...[
            const Gap(AppSpace.s16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.label),
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            isExpanded: true,
            value: value,
            items: [
              for (var a = 1; a <= max; a++)
                DropdownMenuItem(value: a, child: Text(context.num(a))),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.options,
    required this.value,
    required this.onSelected,
  });

  final String label;
  final List<int> options;
  final int value;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.label),
        const Gap(AppSpace.s8),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final o in options)
              AppChip(
                label: context.num(o),
                selected: o == value,
                onTap: () => onSelected(o),
              ),
          ],
        ),
      ],
    );
  }
}
