# Third-party notices

AI Hifz & Tasmeea is a fork of **Quran Revision Companion** (quran_memorization_helper) by Waqar Ahmed, MIT License (see `LICENSE`). Everything below ships inside the app. Nothing is fetched at runtime.

## Fonts

| Font | Files | License | Copyright |
|---|---|---|---|
| IBM Plex Sans Arabic | `fonts/ui/IBMPlexSansArabic-*.ttf` | SIL Open Font License 1.1 (`fonts/ui/OFL-IBMPlexSansArabic.txt`) | © 2017–2019 IBM Corp., Reserved Font Name "Plex" |
| Noto Sans (Latin Extended subset) | `fonts/fallback/NotoSans-LatinExt-*.ttf` | SIL Open Font License 1.1 (`fonts/fallback/OFL-NotoSans.txt`) | © 2022 The Noto Project Authors; converted from the Fontsource WOFF2 files, used only for letters IBM Plex Sans Arabic lacks (Turkish, Hausa) |
| Amiri | `fonts/display/Amiri-*.ttf` | SIL Open Font License 1.1 (`fonts/display/OFL-Amiri.txt`) | © 2010–2022 The Amiri Project Authors |
| Phosphor Icons 2.1 (regular, fill) | `fonts/icons/Phosphor-*.ttf` | MIT (`fonts/icons/LICENSE-Phosphor.txt`) | © 2020–2021 Phosphor Icons |
| DigitalKhatt New Madina (Uthmani mushaf) | `fonts/Digital Khatt V2 Font.otf` | SIL Open Font License 1.1 | © 2020–2024 Amine Anane, © 2024 Tarteel Inc. |
| King Fahd Complex QCF V2 page fonts (Madinah mushaf) | `assets/qcf/fonts/p1..p604.woff`, glyph codes `assets/qcf/glyphs.txt` | © King Fahd Complex for the Printing of the Holy Quran. No public redistribution licence found; used by owner decision (NOTES.md, 2026-11-02) | Fonts via quran.com (static.qurancdn.com); glyph codes from the quran.com API |
| King Fahd Complex surah banner font (QCF_SurahHeader) | `assets/qcf/surah_header.ttf` (not in git; `tools/qcf/fetch_surah_header.sh`) | © King Fahd Complex for the Printing of the Holy Quran. Same owner decision as the page fonts (NOTES.md, 2026-11-02) | Via the Quranic Universal Library (qul.tarteel.ai) |
| Hizb quarter starts (`lib/quran_data/hizb_quarters.dart`) | Tanzil Project, tanzil.net (quran-data.js) | CC BY 3.0, with attribution |
| DigitalKhatt IndoPak | `fonts/DigitalKhattIndoPak.otf` | SIL Open Font License 1.1 | © 2024 Amine Anane, © 2024 Tarteel Inc. |
| Mehr Nastaliq Web 2.0 | `fonts/Mehr_Nastaliq_Web v. 2.0.ttf` | CC BY-SA 4.0 | © 2022 Mehr Type, with CSaLT, Information Technology University of the Punjab |
| Surah names, Bismillah | `fonts/surah_names.ttf`, `fonts/bismillah.ttf` | **Unknown** (IcoMoon-generated, from upstream) | To be confirmed before release (NOTES.md) |

## Data

