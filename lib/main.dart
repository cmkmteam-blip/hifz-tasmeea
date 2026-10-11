import 'package:flutter/material.dart';
import 'package:quran_memorization_helper/pages/main_page.dart';
import 'package:quran_memorization_helper/utils/routing.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/ui/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Settings.instance.readSettings();
  runApp(const MyApp());
}

bool get _deviceIsArabic =>
    WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ar';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'AI Hifz & Tasmeea',
          debugShowCheckedModeBanner: false,
          // Design system (lib/ui/theme). Arabic line heights follow the
          // device language until M2 makes Arabic the app default.
          theme: AppTheme.build(AppPalette.paper, arabic: _deviceIsArabic),
          darkTheme: AppTheme.build(AppPalette.night, arabic: _deviceIsArabic),
          themeMode: Settings.instance.themeMode,
          home: MainPage(),
          onGenerateRoute: handleRoute,
        );
      },
    );
  }
}
