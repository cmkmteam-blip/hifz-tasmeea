import 'package:flutter/widgets.dart';

/// Number display for the current locale (PLAN 3.3): Arabic-Indic digits
/// (٠١٢٣٤٥٦٧٨٩) in Arabic, Western digits otherwise.
abstract final class AppNumbers {
  static const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';

  static bool isArabic(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'ar';

  /// Replaces ASCII digits in [text] when [arabic] is true.
  static String digits(String text, {required bool arabic}) {
    if (!arabic) return text;
    final out = StringBuffer();
    for (final unit in text.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) {
        out.write(_arabicIndic[unit - 0x30]);
      } else {
        out.writeCharCode(unit);
      }
    }
    return out.toString();
  }

  /// [value] formatted for [context]'s locale.
  static String of(BuildContext context, num value) =>
      digits(value.toString(), arabic: isArabic(context));

  /// A percentage such as "٨٥٪" / "85%".
  static String percent(BuildContext context, double fraction) {
    final n = (fraction * 100).round();
    return isArabic(context) ? '${of(context, n)}٪' : '$n%';
  }
}
