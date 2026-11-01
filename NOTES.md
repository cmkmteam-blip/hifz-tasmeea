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

## M1: Design system

Code: `lib/ui/theme/` (tokens), `lib/ui/ornament/`, `lib/ui/components/` (barrel `components.dart`), `lib/ui/brand/`, `lib/ui/format.dart`. Applied app-wide in `lib/main.dart` (Paper light, Night dark).

Decisions:
- **Display font: Amiri** (OFL), chosen over Noto Naskh Arabic after rendering both (`design/font_choice/display_fonts.png`). Amiri's classical Naskh and traditional ligatures fit the printed-mushaf direction; Noto Naskh was cleaner but generic and too close to the UI sans. Noto Naskh is not bundled. In English, headings use IBM Plex Sans Arabic (Amiri's Latin does not match the UI).
- **Icons: Phosphor 2.1 fonts bundled directly** (`fonts/icons/`, MIT, regular + fill). The `phosphor_flutter` package (last release 2.1.0, May 2024) does not compile on Flutter 3.47 (`IconData` became a final class). Code points copied for the icons we use (`lib/ui/theme/app_icons.dart`). Only arrows/carets mirror in RTL (the package mirrored every icon).
- **Dark semantic colors** (contrast >= 4.5:1 on Night surface): correct `#6CC79C`, mistake `#F08A76`, hesitation `#E5AE5F`, mutashabih `#A9ACF2`, hint `#BDB29A`. Sepia: `correct` darkened to `#286F51` (4.33 → 5.23 on sepia surface). All checked by `test/ui/theme/app_colors_test.dart`.
- **Paper `hesitation` `#C9852B` is 2.9:1 on paper**: kept as the plan specifies but used only for marks/underlines, never text (documented in `AppColors`).
- **Arabic line height >= 1.6x** applied on top of the type scale (display 32/40 becomes 32/51 in Arabic, etc.).
- Component names that clash with Material: `AppCard`, `AppChip`, `AppDialog`, `AppBottomSheet`, `AppToast`. Extra: `Pressable` (shared pressed state), `SectionHeader`, `Gap`.
- Mistake types differ by underline style as well as color (forgot solid, similar double, hesitation dashed, pronunciation dotted, added wavy) so meaning never relies on color alone.
- First-letter mode shows the first grapheme plus a zero-width joiner so the letter keeps its connected (initial) form.
- Upstream screens are themed but not yet redesigned; they are rebuilt in M2. The design lint (`test/design_lint_test.dart`: no raw `Color(`, `TextStyle(`, `Colors.*`, `Icons.*`) covers `lib/ui/` now; each redesigned folder is added to it.
- Added `flutter_localizations` (SDK) for locale-aware goldens; ARB setup is M2.

Brand (PLAN 3.9), all from `lib/ui/brand/brand_mark.dart`:
- 3 icon variants were offered (`design/brand/icon_variants.png`: A outline, B solid, C seal). **The owner chose B (2026-10-11)**; it is set once in `kBrandVariant` (`lib/ui/brand/brand_mark.dart`). Regenerate with `flutter test tool/brand/render_android_test.dart` (writes adaptive foreground/background/monochrome, legacy and round icons for all densities, splash icon light/night, splash branding image ar/en × light/night, `store/icon-512.png`).
- Splash: Android 12+ splash API (`values-v31`, `values-night-v31`) with paper/night background, the mark on its green icon circle (`windowSplashScreenIconBackgroundColor`, because B's mark is paper-colored), and the app name in Amiri (Arabic) or Plex (English) as the branding image; pre-12 uses `launch_background.xml` with the full icon in a disc (`splash_legacy.png`). Legacy launcher icons and the pre-12 splash crop the 108 grid at 1.32x so the gold ring keeps a margin.
- Feature graphics: `store/feature-graphic-ar.png`, `store/feature-graphic-en.png` (`tool/brand/feature_graphic_test.dart`).

Goldens: `test/ui/goldens/<component>/<ar|en>_<paper|night>.png`, plus `cards/ar_paper_x1.3.png` for 130 % text. 61 golden/unit tests in `test/ui`, 72 tests total.

### Design QA self-critique (M1)

Fixed before commit:
1. Juz heatmap: white digits on the middle tone were too faint. Light digits now only on the two darkest steps.
2. RecordButton "processing" centre read as a settings gear (outlined star). Now a solid star inside the slowly turning rosette.
3. Feature graphic: the faint rosette sat behind the tagline (rule: never behind readable text). Moved behind the mark.
Also fixed: icon variant C's book covered the star points (book scaled to 74 %); `EmptyState` overflowed in short spaces (now scrolls when tight).

Still to improve (later milestones):
- Toasts use the stock SnackBar entrance; replace with a calmer fade-rise in M2.
- In-app "Licenses & credits" screen should also list the bundled fonts (register them with `LicenseRegistry`), M2/M12.

## M2: Arabic UI, UX foundations, onboarding

Structure: `lib/app/` (AppState + AppScope, HomeShell, l10n and date helpers), `lib/screens/` (today, onboarding, progress, more/about, settings, review), `lib/review/interim_plan.dart`. The reader (`lib/pages/main_page.dart`, `lib/widgets/read_quran.dart`) is restyled in place.

Localization:
- `flutter gen-l10n` with `l10n.yaml`; **Arabic is the template** (`lib/l10n/app_ar.arb`), English second; 236 keys. App language is a setting (default `ar`), not the device locale; the layout follows it (RTL in Arabic).
- Counted nouns use ICU plurals with Arabic agreement (1, 2, 3–10, 11+) and a separate pre-formatted digits placeholder, so numbers are always Arabic-Indic in Arabic (`context.pages(n)`, `context.juz(n)` …).
- Every upstream string was moved to ARB (bookmarks, marked ayahs, similar verses, quiz, search, index lists, reader dialogs). Dead English-only helpers removed (`paraText`, `surahAyahText`, `showSnackBarMessage`).
- Hijri date: `hijri` 3.0.1 (BSD-2-Clause, Umm al-Qura tables, offline); month names come from our ARB (the package keeps a global language). Gregorian via `intl` `DateFormat` for `ar`/`en`.

Decisions and deviations:
- **Default mushaf for new installs: Madinah 15-line Uthmani.** Upstream users (settings file present) keep their mushaf. Upstream users also see onboarding once; their data is untouched.
- **Reader interaction changed:** a tap now shows/hides the chrome (top bar, page pill, bottom navigation); a page turn hides it. Marking a word moved from tap to **long press** (plan 7 "long-press a word"). The setting "Long press shows translation" swaps long press to the upstream details sheet. The read-only page (`ReadOnlyQuranPage`) keeps upstream behaviour.
- **Bug fixed (upstream design, exposed by M2):** `ReadQuranWidget` rebuilt its layout future on every build, which tore down the `PageView` whenever a parent rebuilt mid-swipe (pages snapped back). The layout future is now cached per mushaf/dual-page.
- Reader height comes from `ReaderViewport` (the real layout size) instead of "screen minus a toolbar", so overlay chrome and the bottom navigation never reflow the page.
- Bottom navigation floats over the content; other tabs get matching bottom padding via `MediaQuery`. The reader is built on first visit, and the screen is kept awake only while the Mushaf tab is shown (it used to be kept awake by `IndexedStack` building the reader in the background).
- Quran page arrows are fixed-direction (`AppIcons.quranNextPage` points left in every language).
- Reading palettes: page color setting (same as app / paper / sepia / night). Page transitions: slide (default) or a page-turn effect (off when motion is reduced).
- **Interim daily plan (until M4 FSRS):** rotates through memorized pages, `floor(dailyMinutes / 2.5)` pages a day, unfinished pages carry over; logs kept in `review_plan.json` for the M3 migration. The review session (M2) shows each page with "page x of n" and marks it done; recall modes and ratings come in M4–M5.
- Memorized portions are stored as 0-based pages of the current mushaf; changing the layout converts them by whole juz.
- Settings: theme, language, mushaf layout, page color, page turn, reflow and font size, long-press behaviour, similar-verse colouring, translation file, memorized portions, daily time, target retention (0.85–0.95 with explanation), haptics, reduce motion, backup and restore. Restoring an upstream backup keeps this device's onboarding/language/memorized answers. Reminder time is added with notifications in M7.
- Urdu translation: kept as upstream's optional feature (off unless long press shows details); the decision to replace it with an Arabic tafsir that allows redistribution is deferred to before release (NOTES audit).

Tests: 190 passing (`flutter test`), analyze clean, design lint now covers `lib/ui`, `lib/app`, `lib/screens`, `lib/review`. New: interim planner unit tests; default-mushaf tests; the upstream UI test now drives the shell (tab, swipe, tap-for-chrome, long-press marking).

Screens (PLAN 4.9): `design/screens/<screen>/<ar|en>_<light|dark>_<6.1in|5in>.png`, 13 screens × 8 = 104 images (`test/screens/screens_golden_test.dart`, clock pinned to 2026-10-11 08:30).

### Design QA self-critique (M2)

Fixed before commit (from reviewing the screenshots):
1. Reader top bar was 97 % opaque; in dark mode the page header ghosted through it. Now solid.
2. Settings "Font size" squeezed its hint into the value column ("Turn on 'Reflow tex…"). Settings rows now have a proper subtitle line.
3. Lines-per-day stepper had + before −. Now − then + (mirrors correctly in Arabic).
Also: the onboarding welcome left a large empty gap under the text (content now centred); the summary showed the mark as a hard square (now app-icon shaped).

Still to improve:
- Upstream screens reached from More (bookmarks, marked ayahs, similar verses, quiz, search) are translated and themed but still use stock Material layouts; redesign them as they are rebuilt in M5 (mistakes), M6 (mutashabihat) and M5 (quiz into recall modes).
- The page header row of the mushaf (surah, page, juz) sits under the top bar while the chrome is shown; consider merging them.
- Ayah numbers inside the page come from the font; check the small-screen line fit for IndoPak layouts (screenshots cover Madinah only).

## M3: Local database

Structure: `lib/data/` — `database.dart` (drift schema, generated `database.g.dart` committed), `hifz_store.dart` (the only access point; converts the app's 0-based indexes to the database's human numbering), `legacy_import.dart`, `local_backup.dart`, `hifz_file.dart`. Regenerate with `dart run build_runner build` (`build.yaml` limits the builder to `database.dart`).

Choices:
- **drift 2.35 + sqlite3 3.7** (MIT; SQLite itself is public domain). `sqlite3` 3.x ships SQLite through a Dart build hook: at **build time** it downloads a prebuilt `libsqlite3.so` from the package's GitHub release and checks it against hashes pinned in the package. Nothing is fetched at runtime; the release manifest still has no INTERNET permission. Cost: ~1.7 MB per ABI in the APK (~0.8 MB per device with Play's split APKs). `drift_flutter` was not used: opening the file ourselves gives us its path for backups and recovery.
- **Numbering in the database is the printed one**: page numbers, surah and ayah from 1. Word indexes keep the upstream numbering (from 0) because the mushaf layouts use it.
- **Atomic writes:** every multi-row change (settings, memorized set, marks, bookmarks, migration, import) is one transaction or batch. The upstream JSON write-rename dance is gone.
- **Rolling local backup:** at launch, one `VACUUM INTO` copy per day in `backups/`, newest 7 kept. If the database fails `PRAGMA quick_check` at launch, it is moved aside (`hifz.sqlite.damaged-<time>`, never deleted) and the newest healthy backup takes its place.
- **One-time migration** (`LegacyImport.runOnce`): `settings.json`, `ayatsdb.json` (all upstream formats) and M2's `review_plan.json`, falling back to the upstream `_bck` safety copies; unreadable files are skipped. Import and "done" flag share one transaction. Files then move to `legacy/` (kept). Fixture tests in `test/data/` and `test/fixtures/legacy/`.

