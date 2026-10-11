# NOTES — AI Hifz & Tasmeea

Running log: decisions, deviations, known issues, measurements, and the human's pending tasks.

## Toolchain (M0)

- Flutter **3.47.7** (stable, framework abaf9c5237, 2026-10-08), Dart **3.13.5**, DevTools 2.60.0.
  Installed by Claude Code at `C:\Users\hp\dev\flutter` (git clone of `stable`), added to the user `PATH`.
- Android SDK at `C:\Users\hp\AppData\Local\Android\Sdk` (platform 36.0.0, from Android Studio).
  Command-line tools 16111833 installed into `cmdline-tools/latest` (SHA-1 verified against Google's repository index). `ANDROID_HOME` set for the user.
- `flutter doctor`: all green (Android licenses were already accepted through Android Studio).
- Upstream `.flutter` git submodule (pinned Flutter checkout) is not used; we build with the installed stable SDK.

## Repository

- `git init` here, remote `upstream` = https://github.com/waqar144/quran_memorization_helper, branch `hifz-tasmeea` from `upstream/master` (abd702d, "Bump version to 1.8.2", app 1.8.2+30).
- No `origin` remote yet.

## Upstream baseline (M0 step 1)

- `flutter analyze`: 5 issues (1 deprecation, 1 warning `text_direction_code_point_in_literal` in `lib/quran_data/text_indopak.dart`, 3 lint infos). To be cleared in M0.
- `flutter test`: run in parallel, file-based tests race on shared files in the project root (`ayatsdb_new.json`) on Windows and fail randomly. `flutter test -j 1`: everything passes except `test/ui_test.dart` (`Ui_Unit_Test` + its `tearDownAll` cannot delete a locked file). Re-check after Developer Mode is on (plugins could not be linked).
- `analysis_options.yaml` showed an uncommitted change (an `analyzer.exclude` block for `build/` and platform folders) right after the first `flutter pub get`; not written by Claude Code. Harmless; kept under review.

## Blocked / pending tasks for the human

1. **Enable Windows Developer Mode** (needed for symlinks; without it `flutter pub get` cannot link plugins and no APK can be built). Requested 2026-10-11.
