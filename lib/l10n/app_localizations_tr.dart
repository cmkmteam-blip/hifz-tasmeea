// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class L10nTr extends L10n {
  L10nTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'AI Hifz & Tasmeea';

  @override
  String get ok => 'Tamam';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get save => 'Kaydet';

  @override
  String get close => 'Kapat';

  @override
  String get back => 'Geri';

  @override
  String get next => 'İleri';

  @override
  String get done => 'Bitti';

  @override
  String get start => 'Başla';

  @override
  String get skip => 'Atla';

  @override
  String get change => 'Değiştir';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get loading => 'Yükleniyor';

  @override
  String get errorGeneric => 'Olmadı. Lütfen tekrar deneyin.';

  @override
  String errorWithDetail(String detail) {
    return 'Olmadı: $detail';
  }

  @override
  String get errorTitle => 'Bir sorun oluştu';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get navToday => 'Bugün';

  @override
  String get navMushaf => 'Mushaf';

  @override
  String get navProgress => 'İlerleme';

  @override
  String get navMore => 'Diğer';

  @override
  String get hijriMonth1 => 'Muharrem';

  @override
  String get hijriMonth2 => 'Safer';

  @override
  String get hijriMonth3 => 'Rebiülevvel';

  @override
  String get hijriMonth4 => 'Rebiülahir';

  @override
  String get hijriMonth5 => 'Cemaziyelevvel';

  @override
  String get hijriMonth6 => 'Cemaziyelahir';

  @override
  String get hijriMonth7 => 'Recep';

  @override
  String get hijriMonth8 => 'Şaban';

  @override
  String get hijriMonth9 => 'Ramazan';

  @override
  String get hijriMonth10 => 'Şevval';

  @override
  String get hijriMonth11 => 'Zilkade';

  @override
  String get hijriMonth12 => 'Zilhicce';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year H';
  }

  @override
  String get greetMorning => 'Günaydın';

  @override
  String get greetAfternoon => 'İyi günler';

  @override
  String get greetEvening => 'İyi akşamlar';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sayfa',
      one: '1 sayfa',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n dakika',
      one: '1 dakika',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n cüz',
      one: '1 cüz',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sure',
      one: '1 sure',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n satır',
      one: '1 satır',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hata',
      one: '1 hata',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'Hıfz & Tesmi';

  @override
  String get onbWelcomeBody =>
      'Ezberinizi koruyan sakin bir günlük tekrar; okuyuşunuzu da telefonda, internetsiz dinler.';

  @override
  String get onbMemorizedTitle => 'Neleri ezberlediniz?';

  @override
  String get onbMemorizedBody =>
      'Bildiklerinizi seçin. Bunu daha sonra Ayarlar\'dan değiştirebilirsiniz.';

  @override
  String get onbByJuz => 'Cüze göre';

  @override
  String get onbBySurah => 'Sureye göre';

  @override
  String get onbAll => 'Kur\'an\'ın tamamı';

  @override
  String get onbClear => 'Temizle';

  @override
  String onbSelected(String amount) {
    return 'Seçilen: $amount';
  }

  @override
  String get onbTimeTitle => 'Her gün tekrara ne kadar zaman ayırırsınız?';

  @override
  String get onbTimeBody =>
      'Tekrarınızı bu süreye sığdırırız, asla fazlasına değil.';

  @override
  String onbMinutesShort(String n) {
    return '$n dk';
  }

  @override
  String get onbNewTitle => 'Şu anda yeni bir yer ezberliyor musunuz?';

  @override
  String get onbNewBody =>
      'Nerede olduğunuzu ve günde ne kadar ezberlediğinizi söyleyin; onun için kısa bir tekrar ekleyelim.';

  @override
  String get onbNewNo => 'Hayır, yalnızca tekrar';

  @override
  String get onbNewYes => 'Evet, ezberliyorum';

  @override
  String get onbNewWhere => 'Şu an neredesiniz?';

  @override
  String get onbNewPerDay => 'Günde ne kadar?';

  @override
  String get onbReadyTitle => 'Bugünün tekrarı hazır';

  @override
  String get onbReadyBody =>
      'İşte planınız. İstediğiniz zaman değiştirebilirsiniz.';

  @override
  String get onbSummaryMemorized => 'Ezber';

  @override
  String get onbSummaryTime => 'Tekrar süresi';

  @override
  String get onbSummaryNew => 'Yeni ezber';

  @override
  String get onbSummaryNone => 'Yok';

  @override
  String onbPerDay(String amount) {
    return 'Günde $amount';
  }

  @override
  String get onbGoToday => 'Bugünün tekrarını aç';

  @override
  String get onbNothingSelected =>
      'En az bir cüz seçin ya da bu adımı atlayın.';

  @override
  String todayTiers(String recent, String older) {
    return 'سبقي: $recent · منزل: $older';
  }

  @override
  String todaySession(String pages) {
    return 'Tekrar için $pages';
  }

  @override
  String todayAbout(String minutes) {
    return 'Yaklaşık $minutes';
  }

  @override
  String get todayStart => 'Bugünün tekrarına başla';

  @override
  String get todayContinue => 'Tekrara devam et';

  @override
  String get todayDoneTitle => 'Bugünün tekrarı tamamlandı';

  @override
  String get todayDoneBlessing => 'Allah ezberinizi mübarek kılsın.';

  @override
  String get todayExtra => 'Ek tekrar';

  @override
  String get todayEmptyTitle => 'Önce ezberinizi seçin';

  @override
  String get todayEmptyBody => 'Bildiklerinizden günlük bir tekrar hazırlarız.';

  @override
  String get todayEmptyAction => 'Ezberinizi seçin';

  @override
  String get todayNewTitle => 'Yeni ezber';

  @override
  String todayNewDetail(String lines, String page) {
    return '$page. sayfadan $lines';
  }

  @override
  String get todayOpenNew => 'Aç';

  @override
  String get statStreak => 'gün üst üste';

  @override
  String get statMemorized => 'sayfa ezberde';

  @override
  String todayBacklog(String days) {
    return 'Telafi edilecek çok şey var; bu yüzden $days boyunca dağıttık.';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'Sayfa $x / $n';
  }

  @override
  String get sessionNextPage => 'Sonraki sayfa';

  @override
  String get sessionFinish => 'Bitir';

  @override
  String get sessionFinishedTitle => 'Maşallah';

  @override
  String sessionFinishedBody(String pages) {
    return 'Bugün $pages tekrar ettiniz.';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ayet',
      one: '1 ayet',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return 'Tekrar için $pages ve $ayahs';
  }

  @override
  String get statRetention => 'akılda tutma';

  @override
  String sessionItemOf(String x, String n) {
    return '$x / $n';
  }

  @override
  String get sessionRecent => 'Bu hafta ezberlendi';

  @override
  String get sessionOlder => 'منزل';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'اليوم $review صفحات مراجعة مقابل $fresh صفحة جديدة. الإيقاع المعتاد نحو $ratio صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.';
  }

  @override
  String get sessionRate => 'Bu sayfayı değerlendir';

  @override
  String get sessionRateAyah => 'Bu ayeti değerlendir';

  @override
  String get mistakeSheetTitle => 'Hata türü';

  @override
  String get mistakeSheetBody => 'Bu kelimede ne olduğunu seçin.';

  @override
  String get mistakeForgot => 'Unuttu';

  @override
  String get mistakeMutashabih => 'Benzer ayetle karıştı';

  @override
  String get mistakeHesitation => 'Duraksama';

  @override
  String get mistakePronunciation => 'Hareke veya telaffuz';

  @override
  String get mistakeAdded => 'Fazladan kelime';

  @override
  String get mistakeMarked => 'Hata';

  @override
  String mistakesCleared(String mistakes) {
    return 'Üç hatasız tekrardan sonra $mistakes silindi.';
  }

  @override
  String get modeRead => 'Oku';

  @override
  String get modeHide => 'Gizle';

  @override
  String get modeFirstLetter => 'İlk harf';

  @override
  String get modeWordByWord => 'Kelime kelime';

  @override
  String get modeNextAyah => 'Sonraki ayet';

  @override
  String get modeFillGap => 'Boşluğu doldur';

  @override
  String get modeAyahEnding => 'Ayet sonu';

  @override
  String get hideByLine => 'Satır satır';

  @override
  String get hideByAyah => 'Ayet ayet';

  @override
  String get recallReveal => 'Göster';

  @override
  String get recallRevealHint =>
      'Göstermek için aşağı çekin ya da gizli yere dokunun.';

  @override
  String get sessionDonePage => 'Sayfa bitti';

  @override
  String get resultHints => 'İpuçları';

  @override
  String get resultClean => 'Hata yok';

  @override
  String get resultAccuracy => 'Doğruluk';

  @override
  String get setRecallMode => 'Tekrar modu';

  @override
  String get setGapRatio => '“Boşluğu doldur”daki boşluklar';

  @override
  String get setShowMistakes => 'Hatalarımı mushafta göster';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n grup',
      one: '1 grup',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'Benzer ayetler';

  @override
  String get mutWhereTitle => 'Bu ayet nereden?';

  @override
  String get mutCompleteTitle => 'Bu yere göre tamamlayın';

  @override
  String get mutDifferenceTitle => 'Aralarındaki fark ne?';

  @override
  String get mutDifferenceBody =>
      'Farkları hatırlayın, sonra gösterip değerlendirin.';

  @override
  String get mutRevealDiff => 'Farkları göster';

  @override
  String get mutCorrect => 'Doğru, yeri burası.';

  @override
  String mutWrong(String place) {
    return 'Bu ayetin yeri: $place';
  }

  @override
  String get mutNext => 'İleri';

  @override
  String get mutPracticeGroup => 'Bu ayetleri çalış';

  @override
  String mutHubSub(String groups) {
    return 'Ezberinizde $groups';
  }

  @override
  String mutHubDue(String groups) {
    return 'Bugün çalışılacak $groups';
  }

  @override
  String get mutHubStart => 'Çalışmaya başla';

  @override
  String get mutHubEmpty =>
      'Ezberinizde henüz benzer ayet yok. Ezberinizi ekleyin, burada görünsün.';

  @override
  String get mutHubByJuz => 'Cüze göre';

  @override
  String get mutMarkerLabel => 'Bu ayetin benzerleri var; görmek için dokunun';

  @override
  String get reminderTitle => 'Bugünün tekrarı';

  @override
  String reminderBody(String pages, String minutes) {
    return 'Bugün $pages, yaklaşık $minutes.';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'Birkaç ayetlik kısa bir tekrar, yaklaşık $minutes.';
  }

  @override
  String get reminderChannel => 'Tekrar hatırlatıcısı';

  @override
  String get reminderChannelDescription =>
      'Seçtiğiniz saatte sessiz bir hatırlatma; yalnızca tekrar edilecek bir şey varsa.';

  @override
  String get setReminder => 'Günlük hatırlatma';

  @override
  String get setReminderOff => 'Kapalı';

  @override
  String get setReminderBody =>
      'Yalnızca tekrar edilecek bir şey olduğunda bu saatte hatırlatırız. Telefonunuzdan hiçbir şey dışarı çıkmaz.';

  @override
  String get setReminderOn => 'Aç';

  @override
  String get setReminderStop => 'Kapat';

  @override
  String get setReminderTime => 'Saati değiştir';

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
  String get tourWelcomeTitle => 'Hoş geldiniz';

  @override
  String get tourWelcomeBody =>
      'Uygulamanın ana bölümlerini tanıtan kısa bir tur. Her adım yeri gösterir, sonra kendi başınıza devam edersiniz.';

  @override
  String get tourTodayTitle => 'Bugün';

  @override
  String get tourTodayBody =>
      'Günlük planınız: yeni ezber ve tekrar. Ne yapmanız gerektiğini görmek için bu ekranı her gün açın.';

  @override
  String get tourMushafTitle => 'Mushaf';

  @override
  String get tourMushafBody =>
      'Bu Mushaf\'tır. Açmak için Mushaf sekmesine dokunun.';

  @override
  String get tourMistakeTitle => 'Hataları kaydetme';

  @override
  String get tourMistakeBody =>
      'Mushaf\'ta: bir kelimeye uzun basarak hata kaydedin, bir ayete uzun basarak dinleyin veya anlamını görün.';

  @override
  String get tourProgressTitle => 'İlerleme';

  @override
  String get tourProgressBody =>
      'İlerlemenizi burada görün: günler, istatistikler ve başarılar. Açmak için sekmeye dokunun.';

  @override
  String get tourMoreTitle => 'Diğer';

  @override
  String get tourMoreBody =>
      'Burada: dinle ve tekrarla, oyunlar, benzer ayetler ve ayarlar. Açmak için sekmeye dokunun.';

  @override
  String get tourFinishTitle => 'Tamamlandı';

  @override
  String get tourFinishBody =>
      'Turu Diğer, sonra Ayarlar\'dan yeniden açabilirsiniz. Başarılar.';

  @override
  String get tourTapHint => 'Vurgulanan yere dokunun';

  @override
  String get tourNext => 'İleri';

  @override
  String get tourFinish => 'Tamam';

  @override
  String get tourSkip => 'Atla';

  @override
  String get settingsTour => 'Uygulama turu';

  @override
  String get settingsTourSub => 'Turu yeniden göster';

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
      'Bildirimlere izin verilmemiş. Telefon ayarlarından izin verebilirsiniz.';

  @override
  String get progressDailyTitle => 'Son 30 gün';

  @override
  String progressDailyCaption(String pages) {
    return 'Günde yaklaşık $pages';
  }

  @override
  String get progressMistakesTitle => 'Haftadan haftaya hatalar';

  @override
  String progressMistakesCaption(String mistakes) {
    return 'Son 8 haftada $mistakes';
  }

  @override
  String get progressTopTitle => 'En çok hata yapılan ayetler';

  @override
  String get progressTopEmpty => 'Henüz kaydedilmiş hata yok.';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'Bu sayfa nasıl geçti?';

  @override
  String get rateAyahPrompt => 'Bu ayet nasıl geçti?';

  @override
  String get rateAgain => 'Hata yaptım';

  @override
  String get rateHard => 'İpucu gerekti';

  @override
  String get rateGood => 'Sağlam';

  @override
  String get rateEasy => 'Kolay';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n gün sonra',
      one: 'yarın',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'Bu sayfada $mistakes işaretlediniz; bu yüzden en yüksek değerlendirme «$rating».';
  }

  @override
  String get rateNoMistakes =>
      'Hata işaretlemek için değerlendirmeden önce kelimeye uzun basın.';

  @override
  String get weakAyahEyebrow => 'Güçlendirilecek bir ayet';

  @override
  String get weakAyahBody => 'Ezberden okuyun, sonra gösterip değerlendirin.';

  @override
  String get weakAyahReveal => 'Ayeti göster';

  @override
  String get newDoneAction => 'Bugünün dersini ezberledim';

  @override
  String get newDoneToday => 'Bugünün dersi tamam';

  @override
  String newPageDone(String page) {
    return '$page. sayfa tamamlandı. Bu hafta her gün tekrar edilecek.';
  }

  @override
  String get progressTitle => 'İlerleme';

  @override
  String get progressJuzTitle => 'Cüzler';

  @override
  String get progressLegendNone => 'Ezberde değil';

  @override
  String get progressLegendWeak => 'Tekrar gerek';

  @override
  String get progressLegendStrong => 'Sağlam';

  @override
  String get progressMemorized => 'Ezberde';

  @override
  String get progressReviewedTotal => 'sayfa tekrar edildi';

  @override
  String get progressEmpty =>
      'İlk tekrarınızdan sonra ilerlemeniz burada görünür.';

  @override
  String progressJuzMemorized(String n) {
    return '$n. cüz, ezberde';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return '$n. cüz, ezberde değil';
  }

  @override
  String get moreTitle => 'Diğer';

  @override
  String get moreSectionStudy => 'Çalışma';

  @override
  String get moreSectionApp => 'Uygulama';

  @override
  String get moreMutashabihat => 'Benzer ayetler';

  @override
  String get moreMutashabihatSub => 'Her cüzdeki benzer ayetler';

  @override
  String get moreMarked => 'İşaretli ayetler';

  @override
  String get moreMarkedSub => 'Tekrar için işaretlediğiniz yerler';

  @override
  String get moreBookmarks => 'Yer imleri';

  @override
  String get moreQuiz => 'Kısa sınav';

  @override
  String get moreQuizSub => 'Sonraki ayet ve ayet sonları';

  @override
  String get moreSearch => 'Kur\'an\'da ara';

  @override
  String get moreSettings => 'Ayarlar';

  @override
  String get moreAbout => 'Hakkında';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get setSectionAppearance => 'Görünüm';

  @override
  String get setSectionMushaf => 'Mushaf';

  @override
  String get setSectionReview => 'Tekrar';

  @override
  String get setSectionComfort => 'Rahatlık';

  @override
  String get setSectionData => 'Veriler';

  @override
  String get setSectionAbout => 'Hakkında';

  @override
  String get setTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get setReadingTheme => 'Mushaf sayfa rengi';

  @override
  String get readingAuto => 'Uygulamayla aynı';

  @override
  String get readingPaper => 'Kâğıt';

  @override
  String get readingSepia => 'Sepya';

  @override
  String get readingNight => 'Gece';

  @override
  String get setMushafLayout => 'Mushaf düzeni';

  @override
  String get mushafUthmani15 => 'Medine, 15 satır';

  @override
  String get mushafIndopak16 => 'IndoPak, 16 satır';

  @override
  String get mushafIndopak15 => 'IndoPak, 15 satır';

  @override
  String get mushafIndopak13 => 'IndoPak, 13 satır';

  @override
  String get setReflow => 'Akan metin';

  @override
  String get setReflowSub =>
      'Sabit sayfa düzeni olmadan daha büyük metne izin verir.';

  @override
  String get setFontSize => 'Yazı boyutu';

  @override
  String get setFontSizeSub => 'Boyutu değiştirmek için \'Akan metin\'i açın.';

  @override
  String get setPageTransition => 'Sayfa çevirme';

  @override
  String get transitionSlide => 'Kaydırma';

  @override
  String get transitionTurn => 'Sayfa çevirme';

  @override
  String get setDailyTime => 'Günlük tekrar süresi';

  @override
  String get setRetention => 'Akılda tutma hedefi';

  @override
  String get setRetentionHelp =>
      'Daha yüksek hedef, daha çok tekrar ve daha az unutma demektir. Çoğu kişi için %90 uygundur.';

  @override
  String get setMemorized => 'Ezberlediklerim';

  @override
  String get setNewMemorization => 'Yeni ezber';

  @override
  String get setTapTranslation => 'Uzun basınca meal göster';

  @override
  String get setTapTranslationSub =>
      'Kapalıyken uzun basmak kelimeyi tekrar için işaretler.';

  @override
  String get setColorMutashabihat => 'Benzer ayetleri renklendir';

  @override
  String get setTranslation => 'Meal';

  @override
  String get setTranslationDefault => 'Muhammed Cunagarhi (Urduca)';

  @override
  String get setHaptics => 'Titreşim';

  @override
  String get setReduceMotion => 'Hareketi azalt';

  @override
  String get setLanguage => 'Dil';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'Yedekle';

  @override
  String get setBackupSub => 'Verilerinizin bir kopyasını dosyaya kaydedin.';

  @override
  String get setBackupDone => 'Yedek kaydedildi';

  @override
  String get setRestore => 'Yedeği geri yükle';

  @override
  String get setRestoreSub =>
      'Verilerinizi bir yedek dosyasından geri getirin.';

  @override
  String setRestoreDone(String file) {
    return '$file dosyasından geri yüklendi';
  }

  @override
  String get setRestorePick => 'Yedek dosyasını seçin';

  @override
  String get setRestoreConfirmTitle => 'Bu yedek geri yüklensin mi?';

  @override
  String get setRestoreConfirmBody =>
      'Dosya bu telefondakilerin yerini alır: ezberlenen sayfalar, tekrarlar, hatalar ve ayarlar.';

  @override
  String get setRestoreConfirm => 'Geri yükle';

  @override
  String get setRestoreTooNew =>
      'Bu yedek uygulamanın daha yeni bir sürümünden. Uygulamayı güncelleyip tekrar deneyin.';

  @override
  String get setRestoreUnknown => 'Bu dosya bu uygulamanın yedeği değil.';

  @override
  String get setRestoreProfile =>
      'Bu tek bir öğrencinin dosyası. Halka\'dan açın.';

  @override
  String get setVersion => 'Sürüm';

  @override
  String get setLicenses => 'Lisanslar ve teşekkürler';

  @override
  String get setLicensesSub =>
      'Kullanılan yazı tipleri, veriler ve kütüphaneler';

  @override
  String get setSourceCode => 'Kaynak kodu';

  @override
  String get setPrivacy => 'Gizlilik';

  @override
  String get setPrivacyBody =>
      'Uygulama asla internete bağlanmaz. Tüm verileriniz telefonunuzda kalır.';

  @override
  String get trTitle => 'Meali değiştir';

  @override
  String get trBody =>
      'Aşağıdaki \'Yükle\' düğmesiyle Tanzil\'den \'Text\' biçiminde bir meal dosyası yükleyebilirsiniz.';

  @override
  String get trRestoreDefault => 'Varsayılana dön';

  @override
  String get trRestored => 'Varsayılan meal geri yüklendi';

  @override
  String get trLoad => 'Yükle…';

  @override
  String get trPick => 'Meal dosyasını seçin';

  @override
  String get trInvalid => 'Geçersiz meal dosyası';

  @override
  String get trLoaded => 'Meal yüklendi';

  @override
  String get readerIndex => 'Fihrist';

  @override
  String get readerNextPage => 'Sonraki sayfa';

  @override
  String get readerPrevPage => 'Önceki sayfa';

  @override
  String get readerBookmark => 'Bu sayfaya yer imi ekle';

  @override
  String get readerFontSmaller => 'Daha küçük yazı';

  @override
  String get readerFontLarger => 'Daha büyük yazı';

  @override
  String get readerFontReset => 'Varsayılan boyut';

  @override
  String readerPage(String n) {
    return 'Sayfa $n';
  }

  @override
  String get tocJuz => 'Cüzler';

  @override
  String get tocSurah => 'Sureler';

  @override
  String get tocAyah => 'Ayet';

  @override
  String get tocGoToAyah => 'Ayete git';

  @override
  String juzN(String n) {
    return '$n. cüz';
  }

  @override
  String paraN(String n) {
    return '$n. cüz';
  }

  @override
  String get translation => 'Meal';

  @override
  String get ruku => 'Rükû';

  @override
  String rukuInPara(String n) {
    return 'Cüzdeki rükû: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'Suredeki rükû: $n';
  }

  @override
  String get bookmarksTitle => 'Yer imleri';

  @override
  String get bookmarksEmpty => 'Henüz yer imi yok';

  @override
  String get bookmarksEmptyHint =>
      'Bir sayfaya dönmek için mushaf çubuğundan yer imi ekleyin.';

  @override
  String surahLabel(String name) {
    return '$name Suresi';
  }

  @override
  String markedTitle(String juz) {
    return 'İşaretli ayetler · $juz';
  }

  @override
  String get markedNext => 'Sonraki cüz';

  @override
  String get markedPrev => 'Önceki cüz';

  @override
  String get markedEmpty => 'Bu cüzde işaretli ayet yok';

  @override
  String get mutTitle => 'Benzer ayetler';

  @override
  String mutForJuz(String juz) {
    return 'Benzer ayetler · $juz';
  }

  @override
  String get quizSelectTitle => 'Sınav için cüz seçin';

  @override
  String get quizMode => 'Sınav türü';

  @override
  String get quizModeNext => 'Sonraki ayet';

  @override
  String get quizModeEnd => 'Ayet sonu';

  @override
  String get quizModeMix => 'Karışık';

  @override
  String get quizStart => 'Sınava başla';

  @override
  String get searchTitle => 'Kur\'an\'da ara';

  @override
  String get searchHint => 'Bir kelime ya da ifade yazın…';

  @override
  String get searchWholeWord => 'Tam kelime';

  @override
  String get searchAction => 'Ara';

  @override
  String get searchNoResults => 'Sonuç yok';

  @override
  String get a11yMore => 'Diğer seçenekler';

  @override
  String get a11yIncrease => 'Artır';

  @override
  String get a11yDecrease => 'Azalt';

  @override
  String get a11yDeleteSelected => 'Seçilenleri sil';

  @override
  String get a11ySelectAll => 'Tümünü seç';

  @override
  String get a11yGoTo => 'Oraya git';

  @override
  String get navHalaqa => 'Halka';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n öğrenci',
      one: '1 öğrenci',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'Halka';

  @override
  String get moreHalaqaSub =>
      'Öğrencilerini takip eden hoca ya da kaydını gönderen öğrenci için';

  @override
  String get setTeacherMode => 'Hoca modu';

  @override
  String get setTeacherModeSub => 'Alt çubukta İlerleme\'nin yerini Halka alır';

  @override
  String get halaqaIntroBody =>
      'Öğrencilerinizi bu telefonda takip edin: her birinin kendi sayfaları, tekrarları ve hataları vardır. Okuyuşlarını dinleyin, takıldıkları yerleri işaretleyin; tekrarları onlar için planlanır.';

  @override
  String get halaqaTurnOn => 'Hoca modunu aç';

  @override
  String get halaqaForStudents => 'Öğrenciyseniz';

  @override
  String get halaqaSendMine => 'Kaydımı hocama gönder';

  @override
  String get halaqaSendMineSub =>
      'Sayfalarınızı, tekrarlarınızı ve hatalarınızı içeren tek bir dosya';

  @override
  String get halaqaImport => 'Öğrenci dosyası içe aktar';

  @override
  String get halaqaAddStudent => 'Öğrenci ekle';

  @override
  String get halaqaEmptyTitle => 'Henüz öğrenci yok';

  @override
  String get halaqaEmptyBody =>
      'Ezberini ve tekrarını takip etmek için bir öğrenci ekleyin ya da size gönderdiği dosyayı içe aktarın.';

  @override
  String get halaqaMe => 'İlerlemem';

  @override
  String get halaqaPeer => 'Karşılıklı okuma';

  @override
  String get halaqaPeerSub => 'Bir telefonda iki kişi sırayla';

  @override
  String get halaqaArchived => 'Arşivlenen öğrenciler';

  @override
  String get halaqaStudents => 'Öğrenciler';

  @override
  String get halaqaTools => 'Araçlar';

  @override
  String studentDue(String pages, String minutes) {
    return 'Bugün $pages, yaklaşık $minutes';
  }

  @override
  String get studentNothingDue => 'Bugün tekrar yok';

  @override
  String get studentDoneToday => 'Bugünün tekrarı tamamlandı';

  @override
  String get studentNoPages => 'Ezberlenen sayfalar henüz belirlenmedi';

  @override
  String get studentNameTitle => 'Öğrencinin adı';

  @override
  String get studentNameHint => 'Ad';

  @override
  String get studentUnnamed => 'Adsız öğrenci';

  @override
  String get studentListen => 'Okuyuşunu dinle';

  @override
  String get studentSetPages => 'Ezberlediği sayfaları belirle';

  @override
  String get studentMemorized => 'Ezberlenen sayfalar';

  @override
  String get studentNote => 'Hocanın notu';

  @override
  String get studentNoteSub => 'Haftalık raporda görünür';

  @override
  String get studentNoteEmpty => 'Not yok';

  @override
  String get studentReport => 'Haftalık rapor';

  @override
  String get studentShare => 'Öğrenci dosyasını gönder';

  @override
  String get studentShareSub => 'WhatsApp, Telegram veya Bluetooth ile';

  @override
  String get studentRename => 'Yeniden adlandır';

  @override
  String get studentArchive => 'Öğrenciyi arşivle';

  @override
  String studentArchiveTitle(String name) {
    return '$name arşivlensin mi?';
  }

  @override
  String get studentArchiveBody =>
      'Listeden çıkar; verileri saklanır ve istediğiniz zaman geri getirebilirsiniz.';

  @override
  String get studentArchiveConfirm => 'Arşivle';

  @override
  String get studentUnarchive => 'Geri getir';

  @override
  String get studentDelete => 'Kalıcı olarak sil';

  @override
  String studentDeleteTitle(String name) {
    return '$name kalıcı olarak silinsin mi?';
  }

  @override
  String get studentDeleteBody =>
      'Sayfaları, tekrarları ve hataları bu telefondan silinir. Bu işlem geri alınamaz.';

  @override
  String get studentDeleteConfirm => 'Sil';

  @override
  String get importTitle => 'Öğrenci dosyası';

  @override
  String importNewBody(String name) {
    return 'Bu dosya henüz bu telefonda olmayan “$name” için.';
  }

  @override
  String get importAsStudent => 'Öğrenci olarak ekle';

  @override
  String get importIntoMe => 'Kendi kaydımla birleştir';

  @override
  String importMergedStudent(String name) {
    return '$name kaydı güncellendi.';
  }

  @override
  String get importMergedMe => 'Kaydınız güncellendi.';

  @override
  String importAdded(String name) {
    return '$name halkaya katıldı.';
  }

  @override
  String get importFullBackup =>
      'Bu tam bir yedek; Ayarlar\'dan geri yükleyin.';

  @override
  String listenTitle(String name) {
    return '$name okuyor';
  }

  @override
  String get listenHint =>
      'Unuttuğu kelimeye dokunun; hata türünü seçmek için uzun basın.';

  @override
  String get peerBody =>
      'İki kişi seçin: biri bir sayfa okurken diğeri dinleyip hataları işaretler, sonra yer değiştirirler.';

  @override
  String get peerFirst => 'Birinci';

  @override
  String get peerSecond => 'İkinci';

  @override
  String get peerMe => 'Ben';

  @override
  String get peerPages => 'Kişi başı sayfa';

  @override
  String get peerStart => 'Başla';

  @override
  String peerNothing(String name) {
    return '$name için henüz ezberlenmiş sayfa yok.';
  }

  @override
  String peerTurn(String name) {
    return 'Şimdi okuyan: $name';
  }

  @override
  String get peerTwoPeople => 'İki farklı kişi seçin.';

  @override
  String reportWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportPages => 'sayfa tekrar edildi';

  @override
  String get reportMistakes => 'hata';

  @override
  String get reportTrend => 'Sekiz haftadaki hatalar';

  @override
  String get reportWeak => 'Özen isteyen ayetler';

  @override
  String get reportNoWeak => 'Bu hafta zorlanılan ayet yok';

  @override
  String get reportShare => 'Raporu gönder';

  @override
  String get shareFailed => 'Paylaşım menüsü açılamadı.';

  @override
  String get halaqaReceive => 'Hocamdan gelen dosyayı aç';

  @override
  String get halaqaReceiveSub =>
      'Hocanızın kaydettikleri kendi kaydınızla birleştirilir';

  @override
  String get modeFirstWord => 'İlk kelime';

  @override
  String get moreSurahTest => 'Sure sınavı';

  @override
  String get moreSurahTestSub => 'Bildiğiniz bir sureden rastgele ayetler';

  @override
  String get surahTestPick => 'Bir sure seçin';

  @override
  String get surahTestPickSub => 'Ezberlediğiniz surelerden';

  @override
  String get surahTestNone =>
      'Henüz ezberlenmiş sure yok. Ezberinizi Ayarlar\'dan belirleyin.';

  @override
  String get surahTestCue => 'İpucu';

  @override
  String get surahTestCueNone => 'Yalnızca ayet numarası';

  @override
  String get surahTestCueFirstWord => 'İlk kelime';

  @override
  String get surahTestCuePrevious => 'Önceki ayet';

  @override
  String get surahTestCount => 'Ayet sayısı';

  @override
  String get surahTestPart => 'الجزء من السورة';

  @override
  String get surahTestWhole => 'السورة كاملة';

  @override
  String get surahTestFirstHalf => 'النصف الأول';

  @override
  String get surahTestSecondHalf => 'النصف الثاني';

  @override
  String get surahTestStart => 'Sınava başla';

  @override
  String get surahTestRecite => 'Ayeti ezberden okuyun, sonra gösterin.';

  @override
  String get surahTestBefore => 'Öncesi:';

  @override
  String get surahTestStartsWith => 'Şöyle başlar:';

  @override
  String get surahTestReveal => 'Ayeti göster';

  @override
  String get surahTestHow => 'Nasıl geçti?';

  @override
  String get surahTestResultTitle => 'Sınav sonucu';

  @override
  String surahTestResultBody(String mastered, String total) {
    return '$total ayetten $mastered tanesi sağlamdı.';
  }

  @override
  String get surahTestWeakNote =>
      'Hata yaptığınız ayetler tekrarınıza eklendi.';

  @override
  String get surahTestAllGood =>
      'Tekrarlanacak bir şey yok, Allah mübarek etsin.';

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
  String get tourTodayPlanTitle => 'Yeni ezber';

  @override
  String get tourTodayPlanBody =>
      'İlk kart bugünkü yeni ezberdir. Ayetleri görmek için dokunun. Ezberledikten sonra \"Ezberledim\" ile kaydedin.';

  @override
  String get tourTodayReviewTitle => 'Tekrar';

  @override
  String get tourTodayReviewBody =>
      'Altında tekrar öncelik sırasına göre dizilir. Sırası Ayarlar\'dan değişir: en zayıf önce, en zor veya en kolay. Her sayfadan sonra kendinizi değerlendirin.';

  @override
  String get tourMushafToolsTitle => 'Mushaf araçları';

  @override
  String get tourMushafToolsBody =>
      'Mushaf\'ın üstünde: arama, yazı boyutu, yer imleri ve dizin. Sayfa görünümünü Ayarlar\'dan değiştirebilirsiniz.';

  @override
  String get tourProgressDetailsTitle => 'İlerleme ayrıntıları';

  @override
  String get tourProgressDetailsBody =>
      'Takvim her günü oturum kalitesine göre renklendirir. Döngüler ve başarılar altta. Ne kadar çok tekrar ederseniz ilerleme o kadar büyür.';

  @override
  String get tourMoreStudyTitle => 'Çalışma araçları';

  @override
  String get tourMoreStudyBody =>
      'Burada: Halka (öğretmen için veya kaydınızı göndermek için), okuma kontrolü, dinle ve tekrarla, oyunlar, benzer ayetler, işaretli ayetler, yer imleri ve hızlı sınav.';

  @override
  String get tourMoreSettingsTitle => 'Ayarlar';

  @override
  String get tourMoreSettingsBody =>
      'Ayarlar\'da: görünüm ve dil, Mushaf düzeni, günlük tekrar süresi, hatırlatıcı ve verilerinizi yedekleme. Bu turu buradan yeniden açabilirsiniz.';

  @override
  String get tourTapSettingsTitle => 'Ayarlar';

  @override
  String get tourTapSettingsBody =>
      'Ayarları açmak için dokunun. Burada her şeyi değiştirebilirsiniz.';

  @override
  String get tourSettingsTranslationTitle => 'Meal ve tefsir';

  @override
  String get tourSettingsTranslationBody =>
      'Çeviri\'ye dokunun ve ayetin anlamını kendi dilinizde seçin. Mushaf\'ta bir ayete uzun basınca görünür.';

  @override
  String get tourSettingsTeacherTitle => 'Öğretmen modu';

  @override
  String get tourSettingsTeacherBody =>
      'Öğretmenseniz Öğretmen modunu açın: Halka, İlerlemenin yerini alır; öğrencilerinizi takip eder ve okumalarını değerlendirirsiniz.';
}
