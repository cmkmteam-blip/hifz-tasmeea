import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/tour.dart';

void main() {
  test('the guide has the steps in order, ending with finish', () {
    expect(tourSteps.map((s) => s.id).toList(), [
      'welcome',
      'today',
      'mushaf',
      'mistake',
      'progress',
      'more',
      'finish',
    ]);
  });

  test('a step that waits for a tap is done only when its tab opens', () {
    const mushaf = TourStep(
      id: 'mushaf',
      tab: AppState.tabMushaf,
      advance: TourAdvance.tap,
    );
    expect(mushaf.waitsForTap, isTrue);
    expect(mushaf.isDoneBy(AppState.tabToday), isFalse);
    expect(mushaf.isDoneBy(AppState.tabMushaf), isTrue);
  });

  test('a step with a Next button is never done by a tab', () {
    const today = TourStep(id: 'today', tab: AppState.tabToday);
    expect(today.waitsForTap, isFalse);
    expect(today.isDoneBy(AppState.tabToday), isFalse);
  });

  test('every tab step points at a real tab', () {
    for (final s in tourSteps.where((s) => s.tab != null)) {
      expect(s.tab, inInclusiveRange(0, 3), reason: s.id);
    }
  });
}
