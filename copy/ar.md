# Arabic copy — AI Hifz & Tasmeea

Voice, glossary and first drafts of the app's Arabic text (PLAN 3.8). Since M2 the complete, reviewed copy lives in `lib/l10n/app_ar.arb`; new copy is drafted here first when it is more than a label. English (`app_en.arb`) follows the same meaning, not a word-for-word translation.

## 1. Voice

- Modern Standard Arabic that every Arab reader understands. No dialect, no slang.
- Warm, respectful, short. Speak to the user in the second person, masculine form by default, without honorific inflation.
- Describe the benefit, never the technology: «يستمع إلى تلاوتك ويبيّن مواضع الخطأ», not «مدعوم بالذكاء الاصطناعي». The only exception is the app name.
- No guilt or pressure. Say what is there and how long it takes: «لديك ٨ صفحات اليوم، نحو ٢٠ دقيقة». Never «أنت متأخر».
- No exclamation marks, except genuine celebration (completing a juz or the whole Quran). No emojis.
- Religious expressions are short, sincere and not repeated on every screen: «بارك الله فيك» at a completion, not on every button.
- Digits are Arabic-Indic (٠١٢٣٤٥٦٧٨٩). The percent sign is «٪».
- Buttons are verbs in the imperative: «ابدأ»، «احفظ»، «أعد». Titles are nouns: «مراجعة اليوم»، «التقدّم».
- Shadda and the necessary hamza are always written; other diacritics only where a word could be misread (e.g. «تقدُّمك»).

## 2. Glossary (use these words, and only these)

