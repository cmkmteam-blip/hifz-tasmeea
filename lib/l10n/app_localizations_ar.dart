// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'الحفظ والتسميع الذكي';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get done => 'تم';

  @override
  String get start => 'ابدأ';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get change => 'تغيير';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'نُسخ';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get errorGeneric => 'تعذّر إكمال ذلك. حاول مرة أخرى.';

  @override
  String errorWithDetail(String detail) {
    return 'تعذّر إكمال ذلك: $detail';
  }

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get navToday => 'اليوم';

  @override
  String get navMushaf => 'المصحف';

  @override
  String get navProgress => 'التقدّم';

  @override
  String get navMore => 'المزيد';

  @override
  String get hijriMonth1 => 'محرّم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربيع الأول';

  @override
  String get hijriMonth4 => 'ربيع الآخر';

  @override
  String get hijriMonth5 => 'جمادى الأولى';

  @override
  String get hijriMonth6 => 'جمادى الآخرة';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوّال';

  @override
  String get hijriMonth11 => 'ذو القعدة';

  @override
  String get hijriMonth12 => 'ذو الحجة';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year هـ';
  }

  @override
  String get greetMorning => 'صباح الخير';

  @override
  String get greetAfternoon => 'طاب يومك';

  @override
  String get greetEvening => 'مساء الخير';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n صفحة',
      many: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n جزءًا',
      many: '$n جزءًا',
      few: '$n أجزاء',
      two: 'جزآن',
      one: 'جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سورة',
      many: '$n سورة',
      few: '$n سور',
      two: 'سورتان',
      one: 'سورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سطرًا',
      many: '$n سطرًا',
      few: '$n أسطر',
      two: 'سطران',
      one: 'سطر واحد',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يومًا',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n خطأً',
      many: '$n خطأً',
      few: '$n أخطاء',
      two: 'خطآن',
      one: 'خطأ واحد',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'الحفظ والتسميع';

  @override
  String get onbWelcomeBody =>
      'خطة يومية هادئة لحفظ جديد ومراجعة ما حفظت، وتسمع تلاوتك على هاتفك دون إنترنت.';

  @override
  String get onbMemorizedTitle => 'ماذا تحفظ من القرآن؟';

  @override
  String get onbMemorizedBody =>
      'اختر ما تحفظه، ويمكنك تعديله لاحقًا من الإعدادات.';

  @override
  String get onbByJuz => 'بالجزء';

  @override
  String get onbBySurah => 'بالسورة';

  @override
  String get onbAll => 'القرآن كاملًا';

  @override
  String get onbClear => 'إلغاء التحديد';

  @override
  String onbSelected(String amount) {
    return 'المحدَّد: $amount';
  }

  @override
  String get onbTimeTitle => 'كم دقيقة للمراجعة يوميًا؟';

  @override
  String get onbTimeBody => 'نوزّع المراجعة على هذا الوقت، ولا نطلب أكثر منه.';

  @override
  String onbMinutesShort(String n) {
    return '$n د';
  }

  @override
  String get onbNewTitle => 'هل تحفظ جديدًا هذه الأيام؟';

  @override
  String get onbNewBody =>
      'أخبرنا أين وصلت وكم تحفظ في اليوم، فنضيف له مراجعة قريبة.';

  @override
  String get onbNewNo => 'لا، أراجع فقط';

  @override
  String get onbNewYes => 'نعم، أحفظ جديدًا';

  @override
  String get onbNewWhere => 'أين وصلت؟';

  @override
  String get onbNewPerDay => 'كم تحفظ في اليوم؟';

  @override
  String get onbReadyTitle => 'مراجعة اليوم جاهزة';

  @override
  String get onbReadyBody => 'هذه خطتك، ويمكنك تعديلها في أي وقت.';

  @override
  String get onbSummaryMemorized => 'المحفوظ';

  @override
  String get onbSummaryTime => 'وقت المراجعة';

  @override
  String get onbSummaryNew => 'الحفظ الجديد';

  @override
  String get onbSummaryNone => 'لا يوجد';

  @override
  String onbPerDay(String amount) {
    return '$amount يوميًا';
  }

  @override
  String get onbGoToday => 'افتح مراجعة اليوم';

  @override
  String get onbNothingSelected =>
      'اختر جزءًا واحدًا على الأقل، أو تخطَّ هذه الخطوة.';

  @override
  String todayTiers(String recent, String older) {
    return 'سبقي: $recent · منزل: $older';
  }

  @override
  String todaySession(String pages) {
    return '$pages للمراجعة';
  }

  @override
  String todayAbout(String minutes) {
    return 'نحو $minutes';
  }

  @override
  String get todayStart => 'ابدأ مراجعة اليوم';

  @override
  String get todayContinue => 'تابع المراجعة';

  @override
  String get todayDoneTitle => 'أتممت مراجعة اليوم';

  @override
  String get todayDoneBlessing => 'بارك الله في حفظك.';

  @override
  String get todayExtra => 'مراجعة إضافية';

  @override
  String get todayEmptyTitle => 'ابدأ بتحديد ما تحفظه';

  @override
  String get todayEmptyBody => 'نبني لك مراجعة يومية من محفوظك.';

  @override
  String get todayEmptyAction => 'اختر المحفوظ';

  @override
  String get todayNewTitle => 'الحفظ الجديد';

  @override
  String todayNewDetail(String lines, String page) {
    return '$lines من صفحة $page';
  }

  @override
  String get todayOpenNew => 'افتح';

  @override
  String get statStreak => 'أيام متتالية';

  @override
  String get statMemorized => 'صفحات محفوظة';

  @override
  String todayBacklog(String days) {
    return 'المراجعة المتأخرة كثيرة، فوزّعناها على $days بهدوء.';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'صفحة $x من $n';
  }

  @override
  String get sessionNextPage => 'الصفحة التالية';

  @override
  String get sessionFinish => 'إنهاء';

  @override
  String get sessionFinishedTitle => 'أحسنت';

  @override
  String sessionFinishedBody(String pages) {
    return 'راجعت $pages اليوم.';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n آية',
      many: '$n آية',
      few: '$n آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return '$pages و$ayahs للمراجعة';
  }

  @override
  String get statRetention => 'نسبة التذكّر';

  @override
  String sessionItemOf(String x, String n) {
    return '$x من $n';
  }

  @override
  String get sessionRecent => 'حفظ هذا الأسبوع';

  @override
  String get sessionOlder => 'منزل';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'اليوم $review صفحات مراجعة مقابل $fresh صفحة جديدة. الإيقاع المعتاد نحو $ratio صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.';
  }

  @override
  String get sessionRate => 'قيّم الصفحة';

  @override
  String get sessionRateAyah => 'قيّم الآية';

  @override
  String get mistakeSheetTitle => 'نوع الخطأ';

  @override
  String get mistakeSheetBody =>
      'النوع يظهر في ملخص الصفحة وعلى شكل الكلمة في المصحف، ولا يغيّر التقييم ولا موعد المراجعة.';

  @override
  String get mistakeForgot => 'نسيان';

  @override
  String get mistakeMutashabih => 'خلط بآية متشابهة';

  @override
  String get mistakeHesitation => 'تردّد';

  @override
  String get mistakePronunciation => 'نطق وتشكيل';

  @override
  String get mistakeAdded => 'زيادة';

  @override
  String get mistakeMarked => 'خطأ';

  @override
  String mistakesCleared(String mistakes) {
    return 'أُزيل $mistakes بعد ثلاث مراجعات صحيحة.';
  }

  @override
  String get modeRead => 'قراءة';

  @override
  String get modeHide => 'إخفاء';

  @override
  String get modeFirstLetter => 'الحرف الأول';

  @override
  String get modeWordByWord => 'كلمة كلمة';

  @override
  String get modeNextAyah => 'الآية التالية';

  @override
  String get modeFillGap => 'املأ الفراغ';

  @override
  String get modeAyahEnding => 'خاتمة الآية';

  @override
  String get hideByLine => 'سطرًا سطرًا';

  @override
  String get hideByAyah => 'آيةً آية';

  @override
  String get recallReveal => 'اكشف';

  @override
  String get recallRevealHint => 'اسحب للأسفل أو اضغط على المخفي لتكشفه.';

  @override
  String get sessionDonePage => 'أنهيت الصفحة';

  @override
  String get resultHints => 'تلميحات';

  @override
  String get resultClean => 'بلا أخطاء';

  @override
  String get resultAccuracy => 'دقة التسميع';

  @override
  String get setRecallMode => 'طريقة المراجعة';

  @override
  String get setGapRatio => 'نسبة الفراغات';

  @override
  String get setShowMistakes => 'إظهار أخطائي في المصحف';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مجموعة',
      many: '$n مجموعة',
      few: '$n مجموعات',
      two: 'مجموعتان',
      one: 'مجموعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'آيات متشابهة';

  @override
  String get mutWhereTitle => 'من أين هذه الآية؟';

  @override
  String get mutCompleteTitle => 'أكمل الآية في موضعها';

  @override
  String get mutDifferenceTitle => 'ما الفرق بينهما؟';

  @override
  String get mutDifferenceBody => 'تذكّر الفروق، ثم اكشفها وقيّم.';

  @override
  String get mutRevealDiff => 'اكشف الفروق';

  @override
  String get mutCorrect => 'أحسنت، هذا هو الموضع.';

  @override
  String mutWrong(String place) {
    return 'هذه الآية من $place';
  }

  @override
  String get mutNext => 'التالي';

  @override
  String get mutPracticeGroup => 'تدرّب على هذه الآيات';

  @override
  String mutHubSub(String groups) {
    return '$groups فيما تحفظ';
  }

  @override
  String mutHubDue(String groups) {
    return '$groups للتدريب اليوم';
  }

  @override
  String get mutHubStart => 'ابدأ التدريب';

  @override
  String get mutHubEmpty =>
      'لا متشابهات فيما تحفظ بعد. أضف ما تحفظه لتظهر هنا.';

  @override
  String get mutHubByJuz => 'حسب الجزء';

  @override
  String get mutMarkerLabel => 'آية لها متشابه، اضغط لعرضه';

  @override
  String get reminderTitle => 'مراجعة اليوم';

  @override
  String reminderBody(String pages, String minutes) {
    return 'لديك $pages اليوم، نحو $minutes.';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'مراجعة قصيرة لبعض الآيات، نحو $minutes.';
  }

  @override
  String get reminderChannel => 'تذكير المراجعة';

  @override
  String get reminderChannelDescription =>
      'تذكير هادئ في الوقت الذي تختاره، فقط حين تكون لديك مراجعة.';

  @override
  String get setReminder => 'تذكير يومي';

  @override
  String get setReminderOff => 'متوقف';

  @override
  String get setReminderBody =>
      'نذكّرك في هذا الوقت فقط حين تكون لديك مراجعة. لا يخرج شيء من هاتفك.';

  @override
  String get setReminderOn => 'شغّل التذكير';

  @override
  String get setReminderStop => 'أوقف التذكير';

  @override
  String get setReminderTime => 'غيّر الوقت';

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
  String get tourWelcomeTitle => 'أهلاً بك';

  @override
  String get tourWelcomeBody =>
      'هذي جولة قصيرة تعرّفك على أهم أجزاء التطبيق. كل خطوة بتأشر لك على المكان، وبعدها تكمل لحالك.';

  @override
  String get tourTodayTitle => 'اليوم';

  @override
  String get tourTodayBody =>
      'هنا خطة يومك: الحفظ الجديد والمراجعة. افتح هذي الشاشة كل يوم وتعرف شو المطلوب منك.';

  @override
  String get tourMushafTitle => 'المصحف';

  @override
  String get tourMushafBody => 'هذا هو المصحف. اضغط على تبويب المصحف لتفتحه.';

  @override
  String get tourMistakeTitle => 'تسجيل الأخطاء';

  @override
  String get tourMistakeBody =>
      'في المصحف: اضغط ضغط مطوّل على كلمة لتسجّل خطأ فيها، أو على آية لتسمعها أو تشوف تفسيرها.';

  @override
  String get tourProgressTitle => 'التقدم';

  @override
  String get tourProgressBody =>
      'هنا تشوف تقدمك: الأيام والإحصائيات والإنجازات. اضغط على التبويب لتفتحه.';

  @override
  String get tourMoreTitle => 'المزيد';

  @override
  String get tourMoreBody =>
      'هنا الترديد من القارئ، والألعاب، والآيات المتشابهة، والإعدادات. اضغط على التبويب لتفتحه.';

  @override
  String get tourFinishTitle => 'انتهت الجولة';

  @override
  String get tourFinishBody =>
      'تقدر تعيد الجولة من المزيد ← الإعدادات. بالتوفيق.';

  @override
  String get tourTapHint => 'اضغط على المكان المحدد';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourFinish => 'تم';

  @override
  String get tourSkip => 'تخطّي';

  @override
  String get settingsTour => 'جولة التطبيق';

  @override
  String get settingsTourSub => 'اعرض الجولة من جديد';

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
      'لم يُسمح بالإشعارات. يمكنك السماح بها من إعدادات الهاتف.';

  @override
  String get progressDailyTitle => 'آخر ٣٠ يومًا';

  @override
  String progressDailyCaption(String pages) {
    return 'نحو $pages في اليوم';
  }

  @override
  String get progressMistakesTitle => 'الأخطاء أسبوعًا بأسبوع';

  @override
  String progressMistakesCaption(String mistakes) {
    return '$mistakes في آخر ٨ أسابيع';
  }

  @override
  String get progressTopTitle => 'أكثر الآيات خطأً';

  @override
  String get progressTopEmpty => 'لا أخطاء مسجّلة بعد.';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'كيف كانت هذه الصفحة؟';

  @override
  String get rateAyahPrompt => 'كيف كانت هذه الآية؟';

  @override
  String get rateAgain => 'أخطأت';

  @override
  String get rateHard => 'احتجت تلميحًا';

  @override
  String get rateGood => 'أتقنتها';

  @override
  String get rateEasy => 'سهلة';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $n يوم',
      many: 'بعد $n يومًا',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'غدًا',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'علّمت $mistakes في هذه الصفحة، فأعلى تقييم متاح هو «$rating».';
  }

  @override
  String get rateNoMistakes =>
      'لتعليم خطأ، اضغط مطوّلًا على الكلمة قبل التقييم.';

  @override
  String get weakAyahEyebrow => 'آية تحتاج تثبيتًا';

  @override
  String get weakAyahBody => 'سمّعها من حفظك، ثم اكشفها وقيّم.';

  @override
  String get weakAyahReveal => 'اكشف الآية';

  @override
  String get newDoneAction => 'حفظت ورد اليوم';

  @override
  String get newDoneToday => 'أتممت حفظ اليوم';

  @override
  String newPageDone(String page) {
    return 'اكتملت الصفحة $page، وستُراجَع يوميًا هذا الأسبوع.';
  }

  @override
  String get progressTitle => 'التقدّم';

  @override
  String get progressJuzTitle => 'الأجزاء';

  @override
  String get progressLegendNone => 'غير محفوظ';

  @override
  String get progressLegendWeak => 'يحتاج مراجعة';

  @override
  String get progressLegendStrong => 'ثابت';

  @override
  String get progressMemorized => 'المحفوظ';

  @override
  String get progressReviewedTotal => 'صفحات روجعت';

  @override
  String get progressEmpty => 'سيظهر تقدّمك هنا بعد أول مراجعة.';

  @override
  String progressJuzMemorized(String n) {
    return 'الجزء $n، محفوظ';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return 'الجزء $n، غير محفوظ';
  }

  @override
  String get moreTitle => 'المزيد';

  @override
  String get moreSectionStudy => 'المراجعة';

  @override
  String get moreSectionApp => 'التطبيق';

  @override
  String get moreMutashabihat => 'المتشابهات';

  @override
  String get moreMutashabihatSub => 'الآيات المتشابهة في كل جزء';

  @override
  String get moreMarked => 'الآيات المعلّمة';

  @override
  String get moreMarkedSub => 'المواضع التي علّمتها للمراجعة';

  @override
  String get moreBookmarks => 'العلامات';

  @override
  String get moreQuiz => 'اختبار سريع';

  @override
  String get moreQuizSub => 'الآية التالية ونهاية الآية';

  @override
  String get moreSearch => 'البحث في المصحف';

  @override
  String get moreSettings => 'الإعدادات';

  @override
  String get moreAbout => 'عن التطبيق';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get setSectionAppearance => 'المظهر';

  @override
  String get setSectionMushaf => 'المصحف';

  @override
  String get setSectionReview => 'المراجعة';

  @override
  String get setSectionComfort => 'الراحة';

  @override
  String get setSectionData => 'البيانات';

  @override
  String get setSectionAbout => 'عن التطبيق';

  @override
  String get setTheme => 'السمة';

  @override
  String get themeSystem => 'حسب الجهاز';

  @override
  String get themeLight => 'فاتحة';

  @override
  String get themeDark => 'داكنة';

  @override
  String get setReadingTheme => 'لون صفحة المصحف';

  @override
  String get readingAuto => 'مثل التطبيق';

  @override
  String get readingPaper => 'ورقي';

  @override
  String get readingSepia => 'دافئ';

  @override
  String get readingNight => 'ليلي';

  @override
  String get setMushafLayout => 'نوع المصحف';

  @override
  String get mushafUthmani15 => 'مصحف المدينة، ١٥ سطرًا';

  @override
  String get mushafIndopak16 => 'الخط الهندي، ١٦ سطرًا';

  @override
  String get mushafIndopak15 => 'الخط الهندي، ١٥ سطرًا';

  @override
  String get mushafIndopak13 => 'الخط الهندي، ١٣ سطرًا';

  @override
  String get setReflow => 'نص متدفّق';

  @override
  String get setReflowSub => 'يتيح تكبير الخط، ولا يلتزم بتخطيط الصفحة.';

  @override
  String get setFontSize => 'حجم الخط';

  @override
  String get setFontSizeSub => 'فعّل «نص متدفّق» لتغيير الحجم.';

  @override
  String get setPageTransition => 'تقليب الصفحات';

  @override
  String get transitionSlide => 'انزلاق';

  @override
  String get transitionTurn => 'قلب الصفحة';

  @override
  String get setDailyTime => 'وقت المراجعة اليومي';

  @override
  String get setRetention => 'نسبة التذكّر المستهدفة';

  @override
  String get setRetentionHelp =>
      'كلما ارتفعت النسبة زادت المراجعة وقلّ النسيان. ٩٠٪ توازن مناسب لمعظم الحفّاظ.';

  @override
  String get setMemorized => 'المحفوظ';

  @override
  String get setNewMemorization => 'الحفظ الجديد';

  @override
  String get setTapTranslation => 'الضغط المطوّل يعرض الترجمة';

  @override
  String get setTapTranslationSub =>
      'عند إيقافه، يعلّم الضغط المطوّل الكلمة للمراجعة.';

  @override
  String get setColorMutashabihat => 'تلوين الآيات المتشابهة';

  @override
  String get setTranslation => 'الترجمة';

  @override
  String get setTranslationDefault => 'محمد جوناگڑھی (أردو)';

  @override
  String get setHaptics => 'الاهتزاز';

  @override
  String get setReduceMotion => 'تقليل الحركة';

  @override
  String get setLanguage => 'اللغة';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'نسخة احتياطية';

  @override
  String get setBackupSub => 'احفظ نسخة من بياناتك في ملف.';

  @override
  String get setBackupDone => 'حُفظت النسخة الاحتياطية';

  @override
  String get setRestore => 'استعادة نسخة';

  @override
  String get setRestoreSub => 'استرجع بياناتك من ملف نسخة سابقة.';

  @override
  String setRestoreDone(String file) {
    return 'استُعيدت البيانات من $file';
  }

  @override
  String get setRestorePick => 'اختر ملف النسخة الاحتياطية';

  @override
  String get setRestoreConfirmTitle => 'استعادة هذه النسخة؟';

  @override
  String get setRestoreConfirmBody =>
      'ستحلّ بيانات الملف محلّ ما على هذا الهاتف: المحفوظ والمراجعات والأخطاء والإعدادات.';

  @override
  String get setRestoreConfirm => 'استعد النسخة';

  @override
  String get setRestoreTooNew =>
      'هذه النسخة من إصدار أحدث من التطبيق. حدّث التطبيق ثم أعد المحاولة.';

  @override
  String get setRestoreUnknown => 'هذا الملف ليس نسخة احتياطية من التطبيق.';

  @override
  String get setRestoreProfile => 'هذا ملف طالب واحد، ويُفتح من الحلقة.';

  @override
  String get setVersion => 'الإصدار';

  @override
  String get setLicenses => 'التراخيص والشكر';

  @override
  String get setLicensesSub => 'الخطوط والبيانات والمكتبات المستخدمة';

  @override
  String get setSourceCode => 'الشيفرة المصدرية';

  @override
  String get setPrivacy => 'الخصوصية';

  @override
  String get setPrivacyBody =>
      'لا يتصل التطبيق بالإنترنت، وتبقى بياناتك كلها على هاتفك.';

  @override
  String get trTitle => 'تغيير الترجمة';

  @override
  String get trBody =>
      'يمكنك تحميل ملف ترجمة من موقع تنزيل بصيغة «نص» (Text) باستخدام زر «تحميل» أدناه.';

  @override
  String get trRestoreDefault => 'الترجمة الافتراضية';

  @override
  String get trRestored => 'عادت الترجمة الافتراضية';

  @override
  String get trLoad => 'تحميل…';

  @override
  String get trPick => 'اختر ملف الترجمة';

  @override
  String get trInvalid => 'ملف الترجمة غير صالح';

  @override
  String get trLoaded => 'حُمّلت الترجمة';

  @override
  String get readerIndex => 'الفهرس';

  @override
  String get readerNextPage => 'الصفحة التالية';

  @override
  String get readerPrevPage => 'الصفحة السابقة';

  @override
  String get readerBookmark => 'علامة على هذه الصفحة';

  @override
  String get readerFontSmaller => 'تصغير الخط';

  @override
  String get readerFontLarger => 'تكبير الخط';

  @override
  String get readerFontReset => 'الحجم الافتراضي';

  @override
  String readerPage(String n) {
    return 'صفحة $n';
  }

  @override
  String get tocJuz => 'الأجزاء';

  @override
  String get tocSurah => 'السور';

  @override
  String get tocAyah => 'الآية';

  @override
  String get tocGoToAyah => 'انتقل إلى الآية';

  @override
  String juzN(String n) {
    return 'الجزء $n';
  }

  @override
  String paraN(String n) {
    return 'الجزء $n';
  }

  @override
  String get translation => 'الترجمة';

  @override
  String get ruku => 'الركوع';

  @override
  String rukuInPara(String n) {
    return 'رقم الركوع في الجزء: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'رقم الركوع في السورة: $n';
  }

  @override
  String get bookmarksTitle => 'العلامات';

  @override
  String get bookmarksEmpty => 'لا علامات بعد';

  @override
  String get bookmarksEmptyHint =>
      'أضف علامة من شريط المصحف لتعود إلى الصفحة لاحقًا.';

  @override
  String surahLabel(String name) {
    return 'سورة $name';
  }

  @override
  String markedTitle(String juz) {
    return 'الآيات المعلّمة · $juz';
  }

  @override
  String get markedNext => 'الجزء التالي';

  @override
  String get markedPrev => 'الجزء السابق';

  @override
  String get markedEmpty => 'لا آيات معلّمة في هذا الجزء';

  @override
  String get mutTitle => 'المتشابهات';

  @override
  String mutForJuz(String juz) {
    return 'متشابهات $juz';
  }

  @override
  String get quizSelectTitle => 'اختر السورة والآيات';

  @override
  String get quizMode => 'نوع الاختبار';

  @override
  String get quizModeNext => 'الآية التالية';

  @override
  String get quizModeEnd => 'نهاية الآية';

  @override
  String get quizModeMix => 'مزيج';

  @override
  String get quizStart => 'ابدأ الاختبار';

  @override
  String get searchTitle => 'البحث في المصحف';

  @override
  String get searchHint => 'اكتب كلمة أو عبارة…';

  @override
  String get searchWholeWord => 'الكلمة كاملة';

  @override
  String get searchAction => 'ابحث';

  @override
  String get searchNoResults => 'لا نتائج';

  @override
  String get a11yMore => 'خيارات أخرى';

  @override
  String get a11yIncrease => 'زيادة';

  @override
  String get a11yDecrease => 'إنقاص';

  @override
  String get a11yDeleteSelected => 'حذف المحدَّد';

  @override
  String get a11ySelectAll => 'تحديد الكل';

  @override
  String get a11yGoTo => 'انتقل إليها';

  @override
  String get navHalaqa => 'الحلقة';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n طالب',
      many: '$n طالبًا',
      few: '$n طلاب',
      two: 'طالبان',
      one: 'طالب واحد',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'الحلقة';

  @override
  String get moreHalaqaSub =>
      'لمعلّم يتابع طلابه، أو لطالب يرسل سجلّه إلى معلّمه';

  @override
  String get setTeacherMode => 'وضع المعلّم';

  @override
  String get setTeacherModeSub => 'تظهر الحلقة في الشريط السفلي مكان التقدّم';

  @override
  String get halaqaIntroBody =>
      'تابِع طلابك على هذا الهاتف: لكل طالب صفحاته ومراجعته وأخطاؤه. استمع إلى تسميعه وعلّم مواضع الخطأ، فتُجدوَل مراجعته تلقائيًا.';

  @override
  String get halaqaTurnOn => 'فعّل وضع المعلّم';

  @override
  String get halaqaForStudents => 'إن كنت طالبًا';

  @override
  String get halaqaSendMine => 'أرسل سجلّي إلى معلّمي';

  @override
  String get halaqaSendMineSub => 'ملف واحد فيه صفحاتك ومراجعاتك وأخطاؤك';

  @override
  String get halaqaImport => 'استورد ملف طالب';

  @override
  String get halaqaAddStudent => 'أضف طالبًا';

  @override
  String get halaqaEmptyTitle => 'لا طلاب بعد';

  @override
  String get halaqaEmptyBody =>
      'أضف طالبًا لتتابع حفظه ومراجعته، أو استورد ملفًا أرسله إليك.';

  @override
  String get halaqaMe => 'تقدّمي';

  @override
  String get halaqaPeer => 'التسميع المتبادل';

  @override
  String get halaqaPeerSub => 'اثنان يسمّع كلٌّ منهما للآخر على هاتف واحد';

  @override
  String get halaqaArchived => 'الطلاب المؤرشفون';

  @override
  String get halaqaStudents => 'الطلاب';

  @override
  String get halaqaTools => 'أدوات';

  @override
  String studentDue(String pages, String minutes) {
    return '$pages اليوم، نحو $minutes';
  }

  @override
  String get studentNothingDue => 'لا مراجعة اليوم';

  @override
  String get studentDoneToday => 'أتمّ مراجعة اليوم';

  @override
  String get studentNoPages => 'لم تُحدَّد محفوظاته بعد';

  @override
  String get studentNameTitle => 'اسم الطالب';

  @override
  String get studentNameHint => 'الاسم';

  @override
  String get studentUnnamed => 'طالب بلا اسم';

  @override
  String get studentListen => 'استمع إلى تسميعه';

  @override
  String get studentSetPages => 'حدّد صفحاته المحفوظة';

  @override
  String get studentMemorized => 'الصفحات المحفوظة';

  @override
  String get studentNote => 'ملاحظة المعلّم';

  @override
  String get studentNoteSub => 'تظهر في التقرير الأسبوعي';

  @override
  String get studentNoteEmpty => 'لا ملاحظة';

  @override
  String get studentReport => 'التقرير الأسبوعي';

  @override
  String get studentShare => 'أرسل ملف الطالب';

  @override
  String get studentShareSub => 'عبر واتساب أو تيليجرام أو البلوتوث';

  @override
  String get studentRename => 'غيّر الاسم';

  @override
  String get studentArchive => 'أرشِف الطالب';

  @override
  String studentArchiveTitle(String name) {
    return 'أرشفة $name؟';
  }

  @override
  String get studentArchiveBody =>
      'يختفي من القائمة وتبقى بياناته، ويمكنك إعادته متى شئت.';

  @override
  String get studentArchiveConfirm => 'أرشِف';

  @override
  String get studentUnarchive => 'أعِده إلى الحلقة';

  @override
  String get studentDelete => 'احذف نهائيًا';

  @override
  String studentDeleteTitle(String name) {
    return 'حذف $name نهائيًا؟';
  }

  @override
  String get studentDeleteBody =>
      'تُحذف صفحاته ومراجعاته وأخطاؤه من هذا الهاتف، ولا يمكن التراجع.';

  @override
  String get studentDeleteConfirm => 'احذف';

  @override
  String get importTitle => 'ملف طالب';

  @override
  String importNewBody(String name) {
    return 'هذا الملف لـ«$name»، وليس على هذا الهاتف بعد.';
  }

  @override
  String get importAsStudent => 'أضِفه طالبًا';

  @override
  String get importIntoMe => 'ادمجه في سجلّي';

  @override
  String importMergedStudent(String name) {
    return 'حُدِّث سجلّ $name.';
  }

  @override
  String get importMergedMe => 'حُدِّث سجلّك.';

  @override
  String importAdded(String name) {
    return 'أُضيف $name إلى الحلقة.';
  }

  @override
  String get importFullBackup =>
      'هذا ملف نسخة احتياطية كاملة، استعِده من الإعدادات.';

  @override
  String listenTitle(String name) {
    return 'تسميع $name';
  }

  @override
  String get listenHint =>
      'المس الكلمة التي نسيها، والمس مطوّلًا لتختار نوع الخطأ.';

  @override
  String get peerBody =>
      'اختر اثنين: يسمّع الأول صفحة والثاني يستمع ويعلّم الأخطاء، ثم يتبادلان.';

  @override
  String get peerFirst => 'الأول';

  @override
  String get peerSecond => 'الثاني';

  @override
  String get peerMe => 'أنا';

  @override
  String get peerPages => 'الصفحات لكلٍّ منهما';

  @override
  String get peerStart => 'ابدأ التسميع';

  @override
  String peerNothing(String name) {
    return 'لا صفحات محفوظة عند $name بعد.';
  }

  @override
  String peerTurn(String name) {
    return 'يسمّع الآن: $name';
  }

  @override
  String get peerTwoPeople => 'اختر شخصين مختلفين.';

  @override
  String reportWeekRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get reportPages => 'صفحات روجعت';

  @override
  String get reportMistakes => 'أخطاء';

  @override
  String get reportTrend => 'الأخطاء في ثمانية أسابيع';

  @override
  String get reportWeak => 'آيات تحتاج عناية';

  @override
  String get reportNoWeak => 'لا آيات متعثّرة هذا الأسبوع';

  @override
  String get reportShare => 'أرسل التقرير';

  @override
  String get shareFailed => 'تعذّر فتح نافذة الإرسال.';

  @override
  String get halaqaReceive => 'استلم ملفًّا من معلّمي';

  @override
  String get halaqaReceiveSub => 'يُدمج في سجلّك ما سجّله لك المعلّم';

  @override
  String get modeFirstWord => 'أول كلمة';

  @override
  String get moreSurahTest => 'اختبار في سورة';

  @override
  String get moreSurahTestSub => 'آيات عشوائية من سورة تحفظها';

  @override
  String get surahTestPick => 'اختر سورة';

  @override
  String get surahTestPickSub => 'من السور التي تحفظها';

  @override
  String get surahTestNone => 'لا سور محفوظة بعد. حدّد محفوظاتك من الإعدادات.';

  @override
  String get surahTestCue => 'التلميح';

  @override
  String get surahTestCueNone => 'رقم الآية فقط';

  @override
  String get surahTestCueFirstWord => 'أول كلمة';

  @override
  String get surahTestCuePrevious => 'الآية السابقة';

  @override
  String get surahTestCount => 'عدد الآيات';

  @override
  String get surahTestPart => 'الجزء من السورة';

  @override
  String get surahTestWhole => 'السورة كاملة';

  @override
  String get surahTestFirstHalf => 'النصف الأول';

  @override
  String get surahTestSecondHalf => 'النصف الثاني';

  @override
  String get surahTestStart => 'ابدأ الاختبار';

  @override
  String get surahTestRecite => 'اقرأ الآية من حفظك، ثم أظهرها.';

  @override
  String get surahTestBefore => 'قبلها:';

  @override
  String get surahTestStartsWith => 'تبدأ بـ:';

  @override
  String get surahTestReveal => 'أظهر الآية';

  @override
  String get surahTestHow => 'كيف كانت؟';

  @override
  String get surahTestResultTitle => 'نتيجة الاختبار';

  @override
  String surahTestResultBody(String mastered, String total) {
    return 'أتقنت $mastered من $total.';
  }

  @override
  String get surahTestWeakNote => 'الآيات التي أخطأت فيها أُضيفت إلى مراجعتك.';

  @override
  String get surahTestAllGood => 'لا آيات تحتاج إعادة، بارك الله فيك.';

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
  String get tourTodayPlanTitle => 'الحفظ الجديد';

  @override
  String get tourTodayPlanBody =>
      'البطاقة الأولى هي حفظ اليوم. اضغط عليها لترى الآيات، وبعد الحفظ اضغط «حفظت هذا» لتسجيله.';

  @override
  String get tourTodayReviewTitle => 'المراجعة';

  @override
  String get tourTodayReviewBody =>
      'تحت الحفظ، المراجعة مرتبة حسب الأولوية. ترتيبها تغيّره من الإعدادات: الأضعف أولاً، أو الأصعب، أو الأسهل. بعد كل صفحة قيّم نفسك.';

  @override
  String get tourMushafToolsTitle => 'أدوات المصحف';

  @override
  String get tourMushafToolsBody =>
      'فوق المصحف: البحث، حجم الخط، الإشارات المرجعية، والفهرس. شكل الصفحة تغيّره من الإعدادات.';

  @override
  String get tourProgressDetailsTitle => 'تفاصيل التقدم';

  @override
  String get tourProgressDetailsBody =>
      'التقويم يلوّن كل يوم حسب جودة الجلسة، والدورات والإنجازات تحته. كل ما راجعت أكثر، يكبر تقدمك.';

  @override
  String get tourMoreStudyTitle => 'أدوات الدراسة';

  @override
  String get tourMoreStudyBody =>
      'فيها: الحلقة (للمعلم أو لإرسال سجلك)، فحص التلاوة، الاستماع والترديد، الألعاب، الآيات المتشابهة، الآيات المعلَّمة، الإشارات المرجعية، والاختبار السريع.';

  @override
  String get tourMoreSettingsTitle => 'الإعدادات';

  @override
  String get tourMoreSettingsBody =>
      'من الإعدادات تغيّر: المظهر واللغة، شكل المصحف، وقت المراجعة اليومي، التذكير، ونسخ بياناتك احتياطياً. ومنها تعيد هذه الجولة.';

  @override
  String get tourTapSettingsTitle => 'الإعدادات';

  @override
  String get tourTapSettingsBody =>
      'اضغط على «الإعدادات» لتفتحها. هنا تشوف كل شي تقدر تغيّره.';

  @override
  String get tourSettingsTranslationTitle => 'التفسير والترجمة';

  @override
  String get tourSettingsTranslationBody =>
      'اضغط على «الترجمة» واختار تفسير الآية بلغتك. هذا يظهر لما تضغط ضغط مطوّل على آية في المصحف.';

  @override
  String get tourSettingsTeacherTitle => 'وضع المدرس';

  @override
  String get tourSettingsTeacherBody =>
      'إذا كنت معلماً، فعّل «وضع المدرس»: يصير تبويب الحلقة مكان التقدم، وتتابع طلابك وتقيّم تسميعهم.';
}
