import 'screens/onboarding/language_gate.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show DeviceOrientation, SystemChrome, rootBundle;
import 'package:quran_memorization_helper/app/app_state.dart';
import 'package:quran_memorization_helper/app/home_shell.dart';
import 'package:quran_memorization_helper/app/languages.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/l10n/app_localizations.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/quran_data/qcf.dart';
import 'package:quran_memorization_helper/screens/onboarding/onboarding_flow.dart';
import 'package:quran_memorization_helper/tasmee/asr_model.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';
import 'package:quran_memorization_helper/utils/routing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A mushaf font loads on most page turns; it must not lay out every text
  // of the app again (see Qcf.muteFontChangeMessages).
  Qcf.muteFontChangeMessages();
  // The mushaf is a printed page: the app stays upright (owner decision,
  // 2026-11-02).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // The recitation model's licence (NPL-1.1) is shown with the other licences
  // under Settings → Licenses (PLAN 11.1).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Muno459/fastconformer-quran, recitation model (Quran-Lab No-Profit License 1.1)',
    ], await rootBundle.loadString(asrLicenseAsset));
  });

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
        final arabic = appLanguage(s.language).arabicScript;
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
            localizationsDelegates: appLocalizationsDelegates,
            theme: AppTheme.build(AppPalette.paper, arabic: arabic),
            darkTheme: AppTheme.build(AppPalette.night, arabic: arabic),
            themeMode: s.themeMode,
            builder:
                (context, child) =>
                    ReduceMotion(enabled: s.reduceMotion, child: child!),
            home:
                !s.languageChosen
                    ? const LanguageGate()
                    : s.onboardingDone
                    ? const HomeShell()
                    : OnboardingFlow(onFinished: () {}),
            onGenerateRoute: handleRoute,
          ),
        );
      },
    );
  }
}
