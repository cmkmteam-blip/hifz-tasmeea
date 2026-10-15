import 'package:flutter/foundation.dart';

import 'app_state.dart';

/// How a tour step moves on (PLAN 4.1, first-run guide).
enum TourAdvance {
  /// The student reads the step and presses Next.
  next,

  /// The student taps the highlighted tab; the step ends when that tab opens.
  tap,
}

/// One step of the first-run guide: what to explain, and what it points at.
@immutable
class TourStep {
  const TourStep({required this.id, this.tab, this.advance = TourAdvance.next});

  /// Stable name, used for the strings (`tour<Id>Title`, `tour<Id>Body`).
  final String id;

  /// The bottom tab to point at (an [AppState] tab index), or null for none.
  final int? tab;

  final TourAdvance advance;

  /// Whether this step waits for a tap on its tab.
  bool get waitsForTap => advance == TourAdvance.tap && tab != null;

  /// True when opening [current] tab is what this step is waiting for.
  bool isDoneBy(int current) => waitsForTap && current == tab;
}

/// The guide, in order. The student meets each part of the app by tapping
/// it, so the tour ends knowing where things are.
const tourSteps = <TourStep>[
  TourStep(id: 'welcome'),
  TourStep(id: 'today', tab: AppState.tabToday),
  TourStep(id: 'mushaf', tab: AppState.tabMushaf, advance: TourAdvance.tap),
  TourStep(id: 'mistake'),
  TourStep(id: 'progress', tab: AppState.tabProgress, advance: TourAdvance.tap),
  TourStep(id: 'more', tab: AppState.tabMore, advance: TourAdvance.tap),
  TourStep(id: 'finish'),
];
