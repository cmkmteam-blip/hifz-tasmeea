import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../app/languages.dart';
import '../../app/reminders.dart';
import '../../data/hifz_file.dart';
import '../../data/hifz_store.dart';
import '../../models/settings.dart';
import '../../quran_data/bundled_translations.dart';
import '../../quran_data/quran_text.dart';
import '../../ui/components/components.dart';
import '../../review/recall.dart';
import '../../review/session_builder.dart' show ReviewOrder;
import '../onboarding/memorized_selector.dart';
import '../review/review_session_screen.dart' show recallModeLabel;
import '../../app/tour_controller.dart';
import '../onboarding/onboarding_flow.dart';

/// Settings (PLAN 4.6), grouped: appearance, mushaf, review, comfort,
/// data. Choices open a calm bottom sheet instead of dropdowns.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final s = Settings.instance;
        return AppScaffold(
          padded: false,
          topBar: TopBar(
            title: l.settingsTitle,
            onBack: () => Navigator.of(context).pop(),
            backLabel: l.back,
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpace.s32),
            children: [
              SectionHeader(l.setSectionAppearance),
              SettingsRow(
                icon: AppIcons.palette,
                title: l.setTheme,
                value: _themeLabel(l, s.themeMode),
                onTap:
                    () => _choose<ThemeMode>(
                      context,
                      title: l.setTheme,
                      current: s.themeMode,
                      options: [
                        for (final m in ThemeMode.values)
                          (m, _themeLabel(l, m)),
                      ],
                      onSelected: (m) => s.themeMode = m,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.language,
                title: l.setLanguage,
                value: appLanguage(s.language).nativeName,
                onTap:
                    () => _choose<String>(
                      context,
                      title: l.setLanguage,
                      current: s.language,
                      options: [
                        for (final lang in appLanguageList)
                          (lang.code, lang.nativeName),
                      ],
                      onSelected: (v) => s.language = v,
                    ),
              ),
              SectionHeader(l.setSectionMushaf),
              SettingsRow(
                icon: AppIcons.mushaf,
                title: l.setMushafLayout,
                value: _mushafLabel(l, s.mushaf),
                onTap:
                    () => _choose<Mushaf>(
                      context,
                      title: l.setMushafLayout,
                      current: s.mushaf,
                      options: [
                        for (final m in [
                          Mushaf.Uthmani15Line,
                          Mushaf.Indopak16Line,
                          Mushaf.Indopak15Line,
                          Mushaf.Indopak13Line,
                        ])
                          (m, _mushafLabel(l, m)),
                      ],
                      onSelected: (m) => _changeMushaf(m),
                    ),
              ),
              SettingsRow(
                icon: AppIcons.moon,
                title: l.setReadingTheme,
                value: _readingLabel(l, s.readingTheme),
                onTap:
                    () => _choose<ReadingTheme>(
                      context,
                      title: l.setReadingTheme,
                      current: s.readingTheme,
                      options: [
                        for (final r in ReadingTheme.values)
                          (r, _readingLabel(l, r)),
                      ],
                      onSelected: (r) => s.readingTheme = r,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.forward,
                title: l.setPageTransition,
                value:
                    s.pageTransition == PageTransition.slide
                        ? l.transitionSlide
                        : l.transitionTurn,
                onTap:
                    () => _choose<PageTransition>(
                      context,
                      title: l.setPageTransition,
                      current: s.pageTransition,
                      options: [
                        (PageTransition.slide, l.transitionSlide),
                        (PageTransition.turn, l.transitionTurn),
                      ],
                      onSelected: (v) => s.pageTransition = v,
                    ),
              ),
              _SwitchRow(
                icon: AppIcons.textSize,
                title: l.setReflow,
                subtitle: l.setReflowSub,
                value: s.reflowMode,
                onChanged: (v) => s.reflowMode = v,
              ),
              SettingsRow(
                icon: AppIcons.textSize,
                title: l.setFontSize,
                subtitle: s.reflowMode ? null : l.setFontSizeSub,
                value: s.reflowMode ? context.num(s.fontSize) : null,
                onTap:
                    !s.reflowMode
                        ? null
                        : () => _choose<int>(
                          context,
                          title: l.setFontSize,
                          current: s.fontSize,
                          options: [
                            for (final f in [24, 28, 30, 32, 34, 36, 38])
                              (f, context.num(f)),
                          ],
                          onSelected: (f) => s.fontSize = f,
                        ),
              ),
              _SwitchRow(
                icon: AppIcons.eye,
                title: l.setTapTranslation,
                subtitle: l.setTapTranslationSub,
                value: s.tapToShowTranslation,
                onChanged: (v) => s.tapToShowTranslation = v,
              ),
              _SwitchRow(
                icon: AppIcons.mistake,
                title: l.setShowMistakes,
                value: s.showMistakes,
                onChanged: (v) => s.showMistakes = v,
              ),
              _SwitchRow(
                icon: AppIcons.similar,
                title: l.setColorMutashabihat,
                value: s.colorMutashabihat,
                onChanged: (v) => s.colorMutashabihat = v,
              ),
              KeyedSubtree(
                key: TourController.instance.translationKey,
                child: SettingsRow(
                  icon: AppIcons.language,
                  title: l.setTranslation,
                  value:
                      s.translationFile.isEmpty
                          ? bundledTranslationName(s.language)
                          : s.translationFile
                              .split(Platform.pathSeparator)
                              .last,
                  onTap: () {
                    TourController.instance.onEvent('translationOpened');
                    AppBottomSheet.show<void>(
                      context,
                      const _TranslationSheet(),
                    );
                  },
                ),
              ),
              SectionHeader(l.setSectionReview),
              KeyedSubtree(
                key: TourController.instance.teacherKey,
                child: _SwitchRow(
                  icon: AppIcons.halaqa,
                  title: l.setTeacherMode,
                  subtitle: l.setTeacherModeSub,
                  value: s.teacherMode,
                  onChanged: (v) => s.teacherMode = v,
                ),
              ),
              SettingsRow(
                icon: AppIcons.mushaf,
                title: l.setMemorized,
                value: _memorizedLabel(context, s),
                onTap:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MemorizedEditorScreen(),
                      ),
                    ),
              ),
              SettingsRow(
                icon: AppIcons.clock,
                title: l.setDailyTime,
                value: context.minutes(s.dailyMinutes),
                onTap:
                    () => _choose<int>(
                      context,
                      title: l.setDailyTime,
                      current: s.dailyMinutes,
                      options: [
                        for (final m in [10, 20, 30, 45, 60])
                          (m, context.minutes(m)),
                      ],
                      onSelected: (m) => s.dailyMinutes = m,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.target,
                title: l.setRetention,
                value: AppNumbers.percent(context, s.desiredRetention),
                onTap:
                    () => _choose<double>(
                      context,
                      title: l.setRetention,
                      subtitle: l.setRetentionHelp,
                      current: s.desiredRetention,
                      options: [
                        for (final r in [0.85, 0.88, 0.90, 0.92, 0.95])
                          (r, AppNumbers.percent(context, r)),
                      ],
                      onSelected: (r) => s.desiredRetention = r,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.target,
                title: l.setReviewOrder,
                value: reviewOrderLabel(l, s.reviewOrder),
                onTap:
                    () => _choose<ReviewOrder>(
                      context,
                      title: l.setReviewOrder,
                      subtitle: l.setReviewOrderHelp,
                      current: s.reviewOrder,
                      options: [
                        for (final o in ReviewOrder.values)
                          (o, reviewOrderLabel(l, o)),
                      ],
                      onSelected: (o) => s.reviewOrder = o,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.bell,
                title: l.setReminder,
                value:
                    s.reminderTime == null
                        ? l.setReminderOff
                        : AppNumbers.digits(
                          s.reminderTime!,
                          arabic: AppNumbers.isArabic(context),
                        ),
                onTap:
                    () => AppBottomSheet.show<void>(
                      context,
                      const _ReminderSheet(),
                    ),
              ),
              SettingsRow(
                icon: AppIcons.eyeSlash,
                title: l.setRecallMode,
                value: recallModeLabel(
                  l,
                  RecallMode.values.asNameMap()[s.recallMode] ??
                      RecallMode.hide,
                ),
                onTap:
                    () => _choose<String>(
                      context,
                      title: l.setRecallMode,
                      current: s.recallMode,
                      options: [
                        for (final m in RecallMode.recall)
                          (m.name, recallModeLabel(l, m)),
                      ],
                      onSelected: (m) => s.recallMode = m,
                    ),
              ),
              SettingsRow(
                icon: AppIcons.textSize,
                title: l.setGapRatio,
                value: AppNumbers.percent(context, s.gapRatio),
                onTap:
                    () => _choose<double>(
                      context,
                      title: l.setGapRatio,
                      current: s.gapRatio,
                      options: [
                        for (final r in [0.15, 0.20, 0.25, 0.30])
                          (r, AppNumbers.percent(context, r)),
                      ],
                      onSelected: (r) => s.gapRatio = r,
                    ),
              ),
              SectionHeader(l.setSectionComfort),
              _SwitchRow(
                icon: AppIcons.vibrate,
                title: l.setHaptics,
                value: s.haptics,
                onChanged: (v) => s.haptics = v,
              ),
              _SwitchRow(
                icon: AppIcons.refresh,
                title: l.setReduceMotion,
                value: s.reduceMotion,
                onChanged: (v) => s.reduceMotion = v,
              ),
              SettingsRow(
                icon: AppIcons.info,
                title: l.settingsTour,
                subtitle: l.settingsTourSub,
                onTap: () => _replayTour(context),
              ),
              SectionHeader(l.setSectionData),
              SettingsRow(
                icon: AppIcons.export,
                title: l.setBackup,
                subtitle: l.setBackupSub,
                onTap: () => _backup(context),
              ),
              SettingsRow(
                icon: AppIcons.import,
                title: l.setRestore,
                subtitle: l.setRestoreSub,
                onTap: () => _restore(context),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _themeLabel(L10n l, ThemeMode m) => switch (m) {
    ThemeMode.system => l.themeSystem,
    ThemeMode.light => l.themeLight,
    ThemeMode.dark => l.themeDark,
  };

  static String _readingLabel(L10n l, ReadingTheme r) => switch (r) {
    ReadingTheme.auto => l.readingAuto,
    ReadingTheme.paper => l.readingPaper,
    ReadingTheme.sepia => l.readingSepia,
    ReadingTheme.night => l.readingNight,
  };

  static String _mushafLabel(L10n l, Mushaf m) => switch (m) {
    Mushaf.Uthmani15Line => l.mushafUthmani15,
    Mushaf.Indopak16Line => l.mushafIndopak16,
    Mushaf.Indopak15Line => l.mushafIndopak15,
    Mushaf.Indopak13Line => l.mushafIndopak13,
  };

  static String _memorizedLabel(BuildContext context, Settings s) {
    final pages = s.memorizedPages;
    if (pages.isEmpty) return context.l10n.onbSummaryNone;
    final juz = MemorizedPages.fullJuz(pages, s.mushaf).length;
    return juz > 0 ? context.juz(juz) : context.pages(pages.length);
  }

  /// Memorized pages are stored per mushaf layout; convert by juz so a
  /// layout change keeps what the user knows.
  static void _changeMushaf(Mushaf m) {
    final s = Settings.instance;
    if (m == s.mushaf) return;
    final juz = MemorizedPages.fullJuz(s.memorizedPages, s.mushaf);
    s.mushaf = m;
    s.memorizedPages = MemorizedPages.forJuz(juz, m);
  }

  static Future<void> _choose<T>(
    BuildContext context, {
    required String title,
    String? subtitle,
    required T current,
    required List<(T, String)> options,
    required ValueChanged<T> onSelected,
  }) {
    return AppBottomSheet.show<void>(
      context,
      AppBottomSheet(
        title: title,
        subtitle: subtitle,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (value, label) in options)
              Semantics(
                selected: value == current,
                inMutuallyExclusiveGroup: true,
                child: ListTileRow(
                  title: label,
                  trailing:
                      value == current
                          ? AppIcon(
                            AppIcons.check,
                            color: context.colors.primary,
                          )
                          : null,
                  onTap: () {
                    onSelected(value);
                    Navigator.of(context).pop();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Exports everything as a `.hifz` file the user saves where they like
  /// (PLAN 5.4).
  static Future<void> _backup(BuildContext context) async {
    final l = context.l10n;
    final app = AppScope.read(context);
    try {
      // Write pending changes first so the file has everything.
      await Settings.instance.save();
      await app.model.save();
      final now = AppState.clock();
      final json = await HifzFile.export(HifzStore.instance, now: now);
      final bytes = Uint8List.fromList(HifzFile.encode(json));
      final name = HifzFile.fileName(now);
      final path = await FilePicker.platform.saveFile(
        dialogTitle: l.setBackup,
        fileName: name,
        bytes: bytes,
      );
      if (path == null) return;
      // Desktop pickers only return the path.
      if (!Platform.isAndroid && !Platform.isIOS) {
        await File(path).writeAsBytes(bytes, flush: true);
      }
      if (context.mounted) AppToast.show(context, l.setBackupDone);
    } catch (e) {
      if (context.mounted) _error(context, '$e');
    }
  }

  /// Restores a `.hifz` file, or a JSON backup from the upstream app.
  static Future<void> _restore(BuildContext context) async {
    final l = context.l10n;
    final app = AppScope.read(context);
    try {
      try {
        await FilePicker.platform.clearTemporaryFiles();
      } catch (_) {}
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: l.setRestorePick,
        type: FileType.any, // allowedExtensions fails on Android <= 9
        withData: true,
      );
      final file = result?.files.firstOrNull;
      if (file == null || !context.mounted) return;
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      if (!context.mounted) return;
      final contents = HifzFile.decode(bytes);
      switch (contents) {
        case HifzContents(isProfile: true):
          if (context.mounted) _message(context, l.setRestoreProfile);
          return;
        case HifzContents():
          final ok = await AppDialog.show(
            context,
            AppDialog(
              title: l.setRestoreConfirmTitle,
              message: l.setRestoreConfirmBody,
              confirmLabel: l.setRestoreConfirm,
              cancelLabel: l.cancel,
              destructive: true,
            ),
          );
          if (ok != true) return;
          Settings.instance.timer?.cancel();
          app.model.timer?.cancel();
          await HifzFile.import(HifzStore.instance, contents);
          await app.reloadFromStore();
        case LegacyContents(:final json):
          await _restoreLegacy(app, json);
      }
      if (context.mounted) {
        AppToast.show(context, l.setRestoreDone(file.name));
      }
    } on HifzFileException catch (e) {
      if (!context.mounted) return;
      _message(
        context,
        e.error == HifzFileError.tooNew
            ? l.setRestoreTooNew
            : l.setRestoreUnknown,
      );
    } catch (e) {
      if (context.mounted) _error(context, '$e');
    }
  }

  /// Upstream backups: `{"db": ..., "settings": ...}` or a bare
  /// `ayatsdb.json`. Marks are merged into the database like edits.
  static Future<void> _restoreLegacy(
    AppState app,
    Map<String, dynamic> json,
  ) async {
    final s = Settings.instance;
    final model = app.model;
    if (json.containsKey('db')) {
      final restored = Map<String, dynamic>.from(json['settings'] as Map);
      // Backups from the upstream app have no onboarding/language keys;
      // keep this device's answers for those.
      restored.putIfAbsent('onboardingDone', () => s.onboardingDone);
      restored.putIfAbsent('language', () => s.language);
      restored.putIfAbsent('memorizedPages', () => s.memorizedPages);
      s.initFromJson(restored, notify: true);
      await s.save();
    }
    // Word indexes are checked against the mushaf text.
    QuranText.instance.loadData(s.mushaf);
    model.resetfromJson((json['db'] as Map?)?.cast<String, dynamic>() ?? json);
    await model.save();
  }

  static void _message(BuildContext context, String message) {
    final l = context.l10n;
    AppDialog.show(
      context,
      AppDialog(title: l.setRestore, message: message, confirmLabel: l.ok),
    );
  }

  static void _error(BuildContext context, String detail) {
    final l = context.l10n;
    AppDialog.show(
      context,
      AppDialog(
        title: l.errorTitle,
        message: l.errorWithDetail(detail),
        confirmLabel: l.ok,
      ),
    );
  }
}

/// Daily reminder (PLAN 9.2): a time, or off. Turning it on asks for the
/// Android 13+ notification permission.
class _ReminderSheet extends StatelessWidget {
  const _ReminderSheet();

  /// Picks the first (default Fajr-ish 7:00) or second (default Maghrib-ish
  /// 19:00) daily time. The app suggests Fajr and Maghrib, the user chooses.
  Future<void> _pick(BuildContext context, {required bool second}) async {
    final s = Settings.instance;
    final l = context.l10n;
    final stored = second ? s.reminderTime2 : s.reminderTime;
    final current =
        ReminderPlanner.parseTime(stored) ?? (second ? (19, 0) : (7, 0));
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.$1, minute: current.$2),
      initialEntryMode: TimePickerEntryMode.dial,
    );
    if (picked == null || !context.mounted) return;
    final granted = await Reminders.instance.requestPermission();
    if (!context.mounted) return;
    if (!granted && Reminders.supported) {
      AppToast.show(context, l.setReminderDenied, icon: AppIcons.bell);
      return;
    }
    String two(int n) => n.toString().padLeft(2, '0');
    final value = '${two(picked.hour)}:${two(picked.minute)}';
    if (second) {
      s.reminderTime2 = value;
    } else {
      s.reminderTime = value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.text;
    final c = context.colors;
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final s = Settings.instance;
        final arabic = AppNumbers.isArabic(context);
        final first = s.reminderTime;
        final second = s.reminderTime2;
        return AppBottomSheet(
          title: l.setReminder,
          subtitle: l.setReminderBody,
          actions: [
            if (first == null)
              PrimaryButton(
                label: l.setReminderOn,
                icon: AppIcons.bell,
                onPressed: () => _pick(context, second: false),
              )
            else ...[
              if (second == null)
                SecondaryButton(
                  label: l.setReminderAdd,
                  onPressed: () => _pick(context, second: true),
                )
              else
                SecondaryButton(
                  label: l.setReminderRemove,
                  onPressed: () => s.reminderTime2 = null,
                ),
              GhostButton(
                label: l.setReminderStop,
                onPressed: () {
                  s.reminderTime = null;
                  s.reminderTime2 = null;
                },
              ),
            ],
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (first == null)
                Center(child: Text(l.setReminderOff, style: t.display))
              else ...[
                ListTileRow(
                  title:
                      '${l.setReminderSlot1}: ${AppNumbers.digits(first, arabic: arabic)}',
                  onTap: () => _pick(context, second: false),
                ),
                if (second != null)
                  ListTileRow(
                    title:
                        '${l.setReminderSlot2}: ${AppNumbers.digits(second, arabic: arabic)}',
                    onTap: () => _pick(context, second: true),
                  ),
                const Gap(AppSpace.s12),
                Text(
                  l.setReminderAdvice,
                  style: t.caption.copyWith(color: c.inkMuted),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: ListTileRow(
        title: title,
        subtitle: subtitle,
        onTap: () => onChanged(!value),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: AppRadius.chipAll,
          ),
          child: Center(child: AppIcon(icon, size: 20, color: c.primary)),
        ),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// Load a Tanzil text translation or go back to the bundled one.
class _TranslationSheet extends StatefulWidget {
  const _TranslationSheet();

  @override
  State<_TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<_TranslationSheet> {
  String? _error;

  Future<void> _load() async {
    final l = context.l10n;
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: l.trPick,
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    final path = result?.paths.firstOrNull;
    if (path == null) return;
    final lines = File(path).readAsLinesSync();
    if (lines.length < 6237) {
      setState(() => _error = l.trInvalid);
      return;
    }
    Settings.instance.translationFile = path;
    if (mounted) {
      Navigator.of(context).pop();
      AppToast.show(context, l.trLoaded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    return AppBottomSheet(
      title: l.trTitle,
      subtitle: l.trBody,
      actions: [
        PrimaryButton(label: l.trLoad, onPressed: _load),
        SecondaryButton(
          label: l.trRestoreDefault,
          onPressed: () {
            Settings.instance.translationFile = '';
            Navigator.of(context).pop();
            AppToast.show(context, l.trRestored);
          },
        ),
      ],
      child:
          _error == null
              ? const SizedBox.shrink()
              : Text(_error!, style: t.label.copyWith(color: c.mistake)),
    );
  }
}

/// Localized name of a review order.
String reviewOrderLabel(L10n l, ReviewOrder o) => switch (o) {
  ReviewOrder.weakest => l.orderWeakest,
  ReviewOrder.hardest => l.orderHardest,
  ReviewOrder.easiest => l.orderEasiest,
};

/// Shows the first-run guide again: back to the Today tab, where it starts.
void _replayTour(BuildContext context) {
  final app = AppScope.read(context);
  app.tab = AppState.tabToday;
  Settings.instance.tourDone = false;
  TourController.instance.start(context);
  Navigator.of(context).popUntil((route) => route.isFirst);
}
