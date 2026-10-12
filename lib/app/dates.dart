import 'package:flutter/widgets.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../ui/format.dart';
import 'l10n.dart';
import 'languages.dart';

/// Offline dates for the Today header (PLAN 4.4): Hijri (Umm al-Qura, via
/// the `hijri` package's tables) and Gregorian, in the app language.
abstract final class AppDates {
  static String hijriMonthName(L10n l, int month) => switch (month) {
    1 => l.hijriMonth1,
    2 => l.hijriMonth2,
    3 => l.hijriMonth3,
    4 => l.hijriMonth4,
    5 => l.hijriMonth5,
    6 => l.hijriMonth6,
    7 => l.hijriMonth7,
    8 => l.hijriMonth8,
    9 => l.hijriMonth9,
    10 => l.hijriMonth10,
    11 => l.hijriMonth11,
    _ => l.hijriMonth12,
  };

  /// e.g. «٢٠ ربيع الآخر ١٤٤٨ هـ» / "20 Rabi' al-Akhir 1448 AH".
  static String hijri(BuildContext context, DateTime date) {
    final h = HijriCalendar.fromDate(date);
    return context.l10n.hijriDate(
      context.num(h.hDay),
      hijriMonthName(context.l10n, h.hMonth),
      context.num(h.hYear),
    );
  }

  /// e.g. «السبت ١١ أكتوبر» / "Saturday, 11 October".
  static String gregorian(BuildContext context, DateTime date) {
    final arabic = AppNumbers.isArabic(context);
    final locale = _locale(context);
    final text = switch (locale) {
      'ar' => DateFormat('EEEE d MMMM', 'ar'),
      'en' => DateFormat('EEEE, d MMMM', 'en'),
      _ => DateFormat.MMMMEEEEd(locale),
    }.format(date);
    return AppNumbers.digits(text, arabic: arabic);
  }

  /// The `intl` locale of the interface language (Hausa uses English).
  static String _locale(BuildContext context) =>
      appLanguage(
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'ar',
      ).intlLocale;

  /// e.g. «١١ أكتوبر» / "11 October".
  static String dayMonth(BuildContext context, DateTime date) {
    final arabic = AppNumbers.isArabic(context);
    final locale = _locale(context);
    final text = (locale == 'ar' || locale == 'en'
            ? DateFormat('d MMMM', locale)
            : DateFormat.MMMMd(locale))
        .format(date);
    return AppNumbers.digits(text, arabic: arabic);
  }

  /// Greeting by time of day.
  static String greeting(BuildContext context, DateTime now) {
    final l = context.l10n;
    if (now.hour >= 4 && now.hour < 12) return l.greetMorning;
    if (now.hour >= 12 && now.hour < 17) return l.greetAfternoon;
    return l.greetEvening;
  }
}
