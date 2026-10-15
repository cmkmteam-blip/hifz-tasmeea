import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/settings.dart';
import '../pages/main_page.dart';
import '../screens/halaqa/halaqa_screen.dart';
import '../screens/more/more_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/today/today_screen.dart';
import '../ui/components/components.dart';
import '../ui/components/tour_overlay.dart';
import 'app_state.dart';
import 'l10n.dart';
import 'tour.dart';

/// Height of the floating bottom navigation pill, excluding the system inset.
const double kNavHeight = 60;

/// Gap between the pill and the bottom edge (above the system inset).
const double kNavGap = 12;

/// Space the tabs keep free at the bottom: the pill and its gap.
const double kNavReserve = kNavHeight + kNavGap;

/// Bottom navigation with four destinations (PLAN 4.2): Today, Mushaf,
/// Progress, More. The bar floats over the content so hiding it in the
/// Mushaf tab never relayouts the page; the other tabs get matching bottom
/// padding through [MediaQuery].
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _readerChrome = true;

  /// The first-run guide: the current step (index into [tourSteps]), or null
  /// when the guide is not running.
  int? _tourStep;

  /// Where the current step's control is on screen (null: none to point at).
  Rect? _tourRect;

  /// One key per bottom tab, to find where its control is drawn.
  final _navKeys = List.generate(4, (_) => GlobalKey());

  /// The reader is built on first visit and then kept alive.
  bool _readerBuilt = false;
  int? _lastTab;

  /// Keeps the screen on only while the mushaf is shown.
  void _syncWakelock(int tab) {
    if (tab == _lastTab) return;
    final wasReader = _lastTab == AppState.tabMushaf;
    _lastTab = tab;
    if (tab == AppState.tabMushaf) {
      _readerBuilt = true;
      if (wasReader == false) WakelockPlus.enable().catchError((_) {});
    } else if (wasReader) {
      WakelockPlus.disable().catchError((_) {});
    }
  }

  @override
  void initState() {
    super.initState();
    Settings.instance.addListener(_onSettings);
    if (!Settings.instance.tourDone) _tourStep = 0;
  }

  void _nextTourStep() {
    final step = _tourStep;
    if (step == null) return;
    if (step + 1 >= tourSteps.length) {
      _finishTour();
    } else {
      setState(() => _tourStep = step + 1);
    }
  }

  void _finishTour() {
    Settings.instance.tourDone = true;
    setState(() {
      _tourStep = null;
      _tourRect = null;
    });
  }

  /// Finds the bottom-tab control of [tab] on screen, after this frame.
  void _refreshTourRect(int? tab) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Rect? rect;
      if (tab != null) {
        final box =
            _navKeys[tab].currentContext?.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          rect = box.localToGlobal(Offset.zero) & box.size;
        }
      }
      if (rect != _tourRect) setState(() => _tourRect = rect);
    });
  }

  /// The title and body of a step, from its strings.
  (String, String) _tourText(L10n l, String id) => switch (id) {
    'welcome' => (l.tourWelcomeTitle, l.tourWelcomeBody),
    'today' => (l.tourTodayTitle, l.tourTodayBody),
    'mushaf' => (l.tourMushafTitle, l.tourMushafBody),
    'mistake' => (l.tourMistakeTitle, l.tourMistakeBody),
    'progress' => (l.tourProgressTitle, l.tourProgressBody),
    'more' => (l.tourMoreTitle, l.tourMoreBody),
    _ => (l.tourFinishTitle, l.tourFinishBody),
  };

  @override
  void dispose() {
    Settings.instance.removeListener(_onSettings);
    super.dispose();
  }

  bool _teacher = Settings.instance.teacherMode;

  void _onSettings() {
    final teacher = Settings.instance.teacherMode;
    if (teacher != _teacher && mounted) setState(() => _teacher = teacher);
    // Replaying the guide from Settings turns the flag back off.
    if (!Settings.instance.tourDone && _tourStep == null && mounted) {
      setState(() => _tourStep = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.colors;
    final l = context.l10n;
    final mq = MediaQuery.of(context);
    final navVisible = app.tab != AppState.tabMushaf || _readerChrome;
    // Teacher mode: the halaqa takes the Progress slot (PLAN 4.2).
    final teacher = Settings.instance.teacherMode;
    _syncWakelock(app.tab);

    // A step that waits for a tap moves on when that tab opens.
    final step = _tourStep;
    if (step != null && tourSteps[step].isDoneBy(app.tab)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tourStep == step) _nextTourStep();
      });
    }
    final tourNow = step == null ? null : tourSteps[step];
    if (step != null) _refreshTourRect(tourNow?.tab);

    Widget padded(Widget child) => MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(bottom: mq.padding.bottom + kNavReserve),
        viewPadding: mq.viewPadding.copyWith(
          bottom: mq.viewPadding.bottom + kNavReserve,
        ),
      ),
      child: child,
    );

    final tabs = <Widget>[
      padded(const TodayScreen()),
      if (_readerBuilt)
        MainPage(
          model: app.model,
          loaded: app.loaded,
          pageRequest: app.pageRequest,
          highlight: app.highlightAyahs,
          onChromeChanged: (v) => setState(() => _readerChrome = v),
        )
      else
        const SizedBox.shrink(),
      padded(
        teacher ? const HalaqaScreen(asTab: true) : const ProgressScreen(),
      ),
      padded(const MoreScreen()),
    ];

    final destinations = <(IconData, IconData, String)>[
      (AppIcons.today, AppIcons.todayFill, l.navToday),
      (AppIcons.mushaf, AppIcons.mushafFill, l.navMushaf),
      if (teacher)
        (AppIcons.halaqa, AppIcons.halaqaFill, l.navHalaqa)
      else
        (AppIcons.progress, AppIcons.progressFill, l.navProgress),
      (AppIcons.more, AppIcons.moreFill, l.navMore),
    ];

    return PopScope(
      canPop: app.tab == AppState.tabToday,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) app.tab = AppState.tabToday;
      },
      child: Scaffold(
        backgroundColor: c.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(index: app.tab, children: tabs),
            ),
            Positioned(
              left: AppSpace.s20,
              right: AppSpace.s20,
              bottom: kNavGap + mq.padding.bottom,
              child: IgnorePointer(
                ignoring: !navVisible,
                child: AnimatedSlide(
                  offset: navVisible ? Offset.zero : const Offset(0, 2),
                  duration: AppMotion.of(context, AppMotion.standard),
                  curve: navVisible ? AppMotion.enter : AppMotion.exit,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(kNavHeight / 2),
                      border: Border.all(color: c.hairline),
                    ),
                    child: SizedBox(
                      height: kNavHeight,
                      child: Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            Expanded(
                              key: _navKeys[i],
                              child: _NavItem(
                                icon:
                                    app.tab == i
                                        ? destinations[i].$2
                                        : destinations[i].$1,
                                label: destinations[i].$3,
                                selected: app.tab == i,
                                onTap: () => app.tab = i,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (step != null && tourNow != null)
              Positioned.fill(
                child: Builder(
                  builder: (context) {
                    final l = context.l10n;
                    final (title, body) = _tourText(l, tourNow.id);
                    final last = step == tourSteps.length - 1;
                    return TourOverlay(
                      index: step,
                      total: tourSteps.length,
                      title: title,
                      body: body,
                      skipLabel: l.tourSkip,
                      bottomReserve: kNavReserve + mq.padding.bottom,
                      hint: tourNow.waitsForTap ? l.tourTapHint : null,
                      target: _tourRect,
                      nextLabel:
                          tourNow.waitsForTap
                              ? null
                              : (last ? l.tourFinish : l.tourNext),
                      onNext: tourNow.waitsForTap ? null : _nextTourStep,
                      onSkip: _finishTour,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One bottom-navigation item: an icon, and its label only when selected.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(kNavHeight / 2),
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.micro),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: selected ? c.surfaceAlt : null,
                  borderRadius: BorderRadius.circular(kNavHeight / 2),
                ),
                child: AppIcon(
                  icon,
                  color: selected ? c.primary : c.inkMuted,
                  size: 22,
                ),
              ),
              if (selected)
                Text(
                  label,
                  style: t.caption.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
