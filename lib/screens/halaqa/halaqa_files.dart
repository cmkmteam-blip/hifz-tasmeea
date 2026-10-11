import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../data/hifz_file.dart';
import '../../halaqa/halaqa.dart';
import '../../ui/components/components.dart';

/// Hands [bytes] to the system share sheet (WhatsApp, Telegram,
/// Bluetooth…, PLAN 10.4) as a file called [name]. Nothing is sent by the
/// app itself; the file is written to the cache folder for the share.
Future<void> shareFile(
  BuildContext context, {
  required List<int> bytes,
  required String name,
  required String mimeType,
  String? text,
}) async {
  final l = context.l10n;
  try {
    final dir = await getTemporaryDirectory();
    final out = Directory('${dir.path}${Platform.pathSeparator}share');
    await out.create(recursive: true);
    final file = File('${out.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)], text: text),
    );
  } catch (e) {
    debugPrint('Share failed: $e');
    if (context.mounted) AppToast.show(context, l.shareFailed);
  }
}

/// `.hifz` file name for one person: «hifz-ali-2026-10-11.hifz».
String profileFileName(String name, DateTime now) {
  final safe = name
      .trim()
      .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-')
      .replaceAll(RegExp(r'-+'), '-');
  final base = HifzFile.fileName(now);
  return safe.isEmpty ? base : base.replaceFirst('hifz-', 'hifz-$safe-');
}

/// Picks a student file and brings it in (PLAN 10.4): merges it into the
/// matching student (or the user's own record), or asks what to do when
/// nobody matches. Returns the student it went to, if any.
///
/// [forSelf]: a student opening their teacher's file; anything that is not
/// a known student goes into the user's own record without asking.
Future<Student?> importStudentFile(
  BuildContext context, {
  bool forSelf = false,
}) async {
  final l = context.l10n;
  final app = AppScope.read(context);
  final halaqa = Halaqa.instance;
  try {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: l.halaqaImport,
      type: FileType.any,
      withData: true,
    );
    final picked = result?.files.firstOrNull;
    if (picked == null || !context.mounted) return null;
    final bytes = picked.bytes ?? await File(picked.path!).readAsBytes();
    final contents = HifzFile.decode(Uint8List.fromList(bytes));
    if (contents is! HifzContents || !contents.isProfile) {
      if (context.mounted) _message(context, l.importFullBackup);
      return null;
    }
    final now = AppState.clock();
    final target = await halaqa.targetFor(contents);
    if (!context.mounted) return null;
    switch (target) {
      case MergeIntoStudent(:final student):
        await halaqa.mergeIntoStudent(student, contents, now: now);
        if (context.mounted) {
          AppToast.show(context, l.importMergedStudent(_name(l, student.name)));
        }
        return student;
      case MergeIntoSelf():
        await _mergeSelf(app, contents);
        if (context.mounted) AppToast.show(context, l.importMergedMe);
        return null;
      case NewProfile() when forSelf:
        await _mergeSelf(app, contents);
        if (context.mounted) AppToast.show(context, l.importMergedMe);
        return null;
      case NewProfile():
        final name = (Halaqa.profileOf(contents)?['name'] as String?) ?? '';
        final choice = await AppBottomSheet.show<bool>(
          context,
          AppBottomSheet(
            title: l.importTitle,
            subtitle: l.importNewBody(_name(l, name)),
            actions: [
              Builder(
                builder:
                    (context) => PrimaryButton(
                      label: l.importAsStudent,
                      icon: AppIcons.student,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
              ),
              Builder(
                builder:
                    (context) => SecondaryButton(
                      label: l.importIntoMe,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
              ),
            ],
            child: const SizedBox.shrink(),
          ),
        );
        if (choice == null || !context.mounted) return null;
        if (choice) {
          final s = await halaqa.importAsNew(contents, now: now);
          if (context.mounted) {
            AppToast.show(context, l.importAdded(_name(l, s.name)));
          }
          return s;
        }
        await _mergeSelf(app, contents);
        if (context.mounted) AppToast.show(context, l.importMergedMe);
        return null;
    }
  } on HifzFileException catch (e) {
    if (context.mounted) {
      _message(
        context,
        e.error == HifzFileError.tooNew
            ? l.setRestoreTooNew
            : l.setRestoreUnknown,
      );
    }
  } catch (e) {
    if (context.mounted) _message(context, l.errorWithDetail('$e'));
  }
  return null;
}

Future<void> _mergeSelf(AppState app, HifzContents contents) async {
  await app.model.save();
  await Halaqa.instance.mergeIntoSelf(contents);
  await app.reloadFromStore();
}

String _name(L10n l, String name) =>
    name.trim().isEmpty ? l.studentUnnamed : name.trim();

/// The student's name, or a calm placeholder.
String studentName(BuildContext context, String name) =>
    _name(context.l10n, name);

void _message(BuildContext context, String message) {
  final l = context.l10n;
  AppDialog.show(
    context,
    AppDialog(title: l.importTitle, message: message, confirmLabel: l.ok),
  );
}

/// Asks for a name (add or rename a student).
Future<String?> askStudentName(BuildContext context, {String initial = ''}) {
  return AppBottomSheet.show<String>(context, _NameSheet(initial: initial));
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});

  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppBottomSheet(
      title: l.studentNameTitle,
      actions: [
        ListenableBuilder(
          listenable: _controller,
          builder:
              (context, _) => PrimaryButton(
                label: l.save,
                onPressed: _controller.text.trim().isEmpty ? null : _save,
              ),
        ),
      ],
      child: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        maxLength: 40,
        decoration: InputDecoration(hintText: l.studentNameHint),
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