Schema (PLAN 5.3) and deviations:
- Tables as planned: `profiles`, `memorized_units`, `review_logs`, `mistakes`, `weak_ayahs`, `mutashabihat_progress`, `settings`. All child rows reference `profiles` with ON DELETE CASCADE (foreign keys on).
- **Added `bookmarks`** (profile_id, page_number, created_at): the upstream app has bookmarks and they belong to a profile.
- `review_logs.rating` is **nullable**: M2 interim reviews had no rating. Their `mode` is `interim`; M4 can treat them as "reviewed, no rating".
- `memorized_units.status`: `memorized | learning | removed`. Taking a page out of the memorized set marks it `removed` and **keeps its scheduler state**, so adding it back loses nothing.
- Upstream "marked words" are `mistakes` with `type = marked`, `source = self`. Unmarking sets `resolved_at` instead of deleting (history for the "≥2 unresolved mistakes in 30 days" rule, PLAN 6.2). Teacher and ASR mistakes are never touched by this sync.
- `settings` holds one JSON value per key. Keys starting with `_` are internal (migration flag, interim plan state) and hidden from preferences.
- Page numbers belong to the current mushaf. Changing the mushaf converts the memorized set by juz (M2) and the old pages become `removed`; their scheduling state does not carry over. Acceptable for a rare action; revisit in M4 if needed.

`.hifz` file (PLAN 5.4):
- gzip-compressed JSON: `format`, `schemaVersion` (= `AppDatabase.version`), `scope` (`all` | `profile`), `exportedAt`, `settings` (scope all), `profiles[]` with their rows. Dates as ISO 8601 text. Gzip rather than zip: no extra dependency, and the content is one document.
- Settings → Back up saves it through the system "save as" picker (`file_picker` `saveFile`, no storage permission). The upstream `backupDB` method channel in `MainActivity` was removed.
- Restore accepts `.hifz` (asks first, then replaces everything in one transaction) and upstream JSON backups (merged like edits). Files from a newer schema are refused with a clear message. Profile files are reserved for Halaqa (M8) and refused here for now.

Fixed along the way: since M2 the marked-ayah file could be read before the mushaf text was loaded, and the upstream validation then reset word indexes to 0. Loading now comes from the database (no validation needed), and the legacy import loads the right mushaf text before validating.

### Design QA self-critique (M3)

Little UI changed. Reviewed `settings_data` and `restore_confirm` screenshots (ar/en, light/dark, both phones).
1. Back up / Restore rows had no explanation although the strings existed; they now show their hint lines.
2. Restore replaces data, so its confirmation uses the destructive tone and says exactly what is replaced.
3. Restore errors used to show raw exception text for wrong files; now "not a backup from this app" or "from a newer version, update first".

Still to improve:
- Show "last backup: <date>" under Back up, and gently suggest a backup after the first month of reviews (M7 reminders).
- The local `backups/` copies are invisible to the user; a "restore an automatic copy" screen could help after a bad import.

## M4: FSRS review scheduler

Structure: `lib/review/scheduler.dart` (ratings, mistake cap, cards, FSRS wrapper), `session_builder.dart` (pure "Today's review" rules), `review_store.dart` (state in memory, written through `HifzStore`). The M2 interim plan (`interim_plan.dart`) is gone; its finished days still count for the streak.

FSRS choice (PLAN 6.1, evaluated in order):
- **`fsrs` 2.0.1 (pub.dev, MIT, open-spaced-repetition)** fits: FSRS-6 (21 default weights), pure Dart, SDK `^3.3.0`, only depends on `meta`. Chosen; `dart_srs` and an own implementation were not needed.
- Configured for pages, which are reviewed at most once a day: **no learning steps** (the first rating sets the first interval in whole days: Again/Hard 1, Good 3, Easy 16), **one relearning step of 1 day** (a forgotten page comes back tomorrow however strong it was; without it FSRS-6 gave a strong page 6 days after "Again"), **maximum interval 90 days** (a hafiz should meet every page at least once a season; a judgement call, easy to change), fuzz on (off in tests and for the interval preview).
- Tests (`test/review/scheduler_test.dart`) check the first intervals against the default weights (w0–w3), growth and cap, the lapse, retrievability ≈ target at due, retention ordering and fuzz bounds.

Rules:
- **Unit = one mushaf page.** A page without a card is "not rated yet": it enters the review in rotation, never-reviewed first, then the longest-unreviewed (M2 interim reviews count as reviews here, but no rating is invented for them).
- **Rating cap** (PLAN 6.3): words long-pressed on a page while it is under review are its mistakes; 3+ → at most Again, 1–2 → at most Hard. The sheet shows the capped answers disabled and says why. The saved log keeps the mistake count.
- **Weak ayahs** (PLAN 6.2): an ayah with ≥2 unresolved mistakes from the last 30 days gets its own card (`weak_ayahs`), drilled as "recite from memory, reveal, rate", interleaved one per three pages. It stops being weak when none of its mistakes is unresolved (the user unmarks them). Mutashabihat drills join the same slot in M6.
- **Today's review** (PLAN 6.5): recent new memorization (last 7 days, always), then due pages by lowest retrievability, then not-rated pages, up to `dailyMinutes / minutes-per-page`. Minutes per page is the mean of the last 20 plausible page times (20 s–20 min), 2.5 until there are any. Weak ayahs count a fifth of a page. If due pages don't fit, the card says kindly over how many days they are spread. The plan is fixed in the morning (`_today`) and rebuilt only if the memorized set drops one of its pages.
- **New memorization:** "I've memorized today's portion" moves `newPosition`/`newLine` on by the daily lines. A finished page becomes memorized with `added_at` (schema 2) and is in the daily review for 7 days.
- **Retention estimate** on Today and the Progress heatmap use the mean predicted recall of rated pages.
- Desired retention (0.85–0.95, default 0.90) is the existing setting.

Schema 2: `memorized_units.added_at`. Migrations are verified with drift's schema tools: `drift_schemas/` keeps every released schema, `test/data/migration_test.dart` upgrades each to the current one (commands in that file).

Fixed along the way:
- The review session crashed if opened before the Mushaf tab had ever been opened (the Quran text was loaded only by the reader). The text now loads with the app state. This was already possible in M2.
- The page header in the reader drew "جزء 1" in the mushaf font, which has no Latin digits ("جزء؟"), and the page number in Latin digits. Both now use the UI font and the app's digits.

### Design QA self-critique (M4)

Reviewed: `today`, `today_done`, `today_backlog`, `review_rate`, `review_rate_capped`, `review_weak_ayah` (ar/en, light/dark, 6.1" and 5").
1. The weak-ayah action button read as a question ("How did this ayah go?"); now an action ("Rate this ayah"), the question stays as the sheet title.
2. Reader header showed a "?" glyph and Latin digits (above).
3. Rating answers show when the page comes back ("tomorrow", "in 3 days") so the four buttons mean something; capped answers stay visible but disabled with the reason underneath.

Still to improve:
- The percent sign with Arabic-Indic digits renders before the number («٪٩٠»). It is consistent everywhere (M1 formatter), but check with Arabic readers whether «٩٠٪» is preferred.
- A short "why this page today" line (due / new / weak) would build trust in the scheduler; today only "Learned this week" is shown.
- The new-memorization card mixes a tap target (open the mushaf) with a button; consider splitting.

## M5: Active-recall modes and mistake marking

Structure: `lib/review/recall.dart` (`RecallController`, `RecallScope`), the reader draws every word through it (`read_quran.dart` `_buildLineSpans`); `lib/widgets/mistake_type_sheet.dart`; the session screen hosts modes, mistakes and the result.

Recall modes (PLAN 7), one controller for any mushaf page:
- The page **registers its words while it builds** (line, ayah, word), so the modes work on the real layout of every mushaf, including ayahs that continue on the next page. Hidden words keep their exact width: drawn in transparent ink on a soft veil (`ink` at 7 %), so the line never reflows and justified lines stay justified.
- **Hide** (default): line by line or ayah by ayah (chip next to the mode); the Reveal button, a tap on anything hidden (reveals down to there), or **dragging down** (one unit per 44 px).
- **First letter:** each word's first letter with its marks; a tap reveals the word and counts a hint. The letter shows in its isolated form: text is shaped separately on each side of a style change and the DigitalKhatt font ignores a zero-width joiner across the cut. Isolated first letters are also the usual look of this technique.
- **Word by word**, **Next ayah** (first ayah given), **Fill the gap** (15–30 %, setting, default 20 %; a fixed integer hash per page, not `Object.hash`, which changes between runs), **Ayah ending** (last 40 % of each ayah hidden).
- Changing mode cross-fades the page (reduce motion respected). Hints (first letter, gaps, endings) appear in the result but do not cap the rating; only marked mistakes do.

Mistake marking:
- Long-press a word → type sheet: forgot, mixed up with a similar verse, hesitation, vowel/pronunciation, added word. Saved as its own `mistakes` row at once; long-press a marked word to unmark it (resolved, history kept). Words keep the M1 visual vocabulary: each type has its color **and** underline style (solid, double, dashed, dotted, wavy), so meaning never depends on color alone. The UI enum was renamed `MistakeMark` (visual) next to the data `MistakeType`.
- "Show my mistakes in the mushaf" (setting, on by default) toggles the highlights in the reader; review sessions always show them.
- **Auto-resolve:** a mistake is resolved once its page has been rated Good/Easy three times after it was made (`HifzStore.autoResolve`), with a quiet toast.

Session (PLAN 7 UX): top bar "X of N", page and elapsed time (from the app clock, so screenshots are stable), a calm "Finish" text action; a mode bar; Reveal + "Page done". "Page done" reveals everything and opens `ResultSummary`: an accuracy ring (1 − (mistakes + ½·hints) / words), counts by type, the four ratings with their next interval, capped by the mistakes made on this page during this visit.

Quiz port: the upstream quiz is now **Practice** (More → same juz picker): up to 10 random pages of the chosen juz (memorized ones first) in "Next ayah" or "Ayah ending" (mixed picks one), using the same session; ratings count (logged as `practice`). `quiz_page.dart` and its strings were removed.

