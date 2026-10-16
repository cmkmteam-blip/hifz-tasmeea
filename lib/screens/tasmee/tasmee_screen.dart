import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, rootBundle;
import 'package:path_provider/path_provider.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/settings.dart';
import '../../quran_data/para_bounds.dart' show getPageForAyah;
import '../../quran_data/surahs.dart';
import '../../tasmee/asset_packs.dart';
import '../../tasmee/ayah_check.dart';
import '../../tasmee/ayah_recorder.dart';
import '../../tasmee/asr_model.dart';
import '../../tasmee/recognizer.dart';
import '../../tasmee/word_align.dart';
import '../../ui/components/components.dart';

/// Offer the manual "choose the model file" sideload in the screen. Off for
/// this build: the bundled model is the default and installs on first use.
const bool _sideloadOption = false;

/// How often the live check re-reads the recording (PLAN 11.6, live alerts).
const _liveInterval = Duration(seconds: 8);

/// Recitation check (PLAN 11): choose a surah and a range, recite it from
/// memory with the text hidden, then see every mistake per ayah. A mistake
/// can be announced while the student recites, once the next words are
/// recited correctly. Everything runs on this phone.
class TasmeeScreen extends StatefulWidget {
  const TasmeeScreen({super.key, this.modelRoot});

  /// Folder that holds the installed model; the app's support folder by
  /// default. Tests pass a temporary folder.
  final Directory? modelRoot;

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const TasmeeScreen());

  @override
  State<TasmeeScreen> createState() => _TasmeeScreenState();
}

class _TasmeeScreenState extends State<TasmeeScreen> {
  // Created on first use, so the microphone is never touched just by opening
  // the screen.
  AyahRecorder? _recorder;
  StreamSubscription<double>? _levelSub;
  Timer? _liveTimer;
  bool _liveBusy = false;
  final Set<int> _announced = {};

  AsrModelStore? _store;
  AsrWorker? _worker;
  List<String>? _mushaf;

  bool _loading = true;
  bool _installed = false;
  bool _installing = false;
  bool _installFailed = false;
  bool _permissionExplained = false;
  RecordState _state = RecordState.idle;
  double _level = 0;

  // Selection: surah index (0-based) and the ayah range (1-based, inclusive).
  int _surah = 0;
  int _from = 1;
  int _to = 1;

  LiveMistake? _alert;
  RangeCheck? _result;

  /// Doubts the student confirmed as real mistakes (reference indices).
  final Set<int> _confirmedDoubts = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final root =
        widget.modelRoot ??
        Directory(
          '${(await getApplicationSupportDirectory()).path}/asr/muno459-q8',
        );
    _store = AsrModelStore(root);
    _installed = await _store!.isInstalled();
    if (_installed) await _loadText();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  /// Downloads the model pack through Google Play when the student asks, then
  /// copies the model in and checks it (SHA-256). Nothing is downloaded before.
  Future<void> _downloadModel() async {
    setState(() {
      _installing = true;
      _installFailed = false;
    });
    try {
      final folder =
          await AssetPacks.location(AssetPacks.modelPack) ??
          await AssetPacks.fetch(AssetPacks.modelPack);
      await _store!.installBundled(folder);
      await _loadText();
      _installed = true;
    } catch (_) {
      _installFailed = true;
    }
    if (!mounted) return;
    setState(() => _installing = false);
  }

  /// The mushaf text, read only when the checker is shown.
  Future<void> _loadText() async {
    final text = await rootBundle.loadString('assets/quran_simple.txt');
    _mushaf = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _levelSub?.cancel();
    _worker?.dispose();
    _recorder?.dispose();
    super.dispose();
  }

  /// The ayahs of the chosen range, in order, with their numbers.
  List<({int ayah, String text})> get _rangeAyahs => [
    for (var a = _from; a <= _to; a++)
      (ayah: a, text: _mushaf![toAbsoluteAyahOffset(_surah, a - 1)]),
  ];

