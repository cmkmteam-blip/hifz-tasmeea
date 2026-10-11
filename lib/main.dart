import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/screens/onboarding/onboarding_flow.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';
import 'package:quran_memorization_helper/utils/routing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HifzStore.instance.open();
  await Settings.instance.readSettings();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  MyApp({super.key, AppState? state}) : state = state ?? AppState();

  /// Shared app state; tests may pass their own.
  final AppState state;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final s = Settings.instance;
        final arabic = s.language == 'ar';
        AppHaptics.enabled = s.haptics;
        return AppScope(
          state: widget.state,
          child: MaterialApp(
            title: 'AI Hifz & Tasmeea',
            onGenerateTitle: (context) => L10n.of(context).appName,
            debugShowCheckedModeBanner: false,
            // Arabic first (PLAN 4.1); the layout follows the language.
            locale: Locale(s.language),
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: const [
              L10n.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.build(AppPalette.paper, arabic: arabic),
            darkTheme: AppTheme.build(AppPalette.night, arabic: arabic),
            themeMode: s.themeMode,
            builder:
                (context, child) =>
                    ReduceMotion(enabled: s.reduceMotion, child: child!),
            home:
                s.onboardingDone
                    ? const HomeShell()
                    : OnboardingFlow(onFinished: () {}),
            onGenerateRoute: handleRoute,
          ),
        );
      },
    );
  }
}
