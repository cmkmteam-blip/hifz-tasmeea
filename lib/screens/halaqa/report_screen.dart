import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../app/app_state.dart';
import '../../app/dates.dart';
import '../../app/l10n.dart';
import '../../data/database.dart' show Mistake;
import '../../halaqa/halaqa.dart';
import '../../halaqa/weekly_report.dart';
import '../../ui/brand/brand_mark.dart';
import '../../ui/components/components.dart';
import 'halaqa_files.dart';

/// A student's weekly report (PLAN 10.5): a card to look at and to send
/// as a PNG through the share sheet.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.student, this.mistakes});

  final Student student;

  /// Preloaded mistakes (screenshots); read from the database otherwise.
  final List<Mistake>? mistakes;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _boundary = GlobalKey();
  late final Future<List<Mistake>> _mistakes =
      widget.mistakes != null
          ? Future.value(widget.mistakes)
          : widget.student.store.allMistakes();
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final box =
          _boundary.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (box == null) return;
      // 360 logical px wide → 1080 px.
      final image = await box.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (png == null || !mounted) return;
      final now = AppState.clock();
      final name = profileFileName(
        widget.student.name,
        now,
      ).replaceFirst(RegExp(r'\.hifz$'), '.png');
      await shareFile(
        context,
        bytes: png.buffer.asUint8List(),
        name: name,
        mimeType: 'image/png',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.student;
    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.studentReport,
        subtitle: studentName(context, s.name),
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: l.reportShare,
        icon: AppIcons.share,
        loading: _busy,
        onPressed: _busy ? null : _send,
      ),
      body: FutureBuilder<List<Mistake>>(
        future: _mistakes,
        builder: (context, snap) {
          if (!snap.hasData) return const SizedBox.shrink();
          final now = AppState.clock();
          final report = WeeklyReport.build(
            logs: s.reviews.logs,
            mistakes: snap.data!,
            now: now,
            memorized: s.memorized.length,
            streak: s.reviews.streak(now),
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.gutter),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: RepaintBoundary(
                  key: _boundary,
                  child: ReportCard(
                    report: report,
                    name: studentName(context, s.name),
                    seed: s.profile.uid ?? '${s.id}',
                    note: s.note,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The report card itself, always on paper (it is printed-like and shared
/// as an image): ornament border, name, the week's numbers, a mistakes
/// sparkline, the ayahs that need care and the teacher's note.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    required this.name,
    required this.seed,
    this.note = '',
  });

  static const double width = 360;

  final WeeklyReport report;
  final String name;
  final String seed;
  final String note;

  @override
  Widget build(BuildContext context) {
    final arabic = AppNumbers.isArabicScript(context);
    return Theme(
      data: AppTheme.build(AppPalette.paper, arabic: arabic),
      child: Builder(builder: _card),
    );
  }

  Widget _card(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: t.title.copyWith(
              fontFeatures: const [ui.FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: t.caption.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -70,
            top: -70,
            child: Ornament(
              size: 220,
              opacity: OrnamentOpacity.strong,
              color: c.accent,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OrnamentStrip(color: c.accent, opacity: 0.6),
                const Gap(AppSpace.s20),
                Row(
                  children: [
                    Monogram(name: name, seed: seed, size: 52),
                    const Gap(AppSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: t.title),
                          Text(
                            '${l.studentReport} · ${l.reportWeekRange(AppDates.dayMonth(context, report.from), AppDates.dayMonth(context, report.to))}',
                            style: t.caption.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(AppSpace.s20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: AppRadius.cardAll,
                    border: Border.all(color: c.hairline),
                  ),
                  child: Row(
                    children: [
                      stat(context.num(report.pagesReviewed), l.reportPages),
                      stat(context.num(report.mistakes), l.reportMistakes),
                      stat(context.num(report.memorized), l.statMemorized),
                    ],
                  ),
                ),
                const Gap(AppSpace.s20),
                Text(l.reportTrend, style: t.label),
                const Gap(AppSpace.s8),
                Sparkline(
                  values: report.trend,
                  color: c.hesitation,
                  semanticLabel: l.reportTrend,
                ),
                const Gap(AppSpace.s20),
                Text(l.reportWeak, style: t.label),
                const Gap(AppSpace.s4),
                if (report.weakAyahs.isEmpty)
                  Text(
                    l.reportNoWeak,
                    style: t.caption.copyWith(color: c.inkMuted),
                  )
                else
                  for (final (ayah, n) in report.weakAyahs)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.s4,
                      ),
                      child: Row(
                        children: [
                          Ornament(
                            kind: OrnamentKind.starFilled,
                            size: 8,
                            opacity: 1,
                            color: c.accent,
                          ),
                          const Gap(AppSpace.s8),
                          Expanded(
                            child: Text(context.surahAyah(ayah), style: t.body),
                          ),
                          Text(
                            context.mistakes(n),
                            style: t.caption.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                if (note.isNotEmpty) ...[
                  const Gap(AppSpace.s16),
                  Container(
                    padding: const EdgeInsets.all(AppSpace.s12),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: AppRadius.cardAll,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.studentNote,
                          style: t.caption.copyWith(color: c.inkMuted),
                        ),
                        const Gap(AppSpace.s4),
                        Text(note, style: t.body),
                      ],
                    ),
                  ),
                ],
                const Gap(AppSpace.s20),
                Row(
                  children: [
                    const ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                      child: BrandMark(size: 20, layer: BrandLayer.full),
                    ),
                    const Gap(AppSpace.s8),
                    Text(
                      l.appName,
                      style: t.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
