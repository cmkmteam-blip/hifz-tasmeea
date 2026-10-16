// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AI Hifz & Tasmeea';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get start => 'Start';

  @override
  String get skip => 'Skip';

  @override
  String get change => 'Change';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loading => 'Loading';

  @override
  String get errorGeneric => 'That didn\'t work. Please try again.';

  @override
  String errorWithDetail(String detail) {
    return 'That didn\'t work: $detail';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';

  @override
  String get navToday => 'Today';

  @override
  String get navMushaf => 'Mushaf';

  @override
  String get navProgress => 'Progress';

  @override
  String get navMore => 'More';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi\' al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi\' al-Akhir';

  @override
  String get hijriMonth5 => 'Jumada al-Ula';

  @override
  String get hijriMonth6 => 'Jumada al-Akhirah';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Sha\'ban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qa\'dah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year AH';
  }

  @override
  String get greetMorning => 'Good morning';

  @override
  String get greetAfternoon => 'Good afternoon';

  @override
  String get greetEvening => 'Good evening';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n juz',
      one: '1 juz',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n surahs',
      one: '1 surah',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mistakes',
      one: '1 mistake',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'Hifz & Tasmeea';

  @override
  String get onbWelcomeBody =>
      'A calm daily plan to memorize new ayahs and review what you know, and it listens to your recitation on your phone, offline.';

  @override
  String get onbMemorizedTitle => 'What have you memorized?';

  @override
  String get onbMemorizedBody =>
      'Choose what you know. You can change this later in Settings.';

  @override
  String get onbByJuz => 'By juz';

  @override
  String get onbBySurah => 'By surah';

  @override
  String get onbAll => 'The whole Quran';

  @override
  String get onbClear => 'Clear';

  @override
  String onbSelected(String amount) {
    return 'Selected: $amount';
  }

  @override
  String get onbTimeTitle => 'How much time for review each day?';

  @override
  String get onbTimeBody => 'We fit your review into this time, never more.';

  @override
  String onbMinutesShort(String n) {
    return '$n min';
  }

  @override
  String get onbNewTitle => 'Are you memorizing something new?';

  @override
  String get onbNewBody =>
      'Tell us where you are and how much you learn a day, and we add a short review for it.';

  @override
  String get onbNewNo => 'No, review only';

  @override
  String get onbNewYes => 'Yes, I memorize';

  @override
  String get onbNewWhere => 'Where are you now?';

  @override
  String get onbNewPerDay => 'How much a day?';

  @override
  String get onbReadyTitle => 'Today\'s review is ready';

  @override
  String get onbReadyBody => 'Here is your plan. You can change it any time.';

  @override
  String get onbSummaryMemorized => 'Memorized';

  @override
  String get onbSummaryTime => 'Review time';

  @override
  String get onbSummaryNew => 'New memorization';

  @override
  String get onbSummaryNone => 'None';

  @override
  String onbPerDay(String amount) {
    return '$amount a day';
  }

  @override
  String get onbGoToday => 'Open today\'s review';

  @override
  String get onbNothingSelected =>
      'Choose at least one juz, or skip this step.';

  @override
  String todayTiers(String recent, String older) {
    return 'Recent: $recent · Older: $older';
  }

  @override
  String todaySession(String pages) {
    return '$pages to review';
  }

  @override
  String todayAbout(String minutes) {
    return 'About $minutes';
  }

  @override
  String get todayStart => 'Start today\'s review';

  @override
  String get todayContinue => 'Continue review';

  @override
  String get todayDoneTitle => 'Today\'s review is done';

  @override
  String get todayDoneBlessing => 'May Allah bless your memorization.';

  @override
  String get todayExtra => 'Extra review';

  @override
  String get todayEmptyTitle => 'Start by choosing what you\'ve memorized';

  @override
  String get todayEmptyBody => 'We build a daily review from what you know.';

  @override
  String get todayEmptyAction => 'Choose what you know';

  @override
  String get todayNewTitle => 'New memorization';

  @override
  String todayNewDetail(String lines, String page) {
    return '$lines from page $page';
  }

  @override
  String get todayOpenNew => 'Open';

  @override
  String get statStreak => 'day streak';

  @override
  String get statMemorized => 'pages memorized';

  @override
  String todayBacklog(String days) {
    return 'There is a lot to catch up on, so we spread it over $days.';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'Page $x of $n';
  }

  @override
  String get sessionNextPage => 'Next page';

  @override
  String get sessionFinish => 'Finish';

  @override
  String get sessionFinishedTitle => 'Well done';

  @override
  String sessionFinishedBody(String pages) {
    return 'You reviewed $pages today.';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return '$pages and $ayahs to review';
  }

  @override
  String get statRetention => 'retention';

  @override
  String sessionItemOf(String x, String n) {
    return '$x of $n';
  }

  @override
  String get sessionRecent => 'Learned this week';

  @override
  String get sessionOlder => 'Older';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'Today: $review review pages for $fresh new. The usual pace is about $ratio review pages for each new page. A suggestion only.';
  }

  @override
  String get sessionRate => 'Rate this page';

  @override
  String get sessionRateAyah => 'Rate this ayah';

  @override
  String get mistakeSheetTitle => 'Mistake type';

  @override
  String get mistakeSheetBody =>
      'The type shows in the page summary and on the word. It does not change the rating or the review date.';

  @override
  String get mistakeForgot => 'Forgot';

  @override
  String get mistakeMutashabih => 'Mixed up with a similar verse';

  @override
  String get mistakeHesitation => 'Hesitation';

  @override
  String get mistakePronunciation => 'Vowel or pronunciation';

  @override
  String get mistakeAdded => 'Added word';

  @override
  String get mistakeMarked => 'Mistake';

  @override
  String mistakesCleared(String mistakes) {
    return '$mistakes cleared after three clean reviews.';
  }

  @override
  String get modeRead => 'Read';

  @override
  String get modeHide => 'Hide';

  @override
  String get modeFirstLetter => 'First letter';

  @override
  String get modeWordByWord => 'Word by word';

  @override
  String get modeNextAyah => 'Next ayah';

  @override
  String get modeFillGap => 'Fill the gap';

  @override
  String get modeAyahEnding => 'Ayah ending';

  @override
  String get hideByLine => 'Line by line';

  @override
  String get hideByAyah => 'Ayah by ayah';

  @override
  String get recallReveal => 'Reveal';

  @override
  String get recallRevealHint =>
      'Drag down, or tap what is hidden, to reveal it.';

  @override
  String get sessionDonePage => 'Page done';

  @override
  String get resultHints => 'Hints';

  @override
  String get resultClean => 'No mistakes';

  @override
  String get resultAccuracy => 'Accuracy';

  @override
  String get setRecallMode => 'Review mode';

  @override
  String get setGapRatio => 'Blanks in “Fill the gap”';

  @override
  String get setShowMistakes => 'Show my mistakes in the mushaf';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'Similar verses';

  @override
  String get mutWhereTitle => 'Where is this ayah from?';

  @override
  String get mutCompleteTitle => 'Complete it for this place';

  @override
  String get mutDifferenceTitle => 'What differs between them?';

  @override
  String get mutDifferenceBody =>
      'Recall the differences, then reveal them and rate.';

  @override
  String get mutRevealDiff => 'Reveal the differences';

  @override
  String get mutCorrect => 'Right, this is the place.';

  @override
  String mutWrong(String place) {
    return 'This ayah is from $place';
  }

  @override
  String get mutNext => 'Next';

  @override
  String get mutPracticeGroup => 'Practice these verses';

  @override
  String mutHubSub(String groups) {
    return '$groups in what you know';
  }

  @override
  String mutHubDue(String groups) {
    return '$groups to practice today';
  }

  @override
  String get mutHubStart => 'Start practice';

  @override
  String get mutHubEmpty =>
      'No similar verses in what you know yet. Add what you have memorized to see them here.';

  @override
  String get mutHubByJuz => 'By juz';

  @override
  String get mutMarkerLabel => 'This ayah has similar verses; tap to see them';

  @override
  String get reminderTitle => 'Today\'s review';

  @override
  String reminderBody(String pages, String minutes) {
    return '$pages today, about $minutes.';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'A short review of a few ayahs, about $minutes.';
  }

  @override
  String get reminderChannel => 'Review reminder';

  @override
  String get reminderChannelDescription =>
      'A quiet reminder at your chosen time, only when you have something to review.';

  @override
  String get setReminder => 'Daily reminder';

  @override
  String get setReminderOff => 'Off';

  @override
  String get setReminderBody =>
      'We remind you at this time only when you have something to review. Nothing leaves your phone.';

  @override
  String get setReminderOn => 'Turn on';

  @override
  String get setReminderStop => 'Turn off';

  @override
  String get setReminderTime => 'Change the time';

  @override
  String get setReviewOrder => 'Review order';

  @override
  String get setReviewOrderHelp =>
      'How due pages are ordered in the Today tab.';

  @override
  String get orderWeakest => 'Weakest first';

  @override
  String get orderHardest => 'Hardest first';

  @override
  String get orderEasiest => 'Easiest first';

  @override
  String get progressDayQualityTitle => 'Daily quality this month';

  @override
  String get dayQualityExcellent => 'Excellent';

  @override
  String get dayQualityGood => 'Good';

  @override
  String get dayQualityFair => 'Fair';

  @override
  String get dayQualityNeedsWork => 'Needs practice';

  @override
  String get progressCycleTitle => 'Cycles';

  @override
  String get progressCycleHistory => 'Completed cycles, by date';

  @override
  String progressCycleStatus(String completed, String percent) {
    return '$completed completed · $percent of this cycle';
  }

  @override
  String get progressAchievements => 'Milestones';

  @override
  String get achFirstPage => 'First page';

  @override
  String get achTenPages => '10 pages';

  @override
  String get achFiftyPages => '50 pages';

  @override
  String get achHundredPages => '100 pages';

  @override
  String get achWeek => '7-day streak';

  @override
  String get achMonth => '30-day streak';

  @override
  String get achFirstCycle => 'First full cycle';

  @override
  String get moreListen => 'Listen and repeat';

  @override
  String get moreListenSub =>
      'Hear each ayah, repeat it, then recite it from memory';

  @override
  String get audioListenTitle => 'Listen and repeat';

  @override
  String get listenIntro =>
      'Import a reciter\'s files (a ZIP with one file per ayah), pick a range, then listen and repeat.';

  @override
  String get listenNoAudio =>
      'No reciter files yet. Import a ZIP with per-ayah files (such as 002255.mp3).';

  @override
  String get listenImport => 'Import reciter files';

  @override
  String get listenReciter => 'Reciter';

  @override
  String get listenFrom => 'From ayah';

  @override
  String get listenTo => 'To ayah';

  @override
  String get listenEach => 'Each ayah repeats';

  @override
  String get listenRange => 'The range repeats';

  @override
  String listenNow(String ayah) {
    return 'Now: ayah $ayah';
  }

  @override
  String listenRecite(String ayah) {
    return 'Recite ayah $ayah from memory';
  }

  @override
  String get listenMissing =>
      'Some ayahs in this range are not in this reciter\'s files.';

  @override
  String get listenPlay => 'Play';

  @override
  String get listenStop => 'Stop';

  @override
  String get tourWelcomeTitle => 'Welcome';

  @override
  String get tourWelcomeBody =>
      'A short tour of the main parts of the app. Each step points at the place, then you carry on alone.';

  @override
  String get tourTodayTitle => 'Today';

  @override
  String get tourTodayBody =>
      'Your plan for the day: new memorization and review. Open this screen every day to see what to do.';

  @override
  String get tourMushafTitle => 'Mushaf';

  @override
  String get tourMushafBody =>
      'This is the Mushaf. Tap the Mushaf tab to open it.';

  @override
  String get tourMistakeTitle => 'Logging mistakes';

  @override
  String get tourMistakeBody =>
      'In the Mushaf: long-press a word to log a mistake, or an ayah to listen to it or see its meaning.';

  @override
  String get tourProgressTitle => 'Progress';

  @override
  String get tourProgressBody =>
      'See your progress here: days, statistics and achievements. Tap the tab to open it.';

  @override
  String get tourMoreTitle => 'More';

  @override
  String get tourMoreBody =>
      'Here: listen and repeat, games, similar verses and settings. Tap the tab to open it.';

  @override
  String get tourFinishTitle => 'All set';

  @override
  String get tourFinishBody =>
      'You can replay the tour from More, then Settings. Good luck.';

  @override
  String get tourTapHint => 'Tap the highlighted spot';

  @override
  String get tourNext => 'Next';

  @override
  String get tourFinish => 'Done';

  @override
  String get tourSkip => 'Skip';

  @override
  String get settingsTour => 'App tour';

  @override
  String get settingsTourSub => 'Show the tour again';

  @override
  String get mushafListenAyah => 'Listen';

  @override
  String get listenCredit =>
      'Reciter: Saad Al-Ghamdi (public domain per the source). Timings: Qur\'anic Universal Audio, CC BY 4.0.';

  @override
  String get listenImportEmpty => 'No ayah files found in the chosen ZIP.';

  @override
  String get listenBundledName => 'Saad Al-Ghamdi (in the app)';

  @override
  String get mistakeLogTitle => 'Your mistakes in this group';

  @override
  String get mistakeWordLabel => 'Wrong word';

  @override
  String get mistakeWordNone => 'No word chosen';

  @override
  String get mistakeGroupNote => 'Note on this group';

  @override
  String get mistakeLogEmpty => 'No mistakes logged here yet.';

  @override
  String get mistakeLogAction => 'Log a mistake in this ayah';

  @override
  String get mistakeRepeatTitle => 'Ayahs you keep slipping on';

  @override
  String mistakeRepeatItem(String ref, String count) {
    return '$ref · $count mistakes';
  }

  @override
  String mistakeLogAyah(String number) {
    return 'Ayah $number';
  }

  @override
  String get setReminderSlot1 => 'First time';

  @override
  String get setReminderSlot2 => 'Second time';

  @override
  String get setReminderAdd => 'Add a second time';

  @override
  String get setReminderRemove => 'Remove the second time';

  @override
  String get setReminderAdvice =>
      'Suggested: right after Fajr or after Maghrib.';

  @override
  String get setReminderDenied =>
      'Notifications aren\'t allowed. You can allow them in your phone\'s settings.';

  @override
  String get progressDailyTitle => 'Last 30 days';

  @override
  String progressDailyCaption(String pages) {
    return 'About $pages a day';
  }

  @override
  String get progressMistakesTitle => 'Mistakes, week by week';

  @override
  String progressMistakesCaption(String mistakes) {
    return '$mistakes in the last 8 weeks';
  }

  @override
  String get progressTopTitle => 'Most-missed ayahs';

  @override
  String get progressTopEmpty => 'No mistakes recorded yet.';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'How did this page go?';

  @override
  String get rateAyahPrompt => 'How did this ayah go?';

  @override
  String get rateAgain => 'Mistake';

  @override
  String get rateHard => 'Needed a hint';

  @override
  String get rateGood => 'Mastered';

  @override
  String get rateEasy => 'Easy';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $n days',
      one: 'tomorrow',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'You marked $mistakes on this page, so the highest rating is $rating.';
  }

  @override
  String get rateNoMistakes =>
      'To mark a mistake, long-press the word before rating.';

  @override
  String get weakAyahEyebrow => 'An ayah to strengthen';

  @override
  String get weakAyahBody => 'Recite it from memory, then reveal it and rate.';

  @override
  String get weakAyahReveal => 'Reveal the ayah';

  @override
  String get newDoneAction => 'Record memorization';

  @override
  String get newDoneToday => 'Today\'s portion is done';

  @override
  String newPageDone(String page) {
    return 'Page $page is complete. It will be reviewed daily this week.';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressJuzTitle => 'Juz';

  @override
  String get progressLegendNone => 'Not memorized';

  @override
  String get progressLegendWeak => 'Needs review';

  @override
  String get progressLegendStrong => 'Strong';

  @override
  String get progressMemorized => 'Memorized';

  @override
  String get progressReviewedTotal => 'pages reviewed';

  @override
  String get progressEmpty =>
      'Your progress appears here after your first review.';

  @override
  String progressJuzMemorized(String n) {
    return 'Juz $n, memorized';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return 'Juz $n, not memorized';
  }

  @override
  String get moreTitle => 'More';

  @override
  String get moreSectionStudy => 'Study';

  @override
  String get moreSectionApp => 'App';

  @override
  String get moreMutashabihat => 'Similar verses';

  @override
  String get moreMutashabihatSub => 'Similar verses in each juz';

  @override
  String get moreMarked => 'Marked ayahs';

  @override
  String get moreMarkedSub => 'Places you marked for review';

  @override
  String get moreBookmarks => 'Bookmarks';

  @override
  String get moreQuiz => 'Quick quiz';

  @override
  String get moreQuizSub => 'Next ayah and ayah endings';

  @override
  String get moreSearch => 'Search the Quran';

  @override
  String get moreSettings => 'Settings';

  @override
  String get moreAbout => 'About';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get setSectionAppearance => 'Appearance';

  @override
  String get setSectionMushaf => 'Mushaf';

  @override
  String get setSectionReview => 'Review';

  @override
  String get setSectionComfort => 'Comfort';

  @override
  String get setSectionData => 'Data';

  @override
  String get setSectionAbout => 'About';

  @override
  String get setTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get setReadingTheme => 'Mushaf page color';

  @override
  String get readingAuto => 'Same as app';

  @override
  String get readingPaper => 'Paper';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingNight => 'Night';

  @override
  String get setMushafLayout => 'Mushaf layout';

  @override
  String get mushafUthmani15 => 'Madinah, 15 lines';

  @override
  String get mushafIndopak16 => 'IndoPak, 16 lines';

  @override
  String get mushafIndopak15 => 'IndoPak, 15 lines';

  @override
  String get mushafIndopak13 => 'IndoPak, 13 lines';

  @override
  String get setReflow => 'Reflow text';

  @override
  String get setReflowSub =>
      'Allows larger text, without the fixed page layout.';

  @override
  String get setFontSize => 'Font size';

  @override
  String get setFontSizeSub => 'Turn on \'Reflow text\' to change the size.';

  @override
  String get setPageTransition => 'Page turn';

  @override
  String get transitionSlide => 'Slide';

  @override
  String get transitionTurn => 'Page turn';

  @override
  String get setDailyTime => 'Daily review time';

  @override
  String get setRetention => 'Target retention';

  @override
  String get setRetentionHelp =>
      'A higher target means more review and less forgetting. 90% suits most people.';

  @override
  String get setMemorized => 'What I have memorized';

  @override
  String get setNewMemorization => 'New memorization';

  @override
  String get setTapTranslation => 'Long press shows translation';

  @override
  String get setTapTranslationSub =>
      'When off, a long press marks the word for review.';

  @override
  String get setColorMutashabihat => 'Color similar verses';

  @override
  String get setTranslation => 'Translation';

  @override
  String get setTranslationDefault => 'Muhammad Junagarhi (Urdu)';

  @override
  String get setHaptics => 'Haptics';

  @override
  String get setReduceMotion => 'Reduce motion';

  @override
  String get setLanguage => 'Language';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'Back up';

  @override
  String get setBackupSub => 'Save a copy of your data to a file.';

  @override
  String get setBackupDone => 'Backup saved';

  @override
  String get setRestore => 'Restore a backup';

  @override
  String get setRestoreSub => 'Bring back your data from a backup file.';

  @override
  String setRestoreDone(String file) {
    return 'Restored from $file';
  }

  @override
  String get setRestorePick => 'Choose the backup file';

  @override
  String get setRestoreConfirmTitle => 'Restore this backup?';

  @override
  String get setRestoreConfirmBody =>
      'The file replaces what is on this phone: memorized pages, reviews, mistakes and settings.';

  @override
  String get setRestoreConfirm => 'Restore';

  @override
  String get setRestoreTooNew =>
      'This backup comes from a newer version of the app. Update the app, then try again.';

  @override
  String get setRestoreUnknown => 'This file isn\'t a backup from this app.';

  @override
  String get setRestoreProfile =>
      'This is a single student file. Open it from Halaqa.';

  @override
  String get setVersion => 'Version';

  @override
  String get setLicenses => 'Licenses & credits';

  @override
  String get setLicensesSub => 'Fonts, data and libraries used';

  @override
  String get setSourceCode => 'Source code';

  @override
  String get setPrivacy => 'Privacy';

  @override
  String get setPrivacyBody =>
      'The app never goes online. All your data stays on your phone.';

  @override
  String get trTitle => 'Change translation';

  @override
  String get trBody =>
      'You can load a translation file from Tanzil in \'Text\' format with the \'Load\' button below.';

  @override
  String get trRestoreDefault => 'Restore default';

  @override
  String get trRestored => 'Default translation restored';

  @override
  String get trLoad => 'Load…';

  @override
  String get trPick => 'Choose the translation file';

  @override
  String get trInvalid => 'Invalid translation file';

  @override
  String get trLoaded => 'Translation loaded';

  @override
  String get readerIndex => 'Index';

  @override
  String get readerNextPage => 'Next page';

  @override
  String get readerPrevPage => 'Previous page';

  @override
  String get readerBookmark => 'Bookmark this page';

  @override
  String get readerFontSmaller => 'Smaller text';

  @override
  String get readerFontLarger => 'Larger text';

  @override
  String get readerFontReset => 'Default size';

  @override
  String readerPage(String n) {
    return 'Page $n';
  }

  @override
  String get tocJuz => 'Juz';

  @override
  String get tocSurah => 'Surahs';

  @override
  String get tocAyah => 'Ayah';

  @override
  String get tocGoToAyah => 'Go to ayah';

  @override
  String juzN(String n) {
    return 'Juz $n';
  }

  @override
  String paraN(String n) {
    return 'Para $n';
  }

  @override
  String get translation => 'Translation';

  @override
  String get ruku => 'Ruku';

  @override
  String rukuInPara(String n) {
    return 'Ruku in para: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'Ruku in surah: $n';
  }

  @override
  String get bookmarksTitle => 'Bookmarks';

  @override
  String get bookmarksEmpty => 'No bookmarks yet';

  @override
  String get bookmarksEmptyHint =>
      'Add a bookmark from the mushaf bar to come back to a page.';

  @override
  String surahLabel(String name) {
    return 'Surah $name';
  }

  @override
  String markedTitle(String juz) {
    return 'Marked ayahs · $juz';
  }

  @override
  String get markedNext => 'Next juz';

  @override
  String get markedPrev => 'Previous juz';

  @override
  String get markedEmpty => 'No marked ayahs in this juz';

  @override
  String get mutTitle => 'Similar verses';

  @override
  String mutForJuz(String juz) {
    return 'Similar verses · $juz';
  }

  @override
  String get quizSelectTitle => 'Choose surah and ayahs';

  @override
  String get quizMode => 'Quiz type';

  @override
  String get quizModeNext => 'Next ayah';

  @override
  String get quizModeEnd => 'Ayah ending';

  @override
  String get quizModeMix => 'Mixed';

  @override
  String get quizStart => 'Start quiz';

  @override
  String get searchTitle => 'Search the Quran';

  @override
  String get searchHint => 'Type a word or phrase…';

  @override
  String get searchWholeWord => 'Match whole word';

  @override
  String get searchAction => 'Search';

  @override
  String get searchNoResults => 'No matches';

  @override
  String get a11yMore => 'More options';

  @override
  String get a11yIncrease => 'Increase';

  @override
  String get a11yDecrease => 'Decrease';

  @override
  String get a11yDeleteSelected => 'Delete selected';

  @override
  String get a11ySelectAll => 'Select all';

  @override
  String get a11yGoTo => 'Go to it';

  @override
  String get navHalaqa => 'Halaqa';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'Halaqa';

  @override
  String get moreHalaqaSub =>
      'For a teacher following students, or a student sending their record';

  @override
  String get setTeacherMode => 'Teacher mode';

  @override
  String get setTeacherModeSub =>
      'Halaqa takes the place of Progress in the bottom bar';

  @override
  String get halaqaIntroBody =>
      'Follow your students on this phone: each has their own pages, reviews and mistakes. Listen to their recitation and mark where they slip; their review is scheduled for them.';

  @override
  String get halaqaTurnOn => 'Turn on teacher mode';

  @override
  String get halaqaForStudents => 'If you are a student';

  @override
  String get halaqaSendMine => 'Send my record to my teacher';

  @override
  String get halaqaSendMineSub =>
      'One file with your pages, reviews and mistakes';

  @override
  String get halaqaImport => 'Import a student file';

  @override
  String get halaqaAddStudent => 'Add a student';

  @override
  String get halaqaEmptyTitle => 'No students yet';

  @override
  String get halaqaEmptyBody =>
      'Add a student to follow their memorization and review, or import a file they sent you.';

  @override
  String get halaqaMe => 'My progress';

  @override
  String get halaqaPeer => 'Recite to each other';

  @override
  String get halaqaPeerSub => 'Two people take turns on one phone';

  @override
  String get halaqaArchived => 'Archived students';

  @override
  String get halaqaStudents => 'Students';

  @override
  String get halaqaTools => 'Tools';

  @override
  String studentDue(String pages, String minutes) {
    return '$pages today, about $minutes';
  }

  @override
  String get studentNothingDue => 'Nothing to review today';

  @override
  String get studentDoneToday => 'Today\'s review is done';

  @override
  String get studentNoPages => 'Memorized pages not set yet';

  @override
  String get studentNameTitle => 'Student\'s name';

  @override
  String get studentNameHint => 'Name';

  @override
  String get studentUnnamed => 'Unnamed student';

  @override
  String get studentListen => 'Listen to their recitation';

  @override
  String get studentSetPages => 'Set their memorized pages';

  @override
  String get studentMemorized => 'Memorized pages';

  @override
  String get studentNote => 'Teacher\'s note';

  @override
  String get studentNoteSub => 'Shown on the weekly report';

  @override
  String get studentNoteEmpty => 'No note';

  @override
  String get studentReport => 'Weekly report';

  @override
  String get studentShare => 'Send the student file';

  @override
  String get studentShareSub => 'By WhatsApp, Telegram or Bluetooth';

  @override
  String get studentRename => 'Rename';

  @override
  String get studentArchive => 'Archive student';

  @override
  String studentArchiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get studentArchiveBody =>
      'They leave the list; their data is kept and you can bring them back any time.';

  @override
  String get studentArchiveConfirm => 'Archive';

  @override
  String get studentUnarchive => 'Bring back';

  @override
  String get studentDelete => 'Delete for good';

  @override
  String studentDeleteTitle(String name) {
    return 'Delete $name for good?';
  }

  @override
  String get studentDeleteBody =>
      'Their pages, reviews and mistakes are removed from this phone. This cannot be undone.';

  @override
  String get studentDeleteConfirm => 'Delete';

  @override
  String get importTitle => 'Student file';

  @override
  String importNewBody(String name) {
    return 'This file is for “$name”, who isn\'t on this phone yet.';
  }

  @override
  String get importAsStudent => 'Add as a student';

  @override
  String get importIntoMe => 'Merge into my record';

  @override
  String importMergedStudent(String name) {
    return '$name\'s record was updated.';
  }

  @override
  String get importMergedMe => 'Your record was updated.';

  @override
  String importAdded(String name) {
    return '$name joined the halaqa.';
  }

  @override
  String get importFullBackup =>
      'This is a full backup; restore it from Settings.';

  @override
  String listenTitle(String name) {
    return '$name reciting';
  }

  @override
  String get listenHint =>
      'Tap a word they forgot; long-press to choose the kind of mistake.';

  @override
  String get peerBody =>
      'Choose two people: one recites a page while the other listens and marks mistakes, then they swap.';

  @override
  String get peerFirst => 'First';

  @override
  String get peerSecond => 'Second';

  @override
  String get peerMe => 'Me';

  @override
  String get peerPages => 'Pages each';

  @override
  String get peerStart => 'Start';

  @override
  String peerNothing(String name) {
    return '$name has no memorized pages yet.';
  }

  @override
  String peerTurn(String name) {
    return 'Reciting now: $name';
  }

  @override
  String get peerTwoPeople => 'Choose two different people.';

  @override
  String reportWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportPages => 'pages reviewed';

  @override
  String get reportMistakes => 'mistakes';

  @override
  String get reportTrend => 'Mistakes over eight weeks';

  @override
  String get reportWeak => 'Ayahs that need care';

  @override
  String get reportNoWeak => 'No difficult ayahs this week';

  @override
  String get reportShare => 'Send the report';

  @override
  String get shareFailed => 'Couldn\'t open the share sheet.';

  @override
  String get halaqaReceive => 'Open a file from my teacher';

  @override
  String get halaqaReceiveSub =>
      'What your teacher recorded is merged into your record';

  @override
  String get modeFirstWord => 'First word';

  @override
  String get moreSurahTest => 'Surah test';

  @override
  String get moreSurahTestSub => 'Random ayahs from a surah you know';

  @override
  String get surahTestPick => 'Choose a surah';

  @override
  String get surahTestPickSub => 'From the surahs you have memorized';

  @override
  String get surahTestNone =>
      'No memorized surahs yet. Set what you know in Settings.';

  @override
  String get surahTestCue => 'Cue';

  @override
  String get surahTestCueNone => 'Ayah number only';

  @override
  String get surahTestCueFirstWord => 'First word';

  @override
  String get surahTestCuePrevious => 'Previous ayah';

  @override
  String get surahTestCount => 'Number of ayahs';

  @override
  String get surahTestPart => 'Part of the surah';

  @override
  String get surahTestWhole => 'Whole surah';

  @override
  String get surahTestFirstHalf => 'First half';

  @override
  String get surahTestSecondHalf => 'Second half';

  @override
  String get surahTestStart => 'Start the test';

  @override
  String get surahTestRecite => 'Recite the ayah from memory, then reveal it.';

  @override
  String get surahTestBefore => 'Before it:';

  @override
  String get surahTestStartsWith => 'Starts with:';

  @override
  String get surahTestReveal => 'Reveal the ayah';

  @override
  String get surahTestHow => 'How did it go?';

  @override
  String get surahTestResultTitle => 'Test result';

  @override
  String surahTestResultBody(String mastered, String total) {
    return 'You mastered $mastered of $total.';
  }

  @override
  String get surahTestWeakNote =>
      'The ayahs you missed were added to your review.';

  @override
  String get surahTestAllGood => 'Nothing to repeat, may Allah bless you.';

  @override
  String get tasmeeTitle => 'Recitation check';

  @override
  String get tasmeeIntro =>
      'Choose the surah and range, then recite from memory. The checker finds correct, missing and wrong words and shows an evaluation per ayah. Your audio stays on this phone and is not saved or sent.';

  @override
  String get tasmeeNotInstalledTitle => 'The recitation model is needed first';

  @override
  String get tasmeeNotInstalledBody =>
      'The model is downloaded once from Google Play when you tap the button. The app checks the file\'s fingerprint before using it. The app itself never connects to the internet.';

  @override
  String get tasmeeDownloadModel => 'Download the model (132 MB)';

  @override
  String get randomRecitationButton => 'Random recitation (Saad Al-Ghamdi)';

  @override
  String get randomRecitationTitle => 'Random recitation';

  @override
  String get randomRecitationPlay => 'Play';

  @override
  String get randomRecitationStop => 'Stop';

  @override
  String get randomRecitationNext => 'Another surah';

  @override
  String get randomRecitationNoAudio =>
      'The recitation is not downloaded yet. Download it from the listen screen, then come back.';

  @override
  String get randomRecitationOpenListen => 'Open the listen screen';

  @override
  String get listenDownloadAudio =>
      'Download Saad Al-Ghamdi\'s recitation (162 MB)';

  @override
  String get tasmeeImportModel => 'Choose the model file';

  @override
  String get tasmeeWrongFile => 'This is not the right model file.';

  @override
  String get tasmeeHashMismatch =>
      'The file\'s fingerprint does not match the approved model. Nothing was copied.';

  @override
  String get tasmeeSurah => 'Surah';

  @override
  String get tasmeeAyah => 'Ayah';

  @override
  String get tasmeeRecord => 'Start reciting';

  @override
  String get tasmeeStop => 'Finish';

  @override
  String get tasmeeListening => 'Listening…';

  @override
  String get tasmeeProcessing => 'Checking…';

  @override
  String get tasmeePermissionTitle => 'Microphone permission';

  @override
  String get tasmeePermissionBody =>
      'We need the microphone to hear your recitation. Audio is processed only on this phone, is never sent anywhere, and is not saved.';

  @override
  String get tasmeePermissionContinue => 'Continue';

  @override
  String get tasmeePermissionDenied => 'Microphone permission was not granted.';

  @override
  String get tasmeeCancel => 'Cancel';

  @override
  String get tasmeeClose => 'Close';

  @override
  String get tasmeeEmptyTranscript =>
      'I heard nothing. Try again, a little louder.';

  @override
  String get tasmeeFailed => 'The recitation could not be checked.';

  @override
  String get tasmeeModelLicence => 'Model licence';

  @override
  String get tasmeeResultTitle => 'Result';

  @override
  String tasmeeAccuracy(String percent) {
    return 'Accuracy $percent%';
  }

  @override
  String get tasmeeCountCorrect => 'correct';

  @override
  String get tasmeeCountMissing => 'missing';

  @override
  String get tasmeeCountSubstituted => 'substituted';

  @override
  String get tasmeeCountAdded => 'added';

  @override
  String get tasmeeDisclaimer =>
      'The checker is an aid and does not replace a teacher. Hafs only.';

  @override
  String get tasmeeFrom => 'From ayah';

  @override
  String get tasmeeTo => 'To ayah';

  @override
  String get tasmeeHiddenNote =>
      'Recite from memory. The text stays hidden while you recite; the evaluation appears when you finish.';

  @override
  String tasmeeLiveAlert(String ayah, String word) {
    return 'Alert: mistake in ayah $ayah, word “$word”';
  }

  @override
  String get tasmeeEvaluationTitle => 'Evaluation';

  @override
  String get tasmeeDoubtNote =>
      'Words marked “doubt” are not counted as mistakes until you tap them to confirm.';

  @override
  String tasmeeRepeatsNote(String count) {
    return 'You recited the range $count times in a row; only the first pass was checked.';
  }

  @override
  String get tasmeeOpenAyah => 'Open in the Mushaf';

  @override
  String tasmeeAyahHeader(String n) {
    return 'Ayah $n';
  }

  @override
  String get tasmeeRestart => 'New recitation';

  @override
  String get mistakeForgotHint => 'You forgot the word. Solid line under it.';

  @override
  String get mistakeMutashabihHint =>
      'You said it from a similar ayah. Double line under it.';

  @override
  String get mistakeHesitationHint =>
      'You paused or stumbled but did not forget. Dashed line under it.';

  @override
  String get mistakePronunciationHint =>
      'Wrong pronunciation or vowel marks. Dotted line under it.';

  @override
  String get mistakeAddedHint =>
      'You said a word that is not in the ayah. Wavy line under it.';

  @override
  String get practiceSurah => 'Surah';

  @override
  String get practiceFrom => 'From ayah';

  @override
  String get practiceTo => 'To ayah';

  @override
  String get practicePickFirst => 'Choose a surah first';

  @override
  String get practiceNote =>
      'Page tests show the pages that hold these ayahs. The surah test asks only the chosen ayahs.';

  @override
  String get moreGames => 'Mini games';

  @override
  String get moreGamesSub =>
      'Short games that warm up memory before you memorize';

  @override
  String get gamesIntro =>
      'Pick a surah, then a game. Ayahs appear here only to warm up, not as a test.';

  @override
  String get gamesMixed => 'Mixed games';

  @override
  String get gamesStart => 'Start';

  @override
  String get gamesRoundsNote => 'Five rounds each game';

  @override
  String get gamesEmpty =>
      'This surah is too short for this game. Pick a longer surah or another game.';

  @override
  String get gameReorderTitle => 'Put the words in order';

  @override
  String get gameReorderSub =>
      'The words are shuffled. Put them back in the ayah order.';

  @override
  String get gameReorderHint =>
      'Tap the words in order. Tap a word at the top to put it back.';

  @override
  String get gameFillTitle => 'Fill the gap';

  @override
  String get gameFillSub => 'One word is missing. Pick the right one.';

  @override
  String get gameNextTitle => 'Next ayah';

  @override
  String get gameNextSub => 'Read the ayah, pick the full ayah after it';

  @override
  String get gameLastNextTitle => 'Previous ayah';

  @override
  String get gameLastNextSub =>
      'Read the ayah, pick the full ayah that comes before it';

  @override
  String get gameWhichTitle => 'Ayah number';

  @override
  String get gameWhichSub => 'Read how the ayah begins, pick its number';

  @override
  String get gameOpeningTitle => 'Which ayah is it?';

  @override
  String get gameOpeningSub => 'The ayah number is shown, pick its full text';

  @override
  String get gamesCheck => 'Check';

  @override
  String get gamesNextRound => 'Next round';

  @override
  String get gamesResultTitle => 'Result';

  @override
  String get gamesCorrect => 'Correct';

  @override
  String get gamesWrong => 'Not quite';

  @override
  String get gamesCorrectAnswer => 'Correct answer:';

  @override
  String get gamesPlayAgain => 'Play again';

  @override
  String get gamesDone => 'Done';

  @override
  String get gamesReset => 'Clear order';

  @override
  String get gamesQuestionFill => 'Which word is missing?';

  @override
  String get gamesQuestionNext => 'How does the next ayah begin?';

  @override
  String get gamesQuestionLastNext => 'Which ayah comes before this one?';

  @override
  String get gamesQuestionWhich => 'What is the number of this ayah?';

  @override
  String get gamesQuestionOpening => 'Which text is this ayah?';

  @override
  String get gamesQuestionReorder => 'Put the words in order';

  @override
  String get gamesPoints => 'Points';

  @override
  String get gamesBestStreak => 'Longest run of right answers';

  @override
  String get onbNoneYet => 'I haven\'t memorized anything yet';

  @override
  String get onbReadyEmptyTitle => 'Your memorization starts here';

  @override
  String get onbReadyEmptyBody =>
      'Choose your first portion from the Today tab. Until then, nothing is due for review.';

  @override
  String get onbByPage => 'By page';

  @override
  String get onbStartTitle => 'What do you want to memorize first?';

  @override
  String get onbStartBody =>
      'Pick the surah you start with. We add a short new memorization each day, then review it.';

  @override
  String get onbStartAction => 'Choose where to start';

  @override
  String get todayConfirmDoneTitle => 'Did you memorize today\'s portion?';

  @override
  String get todayConfirmDoneBody => 'Its review starts tomorrow.';

  @override
  String get todayConfirmYes => 'Yes, I memorized it';

  @override
  String get todayConfirmNot => 'Not yet';

  @override
  String get todayNoReviewTitle => 'No review yet';

  @override
  String get todayNoReviewBody =>
      'Your review starts after you memorize today\'s portion below.';

  @override
  String get todayNoReviewDoneBody =>
      'Today\'s portion is saved. Your review starts tomorrow.';

  @override
  String get moreTasmeeSub => 'Recite from memory, get a check for every ayah';

  @override
  String get onbNewWhereStart => 'Where do you start?';

  @override
  String get onbReadyStartBody =>
      'Today\'s portion is waiting in the Today tab. Review starts after your first memorization.';

  @override
  String get onbStartMemorizing => 'Start memorizing';

  @override
  String get onbGoTodayTab => 'Open Today';

  @override
  String get tourTodayPlanTitle => 'New memorization';

  @override
  String get tourTodayPlanBody =>
      'The first card is today\'s new memorization. Tap it to see the ayahs. After you memorize, tap \"Record memorization\" to record it.';

  @override
  String get tourTodayReviewTitle => 'Review';

  @override
  String get tourTodayReviewBody =>
      'Below it, review is sorted by priority. Change the order in Settings: weakest first, hardest, or easiest. After each page, rate yourself.';

  @override
  String get tourMushafToolsTitle => 'Mushaf tools';

  @override
  String get tourMushafToolsBody =>
      'At the top of the Mushaf: search, text size, bookmarks and the index. Change the page look in Settings.';

  @override
  String get tourProgressDetailsTitle => 'Your progress';

  @override
  String get tourProgressDetailsBody =>
      'The calendar colors each day by session quality. Cycles and achievements are below. The more you review, the more you grow.';

  @override
  String get tourMoreStudyTitle => 'Study tools';

  @override
  String get tourMoreStudyBody =>
      'Here: Halaqa (for a teacher, or to send your record), recitation check, listen and repeat, games, similar verses, marked ayahs, bookmarks and a quick quiz.';

  @override
  String get tourMoreSettingsTitle => 'Settings';

  @override
  String get tourMoreSettingsBody =>
      'In Settings you change: appearance and language, the Mushaf layout, daily review time, the reminder, and back up your data. You can replay this tour from there.';

  @override
  String get tourTapSettingsTitle => 'Settings';

  @override
  String get tourTapSettingsBody =>
      'Tap Settings to open it. Here you can change everything.';

  @override
  String get tourSettingsTranslationTitle => 'Translation and tafsir';

  @override
  String get tourSettingsTranslationBody =>
      'Tap Translation and choose the ayah\'s meaning in your language. It appears when you long-press an ayah in the Mushaf.';

  @override
  String get tourSettingsTeacherTitle => 'Teacher mode';

  @override
  String get tourSettingsTeacherBody =>
      'If you are a teacher, turn on Teacher mode: Halaqa takes the place of Progress, and you follow your students and grade their recitation.';
}
