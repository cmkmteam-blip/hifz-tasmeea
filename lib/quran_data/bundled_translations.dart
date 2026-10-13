/// The translation or tafsir shipped with the app, per interface language
/// (Tanzil, non-commercial terms; see THIRD_PARTY_NOTICES.md). Each file has
/// one line per ayah, in Quran order, so line N is absolute ayah N.
const bundledTranslationAssets = {
  'ar': 'assets/translations/ar.muyassar.txt',
  'en': 'assets/translations/en.arberry.txt',
  'tr': 'assets/translations/tr.diyanet.txt',
  'id': 'assets/translations/id.indonesian.txt',
  'ha': 'assets/translations/ha.gumi.txt',
  'ur': 'assets/ur.junagarhi.txt',
};

/// The bundled translation for [language], English when there is none.
String bundledTranslationAsset(String language) =>
    bundledTranslationAssets[language] ?? bundledTranslationAssets['en']!;
