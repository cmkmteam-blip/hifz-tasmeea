// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class L10nUr extends L10n {
  L10nUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'AI Hifz & Tasmeea';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get close => 'بند کریں';

  @override
  String get back => 'واپس';

  @override
  String get next => 'اگلا';

  @override
  String get done => 'ہو گیا';

  @override
  String get start => 'شروع کریں';

  @override
  String get skip => 'چھوڑ دیں';

  @override
  String get change => 'تبدیل کریں';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get yes => 'ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get loading => 'لوڈ ہو رہا ہے';

  @override
  String get errorGeneric => 'یہ کام نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String errorWithDetail(String detail) {
    return 'یہ کام نہیں ہو سکا: $detail';
  }

  @override
  String get errorTitle => 'کچھ غلط ہو گیا';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get navToday => 'آج';

  @override
  String get navMushaf => 'مصحف';

  @override
  String get navProgress => 'پیش رفت';

  @override
  String get navMore => 'مزید';

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربیع الاول';

  @override
  String get hijriMonth4 => 'ربیع الآخر';

  @override
  String get hijriMonth5 => 'جمادی الاولیٰ';

  @override
  String get hijriMonth6 => 'جمادی الآخرہ';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذوالقعدہ';

  @override
  String get hijriMonth12 => 'ذوالحجہ';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year ھ';
  }

  @override
  String get greetMorning => 'صبح بخیر';

  @override
  String get greetAfternoon => 'آپ کا دن اچھا گزرے';

  @override
  String get greetEvening => 'شام بخیر';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n صفحات',
      one: 'ایک صفحہ',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n منٹ',
      one: 'ایک منٹ',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n پارے',
      one: 'ایک پارہ',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سورتیں',
      one: 'ایک سورت',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سطریں',
      one: 'ایک سطر',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دن',
      one: 'ایک دن',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n غلطیاں',
      one: 'ایک غلطی',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'حفظ و تسمیع';

  @override
  String get onbWelcomeBody =>
      'روزانہ پُرسکون دہرائی جو آپ کے حفظ کو محفوظ رکھے، اور آپ کی تلاوت فون پر ہی سنے، انٹرنیٹ کے بغیر۔';

  @override
  String get onbMemorizedTitle => 'آپ نے کیا حفظ کیا ہے؟';

  @override
  String get onbMemorizedBody =>
      'جو آپ کو یاد ہے وہ منتخب کریں۔ بعد میں ترتیبات میں تبدیل کر سکتے ہیں۔';

  @override
  String get onbByJuz => 'پارے کے لحاظ سے';

  @override
  String get onbBySurah => 'سورت کے لحاظ سے';

  @override
  String get onbAll => 'پورا قرآن';

  @override
  String get onbClear => 'صاف کریں';

  @override
  String onbSelected(String amount) {
    return 'منتخب: $amount';
  }

  @override
  String get onbTimeTitle => 'روزانہ دہرائی کے لیے کتنا وقت؟';

  @override
  String get onbTimeBody =>
      'ہم آپ کی دہرائی اسی وقت میں رکھیں گے، اس سے زیادہ نہیں۔';

  @override
  String onbMinutesShort(String n) {
    return '$n منٹ';
  }

  @override
  String get onbNewTitle => 'کیا آپ نیا سبق یاد کر رہے ہیں؟';

  @override
  String get onbNewBody =>
      'بتائیں آپ کہاں تک پہنچے ہیں اور روزانہ کتنا یاد کرتے ہیں، ہم اس کی مختصر دہرائی شامل کر دیں گے۔';

  @override
  String get onbNewNo => 'نہیں، صرف دہرائی';

  @override
  String get onbNewYes => 'ہاں، میں حفظ کر رہا ہوں';

  @override
  String get onbNewWhere => 'آپ اب کہاں ہیں؟';

  @override
  String get onbNewPerDay => 'روزانہ کتنا؟';

  @override
  String get onbReadyTitle => 'آج کی دہرائی تیار ہے';

  @override
  String get onbReadyBody =>
      'یہ آپ کا منصوبہ ہے۔ آپ اسے کبھی بھی بدل سکتے ہیں۔';

  @override
  String get onbSummaryMemorized => 'حفظ';

  @override
  String get onbSummaryTime => 'دہرائی کا وقت';

  @override
  String get onbSummaryNew => 'نیا سبق';

  @override
  String get onbSummaryNone => 'کوئی نہیں';

  @override
  String onbPerDay(String amount) {
    return 'روزانہ $amount';
  }

  @override
  String get onbGoToday => 'آج کی دہرائی کھولیں';

  @override
  String get onbNothingSelected =>
      'کم از کم ایک پارہ منتخب کریں، یا یہ مرحلہ چھوڑ دیں۔';

  @override
  String todayTiers(String recent, String older) {
    return 'سبقي: $recent · منزل: $older';
  }

  @override
  String todaySession(String pages) {
    return 'دہرائی کے لیے $pages';
  }

  @override
  String todayAbout(String minutes) {
    return 'تقریباً $minutes';
  }

  @override
  String get todayStart => 'آج کی دہرائی شروع کریں';

  @override
  String get todayContinue => 'دہرائی جاری رکھیں';

  @override
  String get todayDoneTitle => 'آج کی دہرائی مکمل ہو گئی';

  @override
  String get todayDoneBlessing => 'اللہ آپ کے حفظ میں برکت دے۔';

  @override
  String get todayExtra => 'اضافی دہرائی';

  @override
  String get todayEmptyTitle => 'پہلے اپنا حفظ منتخب کریں';

  @override
  String get todayEmptyBody => 'ہم آپ کے حفظ سے روزانہ کی دہرائی بناتے ہیں۔';

  @override
  String get todayEmptyAction => 'اپنا حفظ منتخب کریں';

  @override
  String get todayNewTitle => 'نیا سبق';

  @override
  String todayNewDetail(String lines, String page) {
    return 'صفحہ $page سے $lines';
  }

  @override
  String get todayOpenNew => 'کھولیں';

  @override
  String get statStreak => 'مسلسل دن';

  @override
  String get statMemorized => 'حفظ شدہ صفحات';

  @override
  String todayBacklog(String days) {
    return 'دہرائی زیادہ جمع ہو گئی ہے، اس لیے ہم نے اسے $days میں بانٹ دیا ہے۔';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'صفحہ $x از $n';
  }

  @override
  String get sessionNextPage => 'اگلا صفحہ';

  @override
  String get sessionFinish => 'ختم کریں';

  @override
  String get sessionFinishedTitle => 'ماشاء اللہ';

  @override
  String sessionFinishedBody(String pages) {
    return 'آج آپ نے $pages دہرائے۔';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n آیات',
      one: 'ایک آیت',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return 'دہرائی کے لیے $pages اور $ayahs';
  }

  @override
  String get statRetention => 'یادداشت';

  @override
  String sessionItemOf(String x, String n) {
    return '$x از $n';
  }

  @override
  String get sessionRecent => 'اس ہفتے یاد کیا';

  @override
  String get sessionOlder => 'منزل';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'اليوم $review صفحات مراجعة مقابل $fresh صفحة جديدة. الإيقاع المعتاد نحو $ratio صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.';
  }

  @override
  String get sessionRate => 'اس صفحے کا جائزہ دیں';

  @override
  String get sessionRateAyah => 'اس آیت کا جائزہ دیں';

  @override
  String get mistakeSheetTitle => 'غلطی کی قسم';

  @override
  String get mistakeSheetBody => 'بتائیں اس لفظ میں کیا ہوا۔';

  @override
  String get mistakeForgot => 'بھول گئے';

  @override
  String get mistakeMutashabih => 'متشابہ آیت سے گڈمڈ';

  @override
  String get mistakeHesitation => 'اٹکنا';

  @override
  String get mistakePronunciation => 'اعراب یا تلفظ';

  @override
  String get mistakeAdded => 'اضافی لفظ';

  @override
  String get mistakeMarked => 'غلطی';

  @override
  String mistakesCleared(String mistakes) {
    return 'تین صاف دہرائیوں کے بعد $mistakes ختم ہو گئیں۔';
  }

  @override
  String get modeRead => 'پڑھیں';

  @override
  String get modeHide => 'چھپائیں';

  @override
  String get modeFirstLetter => 'پہلا حرف';

  @override
  String get modeWordByWord => 'لفظ بہ لفظ';

  @override
  String get modeNextAyah => 'اگلی آیت';

  @override
  String get modeFillGap => 'خالی جگہ پُر کریں';

  @override
  String get modeAyahEnding => 'آیت کا اختتام';

  @override
  String get hideByLine => 'سطر بہ سطر';

  @override
  String get hideByAyah => 'آیت بہ آیت';

  @override
  String get recallReveal => 'ظاہر کریں';

  @override
  String get recallRevealHint =>
      'ظاہر کرنے کے لیے نیچے کھینچیں، یا چھپے حصے کو چھوئیں۔';

  @override
  String get sessionDonePage => 'صفحہ مکمل';

  @override
  String get resultHints => 'اشارے';

  @override
  String get resultClean => 'کوئی غلطی نہیں';

  @override
  String get resultAccuracy => 'درستی';

  @override
  String get setRecallMode => 'دہرائی کا انداز';

  @override
  String get setGapRatio => '“خالی جگہ پُر کریں” میں خالی جگہیں';

  @override
  String get setShowMistakes => 'مصحف میں میری غلطیاں دکھائیں';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n گروہ',
      one: 'ایک گروہ',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'متشابہ آیات';

  @override
  String get mutWhereTitle => 'یہ آیت کہاں کی ہے؟';

  @override
  String get mutCompleteTitle => 'اسے اس مقام کے مطابق مکمل کریں';

  @override
  String get mutDifferenceTitle => 'ان میں کیا فرق ہے؟';

  @override
  String get mutDifferenceBody =>
      'فرق یاد کریں، پھر انہیں ظاہر کر کے جائزہ دیں۔';

  @override
  String get mutRevealDiff => 'فرق ظاہر کریں';

  @override
  String get mutCorrect => 'درست، یہی مقام ہے۔';

  @override
  String mutWrong(String place) {
    return 'یہ آیت $place کی ہے';
  }

  @override
  String get mutNext => 'اگلا';

  @override
  String get mutPracticeGroup => 'ان آیات کی مشق کریں';

  @override
  String mutHubSub(String groups) {
    return 'آپ کے حفظ میں $groups';
  }

  @override
  String mutHubDue(String groups) {
    return 'آج مشق کے لیے $groups';
  }

  @override
  String get mutHubStart => 'مشق شروع کریں';

  @override
  String get mutHubEmpty =>
      'آپ کے حفظ میں ابھی کوئی متشابہ آیات نہیں۔ اپنا حفظ شامل کریں تاکہ یہاں نظر آئیں۔';

  @override
  String get mutHubByJuz => 'پارے کے لحاظ سے';

  @override
  String get mutMarkerLabel =>
      'اس آیت کی متشابہ آیات ہیں؛ دیکھنے کے لیے چھوئیں';

  @override
  String get reminderTitle => 'آج کی دہرائی';

  @override
  String reminderBody(String pages, String minutes) {
    return 'آج $pages، تقریباً $minutes۔';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'چند آیات کی مختصر دہرائی، تقریباً $minutes۔';
  }

  @override
  String get reminderChannel => 'دہرائی کی یاد دہانی';

  @override
  String get reminderChannelDescription =>
      'آپ کے منتخب وقت پر ایک خاموش یاد دہانی، صرف جب دہرائی باقی ہو۔';

  @override
  String get setReminder => 'روزانہ یاد دہانی';

  @override
  String get setReminderOff => 'بند';

  @override
  String get setReminderBody =>
      'ہم صرف اسی دن اس وقت یاد دلائیں گے جب دہرائی باقی ہو۔ آپ کے فون سے کچھ باہر نہیں جاتا۔';

  @override
  String get setReminderOn => 'آن کریں';

  @override
  String get setReminderStop => 'بند کریں';

  @override
  String get setReminderTime => 'وقت تبدیل کریں';

  @override
  String get setReviewOrder => 'ترتيب المراجعة';

  @override
  String get setReviewOrderHelp =>
      'كيف تُرتَّب الصفحات المستحقة في تبويب اليوم.';

  @override
  String get orderWeakest => 'الأضعف أولًا';

  @override
  String get orderHardest => 'الأصعب أولًا';

  @override
  String get orderEasiest => 'الأسهل أولًا';

  @override
  String get progressDayQualityTitle => 'جودة كل يوم هذا الشهر';

  @override
  String get dayQualityExcellent => 'ممتاز';

  @override
  String get dayQualityGood => 'جيد';

  @override
  String get dayQualityFair => 'مقبول';

  @override
  String get dayQualityNeedsWork => 'يحتاج تمرينًا';

  @override
  String get progressCycleTitle => 'الدورات';

  @override
  String get progressCycleHistory => 'تاريخ الدورات المكتملة';

  @override
  String progressCycleStatus(String completed, String percent) {
    return 'أكملت $completed دورة · الدورة الحالية $percent';
  }

  @override
  String get progressAchievements => 'الإنجازات';

  @override
  String get achFirstPage => 'أول صفحة';

  @override
  String get achTenPages => '١٠ صفحات';

  @override
  String get achFiftyPages => '٥٠ صفحة';

  @override
  String get achHundredPages => '١٠٠ صفحة';

  @override
  String get achWeek => 'سلسلة ٧ أيام';

  @override
  String get achMonth => 'سلسلة ٣٠ يومًا';

  @override
  String get achFirstCycle => 'أول دورة كاملة';

  @override
  String get moreListen => 'الترديد من القارئ';

  @override
  String get moreListenSub => 'اسمع الآية وكررها، ثم ردّدها من الذاكرة';

  @override
  String get audioListenTitle => 'الترديد من القارئ';

  @override
  String get listenIntro =>
      'استورد ملفات القارئ (ملف مضغوط فيه ملف لكل آية)، واختر المقطع، ثم استمع وردّد.';

  @override
  String get listenNoAudio =>
      'لا توجد ملفات قارئ بعد. استورد ملف ZIP فيه ملفات الآيات (مثل 002255.mp3).';

  @override
  String get listenImport => 'استورد ملف القارئ';

  @override
  String get listenReciter => 'القارئ';

  @override
  String get listenFrom => 'من الآية';

  @override
  String get listenTo => 'إلى الآية';

  @override
  String get listenEach => 'كل آية تتكرر';

  @override
  String get listenRange => 'المقطع كله يتكرر';

  @override
  String listenNow(String ayah) {
    return 'الآن: الآية $ayah';
  }

  @override
  String listenRecite(String ayah) {
    return 'ردّد الآية $ayah من الذاكرة';
  }

  @override
  String get listenMissing =>
      'بعض الآيات في المقطع غير موجودة في ملفات هذا القارئ.';

  @override
  String get listenPlay => 'ابدأ';

  @override
  String get listenStop => 'أوقف';

  @override
  String get tourWelcomeTitle => 'خوش آمدید';

  @override
  String get tourWelcomeBody =>
      'یہ ایپ کے اہم حصوں کا مختصر دورہ ہے۔ ہر قدم آپ کو جگہ دکھائے گا، پھر آپ خود آگے بڑھیں گے۔';

  @override
  String get tourTodayTitle => 'آج';

  @override
  String get tourTodayBody =>
      'آپ کا آج کا منصوبہ: نیا حفظ اور دہرائی۔ روزانہ یہ اسکرین کھولیں تاکہ معلوم ہو کیا کرنا ہے۔';

  @override
  String get tourMushafTitle => 'مصحف';

  @override
  String get tourMushafBody =>
      'یہ مصحف ہے۔ اسے کھولنے کے لیے مصحف والا ٹیب دبائیں۔';

  @override
  String get tourMistakeTitle => 'غلطیاں درج کریں';

  @override
  String get tourMistakeBody =>
      'مصحف میں: کوئی لفظ دیر تک دبائیں تو غلطی درج ہوگی، اور کوئی آیت دیر تک دبائیں تو اسے سنیں یا اس کا مطلب دیکھیں۔';

  @override
  String get tourProgressTitle => 'پیش رفت';

  @override
  String get tourProgressBody =>
      'یہاں اپنی پیش رفت دیکھیں: دن، اعداد و شمار اور کامیابیاں۔ کھولنے کے لیے ٹیب دبائیں۔';

  @override
  String get tourMoreTitle => 'مزید';

  @override
  String get tourMoreBody =>
      'یہاں: سنیں اور دہرائیں، کھیل، ملتی جلتی آیات اور ترتیبات۔ کھولنے کے لیے ٹیب دبائیں۔';

  @override
  String get tourFinishTitle => 'تیار ہیں';

  @override
  String get tourFinishBody =>
      'مزید ← ترتیبات سے یہ دورہ دوبارہ دیکھ سکتے ہیں۔ کامیابی کی دعا۔';

  @override
  String get tourTapHint => 'نمایاں جگہ دبائیں';

  @override
  String get tourNext => 'آگے';

  @override
  String get tourFinish => 'ہو گیا';

  @override
  String get tourSkip => 'چھوڑیں';

  @override
  String get settingsTour => 'ایپ کا دورہ';

  @override
  String get settingsTourSub => 'دورہ دوبارہ دکھائیں';

  @override
  String get mushafListenAyah => 'استمع';

  @override
  String get listenCredit =>
      'القارئ: سعد الغامدي (ملكية عامة حسب مصدر الملفات). التوقيت: Qur\'anic Universal Audio، رخصة CC BY 4.0.';

  @override
  String get listenImportEmpty => 'لم أجد ملفات آيات في الملف المختار.';

  @override
  String get listenBundledName => 'سعد الغامدي (مع التطبيق)';

  @override
  String get mistakeLogTitle => 'أخطاؤك في هذه المجموعة';

  @override
  String get mistakeWordLabel => 'الكلمة الخاطئة';

  @override
  String get mistakeWordNone => 'لم أحدّد كلمة';

  @override
  String get mistakeGroupNote => 'ملاحظة على هذه المجموعة';

  @override
  String get mistakeLogEmpty => 'لم تسجّل أخطاء هنا بعد.';

  @override
  String get mistakeLogAction => 'سجّل خطأً في هذه الآية';

  @override
  String get mistakeRepeatTitle => 'آيات تكررت فيها أخطاؤك';

  @override
  String mistakeRepeatItem(String ref, String count) {
    return '$ref · $count أخطاء';
  }

  @override
  String mistakeLogAyah(String number) {
    return 'الآية $number';
  }

  @override
  String get setReminderSlot1 => 'الوقت الأول';

  @override
  String get setReminderSlot2 => 'الوقت الثاني';

  @override
  String get setReminderAdd => 'أضف وقتًا ثانيًا';

  @override
  String get setReminderRemove => 'احذف الوقت الثاني';

  @override
  String get setReminderAdvice => 'المقترح: بعد صلاة الفجر أو بعد المغرب.';

  @override
  String get setReminderDenied =>
      'اطلاعات کی اجازت نہیں ہے۔ آپ فون کی ترتیبات میں اجازت دے سکتے ہیں۔';

  @override
  String get progressDailyTitle => 'پچھلے 30 دن';

  @override
  String progressDailyCaption(String pages) {
    return 'روزانہ تقریباً $pages';
  }

  @override
  String get progressMistakesTitle => 'ہفتہ وار غلطیاں';

  @override
  String progressMistakesCaption(String mistakes) {
    return 'پچھلے 8 ہفتوں میں $mistakes';
  }

  @override
  String get progressTopTitle => 'سب سے زیادہ غلطی والی آیات';

  @override
  String get progressTopEmpty => 'ابھی کوئی غلطی درج نہیں ہوئی۔';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'یہ صفحہ کیسا رہا؟';

  @override
  String get rateAyahPrompt => 'یہ آیت کیسی رہی؟';

  @override
  String get rateAgain => 'غلطی ہوئی';

  @override
  String get rateHard => 'اشارہ چاہیے تھا';

  @override
  String get rateGood => 'پختہ';

  @override
  String get rateEasy => 'آسان';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دن بعد',
      one: 'کل',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'آپ نے اس صفحے پر $mistakes لگائیں، اس لیے سب سے اونچا جائزہ «$rating» ہے۔';
  }

  @override
  String get rateNoMistakes =>
      'غلطی لگانے کے لیے جائزے سے پہلے لفظ کو دیر تک دبائیں۔';

  @override
  String get weakAyahEyebrow => 'مضبوط کرنے والی آیت';

  @override
  String get weakAyahBody => 'اسے زبانی پڑھیں، پھر ظاہر کر کے جائزہ دیں۔';

  @override
  String get weakAyahReveal => 'آیت ظاہر کریں';

  @override
  String get newDoneAction => 'میں نے آج کا سبق یاد کر لیا';

  @override
  String get newDoneToday => 'آج کا سبق مکمل';

  @override
  String newPageDone(String page) {
    return 'صفحہ $page مکمل ہو گیا۔ اس ہفتے روزانہ اس کی دہرائی ہو گی۔';
  }

  @override
  String get progressTitle => 'پیش رفت';

  @override
  String get progressJuzTitle => 'پارے';

  @override
  String get progressLegendNone => 'حفظ نہیں';

  @override
  String get progressLegendWeak => 'دہرائی چاہیے';

  @override
  String get progressLegendStrong => 'پختہ';

  @override
  String get progressMemorized => 'حفظ شدہ';

  @override
  String get progressReviewedTotal => 'دہرائے گئے صفحات';

  @override
  String get progressEmpty =>
      'پہلی دہرائی کے بعد آپ کی پیش رفت یہاں نظر آئے گی۔';

  @override
  String progressJuzMemorized(String n) {
    return 'پارہ $n، حفظ شدہ';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return 'پارہ $n، حفظ نہیں';
  }

  @override
  String get moreTitle => 'مزید';

  @override
  String get moreSectionStudy => 'مطالعہ';

  @override
  String get moreSectionApp => 'ایپ';

  @override
  String get moreMutashabihat => 'متشابہ آیات';

  @override
  String get moreMutashabihatSub => 'ہر پارے کی متشابہ آیات';

  @override
  String get moreMarked => 'نشان زدہ آیات';

  @override
  String get moreMarkedSub => 'وہ مقامات جن پر آپ نے دہرائی کا نشان لگایا';

  @override
  String get moreBookmarks => 'بُک مارکس';

  @override
  String get moreQuiz => 'مختصر کوئز';

  @override
  String get moreQuizSub => 'اگلی آیت اور آیات کے اختتام';

  @override
  String get moreSearch => 'قرآن میں تلاش کریں';

  @override
  String get moreSettings => 'ترتیبات';

  @override
  String get moreAbout => 'تعارف';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get setSectionAppearance => 'ظاہری شکل';

  @override
  String get setSectionMushaf => 'مصحف';

  @override
  String get setSectionReview => 'دہرائی';

  @override
  String get setSectionComfort => 'سہولت';

  @override
  String get setSectionData => 'ڈیٹا';

  @override
  String get setSectionAbout => 'تعارف';

  @override
  String get setTheme => 'تھیم';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get setReadingTheme => 'مصحف کے صفحے کا رنگ';

  @override
  String get readingAuto => 'ایپ کی طرح';

  @override
  String get readingPaper => 'کاغذ';

  @override
  String get readingSepia => 'سیپیا';

  @override
  String get readingNight => 'رات';

  @override
  String get setMushafLayout => 'مصحف کی ترتیب';

  @override
  String get mushafUthmani15 => 'مدنی، 15 سطری';

  @override
  String get mushafIndopak16 => 'انڈو پاک، 16 سطری';

  @override
  String get mushafIndopak15 => 'انڈو پاک، 15 سطری';

  @override
  String get mushafIndopak13 => 'انڈو پاک، 13 سطری';

  @override
  String get setReflow => 'متن کو بہاؤ میں دکھائیں';

  @override
  String get setReflowSub =>
      'صفحے کی مقررہ ترتیب کے بغیر بڑا متن ممکن بناتا ہے۔';

  @override
  String get setFontSize => 'حرف کا سائز';

  @override
  String get setFontSizeSub =>
      'سائز بدلنے کے لیے \'متن کو بہاؤ میں دکھائیں\' آن کریں۔';

  @override
  String get setPageTransition => 'صفحہ پلٹنا';

  @override
  String get transitionSlide => 'سرکانا';

  @override
  String get transitionTurn => 'صفحہ پلٹنا';

  @override
  String get setDailyTime => 'روزانہ دہرائی کا وقت';

  @override
  String get setRetention => 'یادداشت کا ہدف';

  @override
  String get setRetentionHelp =>
      'اونچا ہدف یعنی زیادہ دہرائی اور کم بھولنا۔ زیادہ تر لوگوں کے لیے 90% مناسب ہے۔';

  @override
  String get setMemorized => 'میرا حفظ';

  @override
  String get setNewMemorization => 'نیا سبق';

  @override
  String get setTapTranslation => 'دیر تک دبانے پر ترجمہ دکھائیں';

  @override
  String get setTapTranslationSub =>
      'بند ہونے پر دیر تک دبانا لفظ پر دہرائی کا نشان لگاتا ہے۔';

  @override
  String get setColorMutashabihat => 'متشابہ آیات کو رنگ دیں';

  @override
  String get setTranslation => 'ترجمہ';

  @override
  String get setTranslationDefault => 'محمد جوناگڑھی (اردو)';

  @override
  String get setHaptics => 'ارتعاش';

  @override
  String get setReduceMotion => 'حرکت کم کریں';

  @override
  String get setLanguage => 'زبان';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'بیک اپ بنائیں';

  @override
  String get setBackupSub => 'اپنے ڈیٹا کی ایک نقل فائل میں محفوظ کریں۔';

  @override
  String get setBackupDone => 'بیک اپ محفوظ ہو گیا';

  @override
  String get setRestore => 'بیک اپ بحال کریں';

  @override
  String get setRestoreSub => 'بیک اپ فائل سے اپنا ڈیٹا واپس لائیں۔';

  @override
  String setRestoreDone(String file) {
    return '$file سے بحال کیا گیا';
  }

  @override
  String get setRestorePick => 'بیک اپ فائل منتخب کریں';

  @override
  String get setRestoreConfirmTitle => 'یہ بیک اپ بحال کریں؟';

  @override
  String get setRestoreConfirmBody =>
      'یہ فائل اس فون کے ڈیٹا کی جگہ لے لے گی: حفظ شدہ صفحات، دہرائیاں، غلطیاں اور ترتیبات۔';

  @override
  String get setRestoreConfirm => 'بحال کریں';

  @override
  String get setRestoreTooNew =>
      'یہ بیک اپ ایپ کے نئے ورژن کا ہے۔ ایپ اپ ڈیٹ کریں، پھر دوبارہ کوشش کریں۔';

  @override
  String get setRestoreUnknown => 'یہ فائل اس ایپ کا بیک اپ نہیں ہے۔';

  @override
  String get setRestoreProfile =>
      'یہ ایک طالب علم کی فائل ہے۔ اسے حلقے سے کھولیں۔';

  @override
  String get setVersion => 'ورژن';

  @override
  String get setLicenses => 'لائسنس اور شکریہ';

  @override
  String get setLicensesSub => 'استعمال شدہ فونٹس، ڈیٹا اور لائبریریاں';

  @override
  String get setSourceCode => 'سورس کوڈ';

  @override
  String get setPrivacy => 'رازداری';

  @override
  String get setPrivacyBody =>
      'یہ ایپ کبھی انٹرنیٹ سے نہیں جڑتی۔ آپ کا سارا ڈیٹا آپ کے فون پر ہی رہتا ہے۔';

  @override
  String get trTitle => 'ترجمہ تبدیل کریں';

  @override
  String get trBody =>
      'آپ نیچے \'لوڈ کریں\' بٹن سے تنزیل کی \'Text\' فارمیٹ والی ترجمہ فائل لوڈ کر سکتے ہیں۔';

  @override
  String get trRestoreDefault => 'پہلے والا بحال کریں';

  @override
  String get trRestored => 'پہلے والا ترجمہ بحال ہو گیا';

  @override
  String get trLoad => 'لوڈ کریں…';

  @override
  String get trPick => 'ترجمہ فائل منتخب کریں';

  @override
  String get trInvalid => 'ترجمہ فائل درست نہیں';

  @override
  String get trLoaded => 'ترجمہ لوڈ ہو گیا';

  @override
  String get readerIndex => 'فہرست';

  @override
  String get readerNextPage => 'اگلا صفحہ';

  @override
  String get readerPrevPage => 'پچھلا صفحہ';

  @override
  String get readerBookmark => 'اس صفحے کو بُک مارک کریں';

  @override
  String get readerFontSmaller => 'چھوٹا متن';

  @override
  String get readerFontLarger => 'بڑا متن';

  @override
  String get readerFontReset => 'پہلے والا سائز';

  @override
  String readerPage(String n) {
    return 'صفحہ $n';
  }

  @override
  String get tocJuz => 'پارے';

  @override
  String get tocSurah => 'سورتیں';

  @override
  String get tocAyah => 'آیت';

  @override
  String get tocGoToAyah => 'آیت پر جائیں';

  @override
  String juzN(String n) {
    return 'پارہ $n';
  }

  @override
  String paraN(String n) {
    return 'پارہ $n';
  }

  @override
  String get translation => 'ترجمہ';

  @override
  String get ruku => 'رکوع';

  @override
  String rukuInPara(String n) {
    return 'پارے کا رکوع: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'سورت کا رکوع: $n';
  }

  @override
  String get bookmarksTitle => 'بُک مارکس';

  @override
  String get bookmarksEmpty => 'ابھی کوئی بُک مارک نہیں';

  @override
  String get bookmarksEmptyHint =>
      'کسی صفحے پر واپس آنے کے لیے مصحف کی پٹی سے بُک مارک لگائیں۔';

  @override
  String surahLabel(String name) {
    return 'سورۃ $name';
  }

  @override
  String markedTitle(String juz) {
    return 'نشان زدہ آیات · $juz';
  }

  @override
  String get markedNext => 'اگلا پارہ';

  @override
  String get markedPrev => 'پچھلا پارہ';

  @override
  String get markedEmpty => 'اس پارے میں کوئی نشان زدہ آیت نہیں';

  @override
  String get mutTitle => 'متشابہ آیات';

  @override
  String mutForJuz(String juz) {
    return 'متشابہ آیات · $juz';
  }

  @override
  String get quizSelectTitle => 'کوئز کے لیے پارہ منتخب کریں';

  @override
  String get quizMode => 'کوئز کی قسم';

  @override
  String get quizModeNext => 'اگلی آیت';

  @override
  String get quizModeEnd => 'آیت کا اختتام';

  @override
  String get quizModeMix => 'ملا جلا';

  @override
  String get quizStart => 'کوئز شروع کریں';

  @override
  String get searchTitle => 'قرآن میں تلاش کریں';

  @override
  String get searchHint => 'کوئی لفظ یا جملہ لکھیں…';

  @override
  String get searchWholeWord => 'پورا لفظ';

  @override
  String get searchAction => 'تلاش کریں';

  @override
  String get searchNoResults => 'کوئی نتیجہ نہیں';

  @override
  String get a11yMore => 'مزید اختیارات';

  @override
  String get a11yIncrease => 'بڑھائیں';

  @override
  String get a11yDecrease => 'کم کریں';

  @override
  String get a11yDeleteSelected => 'منتخب حذف کریں';

  @override
  String get a11ySelectAll => 'سب منتخب کریں';

  @override
  String get a11yGoTo => 'وہاں جائیں';

  @override
  String get navHalaqa => 'حلقہ';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n طلبہ',
      one: 'ایک طالب علم',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'حلقہ';

  @override
  String get moreHalaqaSub =>
      'طلبہ کی نگرانی کرنے والے استاد کے لیے، یا اپنا ریکارڈ بھیجنے والے طالب علم کے لیے';

  @override
  String get setTeacherMode => 'استاد کا موڈ';

  @override
  String get setTeacherModeSub => 'نچلی پٹی میں پیش رفت کی جگہ حلقہ آ جاتا ہے';

  @override
  String get halaqaIntroBody =>
      'اس فون پر اپنے طلبہ کی نگرانی کریں: ہر ایک کے اپنے صفحات، دہرائیاں اور غلطیاں ہیں۔ ان کی تلاوت سنیں اور جہاں غلطی ہو نشان لگائیں؛ ان کی دہرائی خود بخود ترتیب پاتی ہے۔';

  @override
  String get halaqaTurnOn => 'استاد کا موڈ آن کریں';

  @override
  String get halaqaForStudents => 'اگر آپ طالب علم ہیں';

  @override
  String get halaqaSendMine => 'میرا ریکارڈ استاد کو بھیجیں';

  @override
  String get halaqaSendMineSub =>
      'ایک فائل جس میں آپ کے صفحات، دہرائیاں اور غلطیاں ہیں';

  @override
  String get halaqaImport => 'طالب علم کی فائل درآمد کریں';

  @override
  String get halaqaAddStudent => 'طالب علم شامل کریں';

  @override
  String get halaqaEmptyTitle => 'ابھی کوئی طالب علم نہیں';

  @override
  String get halaqaEmptyBody =>
      'کسی طالب علم کو شامل کریں تاکہ اس کے حفظ اور دہرائی کی نگرانی کر سکیں، یا اس کی بھیجی ہوئی فائل درآمد کریں۔';

  @override
  String get halaqaMe => 'میری پیش رفت';

  @override
  String get halaqaPeer => 'ایک دوسرے کو سنانا';

  @override
  String get halaqaPeerSub => 'ایک فون پر دو افراد باری باری';

  @override
  String get halaqaArchived => 'محفوظ شدہ طلبہ';

  @override
  String get halaqaStudents => 'طلبہ';

  @override
  String get halaqaTools => 'ٹولز';

  @override
  String studentDue(String pages, String minutes) {
    return 'آج $pages، تقریباً $minutes';
  }

  @override
  String get studentNothingDue => 'آج کوئی دہرائی نہیں';

  @override
  String get studentDoneToday => 'آج کی دہرائی مکمل ہو گئی';

  @override
  String get studentNoPages => 'حفظ شدہ صفحات ابھی مقرر نہیں';

  @override
  String get studentNameTitle => 'طالب علم کا نام';

  @override
  String get studentNameHint => 'نام';

  @override
  String get studentUnnamed => 'بے نام طالب علم';

  @override
  String get studentListen => 'اس کی تلاوت سنیں';

  @override
  String get studentSetPages => 'اس کے حفظ شدہ صفحات مقرر کریں';

  @override
  String get studentMemorized => 'حفظ شدہ صفحات';

  @override
  String get studentNote => 'استاد کا نوٹ';

  @override
  String get studentNoteSub => 'ہفتہ وار رپورٹ میں دکھایا جاتا ہے';

  @override
  String get studentNoteEmpty => 'کوئی نوٹ نہیں';

  @override
  String get studentReport => 'ہفتہ وار رپورٹ';

  @override
  String get studentShare => 'طالب علم کی فائل بھیجیں';

  @override
  String get studentShareSub => 'واٹس ایپ، ٹیلی گرام یا بلوٹوتھ سے';

  @override
  String get studentRename => 'نام بدلیں';

  @override
  String get studentArchive => 'طالب علم کو محفوظ کریں';

  @override
  String studentArchiveTitle(String name) {
    return '$name کو محفوظ کریں؟';
  }

  @override
  String get studentArchiveBody =>
      'وہ فہرست سے ہٹ جائے گا؛ اس کا ڈیٹا محفوظ رہے گا اور آپ کبھی بھی اسے واپس لا سکتے ہیں۔';

  @override
  String get studentArchiveConfirm => 'محفوظ کریں';

  @override
  String get studentUnarchive => 'واپس لائیں';

  @override
  String get studentDelete => 'ہمیشہ کے لیے حذف کریں';

  @override
  String studentDeleteTitle(String name) {
    return '$name کو ہمیشہ کے لیے حذف کریں؟';
  }

  @override
  String get studentDeleteBody =>
      'اس کے صفحات، دہرائیاں اور غلطیاں اس فون سے ہٹا دی جائیں گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get studentDeleteConfirm => 'حذف کریں';

  @override
  String get importTitle => 'طالب علم کی فائل';

  @override
  String importNewBody(String name) {
    return 'یہ فائل “$name” کی ہے، جو ابھی اس فون پر نہیں۔';
  }

  @override
  String get importAsStudent => 'طالب علم کے طور پر شامل کریں';

  @override
  String get importIntoMe => 'میرے ریکارڈ میں ملا دیں';

  @override
  String importMergedStudent(String name) {
    return '$name کا ریکارڈ اپ ڈیٹ ہو گیا۔';
  }

  @override
  String get importMergedMe => 'آپ کا ریکارڈ اپ ڈیٹ ہو گیا۔';

  @override
  String importAdded(String name) {
    return '$name حلقے میں شامل ہو گیا۔';
  }

  @override
  String get importFullBackup => 'یہ مکمل بیک اپ ہے؛ اسے ترتیبات سے بحال کریں۔';

  @override
  String listenTitle(String name) {
    return '$name سنا رہا ہے';
  }

  @override
  String get listenHint =>
      'جو لفظ وہ بھول جائے اسے چھوئیں؛ غلطی کی قسم چننے کے لیے دیر تک دبائیں۔';

  @override
  String get peerBody =>
      'دو افراد منتخب کریں: ایک صفحہ سناتا ہے اور دوسرا سن کر غلطیوں پر نشان لگاتا ہے، پھر باری بدلتی ہے۔';

  @override
  String get peerFirst => 'پہلا';

  @override
  String get peerSecond => 'دوسرا';

  @override
  String get peerMe => 'میں';

  @override
  String get peerPages => 'ہر ایک کے صفحات';

  @override
  String get peerStart => 'شروع کریں';

  @override
  String peerNothing(String name) {
    return '$name کے ابھی کوئی حفظ شدہ صفحات نہیں۔';
  }

  @override
  String peerTurn(String name) {
    return 'اب سنا رہا ہے: $name';
  }

  @override
  String get peerTwoPeople => 'دو مختلف افراد منتخب کریں۔';

  @override
  String reportWeekRange(String from, String to) {
    return '$from تا $to';
  }

  @override
  String get reportPages => 'دہرائے گئے صفحات';

  @override
  String get reportMistakes => 'غلطیاں';

  @override
  String get reportTrend => 'آٹھ ہفتوں میں غلطیاں';

  @override
  String get reportWeak => 'توجہ طلب آیات';

  @override
  String get reportNoWeak => 'اس ہفتے کوئی مشکل آیت نہیں';

  @override
  String get reportShare => 'رپورٹ بھیجیں';

  @override
  String get shareFailed => 'شیئر کرنے کا مینو نہیں کھل سکا۔';

  @override
  String get halaqaReceive => 'استاد کی فائل کھولیں';

  @override
  String get halaqaReceiveSub =>
      'استاد نے جو درج کیا وہ آپ کے ریکارڈ میں ملا دیا جاتا ہے';

  @override
  String get modeFirstWord => 'پہلا لفظ';

  @override
  String get moreSurahTest => 'سورت کا امتحان';

  @override
  String get moreSurahTestSub => 'یاد کی ہوئی سورت سے بے ترتیب آیات';

  @override
  String get surahTestPick => 'سورت منتخب کریں';

  @override
  String get surahTestPickSub => 'آپ کی حفظ شدہ سورتوں میں سے';

  @override
  String get surahTestNone =>
      'ابھی کوئی سورت حفظ شدہ نہیں۔ ترتیبات میں اپنا حفظ مقرر کریں۔';

  @override
  String get surahTestCue => 'اشارہ';

  @override
  String get surahTestCueNone => 'صرف آیت نمبر';

  @override
  String get surahTestCueFirstWord => 'پہلا لفظ';

  @override
  String get surahTestCuePrevious => 'پچھلی آیت';

  @override
  String get surahTestCount => 'آیات کی تعداد';

  @override
  String get surahTestPart => 'الجزء من السورة';

  @override
  String get surahTestWhole => 'السورة كاملة';

  @override
  String get surahTestFirstHalf => 'النصف الأول';

  @override
  String get surahTestSecondHalf => 'النصف الثاني';

  @override
  String get surahTestStart => 'امتحان شروع کریں';

  @override
  String get surahTestRecite => 'آیت زبانی پڑھیں، پھر اسے ظاہر کریں۔';

  @override
  String get surahTestBefore => 'اس سے پہلے:';

  @override
  String get surahTestStartsWith => 'شروع ہوتی ہے:';

  @override
  String get surahTestReveal => 'آیت ظاہر کریں';

  @override
  String get surahTestHow => 'کیسا رہا؟';

  @override
  String get surahTestResultTitle => 'امتحان کا نتیجہ';

  @override
  String surahTestResultBody(String mastered, String total) {
    return 'آپ کو $total میں سے $mastered پختہ یاد تھیں۔';
  }

  @override
  String get surahTestWeakNote =>
      'جن آیات میں غلطی ہوئی وہ آپ کی دہرائی میں شامل کر دی گئیں۔';

  @override
  String get surahTestAllGood => 'دوبارہ کرنے کو کچھ نہیں، اللہ آپ کو برکت دے۔';

  @override
  String get tasmeeTitle => 'التسميع';

  @override
  String get tasmeeIntro =>
      'اختر السورة والمدى، ثم سمّع من حفظك. يكتشف المدقق الكلمات الصحيحة والناقصة والمبدّلة، ويعرض التقييم لكل آية. الصوت يبقى على هاتفك ولا يُحفظ ولا يُرسل.';

  @override
  String get tasmeeNotInstalledTitle => 'يلزم ملف النموذج أولًا';

  @override
  String get tasmeeNotInstalledBody =>
      'يُحمَّل النموذج من متجر Google Play مرة واحدة، عندما تضغط الزر. يتحقق التطبيق من بصمة الملف قبل استخدامه، والتطبيق نفسه لا يتصل بالإنترنت.';

  @override
  String get tasmeeDownloadModel => 'تحميل النموذج (132 ميغابايت)';

  @override
  String get randomRecitationButton => 'تلاوة عشوائية (سعد الغامدي)';

  @override
  String get randomRecitationTitle => 'تلاوة عشوائية';

  @override
  String get randomRecitationPlay => 'تشغيل';

  @override
  String get randomRecitationStop => 'إيقاف';

  @override
  String get randomRecitationNext => 'سورة أخرى';

  @override
  String get randomRecitationNoAudio =>
      'لم تُحمَّل التلاوة بعد. حمّلها من شاشة الاستماع، ثم ارجع هنا.';

  @override
  String get randomRecitationOpenListen => 'افتح شاشة الاستماع';

  @override
  String get listenDownloadAudio => 'تحميل تلاوة سعد الغامدي (162 ميغابايت)';

  @override
  String get tasmeeImportModel => 'اختيار ملف النموذج';

  @override
  String get tasmeeWrongFile => 'هذا ليس ملف النموذج الصحيح.';

  @override
  String get tasmeeHashMismatch =>
      'بصمة الملف لا تطابق النموذج المعتمد، ولم يُنسخ شيء.';

  @override
  String get tasmeeSurah => 'السورة';

  @override
  String get tasmeeAyah => 'الآية';

  @override
  String get tasmeeRecord => 'ابدأ التسميع';

  @override
  String get tasmeeStop => 'أنهِ التسميع';

  @override
  String get tasmeeListening => 'أستمع إليك…';

  @override
  String get tasmeeProcessing => 'جارٍ التحقق…';

  @override
  String get tasmeePermissionTitle => 'إذن الميكروفون';

  @override
  String get tasmeePermissionBody =>
      'نحتاج الميكروفون لسماع تلاوتك. يُعالج الصوت على هاتفك فقط، ولا يُرسل إلى أي مكان، ولا يُحفظ.';

  @override
  String get tasmeePermissionContinue => 'متابعة';

  @override
  String get tasmeePermissionDenied => 'لم يُمنح إذن الميكروفون.';

  @override
  String get tasmeeCancel => 'إلغاء';

  @override
  String get tasmeeClose => 'إغلاق';

  @override
  String get tasmeeEmptyTranscript => 'لم أسمع شيئًا، حاول مرة أخرى بصوت أوضح.';

  @override
  String get tasmeeFailed => 'تعذّر التحقق من التلاوة.';

  @override
  String get tasmeeModelLicence => 'رخصة النموذج';

  @override
  String get tasmeeResultTitle => 'النتيجة';

  @override
  String tasmeeAccuracy(String percent) {
    return 'دقة التلاوة $percent٪';
  }

  @override
  String get tasmeeCountCorrect => 'صحيحة';

  @override
  String get tasmeeCountMissing => 'ناقصة';

  @override
  String get tasmeeCountSubstituted => 'مبدّلة';

  @override
  String get tasmeeCountAdded => 'زائدة';

  @override
  String get tasmeeDisclaimer =>
      'المدقق مساعد ولا يغني عن المعلم. يعمل مع رواية حفص فقط.';

  @override
  String get tasmeeFrom => 'من الآية';

  @override
  String get tasmeeTo => 'إلى الآية';

  @override
  String get tasmeeHiddenNote =>
      'سمّع من حفظك. النص مخفي أثناء التسميع، والتقييم يظهر بعد أن تنهي.';

  @override
  String tasmeeLiveAlert(String ayah, String word) {
    return 'تنبيه: خطأ في الآية $ayah، الكلمة «$word»';
  }

  @override
  String get tasmeeEvaluationTitle => 'التقييم';

  @override
  String get tasmeeDoubtNote =>
      'الكلمات المميزة بـ«شك» لا تُحسب خطأ إلا إذا أكّدتها بالضغط عليها.';

  @override
  String tasmeeRepeatsNote(String count) {
    return 'كررت المقطع $count مرات متتالية، وتم فحص المرة الأولى فقط.';
  }

  @override
  String get tasmeeOpenAyah => 'افتح في المصحف';

  @override
  String tasmeeAyahHeader(String n) {
    return 'الآية $n';
  }

  @override
  String get tasmeeRestart => 'تسميع جديد';

  @override
  String get mistakeForgotHint => 'نسيت الكلمة. خط متصل تحتها.';

  @override
  String get mistakeMutashabihHint =>
      'قلتها من آية أخرى تشبهها. خط مزدوج تحتها.';

  @override
  String get mistakeHesitationHint =>
      'توقفت أو تلعثمت دون أن تنسى. خط متقطّع تحتها.';

  @override
  String get mistakePronunciationHint =>
      'نطقتها خطأ أو أخطأت في الحركات. خط منقّط تحتها.';

  @override
  String get mistakeAddedHint => 'قلت كلمة ليست في الآية. خط متموّج تحتها.';

  @override
  String get practiceSurah => 'السورة';

  @override
  String get practiceFrom => 'من الآية';

  @override
  String get practiceTo => 'إلى الآية';

  @override
  String get practicePickFirst => 'اختر سورة أولًا';

  @override
  String get practiceNote =>
      'اختبارات الصفحات تعرض الصفحات التي فيها هذه الآيات. اختبار السورة يسأل الآيات المحددة فقط.';

  @override
  String get moreGames => 'ميني جيم';

  @override
  String get moreGamesSub => 'ألعاب قصيرة تنشّط الذاكرة قبل الحفظ';

  @override
  String get gamesIntro =>
      'اختر سورة ثم لعبة. الآيات تظهر هنا للتنشيط فقط، وليست اختبارًا.';

  @override
  String get gamesMixed => 'خليط من الألعاب';

  @override
  String get gamesStart => 'ابدأ اللعب';

  @override
  String get gamesRoundsNote => 'خمس جولات في كل لعبة';

  @override
  String get gamesEmpty =>
      'هذه السورة قصيرة جدًا لهذه اللعبة. اختر سورة أطول أو لعبة أخرى.';

  @override
  String get gameReorderTitle => 'رتّب الكلمات';

  @override
  String get gameReorderSub => 'الكلمات مخلوطة، رتّبها كما في الآية';

  @override
  String get gameReorderHint =>
      'اضغط الكلمات بالترتيب. اضغط الكلمة في الأعلى لإرجاعها.';

  @override
  String get gameFillTitle => 'أكمل الفراغ';

  @override
  String get gameFillSub => 'كلمة ناقصة، اختر الصحيحة';

  @override
  String get gameNextTitle => 'الآية التالية';

  @override
  String get gameNextSub => 'اقرأ الآية، واختر الآية التي بعدها كاملة';

  @override
  String get gameLastNextTitle => 'الآية السابقة';

  @override
  String get gameLastNextSub => 'اقرأ الآية، واختر الآية التي جاءت قبلها كاملة';

  @override
  String get gameWhichTitle => 'رقم الآية';

  @override
  String get gameWhichSub => 'اقرأ بداية الآية، واختر رقمها';

  @override
  String get gameOpeningTitle => 'من هي الآية؟';

  @override
  String get gameOpeningSub => 'رقم الآية أمامك، اختر نصها الكامل';

  @override
  String get gamesCheck => 'تأكيد';

  @override
  String get gamesNextRound => 'الجولة التالية';

  @override
  String get gamesResultTitle => 'النتيجة';

  @override
  String get gamesCorrect => 'صحيح';

  @override
  String get gamesWrong => 'ليس هذا';

  @override
  String get gamesCorrectAnswer => 'الصحيح:';

  @override
  String get gamesPlayAgain => 'العب مرة أخرى';

  @override
  String get gamesDone => 'تم';

  @override
  String get gamesReset => 'امسح الترتيب';

  @override
  String get gamesQuestionFill => 'ما الكلمة الناقصة؟';

  @override
  String get gamesQuestionNext => 'ما بداية الآية التالية؟';

  @override
  String get gamesQuestionLastNext => 'ما الآية التي قبل هذه؟';

  @override
  String get gamesQuestionWhich => 'ما رقم هذه الآية؟';

  @override
  String get gamesQuestionOpening => 'أي نص هذه الآية؟';

  @override
  String get gamesQuestionReorder => 'رتّب الكلمات';

  @override
  String get gamesPoints => 'النقاط';

  @override
  String get gamesBestStreak => 'أطول سلسلة صحيحة';

  @override
  String get onbNoneYet => 'لم أحفظ شيئًا بعد';

  @override
  String get onbReadyEmptyTitle => 'حفظك يبدأ من هنا';

  @override
  String get onbReadyEmptyBody =>
      'اختر أول جزء تحفظه من تبويب اليوم. إلى أن تفعل، لا توجد مراجعة مستحقة.';

  @override
  String get onbByPage => 'بالصفحة';

  @override
  String get onbStartTitle => 'ماذا تريد أن تحفظ أولًا؟';

  @override
  String get onbStartBody =>
      'اختر السورة التي تبدأ بها. نضيف لك حفظًا جديدًا قصيرًا كل يوم، ثم مراجعة له.';

  @override
  String get onbStartAction => 'حدّد أين تبدأ';

  @override
  String get todayConfirmDoneTitle => 'هل حفظت ورد اليوم؟';

  @override
  String get todayConfirmDoneBody => 'تبدأ مراجعتها غدًا.';

  @override
  String get todayConfirmYes => 'نعم، حفظتها';

  @override
  String get todayConfirmNot => 'ليس بعد';

  @override
  String get todayNoReviewTitle => 'لا مراجعة بعد';

  @override
  String get todayNoReviewBody => 'تبدأ المراجعة بعد أن تحفظ ورد اليوم أدناه.';

  @override
  String get todayNoReviewDoneBody => 'حُفظ ورد اليوم. تبدأ المراجعة غدًا.';

  @override
  String get moreTasmeeSub => 'سمّع من حفظك واحصل على تقييم لكل آية';

  @override
  String get onbNewWhereStart => 'من أين تبدأ؟';

  @override
  String get onbReadyStartBody =>
      'ورد اليوم ينتظرك في تبويب اليوم. تبدأ المراجعة بعد أول حفظ.';

  @override
  String get onbStartMemorizing => 'ابدأ الحفظ';

  @override
  String get onbGoTodayTab => 'افتح تبويب اليوم';

  @override
  String get tourTodayPlanTitle => 'نیا حفظ';

  @override
  String get tourTodayPlanBody =>
      'پہلا کارڈ آج کا نیا حفظ ہے۔ آیات دیکھنے کے لیے دبائیں۔ حفظ کے بعد \"میں نے حفظ کر لیا\" دبائیں تاکہ درج ہو جائے۔';

  @override
  String get tourTodayReviewTitle => 'دہرائی';

  @override
  String get tourTodayReviewBody =>
      'اس کے نیچے دہرائی ترجیح کے مطابق ترتیب سے ہے۔ ترتیب ترتیبات میں بدلیں: سب سے کمزور پہلے، سب سے مشکل، یا سب سے آسان۔ ہر صفحے کے بعد خود کو درجہ دیں۔';

  @override
  String get tourMushafToolsTitle => 'مصحف کے اوزار';

  @override
  String get tourMushafToolsBody =>
      'مصحف کے اوپر: تلاش، متن کا سائز، نشانات اور فہرست۔ صفحے کی شکل ترتیبات میں بدلیں۔';

  @override
  String get tourProgressDetailsTitle => 'پیش رفت کی تفصیل';

  @override
  String get tourProgressDetailsBody =>
      'کیلنڈر ہر دن کو نشست کے معیار کے مطابق رنگ دیتا ہے۔ دور اور کامیابیاں نیچے ہیں۔ جتنا زیادہ دہرائیں گے، اتنی زیادہ ترقی ہوگی۔';

  @override
  String get tourMoreStudyTitle => 'مطالعے کے اوزار';

  @override
  String get tourMoreStudyBody =>
      'یہاں: حلقہ (استاد کے لیے یا اپنا ریکارڈ بھیجنے کے لیے)، تلاوت کی جانچ، سنیں اور دہرائیں، کھیل، ملتی جلتی آیات، نشان زدہ آیات، نشانات اور فوری کوئز۔';

  @override
  String get tourMoreSettingsTitle => 'ترتیبات';

  @override
  String get tourMoreSettingsBody =>
      'ترتیبات میں بدلیں: ظاہری شکل اور زبان، مصحف کی ترتیب، روزانہ دہرائی کا وقت، یاددہانی، اور ڈیٹا کا بیک اپ۔ یہ دورہ یہاں سے دوبارہ دیکھ سکتے ہیں۔';

  @override
  String get tourTapSettingsTitle => 'ترتیبات';

  @override
  String get tourTapSettingsBody =>
      'ترتیبات کھولنے کے لیے دبائیں۔ یہاں آپ ہر چیز بدل سکتے ہیں۔';

  @override
  String get tourSettingsTranslationTitle => 'ترجمہ اور تفسیر';

  @override
  String get tourSettingsTranslationBody =>
      'ترجمہ دبائیں اور آیت کا مطلب اپنی زبان میں چنیں۔ یہ مصحف میں کسی آیت کو دیر تک دبانے پر ظاہر ہوتا ہے۔';

  @override
  String get tourSettingsTeacherTitle => 'استاد کا موڈ';

  @override
  String get tourSettingsTeacherBody =>
      'اگر آپ استاد ہیں تو استاد کا موڈ آن کریں: حلقہ، پیش رفت کی جگہ لیتا ہے، اور آپ طلبہ کی نگرانی کر کے ان کی تلاوت کو درجہ دے سکتے ہیں۔';
}
