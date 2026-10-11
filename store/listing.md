# Google Play listing

Texts live in `fastlane/metadata/android/<locale>/` (`en-US`, `ar`): `title.txt`, `short_description.txt`, `full_description.txt`.

- Title (both): **AI Hifz & Tasmeea** (17 characters).
- Short description: **AI Quran Memorization** / **حفظ القرآن بالذكاء الاصطناعي**.
- Category: **Education**. Tags: Quran, memorization, Islam.
- Contact: the developer email of the Play Console account. Website: the source code repository. Privacy policy: the GitHub Pages URL of `docs/privacy/`.
- Graphics: `store/icon-512.png`, `store/feature-graphic-ar.png` / `-en.png` (1024×500), 8 phone screenshots in `store/screenshots/<ar|en>/` (1080×1920, rendered by `tool/store_shots/store_shots_test.dart`).
- The recitation check is described in the full description only once Milestone 9 ships; until then the descriptions above do not mention it.

## Data safety (Play Console answers)

- Does your app collect or share any of the required user data types? **No.**
- Is all of the user data collected by your app encrypted in transit? *Not applicable (no data collected).*
- Do you provide a way for users to request that their data is deleted? *Not applicable: nothing leaves the device; uninstalling deletes everything.*
- Notes: microphone audio (after M9) is processed on the device only and never transmitted; files leave the device only through the system share sheet when the user chooses.

## Content rating (questionnaire notes)

- Category: Reference, News, or Educational.
- Violence, fear, sexuality, profanity, drugs, gambling: **none**.
- User interaction: no chat, no user-generated content shared through the app, no location sharing, no purchases.
- Expected rating: Everyone / PEGI 3.

## Target audience

- All ages (including children). No ads, no data collection, so the Families policy requirements are met; select ages 13+ only if the Console asks for extra review steps for younger users.