| Data | Source | Terms |
|---|---|---|
| Quran text (search, `assets/quran_simple.txt`) | Tanzil Project, tanzil.net | Verbatim, with attribution to the Tanzil Project |
| Urdu translation (`assets/ur.junagarhi.txt`) | Muhammad Junagarhi, via Tanzil | Non-commercial use with attribution |
| Arabic tafsir, Al-Muyassar (`assets/translations/ar.muyassar.txt`) | King Fahad Quran Complex, via Tanzil (https://tanzil.net/trans/) | Non-commercial use only; other uses need permission from the publisher. Credited in the app. |
| English translation, Arberry (`assets/translations/en.arberry.txt`) | A. J. Arberry, via Tanzil | Non-commercial use only; other uses need permission from the publisher. Credited in the app. |
| Turkish translation, Diyanet (`assets/translations/tr.diyanet.txt`) | Diyanet İşleri Başkanlığı, via Tanzil | Non-commercial use only; other uses need permission from the publisher. Credited in the app. |
| Indonesian translation (`assets/translations/id.indonesian.txt`) | Ministry of Religious Affairs, Indonesia, via Tanzil | Non-commercial use only; other uses need permission from the publisher. Credited in the app. |
| Hausa translation (`assets/translations/ha.gumi.txt`) | Abubakar Mahmoud Gumi, via Tanzil | Non-commercial use only; other uses need permission from the publisher. Credited in the app. |

Tanzil's terms for the translations (https://tanzil.net/trans/): for non-commercial purposes only; other uses need permission from the translator or publisher; more than three translations in an app need a link back to tanzil.net. The app is free, with no ads, purchases or subscriptions. Any change to that needs new permission before release.
| Uthmani and IndoPak text and page layouts (`lib/quran_data/`) | Upstream; matches DigitalKhatt data | Source to be confirmed before release (NOTES.md) |
| Mutashabihat list (`assets/mutashabiha_data.json`) | Upstream author | MIT |

## Dart and Flutter packages

- `hijri` 3.0.1 (BSD-2-Clause, © 2018 Ahmed Aljoaid): Hijri (Umm al-Qura) date conversion, offline.
- `drift` 2.35 (MIT, © Simon Binder): the on-device database layer.
- `sqlite3` 3.7 (MIT, © Simon Binder): Dart bindings; bundles **SQLite**, which is in the public domain (sqlite.org/copyright.html).
- `fsrs` 2.0.1 (MIT, © 2022 Open Spaced Repetition): the FSRS-6 review scheduler.
- `flutter_local_notifications` 22.3 (BSD-3-Clause, © 2018 Michael Bui): local review reminders.
- `timezone` 0.11 (BSD-2-Clause, © 2014 timezone project authors): instants for scheduled reminders.
- `share_plus` 12.0 (BSD-3-Clause, © 2017 The Chromium Authors, Flutter Community Plus): hands student files and weekly reports to the system share sheet. The app sends nothing itself.
- `onnxruntime` 1.4.1 (MIT, © 2023 gtbluesky; bundles Microsoft ONNX Runtime, MIT): runs the recitation model on the phone.
- `record` 7.1.2 (BSD-3-Clause-style licence, © 2022 openapi4j authors; see the package's LICENSE): records the recitation as 16 kHz mono audio, in memory only.
- `crypto` 3.0.7 (BSD-3-Clause, © 2015 the Dart project authors): SHA-256 check of the imported model file.
- `just_audio` 0.10.6 (MIT, © 2019–2025 Ryan Heise; bundles ExoPlayer, Apache-2.0): plays the imported per-ayah recitation files, local files only.
- `archive` 4.3.0 (MIT, © 2013–2025 Brendan Duncan): unpacks the ZIP of per-ayah files the student imports.

## Recitation audio (M9b, listen and repeat)

The app never streams or downloads audio. The student imports a ZIP of per-ayah MP3 files (`001001.mp3` … `114006.mp3`); nothing is bundled in the app today.

| Item | Source | License | Obligations |
|---|---|---|---|
| Recitation by Saad Al-Ghamdi (114 surah files) | Internet Archive item `Quran-MP3-Ghamdi` (https://archive.org/details/Quran-MP3-Ghamdi) | Marked **Public Domain** by the uploader (`licenseurl` http://creativecommons.org/licenses/publicdomain/). Declared by the uploader, not confirmed with the reciter or a publisher. Chosen by the owner on 2026-10-13. | None required; the reciter and the source are credited in the listen screen. |
| Ayah timings used to cut the surah files into ayahs | Qur'anic Universal Audio (QUD) v3.2.0, `saad_al_ghamdi_tarteel` (https://github.com/QUD-Technologies/quranic-universal-audio), © Wider Community | **CC BY 4.0** (https://creativecommons.org/licenses/by/4.0/) | Credit, a link to the license, and a note of the changes: the timings were shifted and re-fitted to the Internet Archive recording, pause by pause (`tools/audio/split_by_ayah.py`). Shown in the listen screen. |

## Recitation model (M9)

| Item | Source | License | Obligations |
|---|---|---|---|
| `model.q8.sherpa.onnx` (imported by the student, never bundled in the app), `tokens.txt` (bundled, `assets/asr/tokens.txt`) | Muno459/fastconformer-quran, q8 ONNX (https://huggingface.co/Muno459/fastconformer-quran), with NeMo CTC metadata added and the vocabulary written from its tokenizer | **Quran-Lab No-Profit License 1.1 (NPL-1.1)**, `assets/asr/LICENSE-NPL-1.1.txt` (shown in the app under Settings → Licenses and in the recitation check) | No charge for the app, the model or any feature it powers; no ads, purchases or subscriptions; the LICENSE file travels with the model; any modified version stays under NPL-1.1 with no added terms. Attribution is not required and is given anyway. |
| Backup model (not shipped) | Tilawa v0.2.0 `fastconformer_full_mixed.onnx` (NVIDIA FastConformer, CC-BY-4.0 weights; repository MIT) | documented in NOTES.md | Used only if the primary model is withdrawn. |

The full list of packages and their licenses is shown in the app under Settings → Licenses (generated by Flutter from each package's LICENSE file).