| Concept | Arabic | English |
|---|---|---|
| App name | الحفظ والتسميع الذكي | AI Hifz & Tasmeea |
| Memorization | الحفظ | Memorization (hifz) |
| Recitation check | التسميع | Recitation check (tasmee') |
| Review (revision) | المراجعة | Review |
| Today's review | مراجعة اليوم | Today's review |
| New portion | الحفظ الجديد | New memorization |
| Page | صفحة / صفحات | page(s) |
| Juz / hizb | الجزء / الحزب | juz / hizb |
| Surah / ayah | السورة / الآية | surah / ayah |
| Mushaf | المصحف | Mushaf |
| Mistake | خطأ / أخطاء | mistake(s) |
| Forgot | نسيان | Forgot |
| Similar verse (mutashabih) | متشابه | Similar verse |
| Hesitation | تردّد | Hesitation |
| Pronunciation / vowel | نطق وتشكيل | Pronunciation |
| Added word | زيادة | Added word |
| Retention (estimate) | نسبة التذكّر | Retention |
| Streak | أيام متتالية | day streak |
| Again / Hard / Good / Easy | أعِد / صعبة / جيدة / سهلة | Again / Hard / Good / Easy |
| Teacher mode | وضع المعلّم | Teacher mode |
| Halaqa | الحلقة | Halaqa |
| Student | الطالب / الطلاب | student(s) |
| Hide / reveal | إخفاء / إظهار | Hide / Reveal |
| First letter | الحرف الأول | First letter |

## 3. Navigation

| Key | Arabic | English |
|---|---|---|
| navToday | اليوم | Today |
| navMushaf | المصحف | Mushaf |
| navProgress | التقدّم | Progress |
| navMore | المزيد | More |
| navHalaqa | الحلقة | Halaqa |

## 4. Onboarding (PLAN 4.3)

| Key | Arabic | English |
|---|---|---|
| onbWelcomeTitle | الحفظ والتسميع | Hifz & Tasmeea |
| onbWelcomeBody | خطة مراجعة يومية هادئة تحفظ ما حفظت، وتسمع تلاوتك على هاتفك دون إنترنت. | A calm daily review that keeps what you have memorized, and listens to your recitation on your phone, offline. |
| onbStart | ابدأ | Start |
| onbMemorizedTitle | ماذا تحفظ من القرآن؟ | What have you memorized? |
| onbMemorizedBody | اختر الأجزاء التي تحفظها، ويمكنك تعديلها لاحقًا. | Choose the juz you know. You can change this later. |
| onbBySurah | بالسورة | By surah |
| onbByJuz | بالجزء | By juz |
| onbAll | القرآن كاملًا | The whole Quran |
| onbTimeTitle | كم دقيقة للمراجعة يوميًا؟ | How much time for review each day? |
| onbTimeBody | نوزّع المراجعة على هذا الوقت، ولا نطلب أكثر منه. | We fit your review into this time, never more. |
| onbMinutes | {n} دقيقة | {n} min |
| onbNewTitle | هل تحفظ جديدًا هذه الأيام؟ | Are you memorizing something new? |
| onbNewBody | أخبرنا أين وصلت وكم تحفظ في اليوم، فنضيف له مراجعة قريبة. | Tell us where you are and how much you learn a day, and we add a short review for it. |
| onbSkip | تخطٍّ | Skip |
| onbReadyTitle | مراجعة اليوم جاهزة | Today's review is ready |

## 5. Today (PLAN 4.4)

| Key | Arabic | English |
|---|---|---|
| greetMorning | صباح الخير | Good morning |
| greetEvening | مساء الخير | Good evening |
| todayPages | {n, plural, =1{صفحة واحدة للمراجعة} =2{صفحتان للمراجعة} few{{n} صفحات للمراجعة} other{{n} صفحة للمراجعة}} | {n, plural, =1{1 page to review} other{{n} pages to review}} |
| todayMinutes | نحو {n} دقيقة | About {n} minutes |
| todayStart | ابدأ مراجعة اليوم | Start today's review |
| todayContinue | تابع المراجعة | Continue review |
| todayDoneTitle | أتممت مراجعة اليوم | Today's review is done |
| todayDoneBlessing | بارك الله في حفظك. | May Allah bless your memorization. |
| todayExtra | مراجعة إضافية | Extra review |
| todayReciteOne | سمّع آية واحدة | Recite one ayah |
| todayBacklog | المراجعة المتأخرة كثيرة، فوزّعناها على {n} أيام بهدوء. | There is a lot to catch up on, so we spread it over {n} days. |

## 6. Review and mistakes (PLAN 6–7)

| Key | Arabic | English |
|---|---|---|
| rateAgain | أعِد | Again |
| rateHard | صعبة | Hard |
| rateGood | جيدة | Good |
| rateEasy | سهلة | Easy |
| ratePrompt | كيف كانت هذه الصفحة؟ | How did this page go? |
| rateCapped | مع {n} أخطاء، أعلى تقييم متاح هو «{rating}». | With {n} mistakes, the highest rating is {rating}. |
| mistakeSheetTitle | نوع الخطأ | Mistake type |
| mistakeSheetBody | اختر ما حدث في هذه الكلمة | Choose what happened with this word |
| finish | إنهاء | Finish |
| pageOf | صفحة {x} من {n} | Page {x} of {n} |

## 7. Recitation check (PLAN 11)

| Key | Arabic | English |
|---|---|---|
| reciteListen | اضغط وابدأ التلاوة | Tap and start reciting |
| reciteListening | أستمع إليك… | Listening… |
| reciteProcessing | أراجع تلاوتك… | Checking your recitation… |
| reciteMicTitle | التسميع على هاتفك | Recitation check on your phone |
| reciteMicBody | يستمع التطبيق إلى تلاوتك ويبيّن مواضع الخطأ. يجري ذلك على هاتفك فقط، ولا يخرج الصوت منه أبدًا. | The app listens to your recitation and shows where you made mistakes. This happens only on your phone; the audio never leaves it. |
| reciteDisclaimer | التسميع هنا معين لك، ولا يغني عن الشيخ. يدعم رواية حفص عن عاصم فقط. | This check helps you; it does not replace a teacher. It supports Hafs 'an 'Asim only. |
| reciteTryAgain | حاول مرة أخرى | Try again |
| reciteLog | سجّل المراجعة | Log review |

## 7b. Halaqa (PLAN 10, M8)

Full strings are in `app_ar.arb` (keys `halaqa*`, `student*`, `import*`, `listen*`, `peer*`, `report*`). The ones that set the tone:

| Key | Arabic | English |
|---|---|---|
| halaqaIntroBody | تابِع طلابك على هذا الهاتف: لكل طالب صفحاته ومراجعته وأخطاؤه. استمع إلى تسميعه وعلّم مواضع الخطأ، فتُجدوَل مراجعته تلقائيًا. | Follow your students on this phone… |
| halaqaEmptyBody | أضف طالبًا لتتابع حفظه ومراجعته، أو استورد ملفًا أرسله إليك. | Add a student to follow… |
| listenHint | المس الكلمة التي نسيها، والمس مطوّلًا لتختار نوع الخطأ. | Tap a word they forgot; long-press… |
| studentArchiveBody | يختفي من القائمة وتبقى بياناته، ويمكنك إعادته متى شئت. | They leave the list; their data is kept… |
| peerBody | اختر اثنين: يسمّع الأول صفحة والثاني يستمع ويعلّم الأخطاء، ثم يتبادلان. | Choose two people… |
| reportNoWeak | لا آيات متعثّرة هذا الأسبوع | No difficult ayahs this week |

Notes: the student is addressed in the masculine by default; the sample note in screenshots is the teacher's own text and may be feminine. The report shows pages reviewed, mistakes and pages memorized, not the streak: a «٠ أيام متتالية» on a card sent to parents reads as blame.

## 8. Empty and error states

| Key | Arabic | English |
|---|---|---|
| emptyMistakes | لا أخطاء محفوظة بعد | No saved mistakes yet |
| emptyMistakesHint | علّم الكلمات بالضغط المطوّل أثناء المراجعة. | Long-press a word during review to mark it. |
| emptyStudents | لا طلاب في الحلقة بعد | No students in the halaqa yet |
| emptyStudentsAction | أضف طالبًا | Add a student |
| errorGeneric | تعذّر إكمال ذلك. حاول مرة أخرى. | That didn't work. Please try again. |

## 9. Review notes

- 2026-10-11 (M1): voice, glossary and first strings drafted. Read as a whole: consistent use of «المراجعة» (never «التكرار» or «المذاكرة»), «التسميع» only for the recitation checker, plurals checked against Arabic number agreement.
- 2026-10-11 (M2): all screens moved to ARB (236 keys). Re-read as a whole: «المراجعة» for review, «التسميع» only for the recitation check, «الآيات المعلّمة» for marked ayahs, «المتشابهات» for similar verses, «العلامات» for bookmarks. The long-press setting reworded to «الضغط المطوّل يعرض الترجمة» after tap became show/hide controls.
- 2026-10-11 (M3): restore strings added (confirm, newer version, not a backup, student file). «نسخة احتياطية» for backup throughout; the confirm button names the action («استعد النسخة») rather than «نعم».
- 2026-10-12 (M4): rating and weak-ayah strings. Answers «أعِد / صعبة / جيدة / سهلة» with when the page returns («غدًا»، «بعد ٣ أيام»). The mistake cap says what happened and what is allowed, without blame: «علّمت خطأين في هذه الصفحة، فأعلى تقييم متاح هو «صعبة»». Buttons stay verbs («قيّم الصفحة»، «اكشف الآية»); questions are only sheet titles.
- 2026-10-12 (M5): mode names are short nouns or patterns readers know from halaqat («إخفاء»، «الحرف الأول»، «كلمة كلمة»، «الآية التالية»، «املأ الفراغ»، «خاتمة الآية»). Mistake types per the glossary; «خلط بآية متشابهة» spells out «متشابه» for the sheet. The quiz is now «تدريب» in behaviour; its old question/score strings were removed.
- 2026-10-12 (M6): drill titles are questions a teacher would ask («من أين هذه الآية؟»، «ما الفرق بينهما؟»، «أكمل الآية في موضعها»). Feedback is calm and factual: «أحسنت، هذا هو الموضع.» / «هذه الآية من البقرة: ٣», never «خطأ!». «مجموعة/مجموعات» counts the groups.
- 2026-10-12 (M7): reminder copy follows 1: it says what is there and how long it takes, no guilt («لديك ٨ صفحات اليوم، نحو ٢٠ دقيقة.»). The settings sheet promises what we keep: «نذكّرك في هذا الوقت فقط حين تكون لديك مراجعة. لا يخرج شيء من هاتفك.»
