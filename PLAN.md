# AI Hifz & Tasmeea — Master Build Plan for Claude Code

> App name: **AI Hifz & Tasmeea** (also the Google Play title; 17 characters, within the 30-character limit).
> Google Play short description: **AI Quran Memorization** (keep as is).
> The app UI is Arabic-first (RTL). All Arabic UI text is written by Claude Code directly into the localization files; this plan describes it in English only.
>
> This document is the single source of truth. Execute it top to bottom, milestone by milestone, without waiting for approval between milestones. Stop and ask the human ONLY for the items in "Manual steps for the human" (section 16).

---

## 0. What we are building

A **free, open-source, fully offline** Android app that helps Arabic-speaking Muslims memorize and **retain** the Quran (Hafs 'an 'Asim, Madinah 15-line mushaf by default) — with a **premium, hand-crafted look and feel** that the author is proud to show.

It is a fork of `waqar144/quran_memorization_helper` (Flutter/Dart, MIT) — https://github.com/waqar144/quran_memorization_helper — extended with:

1. A complete visual redesign built on a custom design system (section 3).
2. Full Arabic UI (RTL) with Madinah 15-line Uthmani as the default mushaf.
3. A science-based review scheduler (FSRS spaced repetition).
4. Active-recall modes (hide, first-letter cue, progressive reveal, next-ayah, fill-the-gap, ayah ending).
5. Word-level mistake tracking that feeds the scheduler.
6. A mutashabihat (similar verses) trainer.
7. An **on-device AI recitation checker (Tasmee')** — FastConformer-Quran ONNX; no network; audio never leaves the phone.
8. Halaqa (teacher) mode: multiple student profiles, file-based export/import, weekly report image.
9. Progress statistics and gentle local reminders.

### Hard constraints (never violate)

- **No network access at all.** The release build must NOT declare `android.permission.INTERNET`. No APIs, analytics, crash reporting, ads, accounts, cloud sync, remote config, or runtime-fetched fonts/assets. Fonts are bundled (never `google_fonts` runtime fetching).
- **No costs.** No paid services, no servers. Everything ships in the app or a Google Play asset pack.
- **Free forever.** No in-app purchases, subscriptions, donation prompts, or ads. (The ASR model license forbids any profit — section 11.)
- **Permissions allowed:** `RECORD_AUDIO` (recitation checker only, requested at first use), `POST_NOTIFICATIONS` (reminders, optional). Justify any other in `NOTES.md`.
- **Privacy:** all data stays on device. Recordings are processed in memory and discarded unless the user explicitly saves one.
- **Attribution:** keep the upstream MIT `LICENSE` and copyright notice. Add `THIRD_PARTY_NOTICES.md` and an in-app "Licenses & credits" screen.
- **No AI-generated imagery** anywhere (icons, illustrations, screenshots, store graphics). All visuals are vector, geometric, and authored in code or SVG.

### Non-goals for v1

- Reciter audio playback in the core milestones. It is covered ONLY by the optional Milestone 9b (section 11b), which runs only after the human confirms the audio license. Do not implement audio anywhere else.
- Qira'at other than Hafs.
- iOS release (keep code cross-platform where free; only test and ship Android).
- Cloud backup or multi-device sync.

---

## 1. How to work

- Branch `hifz-tasmeea` from upstream `master`. Commit at the end of every milestone: `M<n>: <title>`.
- After every milestone: `flutter analyze` (zero issues), `flutter test` (all green), `flutter build apk --debug`, and the **design QA pass** (section 4.9). Fix before moving on.
- Running log in `NOTES.md`: decisions, deviations, known issues, measurements, and the human's pending tasks.
- Prefer well-maintained MIT/BSD/Apache-2.0/OFL packages and assets. Record each in `THIRD_PARTY_NOTICES.md`. Reject anything needing network access or a paid key.
- Unit tests for all pure logic (scheduler, alignment, normalization, diffing, import/export). Widget tests and **golden (screenshot) tests** for every key screen in light and dark mode, Arabic and English.
- All strings via Flutter localization (ARB). Arabic (`ar`) default, English (`en`) secondary.
- Never break existing user data: migrate upstream JSON data (M3).
- If blocked (e.g. model file not provided yet), skip, log it, continue, return later.

---

## 2. Milestone 0 — Setup and audit

1. Clone upstream, run `flutter doctor`, build and run upstream tests unchanged. Record Flutter/Dart versions.
2. Audit and record in `NOTES.md`:
   - Every bundled font and data file with its license/source (Quran text, page layouts, `mutashabiha_data.json`, fonts). Flag unclear redistribution rights.
   - Android `minSdk`, `targetSdk`, `compileSdk`. Set `targetSdk` to the level Google Play currently requires for new apps.
   - Merged release manifest: confirm no `INTERNET` permission.
3. Rebrand: `applicationId` `org.hifztasmeea.app`; app label `AI Hifz & Tasmeea` (English) and its natural Arabic equivalent in the Arabic locale.
4. Remove/hide every outbound link (GitHub, tanzil.net, quran.com, email) except one "Source code" entry on the About screen showing the URL as copyable text.

---

## 3. Milestone 1 — Design system (build BEFORE any new feature screen)

Goal: an identity that feels like a carefully printed mushaf and a modern premium app — calm, warm, precise. It must not look like a generic template or a cheap AI-made app.

### 3.1 Design direction

- Keywords: **sakina (calm), craft, paper and ink, precision, light ornament.**
- Inspiration (feel only, never copy): high-quality printed mushafs, Islamic geometric patterns, premium reading apps.
- The mushaf page is the hero. Chrome around it stays quiet.

### 3.2 Color tokens (define in one `AppColors`/`ThemeExtension`, never hard-code colors in widgets)

Light ("Paper"):
- `background` warm paper `#F7F3EA`; `surface` `#FFFDF8`; `surfaceAlt` `#EFE8DA`
- `ink` (primary text) `#1E2A26`; `inkMuted` `#5E6B66`; `hairline` `#E2D9C6`
- `primary` deep teal-green `#1F5C4F`; `onPrimary` `#FFFFFF`
- `accent` muted gold `#B08D3C` — used sparingly (ornaments, streak, achievements), never for large fills
- Semantic: `correct` `#2E7D5B`, `mistake` `#B3412E`, `hesitation` `#C9852B`, `mutashabih` `#5B5FA8`, `hint` `#7A6F5A`

Dark ("Night"): `background` `#0F1513`, `surface` `#161E1B`, `surfaceAlt` `#1D2724`, `ink` `#E9E4D8`, `inkMuted` `#A3ACA7`, `hairline` `#2A3531`, `primary` `#5FB39E`, `accent` `#CDAE63`, semantic colors adjusted for ≥4.5:1 contrast.

Sepia (reading only): warmer paper `#F1E6CF`, ink `#3B2F22`.

Rules: one primary action color per screen; gold is an accent, not a theme; no purple/blue gradients, no neon, no glassmorphism, no drop-shadow stacks.

### 3.3 Typography (all bundled, OFL)

- UI Arabic + Latin: **IBM Plex Sans Arabic** (weights 400/500/600/700).
- Display/headings in Arabic (sparingly: screen titles, surah names, onboarding): **Amiri** or **Noto Naskh Arabic** — choose one after rendering both; record choice.
- Mushaf text: keep upstream's Quran fonts and layouts untouched.
- Type scale (sp): display 32/40, title 22/30, heading 18/26, body 16/26, label 14/20, caption 12/18. Arabic line height ≥ 1.6×. Never below 12 sp.
- Arabic-Indic digits in the Arabic locale; tabular figures in stats.

### 3.4 Spacing, shape, elevation

- 4-pt grid; standard paddings 8/12/16/20/24/32. Screen side gutter 20.
- Corner radius: cards 16, buttons 14, chips 10, sheets 24 (top). Use these only.
- Elevation: flat surfaces separated by hairlines and tone; at most one soft shadow level for floating elements.

### 3.5 Iconography and ornament

- One icon family only: **Phosphor Icons** (MIT), "regular" weight for UI, "fill" for selected states. Mirror directional icons in RTL.
- Ornament: a small library of **original geometric motifs** (8-point star, rosette, border strip) authored as SVG or `CustomPainter`, used at low opacity (4–8%) in headers, empty states, the splash, and achievement cards. Never behind text that must be read.
- Ayah markers, surah headers and juz/hizb marks styled consistently with the gold accent.

### 3.6 Motion and haptics

- Durations: 150 ms (micro), 250 ms (standard), 400 ms (page/sheet). Curves: `easeOutCubic` in, `easeInCubic` out. Respect reduce-motion (system animation scale 0 → no motion).
- Purposeful animations only: word reveal (fade + 4 px rise), mistake mark (soft color pulse), session complete (calm ornament bloom, no confetti), streak increment.
- Haptics: light tick on reveal, medium on mistake mark, success pattern on session complete. Toggle in settings.

### 3.7 Component library (in `lib/ui/`, each with a golden test)

`AppScaffold`, `TopBar`, `PrimaryButton`, `SecondaryButton`, `GhostButton`, `IconButtonRound`, `Card`, `SessionCard`, `StatTile`, `ProgressRing`, `JuzHeatmap`, `SegmentedControl`, `Chip`, `BottomSheet`, `Dialog`, `Toast/Snackbar`, `EmptyState` (ornament + one line + action), `ListTileRow`, `SettingsRow`, `MushafPageFrame`, `WordToken` (states: normal, hidden, first-letter, revealed, mistake types, asr-correct/missing/substituted), `RecordButton` (idle, listening with live level meter, processing), `ResultSummary`, `OnboardingStep`.

### 3.8 Copywriting voice (Arabic first)

- Warm, respectful, short. Modern Standard Arabic that every Arab understands; no dialect, no slang, no marketing hype.
- Never say "AI-powered" inside the UI; describe the benefit instead (e.g. "listens to you and shows where you made mistakes").
- No guilt or pressure. Tone example: "You have 8 pages today, about 20 minutes." — never "You are behind!".
- No exclamation marks except genuine celebration. No emojis in the UI.
- Write all Arabic copy in `copy/ar.md` first, review it as a whole for consistency, then move it into ARB files.

### 3.9 Brand assets (code/SVG only)

- App icon: an original geometric 8-point-star rosette framing a stylized open mushaf, primary green on paper, gold hairline. Adaptive icon (foreground/background/monochrome for Android 13 themed icons), all densities. Produce 3 variants for the human to choose from.
- Splash: paper background, centered icon, app name in the display font — Android 12+ splash API.
- Feature graphic (1024×500) for Google Play in the same style.

---

## 4. Milestone 2 — Arabic UI, UX foundations, onboarding

### 4.1 Localization and RTL
Translate all strings. Force RTL in Arabic; verify every screen (back arrows, swipes, page turn: next page is to the LEFT in a Madinah mushaf). Arabic-Indic digits.

### 4.2 Information architecture
Bottom navigation with 4 destinations: **Today**, **Mushaf**, **Progress**, **More** (halaqa, mutashabihat, settings, about). When teacher mode is on, **Halaqa** becomes a top-level tab (Progress moves under each student).

### 4.3 Onboarding (≤4 calm screens, skippable after step 1)
1. Welcome: ornament, app name, one-sentence promise, "Start".
2. What have you memorized? Juz grid (30 tappable tiles) + "by surah" toggle + "all" shortcut.
3. Daily time for review: 10 / 20 / 30 / 45 / 60 min.
4. Are you memorizing new portions now? Position + daily amount. Then a summary card: "Today's review is ready".

### 4.4 Today screen (home)
- Greeting by time of day; Hijri + Gregorian date (computed offline).
- Hero `SessionCard`: items due, estimated minutes, progress ring, "Start today's review".
- Secondary row: streak, retention estimate, quick "Recite one ayah" shortcut.
- Done state: ornament + a short blessing line congratulating completion + optional extra review.

### 4.5 Reading experience
Full-bleed `MushafPageFrame`, tap to toggle chrome, page-curl or slide transition (setting), surah/juz indicator, quick jump sheet. Themes: paper, sepia, night.

### 4.6 Settings
Theme, mushaf layout, font size (where layout allows), reminder time, daily cap, desired retention, haptics, reduce motion, language, data export/import, licenses.

### 4.7 States
Every screen has designed loading (skeletons, not spinners, for > 300 ms), empty, and error states.

### 4.8 Accessibility
TalkBack labels, 48 dp touch targets, text contrast ≥ 4.5:1, dynamic text up to 130% without breaking layouts (mushaf excluded).

### 4.9 Design QA pass (run at the end of EVERY milestone from here on)
- Regenerate golden screenshots for all screens (ar/en × light/dark, 6.1" and small 5" phones) into `design/screens/`.
- Check and fix:
  - Only design-system tokens used (lint: no raw `Color(`/`TextStyle(` outside `lib/ui/theme`).
  - Consistent radii, spacing, icon family, 4-pt grid alignment.
  - No truncated Arabic, no clipped diacritics, no overflow at 130% text.
  - One primary action per screen; clear hierarchy; no clutter.
  - Copy follows section 3.8.
- Write a short self-critique in `NOTES.md` ("what still looks generic, what to improve") and fix the top 3 items before moving on.

---

## 5. Milestone 3 — Local database

1. SQLite via `drift` (preferred) or `sqflite`; atomic writes; rolling local backup.
2. One-time migration from upstream JSON (marked ayahs, bookmarks) with fixture tests.
3. Schema:
   - `profiles` (id, name, is_teacher_profile, created_at)
   - `memorized_units` (profile_id, page_number, status, fsrs_state JSON, due_at, last_review_at)
   - `review_logs` (profile_id, unit_page, reviewed_at, rating, mode, duration_ms, mistakes_count)
   - `mistakes` (profile_id, surah, ayah, word_index nullable, type, source: self|teacher|asr, created_at, resolved_at nullable)
   - `weak_ayahs` (profile_id, surah, ayah, fsrs_state JSON, due_at)
   - `mutashabihat_progress` (profile_id, group_id, fsrs_state JSON, due_at)
   - `settings` (key, value)
4. Export/import of the database or one profile as a `.hifz` file (zipped JSON with schema version) via share sheet / file picker.

## 6. Milestone 4 — FSRS review scheduler

1. FSRS implementation, evaluated in order (record choice): `fsrs` (pub.dev, MIT) → `dart_srs` (pub.dev, FSRS-6, MIT, if its SDK constraint fits) → own implementation from the public open-spaced-repetition reference with tests reproducing reference examples.
2. Review unit: **one mushaf page**. Ayah-level cards when an ayah has ≥2 unresolved mistakes within 30 days.
3. Rating after a page: user buttons Again / Hard / Good / Easy. Mistakes cap the rating: ≥3 → Again, 1–2 → Hard. User may lower, never raise. In the Arabic UI show three simple choices: mastered (→ Good), needed a hint (→ Hard), made a mistake (→ Again); "Easy" is offered only on pages already reviewed successfully several times.
4. Desired retention default 0.90 (setting 0.85–0.95 with explanation).
5. Daily session builder ("Today's review"): overdue/due pages by lowest retrievability; weak ayahs and mutashabihat drills interleaved (~1 per 3 pages); optional new-memorization block (today's new lines + last 7 days); respect the time cap using rolling minutes-per-page; spread large backlogs over several days and say so kindly.

## 7. Milestone 5 — Active-recall modes and mistake marking

Reusable page widget with modes (default = Hide):
1. **Hide** — reveal line by line / ayah by ayah (tap or drag).
2. **First letter** — first letter of each word only, word widths preserved; tapping reveals and logs a hint.
3. **Word by word** — progressive reveal on tap.
4. **Next ayah** — show ayah, recite the next, reveal.
5. **Fill the gap** — blank 15–30% of words (configurable).
6. **Ayah ending** — show the start, hide the ending.
7. **First word only** — show only the first word of each ayah; tapping reveals the rest and logs a hint.
8. **Random surah test** — the user picks one of their memorized surahs; the app tests random ayahs from it (any mode above), then summarizes the result and schedules weak ayahs.

Mistake marking: long-press a word → type sheet: forgot, swapped/similar verse, hesitation, vowel/pronunciation, added word. Highlights persist (toggle). Auto-resolve after 3 correct sessions. Port the upstream quiz into this framework.

UX polish: smooth cross-fade between modes; session bar shows page X of N, elapsed time, and a calm "finish" action; finishing shows a `ResultSummary` with the rating buttons.

## 8. Milestone 6 — Mutashabihat trainer

1. Data: upstream `mutashabiha_data.json`; optionally merge QUL Mutashabihat (https://qul.tarteel.ai/resources) only if its license allows redistribution — human downloads it; never fetched at runtime. Normalize to groups.
2. Drills: **Where does it occur?**, **Spot the difference** (side-by-side with word-level diff highlighting), **Complete for the right location**.
3. Small marker on grouped ayahs in the mushaf; tap opens the group sheet.
4. Wrong answers → `mistakes` (type similar verse) + FSRS scheduling.
5. Visual: two stacked cards with the differing words in the `mutashabih` color and a subtle underline — elegant, not a red/green diff tool.

## 9. Milestone 7 — Statistics and reminders

1. Progress screen: 30-cell `JuzHeatmap` (retrievability), pages per day (30 days), mistakes trend, most-missed ayahs, streak. Charts with `fl_chart` (MIT) or custom painters, styled with tokens — no default chart styling.
2. Local reminders (`flutter_local_notifications`) only when items are due; Android 13+ permission; no exact alarms. Notification copy follows section 3.8.

## 10. Milestone 8 — Halaqa (teacher) mode

1. Teacher mode toggle → student list (create, rename, archive; avatar = generated geometric monogram).
2. Per-student schedules, mistakes, stats.
3. Live listening: student recites, teacher taps words (tap = forgot, long-press = choose type). Rating derived per M4.
4. Export one student as `.hifz` via share sheet (WhatsApp, Telegram, Bluetooth…); import merges by timestamps (newest wins, logs unioned), with conflict tests.
5. Weekly report rendered to a **beautiful PNG card** (paper background, ornament border, student name, pages reviewed, mistakes trend sparkline, top weak ayahs, teacher note) and shared.
6. Peer mode: two profiles alternate reciting to each other on one device.

## 11. Milestone 9 — On-device AI recitation checker (Tasmee')

### 11.1 Model and license
- **Chosen model (decided 2026-10-12, owner approved):** **Muno459/fastconformer-quran, q8 ONNX** (`onnx/model.q8.onnx`, 132 MB; https://huggingface.co/Muno459/fastconformer-quran). CTC head, 1,024-token SentencePiece BPE + blank, 16 kHz, 80 log-mel, Hafs only, outputs diacritized imlaei Arabic.
- **Backup (documented, not shipped unless the primary fails):** Tilawa v0.2.0 `fastconformer_full_mixed.onnx` (88 MB, NVIDIA FastConformer CTC branch, int4/int8, raw-audio input). Licence: NVIDIA CC-BY-4.0 for the weights, MIT for the repository.
- **Benchmark** (`Quran-Lab/quranic-asr-benchmark`, 600 clips, official `score.py`, raw WER / CER):

  | Subset | Muno459 q8 WER | Muno459 CER | Tilawa WER | Tilawa CER |
  |---|---|---|---|---|
  | EveryAyah (studio, 200) | 1.14 % | 0.34 % | 1.67 % | 0.53 % |
  | QUL reciter (200) | 8.27 % | 6.33 % | 7.78 % | 4.24 % |
  | Tarteel phone recordings (200) | **8.88 %** | 2.72 % | 17.82 % | 5.93 % |
  | All (600) | **5.68 %** | 3.16 % | 7.81 % | 3.18 % |

  The phone subset is the one that matters for the app; the model was chosen on it.
- **Licence: NPL-1.1 (Quran-Lab No-Profit License, version 1.1)**, read from the LICENSE file shipped with the model. Obligations, binding on us:
  1. The app is free: no charge for the app, the model, or any feature it powers; no paywall, no subscription, no in-app purchase, no advertising. Local use is always free (NPL-1.1 section 4). The app must **never be monetized**; this is also written in `README.md`.
  2. No attribution is required by the licence, but we credit the authors anyway.
  3. **Ship the LICENSE file with the app** (the model's `NPL-1.1` text, saved beside the model file) and show it on the credits screen.
  4. Any derivative (fine-tune, quantization, re-export, pruning) stays under NPL-1.1 with no added terms (share-alike, section 7). The sherpa-onnx metadata copy is such a derivative.
  5. Add the notices to `THIRD_PARTY_NOTICES.md`.
- **Runtime:** sherpa-onnx first (11.4 option 1): the metadata-patched ONNX (`model_type` EncDecCTCModelBPE, `normalize_type` per_feature, `vocab_size` 1024, `feat_dim` 80, `subsampling_factor` 8) lets sherpa-onnx compute the features. Verified against the Python front end on the full benchmark (see NOTES.md).
- Delivery: see 11.3. Gated repo: the human downloads files from the link above with an approved Hugging Face account; the app never downloads them.

### 11.2 Build-time tooling (Python, `tools/asr/`, never shipped)
1. `export_vocab.py` → `tokens.txt` (id → piece).
2. `quantize.py` → int8 dynamic quantization; compare accuracy vs fp16 on demo clips + a small local set; ship the smallest variant with negligible loss; log numbers.
3. `export_head.py` (optional) → pronunciation head to ONNX.
4. `make_golden.py` → reference log-mel features, token ids, text for the 3 demo clips as JSON fixtures.

### 11.3 Delivery without servers
- Google Play **on-demand asset packs** (done in code, M9c): `android/model_pack` (the model, 132 MB) and `android/audio_pack` (the reciter, 162 MB). The student taps a button; Play downloads the pack; the app reads it from the pack folder (`MainActivity.kt` channel `org.hifztasmeea.app/asset_packs`, `lib/tasmee/asset_packs.dart`). The base app stays under the 200 MB base limit, and the app keeps no INTERNET permission.
- Build: `bash tools/prepare_asr_asset.sh`, then `flutter build appbundle`. Packs exist only in Play-delivered builds (see NOTES.md, M9c, for local testing with bundletool).
- Sideload fallback (code kept, hidden in the UI): Settings → "Import model file" via file picker; verify SHA-256.

### 11.4 Runtime inference (evaluate in order, record choice)
1. `sherpa_onnx` Flutter package (supports NeMo CTC + feature extraction); add required metadata to the ONNX in `tools/asr/`.
2. Else `onnxruntime` Flutter bindings + a Dart log-mel front end matching `model_config.yaml` exactly; validate against golden features (document tolerance).
- CTC greedy decoding via `tokens.txt` (`▁` = space). Inference in a background isolate.
- Test: the 3 demo clips decode to their known texts (Al-Fatihah 1:4, Al-Ikhlas 112:1, An-Naba 78:2).

### 11.5 Recording and UX
- 16 kHz mono PCM via `record`; request `RECORD_AUDIO` on first use, after a designed pre-permission screen explaining that audio never leaves the phone.
- Modes: per ayah, and per page (≤25 s chunks split at silences with an energy VAD, or sherpa-onnx VAD if permissively licensed and bundled).
- Recording UI: hidden or first-letter page, large `RecordButton` with a live level meter, calm "processing" animation (ornament rotation, not a spinner).

### 11.6 Alignment and feedback
1. Normalize both sides: imlaei spelling, strip diacritics, unify alef/hamza forms, ta marbuta/ha, alef maqsura/ya, remove tatweel. Build an Uthmani-word → imlaei-word mapping at build time, bundle as JSON, validate full coverage.
2. Word alignment (Needleman–Wunsch/Levenshtein): correct, missing (forgot), substituted (wrong word; if it matches a mutashabih group member → similar verse), inserted (added).
3. Pronunciation hints from CTC GOP (default threshold −3.0 per model card) as soft hints ("check the pronunciation of this word"); GOP-only flags never feed the scheduler.
4. If the head was exported, use 2-of-3 consensus per the model card; else GOP only.
5. Results: colored words on the page with a legend, summary ring (accuracy %), counts by type, "Log review" (derived rating), "Try again".
6. Respectful disclaimer: the checker assists, it does not replace a teacher; Hafs only.

### 11.7 Performance budget
Per-ayah result < 3 s on a mid-range phone (4 GB RAM, 2021 chipset). Log measurements. If per-page is too slow, ship per-ayah only. Hide the feature on < 3 GB RAM or unsupported ABIs.

## 11b. Milestone 9b — Listen and repeat (optional; only after the human confirms the audio license)

**Status (2026-10-13):** built with the owner's choice of Saad Al-Ghamdi,
Internet Archive item `Quran-MP3-Ghamdi`, marked public domain (the owner's
decision). Timings: QUD v3.2.0 `saad_al_ghamdi_tarteel`, CC BY 4.0, credited
on the listen screen. The 6,236 per-ayah files were cut from the surah files
by `tools/audio/split_by_ayah.py` (all 114 surahs pass its checks, 6,236
files, all decode). The files are git-ignored under `tools/audio_source/`
and are **not** bundled: the student imports them as a ZIP (Listen screen,
More → listen and repeat). Done: the splitter, `AudioLibrary` (import from
ZIP in an isolate, streamed; tested), `listenPlan` (tested), `ListenPlayer`
(`just_audio`, local files only), the listen screen. Pending: a "listen"
action on the ayah in the Mushaf, and playback on the phone (not tested yet).
Update 2026-10-14: the "listen" action is in the word's mistake sheet (long
press a word, then "Listen"), and it plays the ayah from the bundled reciter.
The owner tested playback on the phone and confirmed it works. The bundled
audio (162 MB, `assets/audio/ghamdi/`) is still inside the APK; it must move
to a Play asset pack before release.
Licenses and obligations are in THIRD_PARTY_NOTICES.md.

Start only when the human has placed one reciter's audio in `tools/audio_source/` and confirmed in `NOTES.md` that its license allows redistribution in a free app (section 16.9). Otherwise skip and log it.

1. Audio: one reciter, per-ayah files, bundled through a Google Play asset pack (on-demand, like 11.3) or sideloaded via file picker; never streamed or downloaded by the app. Record size, format and license in `NOTES.md` and `THIRD_PARTY_NOTICES.md`.
2. Player: a permissively licensed offline audio package that plays local files only and adds no permission (no INTERNET).
3. Flow: choose a range of ayahs (from–to, or the current page); repeat each ayah N times (1/3/5/7/10) and the whole range M times; optional gap after each ayah (pause = ayah length × 1–2, or fixed seconds) so the user recites it from memory before the next one.
4. The mushaf page follows playback (current ayah highlighted); the screen stays on; playback continues with the screen off via a media notification only if it needs no extra permission, else foreground only.
5. Counts as listening practice in statistics; it never rates pages by itself.
6. Design: calm player bar (`RecordButton`-style control, repetition counters), tokens only; golden tests ar/en × light/dark.

## 11c. Milestone 13 — More interface languages

Requested by the owner (2026-10-12): besides Arabic and English, **Indonesian (`id`), Urdu (`ur`), Turkish (`tr`) and Hausa (`ha`)** for the whole app and its store listing.
1. One language table (`lib/app/languages.dart`): direction (Urdu right to left), Arabic-script typography (Arabic, Urdu), digits (Arabic-Indic only in Arabic), date locale (Hausa falls back to English), default mushaf (IndoPak for Urdu).
2. All strings in ARB for each language; Flutter's own widgets fall back to English where Flutter has no translation (Hausa).
3. Bundled fallback font for Latin letters the UI font lacks (Turkish ğ ş İ, Hausa ɓ ɗ ƙ): Noto Sans (OFL).
4. Language choice on the welcome step and in Settings; a fresh install starts in the device language when supported.
5. Tests: every language builds every main screen without errors; screenshots in `design/screens/l10n/`.
6. A native speaker reviews each translation (`copy/review/<lang>.csv`) before release (section 16.10).

## 11d. Milestone 14 — Habit and review tools (from the competitor study)

Source: public store pages of Al Muraja'ah and Murojaah Tracker (Oct 2026).
Only ideas, no code or assets copied. Status is updated as each item lands.

- [x] **Streak recovery:** one missed day is forgiven per rolling week
      (`SessionBuilder.streakWithRecovery`, used by `ReviewStore.streak`).
- [x] **Hardest first / easiest first** sorting of the review list. Setting
      `reviewOrder` (weakest by default, hardest, easiest) uses the FSRS
      difficulty; changing it rebuilds today's plan and keeps the done items.
- [x] **Surah splitting:** review half a surah instead of the whole surah.
      Done 2026-10-14: the surah test has "whole / first half / second half"
      (halves split the ayah count, `SurahTest.rangeOf`, tested).
- [x] **Cycle tracker:** a cycle completes once every memorized page was
      reviewed at least once (`cycleStatus`, tested). Progress shows the
      completed cycles, the share of the current one, and the date each
      finished cycle was completed (`CycleStatus.completedOn`, tested).
- [x] **Achievements and an all-time pages counter** (kept small, no pressure).
      Seven milestones (1, 10, 50, 100 pages; 7 and 30-day streaks; first full
      cycle), shown as chips in Progress; none expires. The pages counter is the
      existing "pages memorized" tile.
- [x] **Daily calendar colored by session quality** (four levels from the
      day's rated reviews: `dayQualityOf`, tested; shown in Progress for the
      current month). Pending: browsing other months.
- [x] **One or two fixed daily reminder times** chosen by the user (no prayer-
      time calculation in the app). The sheet suggests right after Fajr or
      after Maghrib. `reminderTime` + `reminderTime2`; the second time only
      exists next to the first; equal times count once.
- [x] **Optional backup:** already in Settings as manual "Back up" and
      "Restore a backup" (a file the user saves; never required).

Rules: nothing here may break the existing data (section 1). Each item gets
unit tests for its pure logic before its UI.

### 11d.1 Review plan and error tools (priority from the user's research)

Priority 1 (high):
- [x] **Three-tier review labels in Today:** *sabaq* (new), *sabqi* (recent,
      about the last few days), *manzil* (older). The screen says exactly what
      to review today, not just "you have a review". Ratio hint: about 5 review
      pages per new page (shown as a suggestion, never enforced).
      Done: the Today detail line shows the page count for sabqi and manzil
      (`SessionPlan.pagesFor`). Pending: per-item labels, and the ratio hint.
- [x] **Mutashabihat error notebook:** per similar-verse group, log each
      mistake with date, the two ayahs, and the wrong word. Shows repeat
      offenders over time. Compare-side-by-side view for each group.
      Done: `MistakeNotebook` (pure, tested: per group, repeat offenders,
      JSON with bad-row skipping), saved in the key-value table, and the group
      sheet logs a mistake for the ayah shown and lists the last three. The
      repeat-offender card is on the Mutashabihat hub (451064f). Done: the
      wrong word (picked from the ayah's words) and one note per group.

Priority 2 (medium):
- [x] **Loop practice:** the checker skips extra full passes of a range
      recited in a row (`collapseRepeats`, tested) and says how many. The
      listen-and-repeat order (each ayah N times, range M times, pause after
      each ayah) is `listenPlan` (tested). Playback uses the reciter's audio
      pack (M9c, on-demand). Pending: a test on a real phone.
- [x] **Tap a recognized ayah to jump** to its place in the Mushaf: the
      recitation result has an "Open in the Mushaf" button per ayah (the
      ayah is marked there).
- [x] **Meaning under the ayah** (translation, shown in the ayah sheet).
      Done 2026-10-14: one translation per interface language, chosen by the
      app language (`lib/quran_data/bundled_translations.dart`): Al-Muyassar
      (ar), Arberry (en), Diyanet (tr), Indonesian Ministry (id), Gumi (ha),
      Junagarhi (ur). All from Tanzil, non-commercial terms, recorded in
      THIRD_PARTY_NOTICES.md. Owner confirmed the app is free with no ads or
      purchases. Any change to that needs new permission before release.
- [x] **Fixed reminder times** (done in 11d; no prayer-time calculation).

Priority 3 (later):
- [-] **Reciter choice** for listening: dropped by the owner (2026-10-14).
      One reciter (Saad Al-Ghamdi) stays. The app does not stream or download
      audio.
- [-] **Archive of past recitation recordings:** dropped by the owner
      (2026-10-14). Too hard to build, and the recitation screen promises the
      audio is not saved.

Protection from complaints (applies to the recitation checker, section 11):
- [x] **"Doubt" instead of "error"**: a word one letter away from the
      expected word is a doubt (`isNearMiss`, `RangeCheck.doubts`). It is not
      a mistake until the student taps it to confirm. Tested.
- [x] **No paywall on the core checker:** the app has no paywall; the checker
      is not gated.

---

## 12. Milestone 10 — Tajweed feedback (stretch; do last)

Port the text-analysis part of the model's `tajweed/` engine to Dart with tests; surface only reliable signals; experimental and off by default. If infeasible, skip and document.

**Status (2026-10-14): skipped, as this section allows.** The tajweed engine source is not in the repository. The only candidate with usable weights (Tilawa, NPL-1.2, share-alike) needs a Dart port of its TypeScript tracker and a licence decision first; the obadx model is too large. Details in NOTES.md (M10).

## 13. Milestone 11 — Final design polish pass

1. Walk through every flow end-to-end on a real-size emulator and record a screen video per flow into `design/flows/` for the human to watch.
2. Fix: alignment drift, inconsistent copy, abrupt transitions, any screen that looks like a default Flutter template.
3. Micro-details: pressed states on every tappable element, skeletons, smooth list scrolling, no layout jumps when data loads.
4. Performance: cold start < 2 s; 60 fps page swipes; no jank in reveal modes (profile with DevTools, log results).

## 14. Milestone 12 — Release readiness

1. Docs: `README.md` (English + Arabic: features, privacy, build, credits, no-profit ASR clause), `PRIVACY.md` (English + Arabic: no data collected, no network, microphone processed on-device only, user-initiated export) + `docs/privacy/index.html` for GitHub Pages, `CHANGELOG.md`.
2. Store listing in `store/`:
   - Title: `AI Hifz & Tasmeea`.
   - Short description: `AI Quran Memorization` (plus an Arabic translation for the Arabic listing).
   - Full description in English and Arabic, Data Safety answers ("no data collected or shared"), content rating notes, category Education.
   - **8 designed store screenshots** (1080×1920): real app screens in a clean device-less frame on paper background, with a short Arabic caption in the display font and a subtle ornament; plus the 1024×500 feature graphic. Render them in Flutter (a `tools/store_shots` target) so they are pixel-perfect and reproducible.
3. Release build: `flutter build appbundle --release` with the asset pack; signing from git-ignored `key.properties`; verify the merged release manifest has no INTERNET permission; list final permissions in `NOTES.md`.
4. `RELEASE_CHECKLIST.md`.

## 15. Definition of done

- M0–M9, M11, M12 complete (M9b and M10 optional); analyze clean; all unit, widget and golden tests green.
- Fresh install → onboarding → daily session → recall modes → mistakes → schedule updates correctly across simulated days (debug-only "advance clock", excluded from release).
- Upstream data migration verified.
- Recitation checker passes demo-clip tests and works in airplane mode.
- Halaqa export/import round-trip passes between two emulators.
- Design QA checklist passes on every screen; final self-critique in `NOTES.md` has no open "looks generic" items.
- Release AAB builds; manifest has no INTERNET permission.

## 16. Manual steps for the human (ask for these, nothing else)

1. Install Git for Windows, Android Studio (Standard setup) and Claude Code; Claude Code then installs Flutter.
2. Free Hugging Face account → accept conditions at https://huggingface.co/Muno459/fastconformer-quran → download the chosen files in 11.1 (`onnx/model.q8.onnx`, `tokenizer.model`, `LICENSE`) into `tools/asr_source/`. The LICENSE file must travel with the model into the app. Owner approval of NPL-1.1 is recorded in NOTES.md (2026-10-12).
3. (Optional) Download QUL Mutashabihat into `tools/data_source/` after confirming its license.
4. Choose one of the 3 app-icon variants; review the screenshots in `design/screens/` and the videos in `design/flows/` and give feedback.
5. Create the upload signing key and `key.properties` when instructed; back them up safely.
6. Test on a real Android phone (USB debugging), especially the recitation checker.
7. Google Play Console (US$25 one-time), identity verification, closed test with ≥12 testers for 14 continuous days, then apply for production.
8. Enable GitHub Pages for the privacy policy URL.
9. (Optional, Milestone 9b) Choose one reciter, confirm that its license allows redistribution in a free app, and place its per-ayah audio files in `tools/audio_source/`.
10. Find a native speaker for each added language (Indonesian, Urdu, Turkish, Hausa) to review `copy/review/<lang>.csv`.