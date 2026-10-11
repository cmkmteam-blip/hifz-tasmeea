# NOTES — AI Hifz & Tasmeea

Running log: decisions, deviations, known issues, measurements, and the human's pending tasks.

## Toolchain (M0)

- Flutter **3.47.7** (stable, framework abaf9c5237, 2026-10-08), Dart **3.13.5**, DevTools 2.60.0.
  Installed by Claude Code at `C:\Users\hp\dev\flutter` (git clone of `stable`), added to the user `PATH`.
- Android SDK at `C:\Users\hp\AppData\Local\Android\Sdk` (platforms 34 + 36, from Android Studio / Gradle).
  - Command-line tools 16111833 in `cmdline-tools/latest` (SHA-1 verified against Google's repository index). `ANDROID_HOME` set for the user.
  - NDK 28.2.13676358 (Flutter's default `ndkVersion`) installed with `sdkmanager`.
  - Java: Android Studio's bundled JBR (OpenJDK 25.0.3).
- Windows Developer Mode enabled by the human (needed for plugin symlinks).
- `flutter doctor`: all green.
- Upstream `.flutter` git submodule (pinned Flutter checkout) is not used; we build with the installed stable SDK.
- Build warning to watch: `package_info_plus` and `wakelock_plus` apply the Kotlin Gradle Plugin, which future Flutter versions will reject. Upgrade those plugins when compatible versions ship.

## Repository

- `git init` here, remote `upstream` = https://github.com/waqar144/quran_memorization_helper, branch `hifz-tasmeea` from `upstream/master` (abd702d, "Bump version to 1.8.2", app 1.8.2+30).
- No `origin` remote yet. The About screen's "Source code" entry shows the upstream URL until the fork has its own public repository (update `sourceCodeUrl` in `lib/pages/settings_page.dart` then).
- Removed `.github/workflows/deploy_android.yml` (upstream's Play Store publishing for `com.wqar.quran_mem_helper`). `ci.yml` kept.

## Upstream baseline (M0 step 1)

- `flutter analyze`: 5 issues upstream, now **0**:
  - `DropdownButtonFormField.value` → `initialValue` (+ `ValueKey` so it still follows the setting).
  - Renamed a local `_highlihtStyleLight` → `highlightStyleLight`.
  - `overridden_fields` on `TapAndLongPressGestureRecognizer.onTap`/`deadline`: kept and suppressed (the override is how the 500 ms long-press deadline is set; the base class has no constructor parameter for it).
  - `text_direction_code_point_in_literal` in `lib/quran_data/text_indopak.dart`: the upstream IndoPak text contains a U+202E inside Al-Fatihah 1:7 (line 8). Quran text is kept byte-for-byte, so the lint is suppressed for that file. Not used by the default Madinah mushaf; revisit if IndoPak rendering looks wrong there.
- `flutter test`: **10/10 pass**, also in parallel. Two upstream test problems fixed (test code only):
  - The three file-based tests all used the project folder as "documents" and raced on `ayatsdb*.json` when run in parallel. Each now uses its own temp folder.
  - `ui_test.dart` failed after passing: `wakelock_plus` has no platform in widget tests (now faked on its Pigeon channels), and on Windows the app's delayed save still holds `ayatsdb_new.json` open at tear-down (deletion is now best-effort; the file is in the test's temp folder).
- `flutter build apk --debug`: OK.
- `analysis_options.yaml` gained an `analyzer.exclude` block (build/ and platform folders) during the first `flutter pub get`; not written by Claude Code. Harmless; committed.

## Android configuration (M0 step 2)

- `minSdk` **24**, `targetSdk` **36**, `compileSdk` 36 (Flutter default). min/target are now pinned in `android/app/build.gradle` instead of following `flutter.*`. Google Play requires target API 36 for new apps from 31 Aug 2026.
- **Merged release manifest** (`:app:processReleaseMainManifest`): **no `INTERNET` permission.** Permissions: only `org.hifztasmeea.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (added by AndroidX for its own receivers; signature-level, not shown to users). Debug/profile manifests keep `INTERNET` (Flutter tooling needs it for hot reload; never in release).
- Removed `WRITE_EXTERNAL_STORAGE` (maxSdk 28): backups use the Storage Access Framework (`ACTION_CREATE_DOCUMENT` in `MainActivity.kt`) and restores use `file_picker` (`GET_CONTENT`); neither needs a permission. Verify backup/restore on an Android 7–9 device or emulator in M3.

## Rebrand (M0 step 3)

- `applicationId` and `namespace` → `org.hifztasmeea.app`; `MainActivity.kt` moved to `kotlin/org/hifztasmeea/app/`; `package=` removed from the manifests.
- Launcher label from `@string/app_name`: English **AI Hifz & Tasmeea**; Arabic (`values-ar`) **الحفظ والتسميع الذكي** ("smart memorization and recitation"). Chosen because it is short for a launcher and natural MSA; a literal "...بالذكاء الاصطناعي" is too long under an icon. Human may change it.
- App title in `lib/main.dart`, iOS/macOS/Linux/Windows names and the fastlane title updated. Version reset to **0.1.0+1** (new application ID, so no versionCode conflict).
- Dart package name stays `quran_memorization_helper` (internal only; renaming would touch every import for no user benefit).

## Outbound links (M0 step 4)

Removed, along with the `url_launcher` dependency:
- "Report a bug/issue" (GitHub issues) and "Email support" (upstream author's email) rows in Settings.
- "App version" no longer opens GitHub releases.
- Translation dialog: "Goto tanzil.net" button and the underlined URL; it now just says the file must be a Tanzil Text-format file.
- Reader: "<ayah> on Quran.com" button replaced by the plain ayah reference.
Added: Settings → "Source code" with the URL as selectable text and a copy button. `grep -rn "http\|mailto" lib` now shows only that constant.

## Bundled data and font audit

| File | Source / license | Status |
|---|---|---|
| `fonts/Digital Khatt V2 Font.otf` (family "Uthmanic", Madinah 15-line) | DigitalKhatt New Madina, © 2020–2024 Amine Anane, © 2024 Tarteel Inc., **SIL OFL 1.1** (font name table) | OK. Attribute. |
| `fonts/DigitalKhattIndoPak.otf` | DigitalKhatt IndoPak, same authors, **OFL 1.1** | OK. Attribute. |
| `fonts/Mehr_Nastaliq_Web v. 2.0.ttf` (Urdu translation) | Mehr Type with CSaLT/ITU Lahore, **CC BY-SA 4.0** (name table; the copyright string also says "All rights reserved") | OK to redistribute with attribution; ShareAlike applies to modified versions of the font. Only needed for the Urdu translation. |
| `fonts/bismillah.ttf`, `fonts/surah_names.ttf` | Generated with IcoMoon; **no copyright, license or origin** in the file or upstream commits (605e8bf, 947ca9c) | **FLAG: unclear redistribution rights.** Ask upstream or replace with our own glyphs/OFL font in M1/M2. |
| `assets/quran_simple.txt` (search) | Tanzil "simple" text (commit a8f0dd4). Tanzil terms: verbatim, with attribution to Tanzil Project | **FLAG:** Tanzil's copyright header has been stripped from the file. Credit Tanzil in `THIRD_PARTY_NOTICES.md` and the credits screen; check the terms again before release. |
| `assets/ur.junagarhi.txt` (default translation) | Tanzil, Muhammad Junagarhi Urdu translation (header kept at the end of the file) | **FLAG:** Tanzil translations are for non-commercial use with attribution. We are free, so this is compatible, but an Urdu translation does not serve our Arabic-first audience. Proposal: drop it (−1.4 MB plus the Urdu font) or replace it with an Arabic tafsir that allows redistribution. Decide in M2. |
| `assets/mutashabiha_data.json` | Compiled by the upstream author by hand (commits 9959246 onward), MIT with the app | OK. |
| `lib/quran_data/text_uthmani.dart`, `fifteen_line_uthmani_layout.dart` and the IndoPak text/layout files | Text and line layouts matching the DigitalKhatt fonts; upstream commits record no source | **FLAG: source not recorded.** Very likely DigitalKhatt/QUL (Tarteel) data. Confirm the source and license with upstream before release. |
| `LICENSE` | MIT, © 2023 Waqar Ahmed | Keep as is. |

## Blocked / pending tasks for the human

- None right now. (Developer Mode: done 2026-10-11.)
