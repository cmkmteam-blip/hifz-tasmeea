import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/tour.dart';

void main() {
  test('the guide has the steps in order, ending with finish', () {
    expect(tourSteps.map((s) => s.id).toList(), [
      'welcome',
      'tapMushaf',
      'mushafTools',
      'mistake',
      'tapToday',
      'todayPlan',
      'todayReview',
      'tapProgress',
      'progressDetails',
      'tapMore',
      'moreStudy',
      'tapSettings',
      'settingsTranslation',
      'settingsTeacher',
      'finish',
    ]);
  });

  test('a tap step is done only when its tab opens', () {
    const mushaf = TourStep(
      id: 'tapMushaf',
      tab: AppState.tabMushaf,
      target: TourTarget.mushaf,
      advance: TourAdvance.tap,
    );
    expect(mushaf.waitsForAction, isTrue);
    expect(mushaf.isDoneByTab(AppState.tabToday), isFalse);
    expect(mushaf.isDoneByTab(AppState.tabMushaf), isTrue);
  });

  test('an event step is done only by its own event', () {
    final settings = tourSteps.firstWhere((s) => s.id == 'tapSettings');
    expect(settings.isDoneByEvent('settingsOpened'), isTrue);
    expect(settings.isDoneByEvent('translationOpened'), isFalse);
  });

  test('a Next step is never done by a tab or an event', () {
    const today = TourStep(id: 'todayPlan', tab: AppState.tabToday);
    expect(today.waitsForAction, isFalse);
    expect(today.isDoneByTab(AppState.tabToday), isFalse);
    expect(today.isDoneByEvent('settingsOpened'), isFalse);
  });

  test('every tab step points at a real tab', () {
    for (final s in tourSteps.where((s) => s.tab != null)) {
      expect(s.tab, inInclusiveRange(0, 3), reason: s.id);
    }
  });

  test('the pointer is on the tab only in tap steps, and on Next otherwise', () {
    for (final s in tourSteps) {
      if (s.waitsForAction) {
        expect(s.target == TourTarget.none, isFalse, reason: s.id);
      }
    }
    expect(tourSteps.where((s) => s.waitsForAction).length, 6);
  });
}