Fixed along the way: the surah header's ayah count used the Urdu Nastaliq font (Extended Arabic-Indic digit shapes, and boxes without it); it now uses the UI font. The bismillah band scales its text down on short pages instead of clipping.

### Design QA self-critique (M5)

Reviewed: `review_mode_hide`, `review_mode_first_letter`, `review_mode_fill_gap`, `review_mode_ayah_ending`, `review_rate`, `review_rate_capped`, `mistake_sheet` (ar/en, light/dark, both phones).
1. The result sheet filled the whole screen (its column took all the height); it now fits its content and the page stays visible above it.
2. "Done with this page" wrapped to two lines on the 5" phone in English; now "Page done".
3. First letters: tried keeping joined forms (zero-width joiners); the mushaf font doesn't honour them, so the isolated look is kept on purpose and documented.

Still to improve:
- Veiled words read as grey blocks; a hairline underline in the word's width may feel calmer than a filled veil. Try on a phone.
- The mode bar scrolls sideways on small phones; consider a "modes" sheet if users miss the later modes.
- Accuracy is an estimate from marks and hints; the ASR checker (M9) will measure it properly.

## M6: Similar-verses (mutashabihat) trainer

Structure: `lib/mutashabihat/` (`groups.dart` index, `word_diff.dart`, `drills.dart`, all pure and tested), `lib/screens/mutashabihat/` (verse cards, drill view, group sheet, hub).

Data (PLAN 8.1):
- Source: the upstream `assets/mutashabiha_data.json` only (per juz: a source span and the spans similar to it, optional `ctx`). Normalized at launch (milliseconds) with union-find into **groups**: every span linked directly or through another. Multi-ayah spans are kept as one member. Group id = first member's ayah × 16 + span length, stable while the data is unchanged (it keys `mutashabihat_progress`).
- **QUL Mutashabihat not merged.** It is optional (PLAN 16.3) and needs the human to download it after checking its license; the upstream list (MIT) is enough for v1. Can be added later as a second source feeding the same normalizer.

Drills (PLAN 8.2), rotating per group by day:
- **Where does it occur?** One member's text; choose its place among up to four members.
- **Spot the difference:** two members stacked; differing words veiled, revealed on demand, then the user rates. Differences are the words outside the longest common subsequence, compared **without vowel and pause marks** (a different sign alone is not a difference).
- **Complete for the right location:** a place and the start all members share; choose the continuation that belongs there (six words each, duplicates removed).
- A drill that can't be built for a group (e.g. identical spans, no shared start) falls back to the next kind; a test runs every group in the data through all kinds.

Scheduling and mistakes (PLAN 8.4): each group has an FSRS card. Multiple choice rates itself (right → Good, wrong → Again); "spot the difference" is rated by the user. A wrong answer records a **whole-ayah** mistake of type "similar verse" (`word_index` null): it counts for weak ayahs and history but is never drawn as a word mark (word-mark queries now skip null words). A group is the user's when **two or more members are on memorized pages**. Due groups share Today's slot with weak ayahs (alternating, ~1 per 3 pages); Today counts them with the ayahs.

Mushaf (PLAN 8.3): the ayah-end medallion of an ayah in a group takes the similar-verse color and opens the group sheet (stacked cards, differences from the tapped ayah highlighted, "Practice these verses"). No layout change, so justified lines stay exact. Hidden during recall sessions. The upstream per-juz pages were replaced by the hub (More → Similar verses): counts, what is due today, "Start practice", groups by juz (filed under the first juz the user knows).

Visual (PLAN 8.5): stacked cards, the differing words in the `mutashabih` color with a 45 % underline in the same hue; no red/green diff.

### Design QA self-critique (M6)

Reviewed: `mut_where`, `mut_where_wrong`, `mut_difference`, `mut_complete`, `mut_group_sheet`, `mut_hub` (ar/en, light/dark, both phones).
1. Ellipses drew as a missing-glyph sign: the mushaf fonts have no "…". They now use the UI font.
2. The hub filed a group under its first member's juz even when the user doesn't know that juz ("Juz 24" for someone who knows 1, 2 and 30); now the first juz the user knows.
3. «الصواب هنا: البقرة: ٣» had two colons; now «هذه الآية من البقرة: ٣».

Still to improve:
- "Complete" sometimes offers only a one-word shared start («ٱلَّذِينَ …»); a minimum of two words, or showing the previous ayah's end as context (`ctx` in the data), would make it fairer.
- The hub's two lines repeat the same number on the first day; show "due today" only when it differs.
- Long groups (6+ members) make a long sheet; consider grouping identical members.

## M7: Statistics and reminders

Statistics (PLAN 9.1), `lib/review/stats.dart` (pure, tested) and the Progress screen:
- Tiles: pages memorized, pages reviewed, day streak (equal heights when a label wraps).
- **Juz heatmap** by predicted recall (M4).
- **Last 30 days:** pages reviewed per day (ayah drills excluded), "about N a day" over active days.
- **Mistakes, week by week:** the last 8 weeks.
- **Most-missed ayahs:** top 5 of the last 90 days (resolved ones included: they were missed), each opens the mushaf at its page.
- Charts are our own `BarChart` component (custom painter, tokens only): no axes or grid, rounded bars, the latest bar in the accent, empty days as dots, time running right-to-left in Arabic, a short grow-in that respects reduce motion. `fl_chart` was not needed.

Reminders (PLAN 9.2), `lib/app/reminders.dart`:
- `flutter_local_notifications` 22.3 (BSD-3-Clause) + `timezone` (BSD-2-Clause). One **inexact** one-shot notification per day for the next 7 days at the user's time (Settings → Daily reminder, off by default), **only on days with something due**: the planner asks the scheduler what a review would hold on that day, and skips today once today's review is done. Rescheduled 2 s after any change (settings, a rating) and at every launch. Times are absolute instants (UTC `TZDateTime`), so no time-zone plugin is needed.
- Copy (3.8): «مراجعة اليوم» / «لديك ٨ صفحات اليوم، نحو ٢٠ دقيقة.»; days with only ayah drills say so.
- **Permissions:** `POST_NOTIFICATIONS` (asked when the user turns the reminder on; a refusal is explained, nothing else happens). The plugin's `VIBRATE` is **removed** (`tools:node="remove"`) and the channel never vibrates. No `SCHEDULE_EXACT_ALARM`, no `RECEIVE_BOOT_COMPLETED`: after a reboot the reminders are gone until the app is next opened (the package-replaced receiver needs no permission). Release manifest verified: only `POST_NOTIFICATIONS` (plus Android's internal dynamic-receiver permission).
- Core library desugaring enabled in `android/app/build.gradle` (plugin requirement).
- Notification small icon `ic_stat_hifz` (all densities) rendered from the brand mark by `tool/brand/render_android_test.dart`.

### Design QA self-critique (M7)

Reviewed: `progress`, `progress_active`, `progress_active_trends`, `settings` (ar/en, light/dark, both phones).
1. Stat tiles had different heights when "pages memorized" wrapped; the row now uses equal heights.
2. Charts first drawn left-to-right in Arabic would put "today" on the wrong side; time now runs right-to-left in RTL, with today in the accent.
3. Mistake bars use the hesitation tone, not red: a trend, not an alarm.

Still to improve:
- Charts have no day labels; a "today" caption under the latest bar or a tap-to-read value would help.
- The streak counts only days whose whole plan was finished; a user who reviews most of the plan daily may feel unfairly reset. Consider counting days with ≥1 review.
- Reminder sheet uses the Material time picker (themed); a calmer custom picker could match the app better.

## M8: Halaqa (teacher mode)

Built in a cloud session (Linux, Flutter 3.47.7 cloned from the stable tag; no Android SDK, see "Cloud sessions" below). Structure: `lib/halaqa/` (pure logic: `halaqa.dart`, `profile_merge.dart`, `weekly_report.dart`), `lib/screens/halaqa/` (list, student, peer, report, file helpers), `lib/review/review_context.dart`.

Data (schema 3):
- `profiles.uid` (128-bit random hex, backfilled by the migration) is a student's identity across phones; `profiles.archived_at` archives without deleting.
- New table `profile_values` (profile, key, JSON value, `updated_at`): a student's daily minutes, the teacher's note and their plan state (`_today`, `_completedDays`). The owner's preferences stay in `settings` as before.
- `HifzStore.scoped(id)` is the same database seen as another profile: every existing query already filtered by `profileId`, so the scheduler (`ReviewStore.forStore`), marked words (`ParaAyatModel(store:)`), statistics and exports work per student unchanged. Words marked in a student's store are saved with source `teacher`; word highlights now show `self` and `teacher` marks (not `asr`).

Teacher mode (PLAN 10.1, 4.2): Settings → Teacher mode, or More → Halaqa → "Turn on teacher mode". When on, the Halaqa tab takes the Progress slot; the teacher's own progress is "My progress" in the halaqa. Students: add, rename, archive (archived list: bring back or delete for good, with a destructive confirmation). Avatar: `Monogram` (8- or 12-point star, ring and hue from an FNV hash of the uid, first letter skipping the Arabic article).

Per student (10.2): memorized pages (the onboarding selector, `MemorizedEditorScreen(initial:, onSave:)`), daily time, today's plan, the Progress screen (`ProgressScreen(student:)`), note. No new-memorization position for students in v1 (the teacher updates their memorized pages instead).

Live listening (10.3): the review session with a `ReviewContext` for the student; starts in plain reading (the teacher follows the full text; other modes are a tap away). Tap a word = forgot (tap again to unmark), long press = choose the type. Ratings are capped by the marks exactly as in M4.

