// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hausa (`ha`).
class L10nHa extends L10n {
  L10nHa([String locale = 'ha']) : super(locale);

  @override
  String get appName => 'AI Hifz & Tasmeea';

  @override
  String get ok => 'To';

  @override
  String get cancel => 'Soke';

  @override
  String get save => 'Ajiye';

  @override
  String get close => 'Rufe';

  @override
  String get back => 'Koma';

  @override
  String get next => 'Na gaba';

  @override
  String get done => 'An gama';

  @override
  String get start => 'Fara';

  @override
  String get skip => 'Tsallake';

  @override
  String get change => 'Canza';

  @override
  String get copy => 'Kwafa';

  @override
  String get copied => 'An kwafa';

  @override
  String get yes => 'Ee';

  @override
  String get no => 'A\'a';

  @override
  String get loading => 'Ana lodi';

  @override
  String get errorGeneric => 'Hakan bai yi nasara ba. Da fatan a sake gwadawa.';

  @override
  String errorWithDetail(String detail) {
    return 'Hakan bai yi nasara ba: $detail';
  }

  @override
  String get errorTitle => 'Wani abu ya faru ba daidai ba';

  @override
  String get tryAgain => 'Sake gwadawa';

  @override
  String get navToday => 'Yau';

  @override
  String get navMushaf => 'Mushafi';

  @override
  String get navProgress => 'Ci gaba';

  @override
  String get navMore => 'Ƙari';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi\'ul Awwal';

  @override
  String get hijriMonth4 => 'Rabi\'ul Akhir';

  @override
  String get hijriMonth5 => 'Jimada Ula';

  @override
  String get hijriMonth6 => 'Jimada Akhir';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Sha\'aban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Zul Ƙi\'ida';

