import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../review/interim_plan.dart';
import '../../ui/components/components.dart';
import '../../quran_data/pages.dart';
import '../../widgets/read_quran.dart';

/// Today's review, page by page (interim, M2). Recall modes, mistake types
/// and ratings arrive in M4–M5; here each page is read and marked done.
class ReviewSessionScreen extends StatefulWidget {
  const ReviewSessionScreen({super.key, required this.pages});

  /// 0-based mushaf pages still to review today.
  final List<int> pages;

  @override
  State<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends State<ReviewSessionScreen> {
  int _index = 0;
  bool _finished = false;
  late PageController _controller;

  int get _page => widget.pages[_index];

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: mapToDualModePage(_page));
    if (widget.pages.isEmpty) _finished = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    InterimReviewStore.instance.markDone(_page, DateTime.now());
    if (_index + 1 >= widget.pages.length) {
      AppHaptics.success();
      setState(() => _finished = true);
      return;
    }
    setState(() => _index++);
    _controller.jumpToPage(mapToDualModePage(_page));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = AppScope.of(context);
    final reading = AppTheme.build(
      readingPalette(Theme.of(context).brightness),
      arabic: AppNumbers.isArabic(context),
    );

    if (_finished) return _Finished(count: widget.pages.length);

    return AppScaffold(
      padded: false,
      topBar: TopBar(
        title: l.sessionPageOf(
          context.num(_index + 1),
          context.num(widget.pages.length),
        ),
        subtitle: l.readerPage(context.num(_page + 1)),
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: Row(
        children: [
          GhostButton(
            label: l.sessionFinish,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Gap(AppSpace.s12),
          Expanded(
            child: PrimaryButton(
              label:
                  _index + 1 >= widget.pages.length
                      ? l.done
                      : l.sessionNextPage,
              onPressed: _next,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_index) / widget.pages.length,
            minHeight: 2,
          ),
          Expanded(
            child: Theme(
              data: reading,
              child: ColoredBox(
                color: reading.scaffoldBackgroundColor,
                child: FutureBuilder<void>(
                  future: app.loaded,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const SizedBox.shrink();
                    }
                    return LayoutBuilder(
                      builder:
                          (context, constraints) => ReaderViewport(
                            height: constraints.maxHeight,
                            child: ReadQuranWidget(
                              app.model,
                              pageController: _controller,
                              verticalScrollResetFn: () {},
                              pageChangedCallback: (_) {},
                              orientation: Orientation.portrait,
                              onTap: () {},
                            ),
                          ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = context.l10n;
    return AppScaffold(
      bottomAction: PrimaryButton(
        label: l.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: AppMotion.of(context, AppMotion.page),
              curve: AppMotion.enter,
              builder:
                  (context, v, child) => Opacity(
                    opacity: ((v - 0.8) / 0.2).clamp(0.0, 1.0),
                    child: Transform.scale(scale: v, child: child),
                  ),
              child: Ornament(size: 140, opacity: 0.9, color: c.accent),
            ),
            const Gap(AppSpace.s24),
            Semantics(
              header: true,
              child: Text(l.sessionFinishedTitle, style: t.display),
            ),
            const Gap(AppSpace.s8),
            Text(
              l.sessionFinishedBody(context.pages(count)),
              style: t.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.s4),
            Text(
              l.todayDoneBlessing,
              style: t.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
