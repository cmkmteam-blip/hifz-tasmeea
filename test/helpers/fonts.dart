import 'package:flutter/services.dart';

/// Widget tests render with the "Ahem" box font unless real fonts are loaded.
/// Golden tests call this once (in `setUpAll`) so screenshots show the
/// bundled fonts exactly as the app does.
Future<void> loadAppFonts() async {
  const families = <String, List<String>>{
    'IBMPlexSansArabic': [
      'fonts/ui/IBMPlexSansArabic-Regular.ttf',
      'fonts/ui/IBMPlexSansArabic-Medium.ttf',
      'fonts/ui/IBMPlexSansArabic-SemiBold.ttf',
      'fonts/ui/IBMPlexSansArabic-Bold.ttf',
    ],
    'NotoSansLatinExt': [
      'fonts/fallback/NotoSans-LatinExt-Regular.ttf',
      'fonts/fallback/NotoSans-LatinExt-Medium.ttf',
      'fonts/fallback/NotoSans-LatinExt-SemiBold.ttf',
      'fonts/fallback/NotoSans-LatinExt-Bold.ttf',
    ],
    'Amiri': [
      'fonts/display/Amiri-Regular.ttf',
      'fonts/display/Amiri-Bold.ttf',
    ],
    'Uthmanic': ['fonts/Digital Khatt V2 Font.otf'],
    'SurahNames': ['fonts/surah_names.ttf'],
    'QCF_SurahHeader': ['assets/qcf/surah_header.ttf'],
    'Bismillah': ['fonts/bismillah.ttf'],
    'Al Mushaf': ['fonts/DigitalKhattIndoPak.otf'],
    'PhosphorRegular': ['fonts/icons/Phosphor-Regular.ttf'],
    'PhosphorFill': ['fonts/icons/Phosphor-Fill.ttf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final asset in entry.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