  @override
  String get hijriMonth12 => 'Zul Hajji';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year BH';
  }

  @override
  String get greetMorning => 'Barka da safiya';

  @override
  String get greetAfternoon => 'Barka da rana';

  @override
  String get greetEvening => 'Barka da yamma';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'shafuka $n',
      one: 'shafi 1',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mintuna $n',
      one: 'minti 1',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'juz\'i $n',
      one: 'juz\'i 1',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'surori $n',
      one: 'sura 1',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'layuka $n',
      one: 'layi 1',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kwanaki $n',
      one: 'rana 1',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kurakurai $n',
      one: 'kuskure 1',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'Hifz & Tasmeea';

  @override
  String get onbWelcomeBody =>
      'Bita ta yau da kullum mai natsuwa da ke kare haddarka, kuma tana sauraron karatunka a wayarka, ba tare da intanet ba.';

  @override
  String get onbMemorizedTitle => 'Me ka haddace?';

  @override
  String get onbMemorizedBody =>
      'Zaɓi abin da ka sani. Za ka iya canza wannan daga baya a Saituna.';

  @override
  String get onbByJuz => 'Ta juz\'i';

  @override
  String get onbBySurah => 'Ta sura';

  @override
  String get onbAll => 'Alƙur\'ani duka';

  @override
  String get onbClear => 'Share';

  @override
  String onbSelected(String amount) {
    return 'An zaɓa: $amount';
  }

  @override
  String get onbTimeTitle => 'Lokaci nawa don bita kowace rana?';

  @override
  String get onbTimeBody =>
      'Muna sanya bitarka cikin wannan lokacin, ba fiye da shi ba.';

  @override
  String onbMinutesShort(String n) {
    return 'minti $n';
  }

  @override
  String get onbNewTitle => 'Kana haddace sabon abu yanzu?';

  @override
  String get onbNewBody =>
      'Faɗa mana inda kake da kuma nawa kake haddacewa a rana, za mu ƙara maka gajeriyar bita a kansa.';

  @override
  String get onbNewNo => 'A\'a, bita kawai';

  @override
  String get onbNewYes => 'Ee, ina haddacewa';

  @override
  String get onbNewWhere => 'Ina kake yanzu?';

  @override
  String get onbNewPerDay => 'Nawa a rana?';

  @override
  String get onbReadyTitle => 'Bitar yau ta shirya';

  @override
  String get onbReadyBody =>
      'Ga shirinka. Za ka iya canza shi a kowane lokaci.';

  @override
  String get onbSummaryMemorized => 'Hadda';

  @override
  String get onbSummaryTime => 'Lokacin bita';

  @override
  String get onbSummaryNew => 'Sabuwar hadda';

  @override
  String get onbSummaryNone => 'Babu';

  @override
  String onbPerDay(String amount) {
    return '$amount a rana';
  }

  @override
  String get onbGoToday => 'Buɗe bitar yau';

  @override
  String get onbNothingSelected =>
      'Zaɓi aƙalla juz\'i ɗaya, ko ka tsallake wannan matakin.';

  @override
  String todayTiers(String recent, String older) {
    return 'سبقي: $recent · منزل: $older';
  }

  @override
  String todaySession(String pages) {
    return '$pages don bita';
  }

  @override
  String todayAbout(String minutes) {
    return 'Kusan $minutes';
  }

  @override
  String get todayStart => 'Fara bitar yau';

  @override
  String get todayContinue => 'Ci gaba da bita';

  @override
  String get todayDoneTitle => 'An gama bitar yau';

  @override
  String get todayDoneBlessing => 'Allah Ya albarkaci haddarka.';

  @override
  String get todayExtra => 'Ƙarin bita';

  @override
  String get todayEmptyTitle => 'Fara da zaɓar abin da ka haddace';

  @override
  String get todayEmptyBody =>
      'Muna gina bita ta yau da kullum daga abin da ka sani.';

  @override
  String get todayEmptyAction => 'Zaɓi abin da ka sani';

  @override
  String get todayNewTitle => 'Sabuwar hadda';

  @override
  String todayNewDetail(String lines, String page) {
    return '$lines daga shafi na $page';
  }

  @override
  String get todayOpenNew => 'Buɗe';

  @override
  String get statStreak => 'kwanaki a jere';

  @override
  String get statMemorized => 'shafukan da aka haddace';

  @override
  String todayBacklog(String days) {
    return 'Akwai abubuwa da yawa da za a cim ma, don haka mun raba su cikin $days.';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'Shafi $x cikin $n';
  }

  @override
  String get sessionNextPage => 'Shafi na gaba';

  @override
  String get sessionFinish => 'Gama';

  @override
  String get sessionFinishedTitle => 'Ma sha Allah';

  @override
  String sessionFinishedBody(String pages) {
    return 'Ka yi bitar $pages yau.';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ayoyi $n',
      one: 'aya 1',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return '$pages da $ayahs don bita';
  }

  @override
  String get statRetention => 'riƙewa';

  @override
  String sessionItemOf(String x, String n) {
    return '$x cikin $n';
  }

  @override
  String get sessionRecent => 'An haddace a wannan makon';

  @override
  String get sessionOlder => 'منزل';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'اليوم $review صفحات مراجعة مقابل $fresh صفحة جديدة. الإيقاع المعتاد نحو $ratio صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.';
  }

  @override
  String get sessionRate => 'Kimanta wannan shafin';

  @override
  String get sessionRateAyah => 'Kimanta wannan ayar';

  @override
  String get mistakeSheetTitle => 'Nau\'in kuskure';

  @override
  String get mistakeSheetBody => 'Zaɓi abin da ya faru da wannan kalmar.';

  @override
  String get mistakeForgot => 'Mantuwa';

  @override
  String get mistakeMutashabih => 'Rikicewa da aya mai kama';

  @override
  String get mistakeHesitation => 'Jinkiri';

  @override
  String get mistakePronunciation => 'Wasali ko furuci';

  @override
  String get mistakeAdded => 'Ƙarin kalma';

  @override
  String get mistakeMarked => 'Kuskure';

  @override
  String mistakesCleared(String mistakes) {
    return 'An share $mistakes bayan bita uku marasa kuskure.';
  }

  @override
  String get modeRead => 'Karanta';

  @override
  String get modeHide => 'Ɓoye';

  @override
  String get modeFirstLetter => 'Harafin farko';

  @override
  String get modeWordByWord => 'Kalma bayan kalma';

  @override
  String get modeNextAyah => 'Aya ta gaba';

  @override
  String get modeFillGap => 'Cike gurbi';

  @override
  String get modeAyahEnding => 'Ƙarshen aya';

  @override
  String get hideByLine => 'Layi bayan layi';

  @override
  String get hideByAyah => 'Aya bayan aya';

  @override
  String get recallReveal => 'Bayyana';

  @override
  String get recallRevealHint =>
      'Ja ƙasa, ko taɓa abin da ke ɓoye, don bayyana shi.';

  @override
  String get sessionDonePage => 'An gama shafin';

  @override
  String get resultHints => 'Alamomi';

  @override
  String get resultClean => 'Babu kuskure';

  @override
  String get resultAccuracy => 'Daidaito';

  @override
  String get setRecallMode => 'Yanayin bita';

  @override
  String get setGapRatio => 'Gurabe a “Cike gurbi”';

  @override
  String get setShowMistakes => 'Nuna kurakuraina a mushafi';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rukunai $n',
      one: 'rukuni 1',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'Ayoyi masu kama da juna';

  @override
  String get mutWhereTitle => 'Daga ina wannan ayar take?';

  @override
  String get mutCompleteTitle => 'Cika ta bisa wannan wurin';

  @override
  String get mutDifferenceTitle => 'Me ya bambanta tsakaninsu?';

  @override
  String get mutDifferenceBody =>
      'Tuna bambance-bambancen, sannan ka bayyana su ka kimanta.';

  @override
  String get mutRevealDiff => 'Bayyana bambance-bambancen';

  @override
  String get mutCorrect => 'Daidai ne, nan ne wurin.';

  @override
  String mutWrong(String place) {
    return 'Wannan ayar daga $place take';
  }

  @override
  String get mutNext => 'Na gaba';

  @override
  String get mutPracticeGroup => 'Yi atisayen waɗannan ayoyin';

  @override
  String mutHubSub(String groups) {
    return '$groups cikin abin da ka sani';
  }

  @override
  String mutHubDue(String groups) {
    return '$groups don atisaye yau';
  }

  @override
  String get mutHubStart => 'Fara atisaye';

  @override
  String get mutHubEmpty =>
      'Babu ayoyi masu kama da juna cikin abin da ka sani tukuna. Ƙara haddarka don ganin su a nan.';

  @override
  String get mutHubByJuz => 'Ta juz\'i';

  @override
  String get mutMarkerLabel =>
      'Wannan ayar tana da masu kama da ita; taɓa don ganin su';

  @override
  String get reminderTitle => 'Bitar yau';

  @override
  String reminderBody(String pages, String minutes) {
    return '$pages yau, kusan $minutes.';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'Gajeriyar bitar wasu ayoyi, kusan $minutes.';
  }

  @override
  String get reminderChannel => 'Tunatarwar bita';

  @override
  String get reminderChannelDescription =>
      'Tunatarwa mai natsuwa a lokacin da ka zaɓa, sai kawai idan akwai abin bita.';

  @override
  String get setReminder => 'Tunatarwa ta yau da kullum';

  @override
  String get setReminderOff => 'A kashe';

  @override
  String get setReminderBody =>
      'Muna tunatar da kai a wannan lokacin sai kawai idan akwai abin bita. Babu abin da ke fita daga wayarka.';

  @override
  String get setReminderOn => 'Kunna';

  @override
  String get setReminderStop => 'Kashe';

  @override
  String get setReminderTime => 'Canza lokaci';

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
  String get tourWelcomeTitle => 'Barka da zuwa';

  @override
  String get tourWelcomeBody =>
      'Wannan ɗan rangadi ne na manyan sassan manhaja. Kowane mataki zai nuna wurin, sannan ka ci gaba da kanka.';

  @override
  String get tourTodayTitle => 'Yau';

  @override
  String get tourTodayBody =>
      'Shirin kwanakinka: sabon haddacewa da maimaitawa. Buɗe wannan shafi kowace rana don ganin abin da za ka yi.';

  @override
  String get tourMushafTitle => 'Mushaf';

  @override
  String get tourMushafBody =>
      'Wannan shi ne Mushaf. Taɓa maɓallin Mushaf don buɗe shi.';

  @override
  String get tourMistakeTitle => 'Rubuta kurakurai';

  @override
  String get tourMistakeBody =>
      'A Mushaf: riƙe kalma na daɗewa don rubuta kuskure, ko aya don saurara ko ganin ma\'anarta.';

  @override
  String get tourProgressTitle => 'Ci gaba';

  @override
  String get tourProgressBody =>
      'Nan kake ganin ci gabanka: kwanaki, ƙididdiga da nasarori. Taɓa maɓallin don buɗe shi.';

  @override
  String get tourMoreTitle => 'Ƙari';

  @override
  String get tourMoreBody =>
      'Nan: saurara da maimaitawa, wasanni, ayoyi masu kama da juna, da saitunan. Taɓa maɓallin don buɗe shi.';

  @override
  String get tourFinishTitle => 'An gama';

  @override
  String get tourFinishBody =>
      'Za ka iya sake kallon rangadin daga Ƙari, sannan Saituna. Sa\'a.';

  @override
  String get tourTapHint => 'Taɓa wurin da aka haskaka';

  @override
  String get tourNext => 'Gaba';

  @override
  String get tourFinish => 'An gama';

  @override
  String get tourSkip => 'Tsallake';

  @override
  String get settingsTour => 'Rangadin manhaja';

  @override
  String get settingsTourSub => 'Nuna rangadin kuma';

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
      'Ba a ba da izinin sanarwa ba. Za ka iya ba da izini a saitunan wayarka.';

  @override
  String get progressDailyTitle => 'Kwanaki 30 na ƙarshe';

  @override
  String progressDailyCaption(String pages) {
    return 'Kusan $pages a rana';
  }

  @override
  String get progressMistakesTitle => 'Kurakurai, mako bayan mako';

  @override
  String progressMistakesCaption(String mistakes) {
    return '$mistakes cikin makonni 8 na ƙarshe';
  }

  @override
  String get progressTopTitle => 'Ayoyin da aka fi yin kuskure a cikinsu';

  @override
  String get progressTopEmpty => 'Ba a rubuta wani kuskure ba tukuna.';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'Yaya wannan shafin ya kasance?';

  @override
  String get rateAyahPrompt => 'Yaya wannan ayar ta kasance?';

  @override
  String get rateAgain => 'Na yi kuskure';

  @override
  String get rateHard => 'Na buƙaci alama';

  @override
  String get rateGood => 'Na ƙware';

  @override
  String get rateEasy => 'Mai sauƙi';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bayan kwanaki $n',
      one: 'gobe',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'Ka yi alamar $mistakes a wannan shafin, don haka mafi girman kimantawa ita ce «$rating».';
  }

  @override
  String get rateNoMistakes =>
      'Don yin alamar kuskure, danna kalmar na tsawon lokaci kafin ka kimanta.';

  @override
  String get weakAyahEyebrow => 'Aya da ke buƙatar ƙarfafawa';

  @override
  String get weakAyahBody =>
      'Karanta ta da ka, sannan ka bayyana ta ka kimanta.';

  @override
  String get weakAyahReveal => 'Bayyana ayar';

  @override
  String get newDoneAction => 'Na haddace darasin yau';

  @override
  String get newDoneToday => 'An gama darasin yau';

  @override
  String newPageDone(String page) {
    return 'Shafi na $page ya cika. Za a yi bitarsa kowace rana a wannan makon.';
  }

  @override
  String get progressTitle => 'Ci gaba';

  @override
  String get progressJuzTitle => 'Juz\'i';

  @override
  String get progressLegendNone => 'Ba a haddace ba';

  @override
  String get progressLegendWeak => 'Yana buƙatar bita';

  @override
  String get progressLegendStrong => 'Da ƙarfi';

  @override
  String get progressMemorized => 'An haddace';

  @override
  String get progressReviewedTotal => 'shafukan da aka yi bita';

  @override
  String get progressEmpty =>
      'Ci gabanka zai bayyana a nan bayan bitarka ta farko.';

  @override
  String progressJuzMemorized(String n) {
    return 'Juz\'i na $n, an haddace';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return 'Juz\'i na $n, ba a haddace ba';
  }

  @override
  String get moreTitle => 'Ƙari';

  @override
  String get moreSectionStudy => 'Karatu';

  @override
  String get moreSectionApp => 'Manhaja';

  @override
  String get moreMutashabihat => 'Ayoyi masu kama da juna';

  @override
  String get moreMutashabihatSub => 'Ayoyi masu kama da juna a kowane juz\'i';

  @override
  String get moreMarked => 'Ayoyin da aka yi wa alama';

  @override
  String get moreMarkedSub => 'Wuraren da ka yi wa alama don bita';

  @override
  String get moreBookmarks => 'Alamomin shafi';

  @override
  String get moreQuiz => 'Gajeren gwaji';

  @override
  String get moreQuizSub => 'Aya ta gaba da ƙarshen ayoyi';

  @override
  String get moreSearch => 'Bincika a Alƙur\'ani';

  @override
  String get moreSettings => 'Saituna';

  @override
  String get moreAbout => 'Game da manhajar';

  @override
  String get settingsTitle => 'Saituna';

  @override
  String get setSectionAppearance => 'Kamanni';

  @override
  String get setSectionMushaf => 'Mushafi';

  @override
  String get setSectionReview => 'Bita';

  @override
  String get setSectionComfort => 'Jin daɗi';

  @override
  String get setSectionData => 'Bayanai';

  @override
  String get setSectionAbout => 'Game da manhajar';

  @override
  String get setTheme => 'Jigo';

  @override
  String get themeSystem => 'Na tsarin waya';

  @override
  String get themeLight => 'Haske';

  @override
  String get themeDark => 'Duhu';

  @override
  String get setReadingTheme => 'Launin shafin mushafi';

  @override
  String get readingAuto => 'Kamar manhajar';

  @override
  String get readingPaper => 'Takarda';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingNight => 'Dare';

  @override
  String get setMushafLayout => 'Tsarin mushafi';

  @override
  String get mushafUthmani15 => 'Madina, layuka 15';

  @override
  String get mushafIndopak16 => 'IndoPak, layuka 16';

  @override
  String get mushafIndopak15 => 'IndoPak, layuka 15';

  @override
  String get mushafIndopak13 => 'IndoPak, layuka 13';

  @override
  String get setReflow => 'Rubutu mai gudana';

  @override
  String get setReflowSub =>
      'Yana ba da damar babban rubutu, ba tare da tsayayyen tsarin shafi ba.';

  @override
  String get setFontSize => 'Girman rubutu';

  @override
  String get setFontSizeSub => 'Kunna \'Rubutu mai gudana\' don canza girma.';

  @override
  String get setPageTransition => 'Juya shafi';

  @override
  String get transitionSlide => 'Zamewa';

  @override
  String get transitionTurn => 'Juya shafi';

  @override
  String get setDailyTime => 'Lokacin bita na kullum';

  @override
  String get setRetention => 'Burin riƙewa';

  @override
  String get setRetentionHelp =>
      'Babban buri yana nufin ƙarin bita da ƙarancin mantuwa. Kashi 90% ya dace da yawancin mutane.';

  @override
  String get setMemorized => 'Abin da na haddace';

  @override
  String get setNewMemorization => 'Sabuwar hadda';

  @override
  String get setTapTranslation => 'Dannawa mai tsawo tana nuna fassara';

  @override
  String get setTapTranslationSub =>
      'Idan a kashe yake, dannawa mai tsawo tana yi wa kalma alama don bita.';

  @override
  String get setColorMutashabihat => 'Sanya launi ga ayoyi masu kama';

  @override
  String get setTranslation => 'Fassara';

  @override
  String get setTranslationDefault => 'Muhammad Junagarhi (Urdu)';

  @override
  String get setHaptics => 'Girgiza';

  @override
  String get setReduceMotion => 'Rage motsi';

  @override
  String get setLanguage => 'Harshe';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'Ajiye kwafi';

  @override
  String get setBackupSub => 'Ajiye kwafin bayananka a cikin fayil.';

  @override
  String get setBackupDone => 'An ajiye kwafi';

  @override
  String get setRestore => 'Maido da kwafi';

  @override
  String get setRestoreSub => 'Dawo da bayananka daga fayil na kwafi.';

  @override
  String setRestoreDone(String file) {
    return 'An maido daga $file';
  }

  @override
  String get setRestorePick => 'Zaɓi fayil na kwafi';

  @override
  String get setRestoreConfirmTitle => 'A maido da wannan kwafin?';

  @override
  String get setRestoreConfirmBody =>
      'Fayil ɗin zai maye gurbin abin da ke wannan wayar: shafukan da aka haddace, bita, kurakurai da saituna.';

  @override
  String get setRestoreConfirm => 'Maido';

  @override
  String get setRestoreTooNew =>
      'Wannan kwafin daga sabon sigar manhajar ne. Sabunta manhajar, sannan ka sake gwadawa.';

  @override
  String get setRestoreUnknown =>
      'Wannan fayil ba kwafi ne daga wannan manhajar ba.';

  @override
  String get setRestoreProfile =>
      'Wannan fayil na ɗalibi ɗaya ne. Buɗe shi daga Halƙa.';

  @override
  String get setVersion => 'Siga';

  @override
  String get setLicenses => 'Lasisi da godiya';

  @override
  String get setLicensesSub =>
      'Rubutun haruffa, bayanai da ɗakunan karatu da aka yi amfani da su';

  @override
  String get setSourceCode => 'Lambar tushe';

  @override
  String get setPrivacy => 'Sirri';

  @override
  String get setPrivacyBody =>
      'Manhajar ba ta taɓa shiga intanet. Duk bayananka suna zama a wayarka.';

  @override
  String get trTitle => 'Canza fassara';

  @override
  String get trBody =>
      'Za ka iya loda fayil na fassara daga Tanzil a tsarin \'Text\' da maɓallin \'Loda\' da ke ƙasa.';

  @override
  String get trRestoreDefault => 'Maido da na asali';

  @override
  String get trRestored => 'An maido da fassarar asali';

  @override
  String get trLoad => 'Loda…';

  @override
  String get trPick => 'Zaɓi fayil na fassara';

  @override
  String get trInvalid => 'Fayil na fassara ba daidai ba ne';

  @override
  String get trLoaded => 'An loda fassara';

  @override
  String get readerIndex => 'Jeri';

  @override
  String get readerNextPage => 'Shafi na gaba';

  @override
  String get readerPrevPage => 'Shafi na baya';

  @override
  String get readerBookmark => 'Yi wa wannan shafin alama';

  @override
  String get readerFontSmaller => 'Ƙaramin rubutu';

  @override
  String get readerFontLarger => 'Babban rubutu';

  @override
  String get readerFontReset => 'Girman asali';

  @override
  String readerPage(String n) {
    return 'Shafi na $n';
  }

  @override
  String get tocJuz => 'Juz\'i';

  @override
  String get tocSurah => 'Surori';

  @override
  String get tocAyah => 'Aya';

  @override
  String get tocGoToAyah => 'Je zuwa aya';

  @override
  String juzN(String n) {
    return 'Juz\'i na $n';
  }

  @override
  String paraN(String n) {
    return 'Juz\'i na $n';
  }

  @override
  String get translation => 'Fassara';

  @override
  String get ruku => 'Ruku\'i';

  @override
  String rukuInPara(String n) {
    return 'Ruku\'i a cikin juz\'i: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'Ruku\'i a cikin sura: $n';
  }

  @override
  String get bookmarksTitle => 'Alamomin shafi';

  @override
  String get bookmarksEmpty => 'Babu alamar shafi tukuna';

  @override
  String get bookmarksEmptyHint =>
      'Ƙara alamar shafi daga sandar mushafi don komawa ga wani shafi.';

  @override
  String surahLabel(String name) {
    return 'Suratul $name';
  }

  @override
  String markedTitle(String juz) {
    return 'Ayoyin da aka yi wa alama · $juz';
  }

  @override
  String get markedNext => 'Juz\'i na gaba';

  @override
  String get markedPrev => 'Juz\'i na baya';

  @override
  String get markedEmpty => 'Babu ayoyin da aka yi wa alama a wannan juz\'in';

  @override
  String get mutTitle => 'Ayoyi masu kama da juna';

  @override
  String mutForJuz(String juz) {
    return 'Ayoyi masu kama da juna · $juz';
  }

  @override
  String get quizSelectTitle => 'Zaɓi juz\'i don gwaji';

  @override
  String get quizMode => 'Nau\'in gwaji';

  @override
  String get quizModeNext => 'Aya ta gaba';

  @override
  String get quizModeEnd => 'Ƙarshen aya';

  @override
  String get quizModeMix => 'Gauraye';

  @override
  String get quizStart => 'Fara gwaji';

  @override
  String get searchTitle => 'Bincika a Alƙur\'ani';

  @override
  String get searchHint => 'Rubuta kalma ko jumla…';

  @override
  String get searchWholeWord => 'Daidai da cikakkiyar kalma';

  @override
  String get searchAction => 'Bincika';

  @override
  String get searchNoResults => 'Babu sakamako';

  @override
  String get a11yMore => 'Ƙarin zaɓuɓɓuka';

  @override
  String get a11yIncrease => 'Ƙara';

  @override
  String get a11yDecrease => 'Rage';

  @override
  String get a11yDeleteSelected => 'Goge abin da aka zaɓa';

  @override
  String get a11ySelectAll => 'Zaɓi duka';

  @override
  String get a11yGoTo => 'Je can';

  @override
  String get navHalaqa => 'Halƙa';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ɗalibai $n',
      one: 'ɗalibi 1',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'Halƙa';

  @override
  String get moreHalaqaSub =>
      'Ga malami da ke bibiyar ɗalibai, ko ɗalibi da ke aika bayanansa';

  @override
  String get setTeacherMode => 'Yanayin malami';

  @override
  String get setTeacherModeSub =>
      'Halƙa tana maye gurbin Ci gaba a sandar ƙasa';

  @override
  String get halaqaIntroBody =>
      'Bibiyi ɗalibanka a wannan wayar: kowanne yana da shafukansa, bitarsa da kurakuransa. Saurari karatunsu ka yi alama inda suka yi kuskure; ana tsara musu bitarsu kai tsaye.';

  @override
  String get halaqaTurnOn => 'Kunna yanayin malami';

  @override
  String get halaqaForStudents => 'Idan kai ɗalibi ne';

  @override
  String get halaqaSendMine => 'Aika bayanaina ga malamina';

  @override
  String get halaqaSendMineSub =>
      'Fayil ɗaya da ke ɗauke da shafukanka, bitarka da kurakuranka';

  @override
  String get halaqaImport => 'Shigo da fayil na ɗalibi';

  @override
  String get halaqaAddStudent => 'Ƙara ɗalibi';

  @override
  String get halaqaEmptyTitle => 'Babu ɗalibai tukuna';

  @override
  String get halaqaEmptyBody =>
      'Ƙara ɗalibi don bibiyar haddarsa da bitarsa, ko shigo da fayil da ya aiko maka.';

  @override
  String get halaqaMe => 'Ci gabana';

  @override
  String get halaqaPeer => 'Karanta wa juna';

  @override
  String get halaqaPeerSub => 'Mutum biyu suna bi da bi a waya ɗaya';

  @override
  String get halaqaArchived => 'Ɗaliban da aka adana';

  @override
  String get halaqaStudents => 'Ɗalibai';

  @override
  String get halaqaTools => 'Kayan aiki';

  @override
  String studentDue(String pages, String minutes) {
    return '$pages yau, kusan $minutes';
  }

  @override
  String get studentNothingDue => 'Babu bita yau';

  @override
  String get studentDoneToday => 'An gama bitar yau';

  @override
  String get studentNoPages => 'Ba a saita shafukan da ya haddace ba tukuna';

  @override
  String get studentNameTitle => 'Sunan ɗalibi';

  @override
  String get studentNameHint => 'Suna';

  @override
  String get studentUnnamed => 'Ɗalibi marar suna';

  @override
  String get studentListen => 'Saurari karatunsa';

  @override
  String get studentSetPages => 'Saita shafukan da ya haddace';

  @override
  String get studentMemorized => 'Shafukan da aka haddace';

  @override
  String get studentNote => 'Bayanin malami';

  @override
  String get studentNoteSub => 'Ana nuna shi a rahoton mako';

  @override
  String get studentNoteEmpty => 'Babu bayani';

  @override
  String get studentReport => 'Rahoton mako';

  @override
  String get studentShare => 'Aika fayil na ɗalibi';

  @override
  String get studentShareSub => 'Ta WhatsApp, Telegram ko Bluetooth';

  @override
  String get studentRename => 'Canza suna';

  @override
  String get studentArchive => 'Adana ɗalibi';

  @override
  String studentArchiveTitle(String name) {
    return 'A adana $name?';
  }

  @override
  String get studentArchiveBody =>
      'Zai bar jerin; ana ajiye bayanansa kuma za ka iya dawo da shi a kowane lokaci.';

  @override
  String get studentArchiveConfirm => 'Adana';

  @override
  String get studentUnarchive => 'Dawo da shi';

  @override
  String get studentDelete => 'Goge har abada';

  @override
  String studentDeleteTitle(String name) {
    return 'A goge $name har abada?';
  }

  @override
  String get studentDeleteBody =>
      'Za a cire shafukansa, bitarsa da kurakuransa daga wannan wayar. Ba za a iya dawo da su ba.';

  @override
  String get studentDeleteConfirm => 'Goge';

  @override
  String get importTitle => 'Fayil na ɗalibi';

  @override
  String importNewBody(String name) {
    return 'Wannan fayil na “$name” ne, wanda ba ya wannan wayar tukuna.';
  }

  @override
  String get importAsStudent => 'Ƙara a matsayin ɗalibi';

  @override
  String get importIntoMe => 'Haɗa da bayanaina';

  @override
  String importMergedStudent(String name) {
    return 'An sabunta bayanan $name.';
  }

  @override
  String get importMergedMe => 'An sabunta bayananka.';

  @override
  String importAdded(String name) {
    return '$name ya shiga halƙa.';
  }

  @override
  String get importFullBackup =>
      'Wannan cikakken kwafi ne; maido da shi daga Saituna.';

  @override
  String listenTitle(String name) {
    return '$name yana karatu';
  }

  @override
  String get listenHint =>
      'Taɓa kalmar da ya manta; danna na tsawon lokaci don zaɓar nau\'in kuskure.';

  @override
  String get peerBody =>
      'Zaɓi mutum biyu: ɗaya yana karanta shafi yayin da ɗayan yake saurare yana yin alamar kurakurai, sannan su musanya.';

  @override
  String get peerFirst => 'Na farko';

  @override
  String get peerSecond => 'Na biyu';

  @override
  String get peerMe => 'Ni';

  @override
  String get peerPages => 'Shafuka ga kowanne';

  @override
  String get peerStart => 'Fara';

  @override
  String peerNothing(String name) {
    return '$name ba shi da shafukan da ya haddace tukuna.';
  }

  @override
  String peerTurn(String name) {
    return 'Mai karatu yanzu: $name';
  }

  @override
  String get peerTwoPeople => 'Zaɓi mutum biyu daban-daban.';

  @override
  String reportWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportPages => 'shafukan da aka yi bita';

  @override
  String get reportMistakes => 'kurakurai';

  @override
  String get reportTrend => 'Kurakurai cikin makonni takwas';

  @override
  String get reportWeak => 'Ayoyin da ke buƙatar kulawa';

  @override
  String get reportNoWeak => 'Babu ayoyi masu wahala a wannan makon';

  @override
  String get reportShare => 'Aika rahoto';

  @override
  String get shareFailed => 'Ba a iya buɗe menu na rabawa ba.';

  @override
  String get halaqaReceive => 'Buɗe fayil daga malamina';

  @override
  String get halaqaReceiveSub =>
      'Ana haɗa abin da malaminka ya rubuta da bayananka';

  @override
  String get modeFirstWord => 'Kalmar farko';

  @override
  String get moreSurahTest => 'Gwajin sura';

  @override
  String get moreSurahTestSub => 'Ayoyi ba bisa tsari ba daga surar da ka sani';

  @override
  String get surahTestPick => 'Zaɓi sura';

  @override
  String get surahTestPickSub => 'Daga surorin da ka haddace';

  @override
  String get surahTestNone =>
      'Babu surar da aka haddace tukuna. Saita haddarka a Saituna.';

  @override
  String get surahTestCue => 'Alama';

  @override
  String get surahTestCueNone => 'Lambar aya kawai';

  @override
  String get surahTestCueFirstWord => 'Kalmar farko';

  @override
  String get surahTestCuePrevious => 'Ayar da ta gabata';

  @override
  String get surahTestCount => 'Yawan ayoyi';

  @override
  String get surahTestPart => 'الجزء من السورة';

  @override
  String get surahTestWhole => 'السورة كاملة';

  @override
  String get surahTestFirstHalf => 'النصف الأول';

  @override
  String get surahTestSecondHalf => 'النصف الثاني';

  @override
  String get surahTestStart => 'Fara gwaji';

  @override
  String get surahTestRecite => 'Karanta ayar da ka, sannan ka bayyana ta.';

  @override
  String get surahTestBefore => 'Kafin ta:';

  @override
  String get surahTestStartsWith => 'Tana farawa da:';

  @override
  String get surahTestReveal => 'Bayyana ayar';

  @override
  String get surahTestHow => 'Yaya ya kasance?';

  @override
  String get surahTestResultTitle => 'Sakamakon gwaji';

  @override
  String surahTestResultBody(String mastered, String total) {
    return 'Ka ƙware $mastered cikin $total.';
  }

  @override
  String get surahTestWeakNote =>
      'An ƙara ayoyin da ka yi kuskure a cikinsu zuwa bitarka.';

  @override
  String get surahTestAllGood =>
      'Babu abin da za a maimaita, Allah Ya yi maka albarka.';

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
  String get tourTodayPlanTitle => 'Sabon haddace';

  @override
  String get tourTodayPlanBody =>
      'Katin farko shi ne haddacen yau. Taɓa don ganin ayoyin. Bayan ka haddace, taɓa \"Na haddace\" don rubutawa.';

  @override
  String get tourTodayReviewTitle => 'Maimaitawa';

  @override
  String get tourTodayReviewBody =>
      'A ƙasa, maimaitawa yana bin fifiko. Ana canza tsari a Saituna: mafi rauni da farko, mafi wahala, ko mafi sauƙi. Bayan kowane shafi, ka ba kanka maki.';

  @override
  String get tourMushafToolsTitle => 'Kayan Mushaf';

  @override
  String get tourMushafToolsBody =>
      'A saman Mushaf: bincike, girman rubutu, alamomi da fihirisa. Ana canza kamannin shafi a Saituna.';

  @override
  String get tourProgressDetailsTitle => 'Cikakken ci gaba';

  @override
  String get tourProgressDetailsBody =>
      'Kalanda yana launin kowace rana gwargwadon ingancin zaman. Zagayowa da nasarori suna ƙasa. Yawan maimaitawa, yawan ci gaba.';

  @override
  String get tourMoreStudyTitle => 'Kayan karatu';

  @override
  String get tourMoreStudyBody =>
      'Nan: Halaqa (ga malami ko aika rikodinka), duba karatu, saurara da maimaitawa, wasanni, ayoyi masu kama, ayoyin da aka yi alama, alamomin shafi, da jarrabawa mai sauri.';

  @override
  String get tourMoreSettingsTitle => 'Saituna';

  @override
  String get tourMoreSettingsBody =>
      'A Saituna ka canza: kamanni da harshe, tsarin Mushaf, lokacin maimaitawa na kullum, tunatarwa, da ajiyar bayanai. Daga nan kuma za ka iya sake kallon wannan rangadin.';

  @override
  String get tourTapSettingsTitle => 'Saituna';

  @override
  String get tourTapSettingsBody =>
      'Taɓa Saituna don buɗe su. Anan za ka iya canza komai.';

  @override
  String get tourSettingsTranslationTitle => 'Fassara da tafsiri';

  @override
  String get tourSettingsTranslationBody =>
      'Taɓa Fassara ka zaɓi ma\'anar aya a harshenka. Yana bayyana idan ka riƙe aya na daɗewa a Mushaf.';

  @override
  String get tourSettingsTeacherTitle => 'Yanayin malami';

  @override
  String get tourSettingsTeacherBody =>
      'Idan kai malami ne, kunna Yanayin malami: Halaqa tana maye gurbin Ci gaba, kuma kana bin ɗalibanka tare da ba karatunsu maki.';
}
