# AI Hifz & Tasmeea · الحفظ والتسميع الذكي

A free, open-source, fully offline Android app that helps Arabic-speaking Muslims memorize the Quran and keep it (Hafs 'an 'Asim, Madinah 15-line mushaf by default).

تطبيق مجاني مفتوح المصدر يعمل دون إنترنت، يساعد على حفظ القرآن الكريم وتثبيته (رواية حفص عن عاصم، ومصحف المدينة ذو الخمسة عشر سطرًا افتراضيًا).

---

## English

### Features
- **Today's review**: a daily plan built by a spaced-repetition scheduler (FSRS), one mushaf page at a time, within the minutes you choose.
- **Active recall**: hide line by line or ayah by ayah, first letter, word by word, next ayah, fill the gap, ayah ending, first word only, and a random test inside a surah.
- **Mistakes that count**: long-press a word to mark it (forgot, similar verse, hesitation, pronunciation, added word); mistakes shape the schedule and weak ayahs get their own drills.
- **Similar verses (mutashabihat)**: "where does it occur?", "spot the difference" and "complete for the right place".
- **Recitation check (Tasmee')**: listens to you on the phone and shows which words you forgot or changed. *(In development.)*
- **Halaqa (teacher mode)**: students on one phone, live listening, student files shared by WhatsApp/Telegram/Bluetooth, weekly report card, reciting to each other.
- **Progress** and gentle daily reminders, only on days with something due.
- Arabic first (right to left), then English, Indonesian, Urdu, Turkish and Hausa. Paper, sepia and night themes.

### Privacy
No account, no ads, no analytics, no internet permission. Everything stays on the phone. Recordings are processed on the device and discarded. A file leaves the phone only when you share it yourself. See [PRIVACY.md](PRIVACY.md).

### Build
Flutter 3.47 (stable), Android SDK 36.

```
bash tools/qcf/fetch_surah_header.sh   # font not in git, see THIRD_PARTY_NOTICES.md
flutter pub get
flutter test
flutter run
```

Release: put the upload key in `android/key.properties` (never committed), then `flutter build appbundle --release`. See [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).

### Credits and licenses
- Fork of [quran_memorization_helper](https://github.com/waqar144/quran_memorization_helper) by Waqar Ahmed (MIT, see `LICENSE`).
- Fonts, data and packages: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- The recitation model, FastConformer-Quran by Muno459, is used under the **Quran Lab No-Profit License**: **this app must never be monetized** — no ads, purchases, subscriptions or paid tiers, in any fork that ships the model.

---

## العربية

### المزايا
- **مراجعة اليوم**: خطة يومية يبنيها مُجدوِل التكرار المتباعد (FSRS)، صفحةً صفحة، ضمن الدقائق التي تختارها.
- **الاسترجاع النشط**: إخفاء سطرًا سطرًا أو آيةً آية، والحرف الأول، وكلمة كلمة، والآية التالية، وملء الفراغ، ونهاية الآية، وأول كلمة، واختبار عشوائي في سورة.
- **أخطاء لها أثر**: اضغط مطوّلًا على الكلمة لتعليمها (نسيان، متشابه، تردّد، نطق، زيادة)؛ فتؤثر في الجدولة، وتُراجَع الآيات المتعثّرة وحدها.
- **المتشابهات**: «أين وردت؟» و«ما الفرق؟» و«أكمل في موضعها».
- **التسميع**: يستمع إليك على الهاتف ويبيّن الكلمات التي نسيتها أو بدّلتها. *(قيد التطوير.)*
- **الحلقة (وضع المعلّم)**: طلاب على هاتف واحد، واستماع مباشر، وملف لكل طالب يُرسل عبر واتساب أو تيليجرام أو البلوتوث، وتقرير أسبوعي، وتسميع متبادل.
- **التقدّم** وتذكير يومي هادئ في الأيام التي فيها مراجعة فقط.
- العربية أولًا (من اليمين إلى اليسار)، ثم الإنجليزية والإندونيسية والأردية والتركية والهوسا. مظهر الورق والسيبيا والليل.

### الخصوصية
لا حساب ولا إعلانات ولا تحليلات ولا إذن بالإنترنت. كل شيء يبقى على هاتفك، والتسجيل يُعالَج على الجهاز ثم يُحذف، ولا يخرج ملف إلا إذا أرسلته أنت. التفاصيل في [PRIVACY.md](PRIVACY.md).

### الشكر والتراخيص
- مبني على تطبيق [quran_memorization_helper](https://github.com/waqar144/quran_memorization_helper) لوقار أحمد (ترخيص MIT).
- الخطوط والبيانات والحزم في [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- نموذج التسميع FastConformer-Quran من Muno459 مستخدم بترخيص **Quran Lab No-Profit**: **لا يجوز أن يُدرّ هذا التطبيق ربحًا أبدًا**، فلا إعلانات ولا مشتريات ولا اشتراكات في أي نسخة تتضمن النموذج.