  Future<AsrWorker> _ensureWorker() async =>
      _worker ??= await AsrWorker.start(
        modelPath: _store!.model.path,
        tokensPath: _store!.tokens.path,
      );

  /// Sideload option: used only when [_sideloadOption] is on.
  Future<void> _import(L10n l) async {
    setState(() => _error = null);
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: l.tasmeeImportModel,
      type: FileType.any,
    );
    final path = result?.files.firstOrNull?.path;
    if (path == null) return;
    try {
      await _store!.installFrom(File(path));
      _worker?.dispose();
      _worker = null;
      await _loadText();
      if (mounted) setState(() => _installed = true);
    } on AsrModelException catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            e.error == AsrModelError.wrongFile
                ? l.tasmeeWrongFile
                : l.tasmeeHashMismatch;
      });
    }
  }

  Future<void> _startRecording(L10n l) async {
    setState(() {
      _error = null;
      _result = null;
      _alert = null;
    });
    if (!_permissionExplained) {
      final agreed = await showDialog<bool>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              title: Text(l.tasmeePermissionTitle),
              content: Text(l.tasmeePermissionBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l.tasmeeCancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(l.tasmeePermissionContinue),
                ),
              ],
            ),
      );
      if (agreed != true) return;
      _permissionExplained = true;
    }
    final recorder = _recorder ??= AyahRecorder();
    if (!await recorder.hasPermission()) {
      if (mounted) setState(() => _error = l.tasmeePermissionDenied);
      return;
    }
    try {
      await _ensureWorker();
    } catch (_) {
      if (mounted) setState(() => _error = l.tasmeeFailed);
      return;
    }
    await recorder.start();
    _announced.clear();
    _levelSub = recorder.levels.listen((v) {
      if (mounted) setState(() => _level = v);
    });
    _liveTimer = Timer.periodic(_liveInterval, (_) => _liveCheck());
    if (mounted) setState(() => _state = RecordState.listening);
  }

  /// Re-reads what was recorded so far and announces a mistake once it is
  /// confirmed by the words after it. Skipped while a check is running.
  Future<void> _liveCheck() async {
    final recorder = _recorder;
    if (_liveBusy || recorder == null || _state != RecordState.listening) {
      return;
    }
    _liveBusy = true;
    try {
      final worker = await _ensureWorker();
      final text = await worker.transcribe(recorder.snapshot());
      if (!mounted || _state != RecordState.listening) return;
      final check = checkRange(
        ayahs: _rangeAyahs,
        transcript: text,
        missingOnly: true,
      );
      final mistake = nextLiveMistake(check, announced: _announced);
      if (mistake != null) {
        _announced.add(mistake.index);
        HapticFeedback.heavyImpact();
        setState(() => _alert = mistake);
      }
    } catch (_) {
      // A failed live check is skipped; the final evaluation still runs.
    } finally {
      _liveBusy = false;
    }
  }

  Future<void> _finishRecording(L10n l) async {
    _liveTimer?.cancel();
    _liveTimer = null;
    await _levelSub?.cancel();
    _levelSub = null;
    setState(() {
      _state = RecordState.processing;
      _level = 0;
    });
    final samples = await _recorder!.stop();
    try {
      final worker = await _ensureWorker();
      final text = await worker.transcribe(samples);
      if (!mounted) return;
      setState(() {
        _state = RecordState.idle;
        _alert = null;
        _confirmedDoubts.clear();
        _result =
            text.isEmpty
                ? null
                : checkRange(
                  ayahs: _rangeAyahs,
                  transcript: text,
                  missingOnly: true,
                );
        if (text.isEmpty) _error = l.tasmeeEmptyTranscript;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _state = RecordState.idle;
        _error = l.tasmeeFailed;
      });
    }
  }

  Future<void> _showLicence(L10n l) async {
    final text = await _store!.license.readAsString();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l.tasmeeModelLicence),
            content: SingleChildScrollView(child: Text(text)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l.tasmeeClose),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return AppScaffold(
      topBar: TopBar(title: l.tasmeeTitle),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s24),
                children: [
                  Text(l.tasmeeIntro, style: context.text.body),
                  const Gap(AppSpace.s16),
                  if (!_installed) _notInstalled(l) else ..._checker(l),
                  if (_error != null) ...[
                    const Gap(AppSpace.s12),
                    Text(
                      _error!,
                      style: context.text.body.copyWith(color: c.mistake),
                    ),
                  ],
                  const Gap(AppSpace.s24),
                  Text(l.tasmeeDisclaimer, style: context.text.caption),
                ],
              ),
    );
  }

  Widget _notInstalled(L10n l) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _installing ? l.tasmeeProcessing : l.tasmeeNotInstalledTitle,
            style: context.text.heading,
          ),
          const Gap(AppSpace.s8),
          Text(l.tasmeeNotInstalledBody, style: context.text.body),
          if (_installFailed) ...[
            const Gap(AppSpace.s8),
            Text(
              l.tasmeeFailed,
              style: context.text.body.copyWith(color: context.colors.mistake),
            ),
          ],
          if (!_installing) ...[
            const Gap(AppSpace.s16),
            PrimaryButton(
              label: l.tasmeeDownloadModel,
              icon: AppIcons.import,
              onPressed: _downloadModel,
              expand: true,
            ),
          ],
          if (_sideloadOption) ...[
            const Gap(AppSpace.s16),
            PrimaryButton(
              label: l.tasmeeImportModel,
              onPressed: () => _import(l),
              expand: true,
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _checker(L10n l) {
    final idle = _state == RecordState.idle;
    final ayahCount = surahDataForIdx(_surah).ayahCount;
    return [
      DropdownButtonFormField<int>(
        initialValue: _surah,
        decoration: InputDecoration(labelText: l.tasmeeSurah),
        items: [
          for (var i = 0; i < 114; i++)
            DropdownMenuItem(
              value: i,
              child: Text(surahDataForIdx(i, arabic: true).name),
            ),
        ],
        onChanged:
            idle
                ? (v) => setState(() {
                  _surah = v ?? 0;
                  _from = 1;
                  _to = 1;
                  _result = null;
                })
                : null,
      ),
      const Gap(AppSpace.s12),
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              initialValue: _from,
              decoration: InputDecoration(labelText: l.tasmeeFrom),
              items: [
                for (var a = 1; a <= ayahCount; a++)
                  DropdownMenuItem(value: a, child: Text('$a')),
              ],
              onChanged:
                  idle
                      ? (v) => setState(() {
                        _from = v ?? 1;
                        if (_to < _from) _to = _from;
                        _result = null;
                      })
                      : null,
            ),
          ),
          const Gap(AppSpace.s12),
          Expanded(
            child: DropdownButtonFormField<int>(
              initialValue: _to,
              decoration: InputDecoration(labelText: l.tasmeeTo),
              items: [
                for (var a = _from; a <= ayahCount; a++)
                  DropdownMenuItem(value: a, child: Text('$a')),
              ],
              onChanged:
                  idle
                      ? (v) => setState(() {
                        _to = v ?? _from;
                        _result = null;
                      })
                      : null,
            ),
          ),
        ],
      ),
      const Gap(AppSpace.s16),
      AppCard(child: Text(l.tasmeeHiddenNote, style: context.text.body)),
      const Gap(AppSpace.s24),
      Center(
        child: RecordButton(
          state: _state,
          level: _level,
          semanticLabel:
              _state == RecordState.listening ? l.tasmeeStop : l.tasmeeRecord,
          onPressed:
              () =>
                  _state == RecordState.idle
                      ? _startRecording(l)
                      : _state == RecordState.listening
                      ? _finishRecording(l)
                      : null,
        ),
      ),
      const Gap(AppSpace.s12),
      Center(
        child: Text(switch (_state) {
          RecordState.idle => l.tasmeeRecord,
          RecordState.listening => l.tasmeeListening,
          RecordState.processing => l.tasmeeProcessing,
        }, style: context.text.label),
      ),
      if (_alert != null) ...[
        const Gap(AppSpace.s16),
        AppCard(
          child: Text(
            l.tasmeeLiveAlert('${_alert!.ayah}', _alert!.word),
            style: context.text.bodyStrong.copyWith(
              color: context.colors.mistake,
            ),
          ),
        ),
      ],
      if (_result != null) ...[
        const Gap(AppSpace.s24),
        _evaluation(l, _result!),
      ],
      const Gap(AppSpace.s24),
      Center(
        child: GhostButton(
          label: l.tasmeeModelLicence,
          onPressed: () => _showLicence(l),
        ),
      ),
    ];
  }

  /// Opens [ayah] (1-based, in the chosen surah) in the Mushaf, marked.
  void _openInMushaf(BuildContext context, int ayah) {
    final abs = toAbsoluteAyahOffset(_surah, ayah - 1);
    final page = getPageForAyah(abs, Settings.instance.mushaf);
    Navigator.of(context).popUntil((r) => r.isFirst);
    AppScope.read(context).openMushafAt(page, highlight: [abs]);
  }

  /// The evaluation after the recitation: each ayah with its words, marked
  /// correct, missing or wrong. The text of an ayah appears only here.
  Widget _evaluation(L10n l, RangeCheck r) {
    final confirmed = _confirmedDoubts;
    final statuses = r.statusesWith(confirmed: confirmed);
    final per = r.perAyahWith(confirmed: confirmed);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.tasmeeEvaluationTitle, style: context.text.heading),
          const Gap(AppSpace.s8),
          Text(
            l.tasmeeAccuracy(
              '${(r.accuracyWith(confirmed: confirmed) * 100).round()}',
            ),
            style: context.text.numeric,
          ),
          for (final ayah in r.ayahs) ...[
            const Gap(AppSpace.s16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.tasmeeAyahHeader('$ayah'),
                    style: context.text.bodyStrong,
                  ),
                ),
                GhostButton(
                  label: l.tasmeeOpenAyah,
                  onPressed: () => _openInMushaf(context, ayah),
                ),
              ],
            ),
            const Gap(AppSpace.s8),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (var i = 0; i < r.words.length; i++)
                  if (r.words[i].ayah == ayah)
                    WordToken(
                      word: r.words[i].word,
                      state:
                          r.doubts.contains(i) && !confirmed.contains(i)
                              ? WordState.asrDoubt
                              : switch (statuses[i]) {
                                WordResult.correct => WordState.asrCorrect,
                                WordResult.substituted =>
                                  WordState.asrSubstituted,
                                _ => WordState.asrMissing,
                              },
                      onTap:
                          r.doubts.contains(i)
                              ? () => setState(() {
                                if (!confirmed.remove(i)) confirmed.add(i);
                              })
                              : null,
                    ),
              ],
            ),
            const Gap(AppSpace.s4),
            Text(
              '${l.tasmeeCountCorrect}: ${per[ayah]![WordResult.correct]}  ·  '
              '${l.tasmeeCountMissing}: ${per[ayah]![WordResult.missing]}  ·  '
              '${l.tasmeeCountSubstituted}: ${per[ayah]![WordResult.substituted]}  ·  '
              '${l.tasmeeCountAdded}: ${per[ayah]![WordResult.inserted]}',
              style: context.text.caption,
            ),
          ],
          if (r.repeats > 0) ...[
            const Gap(AppSpace.s12),
            Text(
              l.tasmeeRepeatsNote(context.num(r.repeats + 1)),
              style: context.text.caption,
            ),
          ],
          if (r.doubts.isNotEmpty) ...[
            const Gap(AppSpace.s12),
            Text(l.tasmeeDoubtNote, style: context.text.caption),
          ],
          const Gap(AppSpace.s16),
          SecondaryButton(
            label: l.tasmeeRestart,
            onPressed:
                () => setState(() {
                  _result = null;
                  _alert = null;
                }),
            expand: true,
          ),
        ],
      ),
    );
  }
}
