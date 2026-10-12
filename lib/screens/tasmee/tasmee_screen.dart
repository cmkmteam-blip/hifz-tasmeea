import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../../app/l10n.dart';
import '../../quran_data/surahs.dart';
import '../../tasmee/ayah_check.dart';
import '../../tasmee/ayah_recorder.dart';
import '../../tasmee/asr_model.dart';
import '../../tasmee/recognizer.dart';
import '../../tasmee/word_align.dart';
import '../../ui/components/components.dart';

/// Recitation check (PLAN 11): pick an ayah, recite it, see the words that
/// were right, missing or wrong. Everything runs on this phone.
/// Offer the manual "choose the model file" sideload in the screen. Off for
/// this build: the bundled model is the default and installs on first use.
const bool _sideloadOption = false;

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
  int _surah = 0;
  int _ayah = 1;
  AyahCheck? _check;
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
    if (!_installed) await _installBundled();
    if (_installed) await _loadText();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  /// The default path: the bundled model is copied in and checked (SHA-256)
  /// the first time the screen opens. No file has to be chosen.
  Future<void> _installBundled() async {
    _installing = true;
    try {
      await _store!.installBundled();
      _installed = true;
      _installFailed = false;
    } catch (_) {
      _installFailed = true;
    }
    _installing = false;
  }

  /// The mushaf text, read only when the checker is shown.
  Future<void> _loadText() async {
    final text = await rootBundle.loadString('assets/quran_simple.txt');
    _mushaf = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
  }

  @override
  void dispose() {
    _levelSub?.cancel();
    _worker?.dispose();
    _recorder?.dispose();
    super.dispose();
  }

  String get _ayahText {
    final index = toAbsoluteAyahOffset(_surah, _ayah - 1);
    return _mushaf![index];
  }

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
    setState(() => _error = null);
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
    await recorder.start();
    _levelSub = recorder.levels.listen((v) {
      if (mounted) setState(() => _level = v);
    });
    if (mounted) {
      setState(() {
        _state = RecordState.listening;
        _check = null;
      });
    }
  }

  Future<void> _finishRecording(L10n l) async {
    await _levelSub?.cancel();
    _levelSub = null;
    setState(() {
      _state = RecordState.processing;
      _level = 0;
    });
    final samples = await _recorder!.stop();
    try {
      _worker ??= await AsrWorker.start(
        modelPath: _store!.model.path,
        tokensPath: _store!.tokens.path,
      );
      final text = await _worker!.transcribe(samples);
      if (!mounted) return;
      setState(() {
        _state = RecordState.idle;
        _check =
            text.isEmpty
                ? null
                : checkAyah(ayahText: _ayahText, transcript: text);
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
                  if (!_installed)
                    _notInstalled(l)
                  else
                    ..._checker(l),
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
    final check = _check;
    return [
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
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
                  _state == RecordState.idle
                      ? (v) => setState(() {
                        _surah = v ?? 0;
                        _ayah = 1;
                        _check = null;
                      })
                      : null,
            ),
          ),
          const Gap(AppSpace.s12),
          SizedBox(
            width: 110,
            child: DropdownButtonFormField<int>(
              initialValue: _ayah,
              decoration: InputDecoration(labelText: l.tasmeeAyah),
              items: [
                for (
                  var a = 1;
                  a <= surahDataForIdx(_surah).ayahCount;
                  a++
                )
                  DropdownMenuItem(value: a, child: Text('$a')),
              ],
              onChanged:
                  _state == RecordState.idle
                      ? (v) => setState(() {
                        _ayah = v ?? 1;
                        _check = null;
                      })
                      : null,
            ),
          ),
        ],
      ),
      const Gap(AppSpace.s16),
      AppCard(
        child: Text(
          _ayahText,
          textDirection: TextDirection.rtl,
          style: context.text.body,
        ),
      ),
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
        child: Text(
          switch (_state) {
            RecordState.idle => l.tasmeeRecord,
            RecordState.listening => l.tasmeeListening,
            RecordState.processing => l.tasmeeProcessing,
          },
          style: context.text.label,
        ),
      ),
      if (check != null) ...[
        const Gap(AppSpace.s24),
        _result(l, check),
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

  Widget _result(L10n l, AyahCheck check) {
    final tokens = <Widget>[];
    for (final op in check.ops) {
      switch (op.result) {
        case WordResult.correct:
          tokens.add(
            WordToken(
              word: check.reference[op.ref],
              state: WordState.asrCorrect,
            ),
          );
        case WordResult.missing:
          tokens.add(
            WordToken(
              word: check.reference[op.ref],
              state: WordState.asrMissing,
            ),
          );
        case WordResult.substituted:
          tokens.add(
            WordToken(
              word: op.heard!,
              state: WordState.asrSubstituted,
              semanticLabel: check.reference[op.ref],
            ),
          );
        case WordResult.inserted:
          tokens.add(
            WordToken(
              word: op.heard!,
              state: WordState.mistake,
              mistakeType: MistakeMark.added,
            ),
          );
      }
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.tasmeeResultTitle, style: context.text.heading),
          const Gap(AppSpace.s8),
          Text(
            l.tasmeeAccuracy('${(check.accuracy * 100).round()}'),
            style: context.text.numeric,
          ),
          const Gap(AppSpace.s12),
          Wrap(spacing: AppSpace.s8, runSpacing: AppSpace.s8, children: tokens),
          const Gap(AppSpace.s12),
          Text(
            '${l.tasmeeCountCorrect}: ${check.count(WordResult.correct)}  ·  '
            '${l.tasmeeCountMissing}: ${check.count(WordResult.missing)}  ·  '
            '${l.tasmeeCountSubstituted}: ${check.count(WordResult.substituted)}  ·  '
            '${l.tasmeeCountAdded}: ${check.count(WordResult.inserted)}',
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}
