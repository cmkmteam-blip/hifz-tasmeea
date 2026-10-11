import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../data/database.dart' show Profile;
import '../../halaqa/halaqa.dart';
import '../../models/settings.dart';
import '../../review/session_builder.dart' show PageItem;
import '../../ui/components/components.dart';
import '../progress/progress_screen.dart';
import 'halaqa_files.dart';
import 'peer_screen.dart';
import 'student_screen.dart';

/// The halaqa (PLAN 10): the student list in teacher mode, an introduction
/// otherwise. A tab in teacher mode, else opened from More.
class HalaqaScreen extends StatelessWidget {
  const HalaqaScreen({super.key, this.asTab = false});

  final bool asTab;

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const HalaqaScreen()),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([Settings.instance, Halaqa.instance]),
      builder: (context, _) {
        final teacher = Settings.instance.teacherMode;
        return AppScaffold(
          padded: false,
          topBar: TopBar(
            title: l.navHalaqa,
            ornament: asTab,
            onBack: asTab ? null : () => Navigator.of(context).pop(),
            backLabel: l.back,
          ),
          body: teacher ? const _StudentList() : const _Intro(),
        );
      },
    );
  }

  static Future<void> _add(BuildContext context) async {
    final app = AppScope.read(context);
    final nav = Navigator.of(context);
    final name = await askStudentName(context);
    if (name == null) return;
    final s = await Halaqa.instance.add(name, now: AppState.clock());
    await nav.push(StudentScreen.route(app, s));
  }
}

/// Teacher mode is off: what the halaqa is, and the student's side.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    return ListView(
      padding: EdgeInsets.only(
        bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Padding(
          padding: AppSpace.screen,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppIcon(AppIcons.halaqa, color: c.primary, size: 28),
                    const Gap(AppSpace.s12),
                    Expanded(child: Text(l.setTeacherMode, style: t.heading)),
                  ],
                ),
                const Gap(AppSpace.s12),
                Text(
                  l.halaqaIntroBody,
                  style: t.body.copyWith(color: c.inkMuted),
                ),
                const Gap(AppSpace.s20),
                PrimaryButton(
                  label: l.halaqaTurnOn,
                  onPressed: () {
                    Settings.instance.teacherMode = true;
                    AppScope.read(context).tab = AppState.tabHalaqa;
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        SectionHeader(l.halaqaForStudents),
        const _SendMineRow(),
        _ToolRow(
          icon: AppIcons.import,
          title: l.halaqaReceive,
          subtitle: l.halaqaReceiveSub,
          onTap: () => importStudentFile(context, forSelf: true),
        ),
      ],
    );
  }
}

class _SendMineRow extends StatelessWidget {
  const _SendMineRow();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _ToolRow(
      icon: AppIcons.share,
      title: l.halaqaSendMine,
      subtitle: l.halaqaSendMineSub,
      onTap: () async {
        final app = AppScope.read(context);
        await app.model.save();
        final now = AppState.clock();
        final bytes = await Halaqa.instance.exportSelf(now: now);
        if (!context.mounted) return;
        await shareFile(
          context,
          bytes: bytes,
          name: profileFileName('', now),
          mimeType: 'application/octet-stream',
        );
      },
    );
  }
}

