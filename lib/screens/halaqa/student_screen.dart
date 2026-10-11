import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../halaqa/halaqa.dart';
import '../../review/review_context.dart';
import '../../ui/components/components.dart';
import '../onboarding/onboarding_flow.dart' show MemorizedEditorScreen;
import '../progress/progress_screen.dart';
import '../review/review_session_screen.dart';
import 'halaqa_files.dart';
import 'halaqa_screen.dart' show studentDueLine;
import 'report_screen.dart';

/// One student (PLAN 10.2): today's review to listen to, their pages,
/// statistics, report, file and settings.
class StudentScreen extends StatelessWidget {
  const StudentScreen({super.key, required this.student});

  final Student student;

  static Route<void> route(AppState app, Student s) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: StudentScreen(student: s)),
  );

  ReviewContext _reviewer(BuildContext context) => ReviewContext(
    store: student.store,
    reviews: student.reviews,
    model: student.model,
    name: studentName(context, student.name),
    listening: true,
  );

  void _listen(BuildContext context) {
    final app = AppScope.read(context);
    final today = student.today(AppState.clock());
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(
                items: today.remaining,
                reviewer: _reviewer(context),
              ),
            ),
      ),
    );
  }

  void _pages(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => MemorizedEditorScreen(
              initial: student.memorized,
              onSave: student.setMemorized,
            ),
      ),
    );
  }

  Future<void> _minutes(BuildContext context) async {
    final l = context.l10n;
    final m = await AppBottomSheet.show<int>(
      context,
      AppBottomSheet(
        title: l.setDailyTime,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final m in [10, 20, 30, 45, 60])
              Builder(
                builder:
                    (context) => ListTileRow(
                      title: context.minutes(m),
                      trailing:
                          m == student.dailyMinutes
                              ? AppIcon(
                                AppIcons.check,
                                color: context.colors.primary,
                              )
                              : null,
                      onTap: () => Navigator.of(context).pop(m),
                    ),
              ),
          ],
        ),
      ),
    );
    if (m != null) await student.setDailyMinutes(m);
  }

  Future<void> _note(BuildContext context) async {
    final note = await AppBottomSheet.show<String>(
      context,
      _NoteSheet(initial: student.note),
    );
    if (note != null) await student.setNote(note);
  }

  Future<void> _rename(BuildContext context) async {
    final name = await askStudentName(context, initial: student.name);
    if (name != null) await Halaqa.instance.rename(student, name);
  }

  Future<void> _archive(BuildContext context) async {
    final l = context.l10n;
    final nav = Navigator.of(context);
    final ok = await AppDialog.show(
      context,
      AppDialog(
        title: l.studentArchiveTitle(studentName(context, student.name)),
        message: l.studentArchiveBody,
        confirmLabel: l.studentArchiveConfirm,
        cancelLabel: l.cancel,
      ),
    );
    if (ok != true) return;
    nav.pop();
    await Halaqa.instance.archive(student, now: AppState.clock());
  }

  Future<void> _share(BuildContext context) async {
    await student.model.save();
    final now = AppState.clock();
    final bytes = await Halaqa.instance.exportStudent(student, now: now);
    if (!context.mounted) return;
    await shareFile(
      context,
      bytes: bytes,
      name: profileFileName(student.name, now),
      mimeType: 'application/octet-stream',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final app = AppScope.read(context);
    return ListenableBuilder(
      listenable: Listenable.merge([student, student.reviews]),
      builder: (context, _) {
        final now = AppState.clock();
        final today = student.today(now);
        final name = studentName(context, student.name);
        final canListen = !today.isEmpty && !today.isComplete;
        return AppScaffold(
          padded: false,
          topBar: TopBar(
            title: l.navHalaqa,
            onBack: () => Navigator.of(context).pop(),
            backLabel: l.back,
          ),
          bottomAction:
              student.memorized.isEmpty
                  ? PrimaryButton(
                    label: l.studentSetPages,
                    onPressed: () => _pages(context),
                  )
                  : canListen
                  ? PrimaryButton(
                    label: l.studentListen,
                    icon: AppIcons.microphone,
                    onPressed: () => _listen(context),
                  )
                  : null,
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpace.s24),
            children: [
              Padding(
                padding: AppSpace.screen,
                child: Row(
                  children: [
                    Monogram(
                      name: student.name,
                      seed: student.profile.uid ?? '${student.id}',
                      size: 64,
                    ),
                    const Gap(AppSpace.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: t.title),
                          const Gap(AppSpace.s4),
                          Text(
                            studentDueLine(context, student, now),
                            style: t.label.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(AppSpace.s16),
              Padding(
                padding: AppSpace.screen,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: AppIcons.mushaf,
                          value: context.num(student.memorized.length),
                          label: l.statMemorized,
                        ),
                      ),
                      const Gap(AppSpace.s12),
                      Expanded(
                        child: StatTile(
                          icon: AppIcons.check,
                          value: context.num(student.reviews.totalReviewed),
                          label: l.progressReviewedTotal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SectionHeader(l.progressTitle),
              SettingsRow(
                icon: AppIcons.progress,
                title: l.progressTitle,
                onTap:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) => AppScope(
                              state: app,
                              child: ProgressScreen(student: student),
                            ),
                      ),
                    ),
              ),
              SettingsRow(
                icon: AppIcons.export,
                title: l.studentReport,
                onTap:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) => AppScope(
                              state: app,
                              child: ReportScreen(student: student),
                            ),
                      ),
                    ),
              ),
              SettingsRow(
                icon: AppIcons.share,
                title: l.studentShare,
                subtitle: l.studentShareSub,
                onTap: () => _share(context),
              ),
              SectionHeader(l.setSectionReview),
              SettingsRow(
                icon: AppIcons.mushaf,
                title: l.studentMemorized,
                value: context.pages(student.memorized.length),
                onTap: () => _pages(context),
              ),
              SettingsRow(
                icon: AppIcons.clock,
                title: l.setDailyTime,
                value: context.minutes(student.dailyMinutes),
                onTap: () => _minutes(context),
              ),
              SettingsRow(
                icon: AppIcons.info,
                title: l.studentNote,
                subtitle:
                    student.note.isEmpty ? l.studentNoteSub : student.note,
                onTap: () => _note(context),
              ),
              SettingsRow(
                icon: AppIcons.student,
                title: l.studentRename,
                onTap: () => _rename(context),
              ),
              SettingsRow(
                icon: AppIcons.delete,
                title: l.studentArchive,
                onTap: () => _archive(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppBottomSheet(
      title: l.studentNote,
      subtitle: l.studentNoteSub,
      actions: [
        PrimaryButton(
          label: l.save,
          onPressed: () => Navigator.of(context).pop(_controller.text),
        ),
      ],
      child: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        maxLength: 200,
      ),
    );
  }
}
