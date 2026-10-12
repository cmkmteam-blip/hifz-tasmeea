import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../models/settings.dart';
import '../quran_data/surahs.dart';
import '../review/scheduler.dart' show ReviewRating;
import '../ui/format.dart';

export '../l10n/app_localizations.dart';

/// Short access to localized strings plus counted nouns with locale digits:
/// `context.l10n.todayStart`, `context.pages(8)` → «٨ صفحات» / "8 pages".
extension L10nContext on BuildContext {
  L10n get l10n => L10n.of(this);

  /// [value] with the locale's digits.
  String num(int value) => AppNumbers.of(this, value);

  String pages(int n) => l10n.pagesCount(n, num(n));
  String minutes(int n) => l10n.minutesCount(n, num(n));
  String juz(int n) => l10n.juzCount(n, num(n));
  String surahs(int n) => l10n.surahCount(n, num(n));
  String lines(int n) => l10n.linesCount(n, num(n));
  String days(int n) => l10n.daysCount(n, num(n));
  String mistakes(int n) => l10n.mistakesCount(n, num(n));
  String ayahs(int n) => l10n.ayahsCount(n, num(n));
  String groups(int n) => l10n.mutGroupsCount(n, num(n));
  String students(int n) => l10n.studentsCount(n, num(n));

  /// «غدًا» / «بعد ٣ أيام» for a review interval.
  String inDays(int n) => l10n.rateInDays(n, num(n));

  /// Surah name in the app language (0-based [surahIdx]).
  String surahName(int surahIdx) =>
      AppNumbers.isArabicScript(this)
          ? surahDataForIdx(surahIdx, arabic: true).name
          : surahNameForIdx(surahIdx);

  /// «البقرة: ٢٥٥» / "Al-Baqarah: 255" for an absolute ayah index.
  String surahAyah(int absoluteAyah) {
    final surah = surahForAyah(absoluteAyah);
    final ayah = toSurahAyahOffset(surah, absoluteAyah) + 1;
    return '${surahName(surah)}: ${num(ayah)}';
  }

  /// A list of ayah numbers ("3, 5") with locale digits and comma.
  String ayahList(String ascii) {
    final arabic = AppNumbers.isArabic(this);
    final text = AppNumbers.digits(ascii, arabic: arabic);
    return AppNumbers.isArabicScript(this) ? text.replaceAll(', ', '، ') : text;
  }

  /// "Juz 3" / «الجزء ٣» (1-based [n]); "Para 3" for IndoPak in English.
  String juzName(int n) =>
      isIndoPak(Settings.instance.mushaf) && !AppNumbers.isArabic(this)
          ? l10n.paraN(num(n))
          : l10n.juzN(num(n));
}

/// «أخطأت» / «احتجت تلميحًا» / «أتقنتها» / «سهلة» (PLAN 6.3).
String ratingLabel(L10n l, ReviewRating r) => switch (r) {
  ReviewRating.again => l.rateAgain,
  ReviewRating.hard => l.rateHard,
  ReviewRating.good => l.rateGood,
  ReviewRating.easy => l.rateEasy,
};