class _StudentList extends StatelessWidget {
  const _StudentList();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = AppScope.read(context);
    final halaqa = Halaqa.instance;
    final students = halaqa.students;
    final now = AppState.clock();
    return ListView(
      padding: EdgeInsets.only(
        bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (students.isEmpty)
          Padding(
            padding: AppSpace.screen,
            child: SizedBox(
              height: 300,
              child: EmptyState(
                message: l.halaqaEmptyTitle,
                detail: l.halaqaEmptyBody,
                actionLabel: l.halaqaAddStudent,
                onAction: () => HalaqaScreen._add(context),
              ),
            ),
          )
        else ...[
          SectionHeader(l.halaqaStudents),
          _ToolRow(
            icon: AppIcons.add,
            title: l.halaqaAddStudent,
            navigates: false,
            onTap: () => HalaqaScreen._add(context),
          ),
          for (final s in students)
            ListenableBuilder(
              listenable: Listenable.merge([s, s.reviews]),
              builder:
                  (context, _) => ListTileRow(
                    leading: Monogram(
                      name: s.name,
                      seed: s.profile.uid ?? '${s.id}',
                    ),
                    title: studentName(context, s.name),
                    subtitle: studentDueLine(context, s, now),
                    navigates: true,
                    onTap:
                        () => Navigator.of(
                          context,
                        ).push(StudentScreen.route(app, s)),
                  ),
            ),
        ],
        SectionHeader(l.halaqaTools),
        _ToolRow(
          icon: AppIcons.progress,
          title: l.halaqaMe,
          onTap:
              () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder:
                      (_) => AppScope(
                        state: app,
                        child: const ProgressScreen(pushed: true),
                      ),
                ),
              ),
        ),
        _ToolRow(
          icon: AppIcons.microphone,
          title: l.halaqaPeer,
          subtitle: l.halaqaPeerSub,
          onTap: () => Navigator.of(context).push(PeerScreen.route(app)),
        ),
        _ToolRow(
          icon: AppIcons.import,
          title: l.halaqaImport,
          onTap: () async {
            final nav = Navigator.of(context);
            final s = await importStudentFile(context);
            if (s != null) await nav.push(StudentScreen.route(app, s));
          },
        ),
        const _SendMineRow(),
        if (halaqa.archived.isNotEmpty)
          _ToolRow(
            icon: AppIcons.student,
            title: l.halaqaArchived,
            subtitle: context.students(halaqa.archived.length),
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (_) => AppScope(state: app, child: const _Archived()),
                  ),
                ),
          ),
      ],
    );
  }
}

/// «٣ صفحات اليوم، نحو ١٠ دقائق» under a student's name.
String studentDueLine(BuildContext context, Student s, DateTime now) {
  final l = context.l10n;
  if (s.memorized.isEmpty) return l.studentNoPages;
  final today = s.today(now);
  if (today.isComplete) return l.studentDoneToday;
  if (today.isEmpty) return l.studentNothingDue;
  final pages = today.remaining.whereType<PageItem>().length;
  if (pages == 0) {
    return l.studentDue(
      context.ayahs(today.remaining.length),
      context.minutes(today.remainingMinutes),
    );
  }
  return l.studentDue(
    context.pages(pages),
    context.minutes(today.remainingMinutes),
  );
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.navigates = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool navigates;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTileRow(
      title: title,
      subtitle: subtitle,
      navigates: navigates,
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: AppRadius.chipAll,
        ),
        child: Center(child: AppIcon(icon, size: 20, color: c.primary)),
      ),
    );
  }
}

/// Archived students: bring back or delete for good.
class _Archived extends StatelessWidget {
  const _Archived();

  Future<void> _actions(BuildContext context, Profile p) async {
    final l = context.l10n;
    final name = studentName(context, p.name);
    final choice = await AppBottomSheet.show<String>(
      context,
      AppBottomSheet(
        title: name,
        actions: [
          Builder(
            builder:
                (context) => PrimaryButton(
                  label: l.studentUnarchive,
                  onPressed: () => Navigator.of(context).pop('back'),
                ),
          ),
          Builder(
            builder:
                (context) => GhostButton(
                  label: l.studentDelete,
                  icon: AppIcons.delete,
                  onPressed: () => Navigator.of(context).pop('delete'),
                ),
          ),
        ],
        child: const SizedBox.shrink(),
      ),
    );
    if (!context.mounted || choice == null) return;
    final now = AppState.clock();
    if (choice == 'back') {
      await Halaqa.instance.unarchive(p.id, now: now);
      return;
    }
    final ok = await AppDialog.show(
      context,
      AppDialog(
        title: l.studentDeleteTitle(name),
        message: l.studentDeleteBody,
        confirmLabel: l.studentDeleteConfirm,
        cancelLabel: l.cancel,
        destructive: true,
      ),
    );
    if (ok == true) await Halaqa.instance.delete(p.id, now: now);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: Halaqa.instance,
      builder: (context, _) {
        final list = Halaqa.instance.archived;
        return AppScaffold(
          padded: false,
          topBar: TopBar(
            title: l.halaqaArchived,
            onBack: () => Navigator.of(context).pop(),
            backLabel: l.back,
          ),
          body: ListView(
            children: [
              for (final p in list)
                ListTileRow(
                  leading: Monogram(name: p.name, seed: p.uid ?? '${p.id}'),
                  title: studentName(context, p.name),
                  onTap: () => _actions(context, p),
                ),
            ],
          ),
        );
      },
    );
  }
}
