# Release checklist

Run on the Windows machine (the cloud session has no Android SDK).

1. `flutter analyze` → no issues; `flutter test` → all green (goldens are compared on Windows).
2. Version: `pubspec.yaml` `version:` and `appVersion` in `lib/screens/more/more_screen.dart`; add the entry to `CHANGELOG.md`.
3. `android/key.properties` present (never committed) with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`; the keystore backed up in two safe places.
4. `flutter build appbundle --release` (with the `asr_model` asset pack once M9 ships).
5. Merged release manifest (`build/app/intermediates/merged_manifests/release/.../AndroidManifest.xml`): **no `android.permission.INTERNET`**; only `POST_NOTIFICATIONS` (and `RECORD_AUDIO` after M9) plus Android's internal `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Record the list in `NOTES.md`.
6. Install the release build on a real phone in airplane mode: onboarding, a review, a halaqa export/import, a backup and restore, a reminder.
7. Store listing from `store/` (texts, 8 screenshots, feature graphic, icon); Data safety: "no data collected or shared"; category Education; content rating questionnaire (`store/content-rating.md`).
8. Privacy policy URL live (GitHub Pages, `docs/privacy/`).
9. Tag the release `v<version>` and push.
