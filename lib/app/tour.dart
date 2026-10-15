import 'package:flutter/foundation.dart';

import 'app_state.dart';

/// How a tour step moves on (PLAN 4.1, first-run guide).
enum TourAdvance {
  /// The student reads the step and presses Next.
  next,

  /// The student taps the highlighted tab; the step ends when it opens.
  tap,

  /// The student opens the screen or sheet named by [TourStep.event].
  event,
}

/// The control a step points at. Each one has a key in the controller.
enum TourTarget {
  none,
  today,
  mushaf,
  progress,
  more,
  settings,
  translation,
  teacher,
}

/// One step of the first-run guide: what to explain, and what it points at.
@immutable
class TourStep {
  const TourStep({
    required this.id,
    this.tab,
    this.target = TourTarget.none,
    this.advance = TourAdvance.next,
    this.event,
  });

  /// Stable name, used for the strings (`tour<Id>Title`, `tour<Id>Body`).
  final String id;

  /// The bottom tab this step is about (an [AppState] tab index), or null.
  final int? tab;

  /// The control the pointer marks, or none.
  final TourTarget target;

  final TourAdvance advance;

  /// For [TourAdvance.event]: what the app reports when the student opens the
  /// screen or sheet this step waits for.
  final String? event;

  /// Whether this step waits for the student to do something first.
  bool get waitsForAction => advance != TourAdvance.next;

  /// True when opening [current] tab is what this step is waiting for.
  bool isDoneByTab(int current) =>
      advance == TourAdvance.tap && tab != null && current == tab;

  /// True when the app reported [name] and this step is waiting for it.
  bool isDoneByEvent(String name) =>
      advance == TourAdvance.event && event == name;
}

/// The guide, in order. The student taps each tab and opens Settings, so the
/// tour ends knowing where things are and how to turn them on.
const tourSteps = <TourStep>[
  TourStep(id: 'welcome'),
  TourStep(
    id: 'tapMushaf',
    tab: AppState.tabMushaf,
    target: TourTarget.mushaf,
    advance: TourAdvance.tap,
  ),
  TourStep(
    id: 'mushafTools',
    tab: AppState.tabMushaf,
    target: TourTarget.mushaf,
  ),
  TourStep(id: 'mistake', tab: AppState.tabMushaf),
  TourStep(
    id: 'tapToday',
    tab: AppState.tabToday,
    target: TourTarget.today,
    advance: TourAdvance.tap,
  ),
  TourStep(id: 'todayPlan', tab: AppState.tabToday, target: TourTarget.today),
  TourStep(id: 'todayReview', tab: AppState.tabToday, target: TourTarget.today),
  TourStep(
    id: 'tapProgress',
    tab: AppState.tabProgress,
    target: TourTarget.progress,
    advance: TourAdvance.tap,
  ),
  TourStep(
    id: 'progressDetails',
    tab: AppState.tabProgress,
    target: TourTarget.progress,
  ),
  TourStep(
    id: 'tapMore',
    tab: AppState.tabMore,
    target: TourTarget.more,
    advance: TourAdvance.tap,
  ),
  TourStep(id: 'moreStudy', tab: AppState.tabMore, target: TourTarget.more),
  TourStep(
    id: 'tapSettings',
    tab: AppState.tabMore,
    target: TourTarget.settings,
    advance: TourAdvance.event,
    event: 'settingsOpened',
  ),
  TourStep(
    id: 'settingsTranslation',
    target: TourTarget.translation,
    advance: TourAdvance.event,
    event: 'translationOpened',
  ),
  TourStep(id: 'settingsTeacher', target: TourTarget.teacher),
  TourStep(id: 'finish'),
];
