import 'package:flutter/material.dart';

import '../models/settings.dart';
import '../ui/components/tour_overlay.dart';
import 'app_state.dart';
import 'l10n.dart';
import 'tour.dart';

/// Space the bottom bar takes (see kNavReserve in home_shell.dart); the tour
/// card sits above it.
const _navReserve = 72.0;

/// Runs the first-run guide (lib/app/tour.dart) over every screen, Settings
/// included. The student moves on by doing what each step asks.
class TourController extends ChangeNotifier {
  TourController._();

  static final TourController instance = TourController._();

  /// One key per bottom tab (Today, Mushaf, Progress or Halaqa, More).
  final navKeys = List.generate(4, (_) => GlobalKey());

  /// The controls inside the screens the tour sends the student to.
  final settingsKey = GlobalKey();
  final translationKey = GlobalKey();
  final teacherKey = GlobalKey();

  int? _step;
  Rect? _rect;
  AppState? _app;
  OverlayEntry? _entry;

  /// The step being shown (index into [tourSteps]), or null when not running.
  int? get step => _step;

  /// Where the current step's control is on screen, or null.
  Rect? get rect => _rect;

  TourStep? get current => _step == null ? null : tourSteps[_step!];

  /// Starts the guide from the first step, over the whole app.
  void start(BuildContext context) {
    if (_entry != null) return;
    final app = AppScope.read(context);
    _app = app..addListener(_onTab);
    _step = 0;
    _rect = null;
    _entry = OverlayEntry(builder: (_) => _TourLayer(controller: this));
    Overlay.of(context, rootOverlay: true).insert(_entry!);
    notifyListeners();
  }

  /// Moves to the next step, or finishes after the last one.
  void next() {
    final s = _step;
    if (s == null) return;
    if (s + 1 >= tourSteps.length) {
      finish();
      return;
    }
    _step = s + 1;
    _rect = null;
    notifyListeners();
  }

  /// Ends the guide and remembers that it was done.
  void finish() {
    Settings.instance.tourDone = true;
    _app?.removeListener(_onTab);
    _app = null;
    _entry?.remove();
    _entry = null;
    _step = null;
    _rect = null;
    notifyListeners();
  }

  /// The app reports that the student opened [name] (a screen or a sheet).
  void onEvent(String name) {
    final c = current;
    if (c != null && c.isDoneByEvent(name)) next();
  }

  /// A tab opened; a step waiting for that tab moves on.
  void _onTab() {
    final c = current;
    final app = _app;
    if (c == null || app == null || !c.isDoneByTab(app.tab)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (current == c) next();
    });
  }

  /// The step whose control was already scrolled into view.
  int? _revealedStep;

  /// Finds where the current step's control is drawn, after this frame.
  void refreshRect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = current;
      if (c == null) return;
      // The guide covers the screen and blocks scrolling, so a control inside
      // a list is scrolled into view here, once per step.
      final listKey = _listKeyOf(c.target);
      if (listKey != null && _revealedStep != _step) {
        _revealedStep = _step;
        final ctx = listKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: const Duration(milliseconds: 300),
          ).then((_) => refreshRect());
          return;
        }
      }
      final r = _rectOf(c.target);
      if (r != _rect) {
        _rect = r;
        notifyListeners();
      }
    });
  }

  /// The key of a control inside a scrollable list, or null for the bar tabs.
  GlobalKey? _listKeyOf(TourTarget t) => switch (t) {
    TourTarget.settings => settingsKey,
    TourTarget.translation => translationKey,
    TourTarget.teacher => teacherKey,
    _ => null,
  };

  Rect? _rectOf(TourTarget t) {
    final key = switch (t) {
      TourTarget.today => navKeys[AppState.tabToday],
      TourTarget.mushaf => navKeys[AppState.tabMushaf],
      TourTarget.progress => navKeys[AppState.tabProgress],
      TourTarget.more => navKeys[AppState.tabMore],
      TourTarget.settings => settingsKey,
      TourTarget.translation => translationKey,
      TourTarget.teacher => teacherKey,
      TourTarget.none => null,
    };
    final box = key?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

/// The guide's layer, drawn above the whole app.
class _TourLayer extends StatelessWidget {
  const _TourLayer({required this.controller});

  final TourController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final step = controller.current;
        final index = controller.step;
        if (step == null || index == null) return const SizedBox.shrink();
        controller.refreshRect();
        final l = context.l10n;
        final (title, body) = tourTextFor(l, step.id);
        final last = index == tourSteps.length - 1;
        // Material gives the text its theme style (the overlay sits above the
        // app, outside any Material, so plain text would get debug underlines).
        return Material(
          type: MaterialType.transparency,
          child: TourOverlay(
            index: index,
            total: tourSteps.length,
            title: title,
            body: body,
            skipLabel: l.tourSkip,
            // Lifted so the card never covers the bar or the Settings row.
            bottomReserve:
                _navReserve + 40 + MediaQuery.paddingOf(context).bottom,
            hint: step.waitsForAction ? l.tourTapHint : null,
            target: controller.rect,
            // Lower controls push the card up, so the card never hides them.
            cardAtTop: _isLow(controller.rect, MediaQuery.sizeOf(context)),
            // The blue dot marks the tab or row in a "tap it" step, and the
            // Next button in every other step (after the tap, it moves there).
            pointer: step.waitsForAction && step.target != TourTarget.none,
            showNextPointer: !step.waitsForAction,
            nextLabel:
                step.waitsForAction ? null : (last ? l.tourFinish : l.tourNext),
            onNext: step.waitsForAction ? null : controller.next,
            onSkip: controller.finish,
          ),
        );
      },
    );
  }
}

/// True when [r] sits in the lower part of the screen, where the card would be.
bool _isLow(Rect? r, Size screen) =>
    r != null && r.center.dy > screen.height * 0.4;

/// The title and body of a step, from its strings.
(String, String) tourTextFor(L10n l, String id) => switch (id) {
  'welcome' => (l.tourWelcomeTitle, l.tourWelcomeBody),
  'tapMushaf' => (l.tourMushafTitle, l.tourMushafBody),
  'mushafTools' => (l.tourMushafToolsTitle, l.tourMushafToolsBody),
  'mistake' => (l.tourMistakeTitle, l.tourMistakeBody),
  'tapToday' => (l.tourTodayTitle, l.tourTodayBody),
  'todayPlan' => (l.tourTodayPlanTitle, l.tourTodayPlanBody),
  'todayReview' => (l.tourTodayReviewTitle, l.tourTodayReviewBody),
  'tapProgress' => (l.tourProgressTitle, l.tourProgressBody),
  'progressDetails' => (l.tourProgressDetailsTitle, l.tourProgressDetailsBody),
  'tapMore' => (l.tourMoreTitle, l.tourMoreBody),
  'moreStudy' => (l.tourMoreStudyTitle, l.tourMoreStudyBody),
  'tapSettings' => (l.tourTapSettingsTitle, l.tourTapSettingsBody),
  'settingsTranslation' => (
    l.tourSettingsTranslationTitle,
    l.tourSettingsTranslationBody,
  ),
  'settingsTeacher' => (l.tourSettingsTeacherTitle, l.tourSettingsTeacherBody),
  _ => (l.tourFinishTitle, l.tourFinishBody),
};
