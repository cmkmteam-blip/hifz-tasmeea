import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';

/// A language of the interface (PLAN 4.1; M13 adds Indonesian, Urdu,
/// Turkish and Hausa).
class AppLanguage {
  const AppLanguage(
    this.code,
    this.nativeName, {
    this.rtl = false,
    this.arabicScript = false,
    this.arabicDigits = false,
    this.dateLocale,
    this.indoPak = false,
  });

  final String code;

  /// The name in its own language, as shown in the language list.
  final String nativeName;
  final bool rtl;

  /// Arabic-script typography: line height ≥ 1.6×, Amiri headings, Arabic
  /// surah names.
  final bool arabicScript;

  /// Arabic-Indic digits (٠١٢…). Urdu uses Western digits, as most Urdu
  /// apps do.
  final bool arabicDigits;

  /// The `intl` locale for dates; Hausa has none and uses English.
  final String? dateLocale;

  /// Readers of this language usually learn on an IndoPak mushaf (the
  /// default for a new install in that language).
  final bool indoPak;

  String get intlLocale => dateLocale ?? code;
}

/// Arabic first (the default), English second, then by number of Muslim
/// speakers the app serves.
const List<AppLanguage> appLanguageList = [
  AppLanguage(
    'ar',
    'العربية',
    rtl: true,
    arabicScript: true,
    arabicDigits: true,
  ),
  AppLanguage('en', 'English'),
  AppLanguage('id', 'Bahasa Indonesia'),
  AppLanguage('ur', 'اردو', rtl: true, arabicScript: true, indoPak: true),
  AppLanguage('tr', 'Türkçe'),
  AppLanguage('ha', 'Hausa', dateLocale: 'en'),
];

AppLanguage appLanguage(String code) => appLanguageList.firstWhere(
  (l) => l.code == code,
  orElse: () => appLanguageList.first,
);

/// The device's language when the app supports it, else Arabic (used once,
/// on a fresh install).
String deviceLanguage() {
  for (final locale in WidgetsBinding.instance.platformDispatcher.locales) {
    for (final l in appLanguageList) {
      if (l.code == locale.languageCode) return l.code;
    }
  }
  return appLanguageList.first.code;
}

/// Our strings plus Flutter's own (buttons, pickers, text direction).
/// Flutter has no Hausa: its widgets fall back to English there.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  L10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  _Fallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _Fallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _Fallback<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
];

/// Loads [inner] in English for app languages [inner] does not support.
class _Fallback<T> extends LocalizationsDelegate<T> {
  const _Fallback(this.inner);

  final LocalizationsDelegate<T> inner;

  @override
  bool isSupported(Locale locale) =>
      !inner.isSupported(locale) &&
      appLanguageList.any((l) => l.code == locale.languageCode);

  @override
  Future<T> load(Locale locale) => inner.load(const Locale('en'));

  @override
  bool shouldReload(_Fallback<T> old) => false;
}
