import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/settings.dart';
import '../pages/main_page.dart';
import '../screens/halaqa/halaqa_screen.dart';
import '../screens/more/more_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/today/today_screen.dart';
import '../ui/components/components.dart';
import 'app_state.dart';
import 'l10n.dart';

/// Height of the bottom navigation, excluding the system inset.
const double kNavHeight = 72;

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
  }

  @override
  void dispose() {
    Settings.instance.removeListener(_onSettings);
    super.dispose();
  }

  bool _teacher = Settings.instance.teacherMode;

  void _onSettings() {
    final teacher = Settings.instance.teacherMode;
    if (teacher != _teacher && mounted) setState(() => _teacher = teacher);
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

    Widget padded(Widget child) => MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(bottom: mq.padding.bottom + kNavHeight),
        viewPadding: mq.viewPadding.copyWith(
          bottom: mq.viewPadding.bottom + kNavHeight,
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
          onChromeChanged: (v) => setState(() => _readerChrome = v),
        )
      else
        const SizedBox.shrink(),
      padded(
        teacher ? const HalaqaScreen(asTab: true) : const ProgressScreen(),
      ),
      padded(const MoreScreen()),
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
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !navVisible,
                child: AnimatedSlide(
                  offset: navVisible ? Offset.zero : const Offset(0, 1),
                  duration: AppMotion.of(context, AppMotion.standard),
                  curve: navVisible ? AppMotion.enter : AppMotion.exit,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.hairline)),
                    ),
                    child: NavigationBar(
                      height: kNavHeight,
                      selectedIndex: app.tab,
                      onDestinationSelected: (i) => app.tab = i,
                      labelBehavior:
                          NavigationDestinationLabelBehavior.alwaysShow,
                      destinations: [
                        NavigationDestination(
                          icon: const AppIcon(AppIcons.today),
                          selectedIcon: AppIcon(
                            AppIcons.todayFill,
                            color: c.primary,
                          ),
                          label: l.navToday,
                        ),
                        NavigationDestination(
                          icon: const AppIcon(AppIcons.mushaf),
                          selectedIcon: AppIcon(
                            AppIcons.mushafFill,
                            color: c.primary,
                          ),
                          label: l.navMushaf,
                        ),
                        if (teacher)
                          NavigationDestination(
                            icon: const AppIcon(AppIcons.halaqa),
                            selectedIcon: AppIcon(
                              AppIcons.halaqaFill,
                              color: c.primary,
                            ),
                            label: l.navHalaqa,
                          )
                        else
                          NavigationDestination(
                            icon: const AppIcon(AppIcons.progress),
                            selectedIcon: AppIcon(
                              AppIcons.progressFill,
                              color: c.primary,
                            ),
                            label: l.navProgress,
                          ),
                        NavigationDestination(
                          icon: const AppIcon(AppIcons.more),
                          selectedIcon: AppIcon(
                            AppIcons.moreFill,
                            color: c.primary,
                          ),
                          label: l.navMore,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
