import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../models/quiz.dart';
import '../../models/routing.dart';
import '../../models/settings.dart';
import '../../pages/page_constants.dart';
import '../../quran_data/pages.dart';
import '../../review/recall.dart';
import '../../review/session_builder.dart';
import '../../ui/brand/brand_mark.dart';
import '../../ui/components/components.dart';
import '../../widgets/search_dialog.dart';
import '../halaqa/halaqa_screen.dart';
import '../mutashabihat/mutashabihat_screen.dart';
import '../review/review_session_screen.dart';
import '../review/surah_test_screen.dart';
import '../settings/settings_screen.dart';
import '../tasmee/tasmee_screen.dart';

/// Version shown in About; keep in step with pubspec.yaml.
const String appVersion = '0.1.0';

/// The only outbound reference in the app, shown as copyable text (M0).
const String sourceCodeUrl = 'https://github.com/cmkmteam-blip/hifz-tasmeea';

/// More (PLAN 4.2): study tools and app entries.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  /// Practice (the upstream quiz, PLAN 7): random pages of the chosen
  /// juz in the "next ayah" or "ayah ending" mode, rated like a review.
  Future<void> _quiz(BuildContext context) async {
    final app = AppScope.read(context);
    final nav = Navigator.of(context);
    final args = await nav.pushNamed(quizSelectionPage) as QuizCreationArgs?;
    if (args == null || args.selectedParas.isEmpty) return;
    final pages = practicePages(
      args.selectedParas,
      memorized: Settings.instance.memorizedPages,
      mushaf: Settings.instance.mushaf,
    );
    final mode = switch (args.mode) {
      QuizMode.endAyah => RecallMode.ayahEnding,
      QuizMode.nextAyah => RecallMode.nextAyah,
      QuizMode.mix =>
        Random().nextBool() ? RecallMode.nextAyah : RecallMode.ayahEnding,
    };
    await nav.push(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(
                items: [for (final p in pages) PageItem(p, PageReason.due)],
                initialMode: mode,
                practice: true,
              ),
            ),
      ),
    );
  }

  /// Up to [count] random pages of [paras] (1-based juz), memorized ones
  /// when there are any.
  static List<int> practicePages(
    List<int> paras, {
    required List<int> memorized,
    required Mushaf mushaf,
    int count = 10,
    Random? random,
  }) {
    final inJuz = [
      for (final para in paras)
        for (var i = 0; i < pageCountForPara(para - 1, mushaf); i++)
          paraStartPage(para - 1, mushaf) + i,
    ];
    final known = memorized.toSet();
    final pool = inJuz.where(known.contains).toList();
    final pick = (pool.isEmpty ? inJuz : pool)..shuffle(random ?? Random());
    return (pick.take(count).toList()..sort());
  }

  Future<void> _search(BuildContext context) async {
    final app = AppScope.read(context);
    final result = await showDialog<SearchDialogResult>(
      context: context,
      builder: (_) => const SearchDialog(),
    );
    if (result == null || result.term.isEmpty || !context.mounted) return;
    Navigator.pushNamed(
      context,
      openSearchPage,
      arguments: QuranSearchPageArgs(
        searchTerm: result.term,
        model: app.model,
        wholeWord: result.wholeWord,
      ),
    );
  }

  Future<void> _marked(BuildContext context) async {
    final app = AppScope.read(context);
    final para =
        paraForPage(
          Settings.instance.currentReadingPage,
          Settings.instance.mushaf,
        ) +
        1;
    final page =
        await Navigator.pushNamed(
              context,
              markedAyahsPage,
              arguments: {'model': app.model, 'para': para},
            )
            as int?;
    if (page != null) app.openMushafAt(page);
  }

  Future<void> _bookmarks(BuildContext context) async {
    final app = AppScope.read(context);
    final page =
        await Navigator.pushNamed(context, bookmarksPage, arguments: app.model)
            as int?;
    if (page != null) app.openMushafAt(page);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = AppScope.read(context);
    return AppScaffold(
      padded: false,
      topBar: TopBar(title: l.moreTitle, ornament: true),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: AppSpace.s24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          SectionHeader(l.moreSectionStudy),
          // In teacher mode the halaqa is a tab of its own.
          ListenableBuilder(
            listenable: Settings.instance,
            builder:
                (context, _) =>
                    Settings.instance.teacherMode
                        ? const SizedBox.shrink()
                        : _MoreRow(
                          icon: AppIcons.halaqa,
                          title: l.moreHalaqa,
                          subtitle: l.moreHalaqaSub,
                          onTap:
                              () => Navigator.of(
                                context,
                              ).push(HalaqaScreen.route(app)),
                        ),
          ),
          _MoreRow(
            icon: AppIcons.microphone,
            title: l.tasmeeTitle,
            subtitle: l.tasmeeNotInstalledTitle,
            onTap: () => Navigator.of(context).push(TasmeeScreen.route()),
          ),
          _MoreRow(
            icon: AppIcons.similar,
            title: l.moreMutashabihat,
            subtitle: l.moreMutashabihatSub,
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (_) => AppScope(
                          state: app,
                          child: const MutashabihatScreen(),
                        ),
                  ),
                ),
          ),
          _MoreRow(
            icon: AppIcons.mistake,
            title: l.moreMarked,
            subtitle: l.moreMarkedSub,
            onTap: () => _marked(context),
          ),
          _MoreRow(
            icon: AppIcons.bookmark,
            title: l.moreBookmarks,
            onTap: () => _bookmarks(context),
          ),
          _MoreRow(
            icon: AppIcons.target,
            title: l.moreQuiz,
            subtitle: l.moreQuizSub,
            onTap: () => _quiz(context),
          ),
          _MoreRow(
            icon: AppIcons.target,
            title: l.moreSurahTest,
            subtitle: l.moreSurahTestSub,
            onTap: () => Navigator.of(context).push(SurahTestScreen.route(app)),
          ),
          _MoreRow(
            icon: AppIcons.search,
            title: l.moreSearch,
            onTap: () => _search(context),
          ),
          SectionHeader(l.moreSectionApp),
          _MoreRow(
            icon: AppIcons.settings,
            title: l.moreSettings,
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (_) =>
                            AppScope(state: app, child: const SettingsScreen()),
                  ),
                ),
          ),
          _MoreRow(
            icon: AppIcons.info,
            title: l.moreAbout,
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
          ),
        ],
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTileRow(
      title: title,
      subtitle: subtitle,
      navigates: true,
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

/// About: the mark, version, privacy promise, licenses and source.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.moreAbout,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      body: ListView(
        children: [
          const Gap(AppSpace.s24),
          const Center(
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(28)),
              child: BrandMark(size: 104, layer: BrandLayer.full),
            ),
          ),
          const Gap(AppSpace.s16),
          Text(l.appName, style: t.title, textAlign: TextAlign.center),
          Text(
            '${l.setVersion} ${AppNumbers.digits(appVersion, arabic: AppNumbers.isArabic(context))}',
            style: t.caption.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.s24),
          Padding(
            padding: AppSpace.screen,
            child: AppCard(
              tone: true,
              child: Row(
                children: [
                  AppIcon(AppIcons.shield, color: c.primary),
                  const Gap(AppSpace.s12),
                  Expanded(child: Text(l.setPrivacyBody, style: t.label)),
                ],
              ),
            ),
          ),
          const Gap(AppSpace.s16),
          SettingsRow(
            icon: AppIcons.license,
            title: l.setLicenses,
            onTap:
                () => showLicensePage(
                  context: context,
                  applicationName: l.appName,
                  applicationVersion: appVersion,
                ),
          ),
          SettingsRow(
            icon: AppIcons.code,
            title: l.setSourceCode,
            control: IconButtonRound(
              icon: AppIcons.copy,
              semanticLabel: l.copy,
              onPressed: () async {
                await Clipboard.setData(
                  const ClipboardData(text: sourceCodeUrl),
                );
                if (context.mounted) AppToast.show(context, l.copied);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpace.gutter + 36 + AppSpace.s16,
              end: AppSpace.gutter,
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                sourceCodeUrl,
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