Files (10.4): a profile `.hifz` file (same format, scope `profile`, now with `profileValues`) through the share sheet (`share_plus`, BSD-3; no permission; the file is written to the cache folder first). Import (Halaqa → Import, or the student's "Open a file from my teacher"):
- same uid as a student → merge into them; the owner's own uid, or a uid merged into the owner before (`_aliases`) → merge into the owner's record; an archived student comes back; otherwise the teacher chooses "Add as a student" or "Merge into my record".
- Merge (`ProfileMerge`, tested): pages/weak ayahs/similar-verse cards: the copy reviewed last wins (ties keep local); review logs and bookmarks unioned (a review is page + time + mode); mistakes unioned (place + type + time), resolved if either side resolved; values newest-write-wins, finished days unioned. Merging the same file twice adds nothing. The merged rows replace the profile's rows in one transaction.
- A student's own phone sends their record with More → Halaqa → "Send my record to my teacher" (no teacher mode needed).

Weekly report (10.5): `ReportCard` (always on paper, ornament strip and rosette, monogram, the week's dates, pages reviewed / mistakes / pages memorized, an 8-week mistakes sparkline, up to 3 ayahs that need care, the teacher's note, the app mark) rendered at 3× (1080 px wide) and shared as PNG. New component `Sparkline` (tokens only, right-to-left in Arabic).

Peer mode (10.6): Halaqa → Recite to each other: choose two people (me or any student) and 1–5 pages each (their due pages first, then the longest unreviewed); turns alternate A1, B1, A2, B2; the reciter's name is the session title; each one's ratings and marks go to their own record.

Tests: `test/halaqa/` (merge rules, scoped stores, export → import on a fresh database → merge back, owner aliases, weekly report, peer order), migration v2 → v3, goldens `monogram` and the 7 `halaqa_*` screens.

Not verified here (no Android SDK in the cloud container; `dl.google.com` is blocked): `flutter build apk --debug` and the merged release manifest with `share_plus`. share_plus declares no permission, but **check on Windows**: `flutter build apk --debug`, then the release manifest still has no `INTERNET`.

### Cloud sessions and goldens

Goldens were made on Windows; Linux rasterizes text slightly differently (about 4 % of pixels), so all 301 screen goldens "failed" here although nothing changed. `test/flutter_test_config.dart` now:
- on Windows: compares exactly; a golden that doesn't exist yet is written and passes (so the new `halaqa_*` and `monogram` goldens are created on the next Windows run; **commit them**);
- elsewhere: renders every screen (layout errors and exceptions still fail) and writes the image under `build/golden_preview/` instead of comparing.
`test/**/failures/` (golden diff output) was committed by mistake earlier; it is now ignored and removed from git.

### Design QA self-critique (M8)

Reviewed (Linux previews): `halaqa_intro`, `halaqa_list`, `halaqa_empty`, `halaqa_student`, `halaqa_listen`, `halaqa_report`, `halaqa_peer` (ar/en, light/dark, both phones).
1. The "add student" button in the top bar collided with the header ornament; it is now the first row of the student list (and the empty state's action).
2. The student screen repeated the name in the top bar and the header; the top bar now says where you are (Halaqa).
3. A «٠ أيام متتالية» tile on the student screen and on the report sent to parents read as blame (3.8); replaced by pages reviewed / pages memorized.
Also: the due line counted ayah drills as pages; it counts pages now.

Still to improve:
- The listening screen could show a small legend (tap = forgot, long press = type) as a one-time coach mark instead of the caption on the first page.
- Student rows could show a tiny retention ring next to the monogram.
- Peer mode starts both people in plain reading; a "hide for the reciter" toggle could help when the phone is passed back and forth.

## M5b: PLAN additions (first word, surah test, Arabic ratings)

Added after M8 when the PLAN edits arrived (cloud session).
- **First word only** (`RecallMode.firstWord`, PLAN 7.7): the first word of each ayah on the page (for an ayah that began on the previous page, its first word here); a tap or Reveal shows the whole ayah and counts a hint. Offered last in the mode bar and in Settings.
- **Random surah test** (PLAN 7.8): More → Surah test. Choose a fully memorized surah, a cue (ayah number only / first word / previous ayah) and 5/10/15 ayahs; recite each, reveal, answer with the three choices. Ayahs answered "made a mistake" get a whole-ayah mistake (type forgot) and become weak ayahs at once (`HifzStore.markWeakAyah`), so they join the review; "needed a hint" records nothing. `lib/review/surah_test.dart` (pure, tested), `lib/screens/review/surah_test_screen.dart`.
- **Rating choices** (PLAN 6.3): «أخطأت» (Again), «احتجت تلميحًا» (Hard), «أتقنتها» (Good); «سهلة» (Easy) only for a page whose last three rated reviews were Good or Easy (`RatingChoices`, `ReviewStore.easyAllowed`). Weak ayahs, similar-verse drills and the surah test never offer Easy. Applied in English too (Mistake / Needed a hint / Mastered / Easy) so both languages behave the same; the stored ratings (1–4) are unchanged.
- Goldens: `review_mode_first_word`, `surah_test_setup`, `surah_test_ayah` (created on the next Windows run; the rating sheets' goldens change because of the new labels and must be regenerated there: `flutter test --update-goldens` on Windows, then review).

### Design QA self-critique (M5b)

1. The test's answer buttons stretched to the full screen height in the bottom bar; now a compact block with "How did it go?".
2. "Made a mistake" wrapped to two lines in English; shortened to "Mistake".
3. The cue sits in the muted ink above the hidden ayah, so it reads as a hint, not as the answer.

Still to improve: a "test again with the missed ayahs" action on the result screen; partly memorized surahs are not offered yet.

## M9: Recitation checker (in progress)

Blocked on the model: the owner requested access to the gated repository (pending the author's review, 2026-10-12). The author confirmed in the repo discussions that free, non-profit apps may use it without special permission. Plan: ship `onnx/model.q8.onnx` (132 MB).

Started without the model (`lib/tasmee/`):
- `ArabicNormalize`: strips diacritics and Quranic marks, unifies alef/hamza forms, ta marbuta → ha, alef maqsura → ya; `skeleton` also drops alef. No edit-distance tolerance (one letter separates «العالمين» / «الظالمين»).
- `WordAlign`: Needleman–Wunsch over words → correct / missing / substituted / inserted; `mistakes` and `accuracy`.
- **The bundled `assets/quran_simple.txt` (Tanzil simple) matches the Uthmani 15-line text word for word in all 6236 ayahs**, so the Uthmani → plain word mapping is the word index; no separate JSON is needed.
- Open: plain and Uthmani spellings still differ in 9004 words after normalization (e.g. «الصلوة» / «الصلاة», «يأيها»). The reference side will use the plain text (closer to the recognizer's imlaei output); the measured difference count is printed by `test/tasmee/align_test.dart`. Next: compare against real model output once the demo clips are available.

## M12: Release readiness (documents and store; done ahead of M9/M11)

Done in the cloud session while the model access is pending:
- `README.md` (English + Arabic: features, privacy, build, credits, the no-profit clause for the recitation model), `PRIVACY.md` (English + Arabic) and `docs/privacy/index.html` (same text, paper/night colors, for GitHub Pages), `CHANGELOG.md`, `RELEASE_CHECKLIST.md` (replaces upstream's `release-check-list`).
- Store texts in `fastlane/metadata/android/en-US` and new `ar` (title, short and full descriptions; the recitation check is not mentioned until M9 ships), `store/listing.md` (category, Data safety answers: no data collected or shared, content rating notes, target audience).
- **8 store screenshots** ar/en, 1080×1920, rendered by `tool/store_shots/store_shots_test.dart` (`flutter test tool/store_shots --update-goldens`): Today, reciting in Hide mode, the rating capped by mistakes, the mushaf, spot the difference, Progress, the halaqa, the weekly report. Each is a real app screen (6.1" phone) in a hairline frame on paper with a faint rosette, the caption in Amiri / Plex and a gold strip. Rendered on Linux; re-render on Windows before upload if fonts look different.
- About → Source code now shows this fork's repository (`https://github.com/cmkmteam-blip/hifz-tasmeea`).

Left for later: the release build and manifest check (needs the Android SDK, Windows), the asset pack (M9), the Play Console steps (human).

## M13: More interface languages (Indonesian, Urdu, Turkish, Hausa)

Asked by the owner on 2026-10-12 ("Nigerian" read as **Hausa**, the main language of Muslims in northern Nigeria; confirmed).
- `lib/app/languages.dart`: the language table (code, native name, RTL, Arabic-script typography, Arabic-Indic digits, `intl` locale, IndoPak default) and `appLocalizationsDelegates`. Flutter has no Hausa: a `_Fallback` delegate loads Material/Cupertino/Widgets strings in English for it (dates too). `AppNumbers.isArabic` stays "Arabic-Indic digits" (Arabic only; **Urdu uses Western digits**, as most Urdu apps do); `AppNumbers.isArabicScript` (Arabic, Urdu) chooses Arabic surah names, the Arabic comma and Arabic-script typography (line height ≥ 1.6×, Amiri headings; Amiri covers Urdu letters).
- Fonts: IBM Plex Sans Arabic lacks Turkish ğ Ğ ş Ş İ and Hausa ɓ Ɓ ɗ Ɗ ƙ Ƙ. Added **Noto Sans Latin Extended** (OFL; Fontsource WOFF2 converted to TTF with fontTools, ~580 KB for 4 weights) as `fontFamilyFallback`; Plex still draws everything it has. (IBM Plex Sans Latin was checked first: it has Turkish but not Hausa.)
- Fresh installs start in the device language when it is one of ours (else Arabic); a fresh Urdu install defaults to the **IndoPak 15-line** mushaf (the usual hifz mushaf in Pakistan/India). The welcome step has a language button (the same choice re-picks the mushaf while nothing is memorized yet). Indonesian keeps the Madinah layout (Indonesian huffaz mostly use the 15-line corner-page mushaf).
- Translations: all 417 strings in `app_id.arb`, `app_ur.arb`, `app_tr.arb`, `app_ha.arb`, written by Claude (placeholders and plurals checked by script). Terms: id murajaah/hafalan/halaqah/murid; ur دہرائی/حفظ/پارہ/حلقہ/طالب علم; tr tekrar/ezber/cüz/halka/hoca; ha bita/hadda/juz'i/halƙa/ɗalibi. **Hausa is the least certain and must be reviewed by a native speaker**; review sheets: `copy/review/<lang>.csv` (key, Arabic, English, translation, a column for corrections).
- Store: `fastlane/metadata/android/{id,ur,tr}` (title, short and full description); en/ar descriptions list the languages. Google Play has no Hausa listing language, so Hausa users see English.
- Tests: `test/l10n/languages_test.dart` builds Today, Progress, More, Settings, Halaqa and onboarding in every language (no exceptions, correct direction) and writes `design/screens/l10n/<lang>_<screen>.png` (created on Windows).

### Design QA self-critique (M13)

1. The debug banner showed on the first language previews; turned off.
2. Turkish and Hausa special letters rendered as boxes before the fallback font; now drawn by Noto Sans at matching weights.
3. Hausa plural phrases put the number after the noun («shafuka 8»), as Hausa does; checked that the Today card still fits on 5" phones.

Still to improve: the onboarding language button is easy to miss; a first screen "choose your language" could help users whose phone language is not one of ours.

## Windows check after the cloud milestones (2026-10-12)

Pulled M8, M5b, M13, part of M12 and the M9 start; checked on Windows:
- `flutter test --update-goldens` once: new goldens for `halaqa_*`, `surah_test_*`, `review_mode_first_word`, `l10n/*` and `monogram`; updated rating sheets (Arabic rating labels), More, About, onboarding welcome, settings data. Reviewed in `design/screens/`: nothing clipped or overlapping; one note: the Indonesian "day streak" label is truncated on the 5" phone (M11).
- The `halaqa_*` goldens changed on every run: avatars are coloured from the profile uid, which was random. Screenshot tests now seed it (`uidRandomForTest`); the full suite passes twice in a row (578 tests).
- `flutter build apk --debug`: builds.
- **Release manifest permissions with `share_plus`** (`:app:processReleaseMainManifest`):
  - `android.permission.POST_NOTIFICATIONS`
  - `org.hifztasmeea.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (Android's own, signature-level, for receivers registered at runtime; not a user permission)
  - **No `INTERNET`**, no `VIBRATE`, no storage permission.
- Store screenshots re-rendered on Windows (`flutter test tool/store_shots --update-goldens`, 16 images, ar/en); seeded uids there too, so they are stable run to run.

## M11: Final design polish (in progress)

Done without a device (2026-10-12):
- Pressed states: every tappable element goes through `Pressable`/`AppCard(onTap)`/buttons; the one exception, the group cards of a juz in Similar verses (a bare `GestureDetector`), now uses `VerseCard(onTap:)`. Remaining bare `GestureDetector`s are the drag-to-reveal area and `WordToken` (long press marks a word; no pressed tint on purpose).
- Indonesian "day streak" was cut on small phones («hari berturut-t…»); now «hari beruntun» (also in `copy/review/id.csv` for the reviewer).

Blocked: **the emulator does not start** ("Android Emulator hypervisor driver is not installed"). Installing a hypervisor driver changes Windows security settings, so the owner installs it (pending task below). Then: walkthrough videos per flow into `design/flows/` (`adb shell screenrecord`), cold start and swipe/reveal frame timings with `flutter run --profile`.

## Blocked / pending tasks for the human

- Emulator for M11 videos and performance: install the Android Emulator hypervisor driver (Android Studio → SDK Manager → SDK Tools → "Android Emulator hypervisor driver (installer)"), then restart Windows.
- M9 waits for the Hugging Face access approval (requested; "awaiting a review from the repository authors" on 2026-10-12), then the model files go in `tools/asr_source/`.
- App icon: chosen (B), 2026-10-11.
- Developer Mode: done 2026-10-11.
- PLAN.md edits (M5 modes 7–8, Arabic rating choices, optional M9b "Listen and repeat", manual step 9) never reached the repository from the owner's PC; they were re-applied in the cloud session after M8 (M9b text written from the owner's description). M5 modes 7–8 and the rating choices were then built (M5b).
- Windows goldens, build and manifest check after M8/M5b/M13: done 2026-10-12 (section above).
- GitHub: the repository is private. To publish the source (the app is open source) and host the privacy policy on GitHub Pages for free, make it public (Settings → General → Change visibility), then Settings → Pages → Branch `hifz-tasmeea`, folder `/docs`. The privacy URL is then `https://cmkmteam-blip.github.io/hifz-tasmeea/privacy/`.
- Translations: ask native speakers to review `copy/review/id.csv`, `ur.csv`, `tr.csv`, `ha.csv` (open in Excel or Google Sheets; write corrections in the last column) and send them back.

## M9 model selection (2026-10-12)

**Result: no winner yet.** Licenses were checked, and runtime fit and CPU speed were measured. Accuracy (CER/WER) was **not** measured: this account can reach no labelled Quran audio. The model is not chosen, PLAN.md is unchanged, and M9 implementation has not started.

### Access
- `Muno459/fastconformer-quran` (candidate e): the ONNX files and the demo clips return HTTP 401 (manual gate, no access granted to this account). Skipped; nothing downloaded beyond the file list.
- `Quran-Lab/quranic-asr-benchmark` (the only public labelled Quran audio found, 600 clips): manual gate, no access. Not requested: the access form asks for a name and an affiliation, which the owner must submit.
- No recordings in `tools/eval_audio/` (folder absent).

### Test set status
- The three demo verses (1:4, 112:1, 78:2) are in Muno459's `demo/` folder, which is refused. Saboorhsn and Synthesium ship no demo clips.
- Reference texts confirmed against `assets/quran_simple.txt` by content (line 4, line 6222, line 5674): `tools/asr_eval/manifest.jsonl`. The audio files are missing.

### Results table

| Candidate | License status | Size on disk | CER | WER | ms per 6 s clip (PC, 4 threads, noise input) | Runtime fit | Decision |
|---|---|---|---|---|---|---|---|
| a. Saboorhsn/quran-stt-onnx (Zipformer CTC, int8) | Allowed under NPL-1.2, with conditions (below). Card metadata says NPL-1.1; the linked licence text is 1.2 | 72.7 MB | not measured | not measured | 314 (online recognizer; loads in 2.3 s) | sherpa-onnx online recognizer works. **Needs runtime work:** the streaming graph has a fixed 61-frame chunk, and the output is `arabic-phonemes` (251 units), not text, so a phoneme-to-text step is needed before scoring | Pending labelled audio |
| b. rabah2026/wav2vec2-large-xlsr-53-arabic-quran-v2 | **Unclear, so rejected.** Card says Apache-2.0; there is no LICENSE file in the repo, and the training corpus licence is not stated | 1.26 GB (fp32 PyTorch only) | — | — | not downloaded | PyTorch; needs ONNX export and quantization | Rejected: licence unclear, and far too large for the app |
| c. rabah2026/wav2vec2-large-xlsr-53-arabic-quran-v_final | Same as b | 1.26 GB (fp32 PyTorch only) | — | — | not downloaded | Same as b | Rejected: as b |
| d. Synthesium/quran-recitation-v2-onnx, transducer folder (int8) | Allowed under CC-BY-4.0 (NVIDIA base, converted by the upstream project); attribution required | 189.6 MB (encoder 172.4, decoder 15.8, joiner 1.4) | not measured | not measured | 130 (offline recognizer; loads in 1.3 s) | sherpa-onnx `nemo_transducer` works, no extra runtime work | Pending labelled audio. **Caveat:** the NVIDIA base model was trained including the EveryAyah corpus, so clean EveryAyah clips would flatter it |
| e. Muno459/fastconformer-quran | Gated; access not granted | — | — | — | — | — | Skipped: no access (401) |

Not evaluated: Synthesium's `muaalem/` (MIT phrase judge, 2.4 GB fp32; a judge, not a recognizer) and its `wav2vec2-ar-ctc-aligner/` (Apache-2.0 aligner, not in the candidate list).

### Licence summaries
- **a. Saboorhsn (NPL-1.2, Quran-Lab):** a free, non-profit app with no ads or purchases is allowed. Local Use is always permitted (§4). The Work and any feature it powers may not be charged for, placed behind a paywall, or carry advertising (§3, §5, §9). The app is free, so this holds. No attribution is required (§6). The converted ONNX file is a Derivative and must be distributed under the same NPL-1.2 with the licence file and no added terms (§1, §7). The model card's "npl-1.1" label disagrees with the linked 1.2 text; the linked text governs, but the owner should confirm. Full text saved beside the model as `LICENSE-NPL-1.2.txt`.
- **d. Synthesium transducer (CC-BY-4.0):** a free app is allowed, and commercial use would also be allowed. Attribution to NVIDIA is required, with the CC-BY-4.0 link, and the changes (int8 export, sherpa format) must be stated. These go in `THIRD_PARTY_NOTICES.md` when a model is chosen.

### Speed and size (PC only, not phone figures)
- `tools/asr_eval/speed_probe.py` loads each model, then decodes a seeded 6 s noise clip three times. It proves that both load and decode, and gives timing only, not accuracy. Results: `tools/asr_eval/speed_probe.json`.
- Both are well under the 3 s per-ayah budget on this PC. A mid-range phone will be slower; the phone figure must be measured on a device.

### Scoring tool
- `tools/asr_eval/score.py`: PLAN 11.6 normalization (diacritics, Quranic signs and tatweel removed; superscript alef kept as alef; alef/hamza/ta marbuta/alef maqsura/ya unified; zero-width marks removed), with CER and WER. Checked: the Uthmani and imlaei forms of 1:4 normalize equal; a one-letter error gives CER 0.083.

### Next steps (the owner)
1. Either record 3–5 short Quran clips (one reciter, one ayah each, WAV 16 kHz mono) into `tools/eval_audio/` named `<surah>_<ayah>.wav`, e.g. `1_4.wav`, `112_1.wav`, `78_2.wav`, and say which reciter it is; or
2. Ask for access to `Quran-Lab/quranic-asr-benchmark` yourself, and say so in chat. I will then fetch a small held-out subset (license NPL-1.2 applies, local evaluation only, not shipped).
3. Once the audio is there: run both candidates, score with `score.py`, pick the lowest CER per the decision rule, update PLAN.md §11.1 and §16.2, and then stop for your confirmation before M9 implementation.
### Run on five clips (2026-10-12, owner's files)
- Clips: `tools/eval_audio/` 1_4, 1_5, 2_2, 2_3, 2_4 (the owner's recordings; 1_4 and 1_5 are 48 kHz stereo, resampled to 16 kHz mono). Al-An'am and Al-Ma'idah entries ignored, as instructed.
- References: taken from `assets/quran_simple.txt` (lines 4, 5, 9, 10, 11). The owner's Uthmani references differ only in orthography (ؤ/و, ى/ا, ۛ marks, hamza forms); they normalize to the same text under PLAN 11.6.
- Scorer fix found during the run: ZWNJ (U+200C) separates words in the project text and is now read as a space (it was deleted before, which joined the words).
- Runner: `tools/asr_eval/run_eval.py` (writes `hyps_*.jsonl`, git-ignored outputs are not committed).

| Model | 1_4 CER | 1_5 CER | 2_2 CER | 2_3 CER | 2_4 CER | Overall CER | WER | Output | Mean decode ms per clip (PC) |
|---|---|---|---|---|---|---|---|---|---|
| Synthesium transducer (int8) | 0.750 | 1.000 | 0.964 | 0.894 | 1.000 | 0.943 | not meaningful (1.0) | almost empty: "مكي", "", "نَحْكُ", "الغَيْبَ", "" | 241 |
| Saboorhsn zipformer CTC (int8) | 0.333 | 0.368 | 0.321 | 0.468 | 0.519 | 0.437 | not meaningful (1.0; no word spaces) | phoneme-style Arabic, e.g. "ذَاالِكَلكِتَاابُلَاارَيبَفِۦۦهِهُدَللِلمُتتَقِۦۦۦۦ" | 592 |

- Synthesium: the ONNX metadata (`normalize_type: per_feature`, 1024 + blank tokens) and the audio levels match the card, and the call matches the model card's own example. No setup error was found, so the near-empty output is recorded as measured. Cause not established.
- Saboorhsn: output is phoneme-style (`config.json`: `arabic-phonemes`) with doubled letters and extra symbols (ۦ, ۥ, ں, ڇ) and no word spaces, so WER cannot be read. A rough heuristic (remove those symbols, collapse doubled letters) brings its mean per-file CER to about 0.23. This heuristic was tuned on these same five clips, so it is a hint, not a score. A proper phoneme-to-text step is still needed.
- **Recommendation (not a decision):** neither model is ready for the app yet. Saboorhsn is the only one producing usable output, so it is the leading candidate, but its raw CER (0.44) is too high, and it needs a phoneme-to-text step (NPL-1.2 share-alike applies to the converted file). Five clips (about 52 s) is too small to choose with confidence. PLAN.md is not updated until the owner confirms.
### Saboorhsn converted by ayah lookup (2026-10-12)
- Method: `tools/asr_eval/ayah_lookup.py`. Each raw phoneme output is matched (Levenshtein, all 6236 ayahs) to `aya_phoneme` in `tools/asr_candidates/quran-stt-onnx/ordered_quran_phonemes.json`; the matched ayah's Uthmani text is the output. Scored by the same `score.py` on the same five clips.
- Results: all five ayahs identified (1:4, 1:5, 2:2, 2:3, 2:4). Overall CER 0.006, WER 0.029 (2:3 has one orthography difference). Best vs second-best phoneme distance: 2 vs 12, 3 vs 21, 6 vs 29, 7 vs 25, 10 vs 55.
- **Caveat:** this measures ayah identification, not transcription. The output is a known ayah, so the CER is near zero whenever the right ayah is found. It only shows the model's phonemes identify the ayah in these five clips. It does not show the app can read a student's mistakes word by word, which is what the checker needs. A real phoneme-to-text conversion (word-level, keeping mistakes) is still missing and is the next step if we keep this model.
- The earlier character heuristic (CER about 0.23) is superseded.
- Still no decision; PLAN.md unchanged.
### Saboorhsn word by word (2026-10-12)
- Method: `tools/asr_eval/word_align.py`. The raw output is cut into one piece per expected word, cuts chosen to minimise phoneme edit distance to each word's phonemes (`aya_phonemes_list`). A word is ok (piece within 30% of its phoneme length), wrong, or missing (empty piece). Uses the known ayah, as the app would.
- **Limit found:** the model's phoneme chunks match the Arabic words one-to-one in only 2,121 of 6,236 ayahs (34%). Clips 2_2 (7 words, 6 chunks) and 2_4 (12 words, 11 chunks) cannot be scored word by word. An earlier version of the script silently dropped the last word in such cases; it now skips them.
- Real clips scored word by word (1_4, 1_5, 2_3): every word ok. Overall CER 0.013, WER 0.067 (the residual difference is orthography: alef/hamza/ta-marbuta spellings in the project text).
- **Caveat:** all three are correct recitations, so the result says nothing about detecting real mistakes. The only error test is synthetic (on 2:3): deleting word 4 flags word 4 only; replacing word 6 flags word 6 only; the true phonemes flag nothing.
- Conclusion: word-level output is reliable only for ayahs where the chunk count matches. Across the Quran that is about one ayah in three, so Saboorhsn's output cannot yet serve as a general word-by-word transcript.
- Still no decision; PLAN.md unchanged.

## M9 wide model search (2026-10-12)

Searched Hugging Face (all models with quran/quranic/tarteel/tajweed/recitation/qari/hafs, plus the authors Quran-Lab, Muno459, obadx, IqraEval, quranic-orgz, tarteel-ai, mohammed), GitHub (apps and engines), the sherpa-onnx `asr-models` release (498 assets), NVIDIA NeMo, arXiv, and Kaggle via web search. Model cards and LICENSE files are kept in `tools/asr_candidates/_cards/` (git-ignored).

### Independent-ish evidence: Quran-Lab held-out leaderboard
`Quran-Lab/quranic-asr-leaderboard` (public space, Apache-2.0) scores models on the same 600 held-out clips (200 clean studio, 200 unseen reciter, 200 real phone recordings `tlog`). It is run by the authors of two of the entries (Quran-Lab / Muno459), so treat their own rows with care. Open-vocabulary text models (WER %, all / phone):

| Model | All | Phone (tlog) |
|---|---|---|
| Muno459 fastconformer-quran, offline (NPL-1.1, gated) | 5.41 | 8.88 |
| mohammed fastconformer-quran-ar (CC-BY-4.0) | 6.95 | 15.12 |
| deepdml whisper-base-quran (Apache-2.0) | 6.89 | 22.75 |
| NVIDIA stt_ar_fastconformer_hybrid_large_pcd_v1.0 (CC-BY-4.0) | 7.44 | 16.77 |
| tarteel-ai whisper-base-ar-quran (Apache-2.0) | 7.97 | 23.27 |
| Tilawa v0.2.0 full-mixed ONNX = NVIDIA base, 88 MB | 8.60 | 17.62 |
| Tarteel official app (closed) | 9.56 | 16.17 |
| tarteel-ai whisper-tiny-ar-quran (Apache-2.0) | 13.02 | 36.03 |
| General ASR (Whisper-large-v3, Chirp 3, ElevenLabs, Deepgram, MMS, Seamless, Qwen3-ASR and others) | 10–46 | 15–44 |

Phoneme models with nearest-ayah retrieval score lower WER (Quran-Lab zipformer v3: 3.46 / 7.56), but retrieval snaps to a correct ayah and hides mistakes, so they are not comparable for a checker.

### Candidates

| Candidate | Output | Size | Licence (what was read) | Evidence | Runtime fit | Verdict |
|---|---|---|---|---|---|---|
| **Tilawa v0.2.0 `fastconformer_full_mixed.onnx`** (NVIDIA base, CTC branch, preprocessor inside the graph, int4/int8; exported by Cyberistic/offline-quran-validation) | Diacritized Arabic text | 88.3 MB (SHA-256 matches the release) | Weights: NVIDIA CC-BY-4.0 (model card; NVIDIA ships no LICENSE file; the card says commercial and non-commercial use). Tilawa repo: MIT (LICENSE read); its NOTICE says FastConformer assets are MIT / NVIDIA CC-BY-4.0. **Flag:** the exporting repo (Cyberistic) has no licence; re-exporting from NVIDIA's `.nemo` ourselves would remove that doubt | Leaderboard row for this exact file: 8.6 / 17.6. NVIDIA paper (arXiv 2507.13977, Table V): EveryAyah WER 5.73 % after removing train/test overlap. Ships offline in the Iqra Android app (MIT, via Tilawa) and QuranRecognitionKit (iOS, MIT). **Our 5 clips:** CER 0.038 / WER 0.147 raw; with 0.25 s lead and 0.5 s tail silence CER 0.006 / WER 0.029 (only miss: ذلك vs the project's ذالك, spelling) | onnxruntime only: raw 16 kHz float in, `log_probs` out, greedy CTC over `vocab.json`. No Dart log-mel front end needed. PC: 0.3–1.1 s for 4.5–18 s clips (4 threads) | **Recommended** |
| Muno459/fastconformer-quran (and -streaming) | Text | 132 MB q8 | NPL-1.1 (manual gate) | Best text model on phone audio (8.88) | sherpa / onnxruntime | Best accuracy, but **no access** (401). Upgrade path if granted |
| mohammed/fastconformer-quran-ar (+ `-onnx-int8`) | Text | 143 MB int8 | CC-BY-4.0 in the card only; **no LICENSE file** (flag) | Leaderboard 6.95 / 15.12. The card's 0.14 % WER is on the EveryAyah validation split, which shares reciters with training (inflated) | **Export broken:** the "joiner" file is a copy of NeMo's decoder+joint graph (it takes `targets`), so sherpa-onnx fails. Needs a re-export from the 459 MB `.nemo` (NeMo toolkit) | Drop-in upgrade of the recommended model if re-exported; modest gain (phone 15.1 vs 16.8) |
| Tilawa zipformer `a0w-ep1-a0.5` (Quran-Lab v3 blended with a fine-tune on about 1,165 h including TLOG phone audio) | Tajweed phonemes | 69 MB int8 | NPL-1.2 (file read; share-alike, no charge) | PER 3.59 % on the 600 held-out clips (Quran-Lab v3: 4.45 %). Tilawa ships an MIT word tracker and a "correction mode" (skipped ayah, similar-verse substitution, omission) with a per-word phoneme lexicon (`prompter_quran.json`) | sherpa-onnx online zipformer2 CTC works (tested on v3). The tracker is TypeScript: needs a Dart port | Strong alternative; more work, NPL |
| Quran-Lab zipformer v3/v3.1 (= Saboorhsn) | Phonemes | 73 MB | NPL-1.2, gated at source | See the earlier sections | as above | Superseded by Tilawa a0w |
| Synthesium transducer (NVIDIA base, RNNT branch) | Text | 190 MB | CC-BY-4.0 | Near-empty output here, while the same base model's CTC branch works | Export or sherpa issue | Drop this artefact |
| tarteel-ai whisper-tiny / base | Text | 39M / 74M params (about 40 / 75 MB int8) | Apache-2.0 in the card; no LICENSE file | Phone WER 36.0 / 23.3 | sherpa-onnx Whisper | Too weak on phone audio |
| deepdml whisper-base-ar-quran-mix(-norm) | Text | 74M params | Apache-2.0 card | 6.89 all but 22.75 phone | Whisper | Too weak on phone audio |
| obadx muaalem-model-v3_2 (arXiv 2509.00094, ICML 2026) | Phonemes + tajweed attributes | 606M params, 2.4 GB fp32 / 1.2 GB fp16 | MIT (card; GitHub repo MIT; LICENSE copy in Synthesium) | Paper: PER 0.16–0.21 % on its test set, 1.94 % on qdat_bench, tajweed F1 75.8 % (expert male reciters only) | Far over the size budget. Small variants (v3-mini, w2v2-384, whisper-encoder-small, streaming-rnn-v0) are published **without weights**; `muaalem-edge-bench` is a TODO list; the Rust SDK is in progress | Not deployable yet; revisit for tajweed hints |
| TBOGamer22/wav2vec2-quran-phonetics | Phonemes | 95M params (378 MB fp32) | Apache-2.0 card | Single-word clips, random 90/10 split, no held-out number | ORT | Weak evidence |
| quranic-orgz omni-ctc-ipa | IPA | 1.26 GB | **CC-BY-NC-4.0** | — | — | Rejected (NC) |
| rabah2026 v2 / v_final, and mostafanewir70's q4 ONNX of it | Text | 1.26 GB / 241 MB | Unclear (no LICENSE file) | Card only | ORT | Rejected (licence) |
| IqraEval baselines (wav2vec2 / HuBERT / WavLM base) | MSA phonemes | about 600 MB checkpoint | Apache-2.0 card | Built for MSA reading of Quranic text (QuranMB); baseline F1 about 0.44 | — | Not Hafs recitation |
| sherpa-onnx pretrained models | — | — | Apache-2.0 | No Quran model; only general Arabic (Moonshine-base-ar, Dolphin), which degrade on recitation | — | None |
| arXiv 2606.19747 (wav2vec2 / HuBERT / XLS-R, 870 h) | — | — | — | WER 0.08 / 0.11 | No weights released | Not available |

### Mistake controls on real audio (Tilawa FastConformer, clip 2_4, `tools/asr_eval/splice_controls.py`)
- Original: no flags.
- Word 9 (قبلك) replaced by the audio of word 5: flagged **wrong** on word 9 only (output "قبيك").
- Word 5 (إليك) cut out: flagged **missing**, but words 3–4 were also lost from the output, so 3 words were flagged instead of 1. The cut is an abrupt splice (harsher than a real skip), but over-flagging near a skip is a real risk.
- Implication for M9: free decoding alone will over-flag on phone audio (phone WER about 17 %). The checker should also score the expected words against the CTC output (forced alignment or per-word CTC score, as Tilawa and Cyberistic do with CTC re-ranking) and flag a word only when both disagree. The 0.25 s / 0.5 s padding was chosen on these five clips (three settings tried).

### Recommendation (not a decision; PLAN.md unchanged)
Use **Tilawa v0.2.0 `fastconformer_full_mixed.onnx`** (NVIDIA FastConformer, CC-BY-4.0, 88 MB) through onnxruntime, with greedy CTC plus expected-text scoring. Credit NVIDIA (CC-BY-4.0, and state the int4/int8 export) and Tilawa (MIT). Upgrade paths with the same architecture and runtime: a clean re-export of mohammed's Quran fine-tune, or Muno459's model if access is granted.

## M9 full benchmark: Muno459 vs Tilawa FastConformer (2026-10-12)

Dataset: `Quran-Lab/quranic-asr-benchmark` (600 clips: 200 EveryAyah studio, 200 QUL reciter, 200 Tarteel phone recordings), scored with the benchmark's own `score.py` (raw WER/CER, same normalisation as the leaderboard). Audio and models stay on the PC (git-ignored).

| Model | Licence (read from the LICENSE file) | Size | ALL WER | ALL CER | EveryAyah WER | QUL WER | Phone (tlog) WER | Phone CER |
|---|---|---|---|---|---|---|---|---|
| Muno459/fastconformer-quran, q8 ONNX | NPL-1.1 (no profit; no charge for the model or any feature; share-alike) | 132 MB | 5.68 | 3.16 | 1.14 | 8.27 | **8.88** | 2.72 |
| Tilawa FastConformer full-mixed ONNX (NVIDIA base, int4/int8) | NVIDIA CC-BY-4.0 (weights; attribution); repository MIT | 88 MB | 7.81 | 3.18 | 1.67 | 7.78 | 17.82 | 5.93 |

Leaderboard values for comparison (Quran-Lab board, its own run): Muno459 5.41 / 8.88; Tilawa 8.60 / 17.62.

Findings:
- Muno459 is clearly better on real phone recordings (8.9 % vs 17.8 % WER). The phone set is the case that matters for the app.
- Tilawa is slightly better on the QUL reciter (7.8 vs 8.3). The two are close on studio audio.
- Our numbers reproduce the leaderboard within about 0.3 points for Muno459 and within about 0.8 for Tilawa.
- Muno459 needs its own front end (80-dim log-mel, NeMo settings in `model_config.yaml`); Tilawa takes raw audio. The Muno459 front end is written in Python here; the app would need a Dart port, which is the main extra work.
- Licence: NPL-1.1 forbids any charge and any ads-funded feature. A free app with no ads or purchases is allowed. Every derivative, including the q8 export, must stay under NPL-1.1 (share-alike). Attribution not required. The app must ship the LICENSE file with the model.

Recommendation (not a decision; PLAN.md unchanged): **Muno459 q8** if the owner accepts an NPL-1.1 model in a free, no-ads app and we port the log-mel front end to Dart. **Tilawa** is the fallback if NPL is unacceptable: it is CC-BY-4.0 and needs no front end, but is about twice as wrong on phone audio.

## M9: Recitation checker (2026-10-12, approved model: Muno459 q8 under NPL-1.1)

Owner approval (2026-10-12): use Muno459/fastconformer-quran q8 under NPL-1.1 for M9; Tilawa FastConformer is the documented backup. PLAN.md 11.1 and 16.2 updated with the choice, the per-subset benchmark, the NPL-1.1 obligations and the backup.

### Runtime decision (PLAN 11.4)
- **Option 1 (sherpa-onnx) tried and rejected.** The metadata-patched ONNX (`model_type` EncDecCTCModelBPE, `normalize_type` per_feature, `vocab_size` 1024, `feat_dim` 80, `subsampling_factor` 8) runs, but sherpa's built-in features differ from the training front end. Full benchmark, same clips and official scorer: **ALL WER 8.93** (EveryAyah 5.77, QUL 12.06, Tarteel phone 9.07) against 5.68 with the Python front end. That misses the 0.5-point criterion. Its output also dropped the last letters of verses.
- **Option 2 (Dart front end + onnxruntime) used.** `lib/tasmee/log_mel.dart` ports the Python front end (pre-emphasis 0.97, periodic Hann 400 in 512, hop 160, centred zero padding, power spectrum, Slaney mel 80 bins 0–8 kHz, log with floor 2^-24, per-feature normalization over time). `lib/tasmee/recognizer.dart` runs the ONNX in a background isolate. CTC greedy decode in `lib/tasmee/ctc_decode.dart`.
- **Full benchmark through the Dart pipeline** (600 clips, official `score.py`):

  | Subset | Dart pipeline WER | Python reference WER | Difference |
  |---|---|---|---|
  | EveryAyah (200) | 1.06 | 1.14 | -0.08 |
  | QUL reciter (200) | 8.40 | 8.27 | +0.13 |
  | Tarteel phone (200) | 8.74 | 8.88 | -0.14 |
  | All (600) | **5.66** | 5.68 | -0.02 |

  Criterion (within 0.5 points) met.
- **Golden test:** the Dart log-mel matches the Python reference on a synthetic tone to within 1e-3 (`test/fixtures/tasmee/logmel_golden.json`). No benchmark audio is in the repository.
- **Owner's five recordings** (1_4, 1_5, 2_2, 2_3, 2_4) through the Dart pipeline: word accuracy 100 % each (`test/tasmee/asr_pipeline_test.dart`).

### Packages
- Added `onnxruntime` 1.4.1 (MIT, © 2023 gtbluesky; bundles Microsoft ONNX Runtime, MIT), `record` 7.1.2 (BSD-3-Clause style, © 2022 openapi4j authors), `crypto` 3.0.7 (BSD-3-Clause). `sherpa_onnx` was added for the trial and then removed.

### App changes
- `lib/tasmee/`: `asr_model.dart` (model store; the file is accepted only when its SHA-256 equals `87d25ba5…f3288`, 131,801,910 bytes; tokens and LICENSE are copied from assets), `ayah_recorder.dart` (16 kHz mono PCM16 in memory, never stored), `pcm.dart`, `log_mel.dart`, `ctc_decode.dart`, `recognizer.dart`, `ayah_check.dart` (alignment with the existing `WordAlign` and `ArabicNormalize`).
- `lib/screens/tasmee/tasmee_screen.dart`: model import (SHA-256 checked), surah and ayah choice, explanation before the microphone permission, record button with live level meter, result with per-word states (correct, missing, substituted, added) and accuracy, licence view, disclaimer. The recorder is created on first use, so the microphone is not touched by opening the screen.
- More screen: new row "التسميع / Recitation check".
- `assets/asr/tokens.txt` (12,858 bytes) and `assets/asr/LICENSE-NPL-1.1.txt` bundled; the model itself is **not** in the APK (sideload only, PLAN 11.3; the Play asset pack is a later step).
- `main.dart`: the NPL-1.1 licence is registered with `LicenseRegistry`, so it appears under Settings → Licenses.
- `AndroidManifest.xml`: `RECORD_AUDIO` added (with `POST_NOTIFICATIONS`).
- `THIRD_PARTY_NOTICES.md`: the new packages, and a section for the model with its NPL-1.1 obligations.
- Localisation: 29 strings in Arabic and English. Indonesian, Hausa, Turkish and Urdu fall back to Arabic for these 29 strings until native review (`copy/review`).

### Tests
- Unit: `test/tasmee/` (log-mel golden, CTC decode, PCM, ayah alignment, model SHA-256 refusals). Widget: `test/screens/tasmee_screen_test.dart` (not-installed state, Arabic and English).
- Pipeline (host Windows, needs model and raw clips; skipped otherwise): owner's five recordings, and the full benchmark with `HIFZ_BENCH=1`.
- Host note: on Windows the plugin's `OrtSession.fromFile` mangles paths, so the host loads the bytes; Android keeps `fromFile`. A System32 `onnxruntime.dll` shadows the plugin's DLL on this PC; tests load the plugin copy first via `HIFZ_ORT_DLL`.

### Not done (honest)
- **No on-device smoke test.** No emulator (AEHD problem) and no phone connected. The two "deliberate error" clips are not present. The on-device check is a human task.
- **Accuracy of the checker on mistakes** is only tested with synthetic errors on real audio (earlier notes). Real student mistakes are not measured.
- **Golden screenshots of the Tasmee screen** are not generated yet (the screen has async file reads; the existing golden helper needs a sync setup). Design QA screenshots pending.
- **Release APK** not built; the release manifest check (`processReleaseMainManifest`) is pending.
- Model delivery: sideload only. Play on-demand asset pack (PLAN 11.3) not configured.
- Benchmark duplicate: `tlog_holdout/11_90_2170378964` appears twice in `benchmark.jsonl` (599 unique clips), which the official scorer counts twice; this affects every model equally.

### Build, manifest and tests (2026-10-12)
- `flutter analyze`: no issues.
- `flutter test`: **600 passed, 2 skipped** (the two skips are the model pipeline tests, which run only on this PC with `HIFZ_ORT_DLL` set). The More-screen goldens were regenerated on purpose: the new "Recitation check" row is the only change.
- `flutter build apk --debug`: built. The first build failed on the onnxruntime plugin, which compiles against SDK 33 while its AndroidX dependencies require 34+. `android/build.gradle` now raises **only that plugin's** compileSdk to 36 (the app's level); no other module changes.
- Release manifest (`processReleaseMainManifest`): `POST_NOTIFICATIONS`, `RECORD_AUDIO`, and the plugin's internal `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. **No INTERNET**, no VIBRATE, no storage.
- Owner's recordings through the app's Dart pipeline: 100 % word accuracy on each of the five.

### Human tasks (M9)
1. Download `model.q8.onnx` and `LICENSE` from the approved Hugging Face page (the owner's account) and save them on the phone; then in the app choose the model file. The app checks its fingerprint.
2. Test the recitation check on a real phone (USB debugging). The emulator is still blocked by the hypervisor driver; this has not been run on any device yet.
3. Native review of the 29 Tasmee strings in Indonesian, Hausa, Turkish and Urdu (they fall back to Arabic until reviewed).
4. (Optional, for the deliberate-error smoke test) record two clips with deliberate mistakes into `tools/eval_audio/`.

## M9 build: bundled model (2026-10-12)

The recitation model now ships **inside the app** as a Flutter asset, so the student needs no import. The manual "choose the model file" button is hidden for this build (`_sideloadOption = false` in `lib/screens/tasmee/tasmee_screen.dart`); the sideload code path (`AsrModelStore.installFrom`) is kept.

**Build step (required before every build).** The model is never committed (NPL-1.1 file, 132 MB, git-ignored).
1. Keep the model at `tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx` (git-ignored).
2. Run `bash tools/prepare_asr_asset.sh` from the repository root (Git Bash). It copies the model to `assets/asr/model.q8.onnx` (git-ignored) and checks the SHA-256 (`87d25ba5…f3288`). It fails if the hash differs.
3. Then `flutter build apk`. Without step 2 the build fails, because `pubspec.yaml` lists the asset.

**First use.** The screen copies the bundled model into the app's support folder, checks the SHA-256 on the phone, and only then makes it active. A file that fails the check is deleted. The tokens and licence are written alongside.

**Build results.**
- Debug APK: 335,740,227 bytes (about 336 MB). This debug build includes all ABIs and the debug runtime; the release size is not measured yet.
- Release manifest: POST_NOTIFICATIONS, RECORD_AUDIO and the plugin's internal permission only. **No INTERNET.**
- Installed on Samsung SM_A346E (Galaxy A34, Android); the app starts with no crash in the log.

**Tests.** Store test: bundled install and SHA-256 check (passes; needs the copied asset). Screen test: an installed model opens straight to the checker, in Arabic and English (passes). A widget test for the empty-folder first run was removed: in the widget harness the 132 MB asset copy did not finish within the limit. The store test covers the copy and check; the first run on the phone is the real test of that path, and its timing is **not measured yet**.

**Not done.**
- The recitation check itself has not been run on the phone (needs a tap through More → التسميع → choose ayah → record).
- PLAN.md is unchanged (Play asset pack decision left to the owner).

## M9: memorization mode (2026-10-12, owner's test on the phone)

Owner's feedback after the first on-device test: the recognition works, but the screen must test memorization, not reading:
- He chooses a surah and a range (example: Yusuf 5–16) and recites from memory. **The text stays hidden while he recites.**
- **Evaluation at the end, per ayah**: each word correct, missing or wrong, grouped by ayah, with counts.
- **Live alert** (optional, on by default): a mistake is announced while he recites (haptic + a line naming the ayah and the word). A mistake is announced only after the next 3 words were recited correctly, so the recognizer has heard them.
- The earlier display showed ayah text with the words run together (the project text separates words with a zero-width non-joiner). The text is now shown only in the evaluation, one word per token.

Implementation:
- `lib/tasmee/ayah_check.dart`: `checkRange` aligns the words of a whole range as one stream (each word tagged with its ayah); `RangeCheck.perAyah()`; `nextLiveMistake` (announcement rule above).
- `lib/tasmee/ayah_recorder.dart`: `snapshot()` reads the recording so far without stopping.
- `lib/screens/tasmee/tasmee_screen.dart`: range selection, hidden-text recording, a live check every 8 s (skipped while a check runs), final evaluation per ayah, "new recitation".
- Strings: `tasmeeFrom`, `tasmeeTo`, `tasmeeHiddenNote`, `tasmeeLiveAlert`, `tasmeeEvaluationTitle`, `tasmeeAyahHeader`, `tasmeeRestart`; intro text updated (Arabic and English; other locales fall back to Arabic until reviewed).

Tests: `test/tasmee/range_check_test.dart` (7 tests: range as one stream, per-ayah counts, early stop, live rule, newest words never announced). Screen test: an installed model opens to the checker, Arabic and English (with a taller test surface, since the English page is longer).

Notes for the next round:
- A long range (for example 12 ayahs, about 60–90 s of audio) is decoded in one pass on the phone. The live check re-decodes the whole recording every 8 s, which gets slower as the recording grows. The phone timing is not measured yet.
- Live alerts depend on the recognizer hearing the words; a word still in progress is not announced.

## M9c: Play on-demand asset packs (2026-10-14)

The recitation model (132 MB) and the reciter audio (162 MB) left the base app.
Both are now Google Play **on-demand** asset packs, downloaded only when the
student taps the button. The base app stays small, and the app keeps no INTERNET
permission (Play does the download, not the app).

### What changed
- `android/settings.gradle`: includes `:model_pack` and `:audio_pack`.
- `android/model_pack/build.gradle`, `android/audio_pack/build.gradle`: `com.android.asset-pack`, on-demand. Files go in `src/main/assets/` (git-ignored).
- `android/app/build.gradle`: `assetPacks = [":model_pack", ":audio_pack"]`; dependency `com.google.android.play:asset-delivery:2.3.0`.
- `MainActivity.kt`: MethodChannel `org.hifztasmeea.app/asset_packs` with `location` (pack folder or null) and `fetch` (download, then the folder). Cellular data confirmation is passed to Play's dialog.
- `lib/tasmee/asset_packs.dart`: the Dart wrapper. Builds without Play (sideload, debug) get null / an exception, and the feature stays hidden or shows its download error.
- `lib/tasmee/asr_model.dart`: `installBundled(packFolder)` copies the model from the pack, checks SHA-256, and deletes a bad copy. New error `notDownloaded`.
- `lib/tasmee/bundled_audio.dart`: reads `ghamdi/index.json` from the pack; plays files with `setFilePath`.
- `lib/screens/tasmee/tasmee_screen.dart`: a "Download the model (132 MB)" button; nothing downloads on open.
- `lib/screens/listen/listen_screen.dart`: "Download Saad Al-Ghamdi's recitation (162 MB)" button when the pack is missing.
- `pubspec.yaml`: the model and the audio are no longer Flutter assets. `assets/asr/tokens.txt` and the licence stay (small).
- `tools/prepare_asr_asset.sh` now writes to `android/model_pack/src/main/assets/asr/`. `tools/audio/encode_bundle.py` output goes to `android/audio_pack/src/main/assets/ghamdi/`.
- CI: the two placeholder steps are gone (nothing big is in the Flutter bundle any more).
- Privacy: PRIVACY.md now says the two optional downloads come from Google Play, on tap.

### Verified here (cloud container)
- `flutter analyze`: no issues.
- `flutter test test/tasmee test/screens`: all passed (model and audio tests skip without the real files; a new test checks the "no pack" refusal and the empty audio index).

### Not verified (needs the owner's PC)
- **Gradle / app bundle build.** The Android SDK and `dl.google.com` are not reachable here, so `flutter build appbundle` and the asset-pack Gradle setup have never run. First build on Windows may need a fix (for example the asset-delivery version or the AGP asset-pack DSL). Send me the error.
- **Play delivery** itself: needs a real `.aab` uploaded to Play (internal testing) or bundletool local testing. Until then, `location` returns null on sideloaded builds.
- **Golden screenshots:** the listen screen changed. On Windows run `flutter test --update-goldens` only if the listen golden fails.
- **Audio rights** for the Ghamdi recordings: approved by the owner on 2026-10-14. Keep the permission record (the owner's written confirmation) with the project; THIRD_PARTY_NOTICES.md still says the source is a public-domain declaration by the uploader, so the owner's permission should be recorded there too.

### Owner steps for the next build (Windows)
1. Put the model at `tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx` (as before).
2. In Git Bash, from the project folder: `bash tools/prepare_asr_asset.sh`.
3. Put the reciter audio files in `android/audio_pack/src/main/assets/ghamdi/` (the encoder writes there).
4. `flutter build appbundle --release` (the `.aab` file is the one for Play, not the APK).
5. Send me any error text it prints.

## M10 (tajweed): cancelled (2026-10-14)

Cancelled by the owner: the app is for memorization and recall, not tajweed. Earlier analysis, kept for reference. Reasons it was also hard:
- No tajweed engine code is in this repository, and this container has no model weights for it (gated and large models were not downloaded).
- The only candidate with a usable size is Tilawa (`a0w-ep1-a0.5`, 69 MB int8). Its licence is NPL-1.2 (share-alike), which the owner has not approved. Its word tracker is TypeScript and would need a full Dart port with tests.
- obadx muaalem (606M params, 1.2 GB fp16) is far over the size budget.

Not planned.

## M9b audio pack: owner steps (Windows, 2026-10-14)

The audio source is not in the cloud. The owner builds the pack on the PC:
1. Download the 114 surah files (`001.mp3` … `114.mp3`) from the Internet Archive item `Quran-MP3-Ghamdi` into one folder, e.g. `C:\Projects\audio\surahs`.
2. Download the QUD timing file `saad_al_ghamdi_tarteel.zip` (CC BY 4.0) from https://github.com/QUD-Technologies/quranic-universal-audio into the same parent folder.
3. Run `python tools/audio/split_by_ayah.py C:\Projects\audio\surahs C:\Projects\audio\saad_al_ghamdi_tarteel.zip C:\Projects\audio\ayahs --dry-run` first. It checks and writes nothing. Then run it again without `--dry-run`. It refuses any surah it cannot verify, and says which.
4. Run `python tools/audio/encode_bundle.py C:\Projects\audio\ayahs android\audio_pack\src\main\assets\ghamdi` from the project folder. This writes the Opus files and `index.json`.
5. Build the bundle: `flutter build appbundle --release`.


## Random recitation on Today (2026-10-14)

- Button on the Today screen: "تلاوة عشوائية (سعد الغامدي)". It plays a random surah from the reciter's audio pack, one surah after another, until stopped. "سورة أخرى" skips to another random surah.
- If the audio pack is not downloaded, the screen says so and opens the listen screen (the download button is there).
- Logic: `lib/tasmee/random_recitation.dart` (tested). Screen: `lib/screens/listen/random_recitation_screen.dart`.
- Goldens: the Today screen has a new button. On Windows run `flutter test --update-goldens` if the Today golden fails.
- Not tested on a phone yet.

## King Fahd mushaf fonts (QCF V2) for the Madinah mushaf (2026-11-02)

- **Owner decision (Jehad, 2026-11-02):** use the King Fahd Complex page fonts (QCF V2) for the 15-line Madinah mushaf, "on my responsibility". The fonts belong to the King Fahd Complex for the Printing of the Holy Quran; no official redistribution licence was found (some sources state that copying or distribution needs the Complex's written approval). Recommended: ask the Complex for written permission and keep it with the project.
- Source: page fonts `https://static.qurancdn.com/fonts/quran/hafs/v2/woff/p<n>.woff` (604 files, about 88 MB) in `assets/qcf/fonts/`; word glyph codes from the quran.com API v4 (`code_v2`), built into `assets/qcf/glyphs.txt` by `tools/qcf/build_glyphs.py`.
- The quran.com 15-line line breaks match our `fifteen_line_uthmani_layout.dart` word for word, so the page data is unchanged: each word is drawn as its page glyph (`lib/quran_data/qcf.dart`). `test/quran_data/qcf_glyphs_test.dart` checks every ayah has one glyph per word.
- Flowing text and the recall modes (first letter, hidden words) keep the DigitalKhatt text font, because they work on letters.
- **Page look as in print (owner request, 2026-11-02, after the Khatmah screenshots):** the Madinah page uses the King Fahd surah banner font (`assets/qcf/surah_header.ttf`, same owner decision), the bismillah as printed (Al-Fatiha 1:1 glyphs), olive-green ayah markers and header (`AppColors.mushafFrame`), and a printed-style header line: «رقم السورة اسمها (عدد آياتها)», the page number, «الجزء ن (٨/ربع)» from the Tanzil hizb-quarter table. Opening pages (1–2) sit in the middle of the page in a narrower column. The layout data starts 573 lines with an ayah marker; in print the marker ends the line before, so it is moved back when the page is drawn.
