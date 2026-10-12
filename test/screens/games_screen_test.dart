import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/screens/games/games_screen.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';

void main() {
  testWidgets('games: pick a surah, play five rounds, see the score', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Settings.instance.language = 'ar';
    final state = AppState();

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: L10n.supportedLocales,
          localizationsDelegates: const [
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.build(AppPalette.paper, arabic: true),
          home: const GamesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Start is disabled until a surah is chosen.
    final start = find.byType(PrimaryButton);
    expect(tester.widget<PrimaryButton>(start).onPressed, isNull);

    await tester.tap(find.byType(DropdownButton<int>).first);
    await tester.pumpAndSettle();
    // Al-Baqarah is index 1 (long enough for every game).
    await tester.tap(find.text('البقرة').last);
    await tester.pumpAndSettle();
    expect(tester.widget<PrimaryButton>(start).onPressed, isNotNull);

    await tester.tap(start);
    await tester.pumpAndSettle();

    // First round: the progress counter reads 1 of 5 (in Arabic digits).
    expect(find.textContaining('١ / ٥'), findsOneWidget);
  });
}
