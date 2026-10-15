// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class L10nId extends L10n {
  L10nId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'AI Hifz & Tasmeea';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get close => 'Tutup';

  @override
  String get back => 'Kembali';

  @override
  String get next => 'Berikutnya';

  @override
  String get done => 'Selesai';

  @override
  String get start => 'Mulai';

  @override
  String get skip => 'Lewati';

  @override
  String get change => 'Ubah';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get loading => 'Memuat';

  @override
  String get errorGeneric => 'Gagal. Silakan coba lagi.';

  @override
  String errorWithDetail(String detail) {
    return 'Gagal: $detail';
  }

  @override
  String get errorTitle => 'Terjadi kesalahan';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navMushaf => 'Mushaf';

  @override
  String get navProgress => 'Kemajuan';

  @override
  String get navMore => 'Lainnya';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabiul Awal';

  @override
  String get hijriMonth4 => 'Rabiul Akhir';

  @override
  String get hijriMonth5 => 'Jumadil Awal';

  @override
  String get hijriMonth6 => 'Jumadil Akhir';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Syakban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Syawal';

  @override
  String get hijriMonth11 => 'Zulkaidah';

  @override
  String get hijriMonth12 => 'Zulhijah';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year H';
  }

  @override
  String get greetMorning => 'Selamat pagi';

  @override
  String get greetAfternoon => 'Selamat siang';

  @override
  String get greetEvening => 'Selamat malam';

  @override
  String pagesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n halaman',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n menit',
    );
    return '$_temp0';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n juz',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n surah',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n baris',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hari',
    );
    return '$_temp0';
  }

  @override
  String mistakesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n kesalahan',
    );
    return '$_temp0';
  }

  @override
  String get onbWelcomeTitle => 'Hifz & Tasmeea';

  @override
  String get onbWelcomeBody =>
      'Murajaah harian yang tenang untuk menjaga hafalanmu, dan mendengarkan bacaanmu di ponsel, tanpa internet.';

  @override
  String get onbMemorizedTitle => 'Apa yang sudah kamu hafal?';

  @override
  String get onbMemorizedBody =>
      'Pilih yang sudah kamu hafal. Kamu bisa mengubahnya nanti di Pengaturan.';

  @override
  String get onbByJuz => 'Per juz';

  @override
  String get onbBySurah => 'Per surah';

  @override
  String get onbAll => 'Seluruh Al-Qur\'an';

  @override
  String get onbClear => 'Hapus pilihan';

  @override
  String onbSelected(String amount) {
    return 'Dipilih: $amount';
  }

  @override
  String get onbTimeTitle => 'Berapa lama waktu murajaah setiap hari?';

  @override
  String get onbTimeBody =>
      'Murajaahmu kami sesuaikan dengan waktu ini, tidak lebih.';

  @override
  String onbMinutesShort(String n) {
    return '$n mnt';
  }

  @override
  String get onbNewTitle => 'Apakah kamu sedang menambah hafalan baru?';

  @override
  String get onbNewBody =>
      'Beri tahu posisimu dan berapa banyak yang kamu hafal sehari, lalu kami tambahkan murajaah singkat untuknya.';

  @override
  String get onbNewNo => 'Tidak, murajaah saja';

  @override
  String get onbNewYes => 'Ya, saya sedang menghafal';

  @override
  String get onbNewWhere => 'Sampai mana sekarang?';

  @override
  String get onbNewPerDay => 'Berapa banyak sehari?';

  @override
  String get onbReadyTitle => 'Murajaah hari ini sudah siap';

  @override
  String get onbReadyBody =>
      'Inilah rencanamu. Kamu bisa mengubahnya kapan saja.';

  @override
  String get onbSummaryMemorized => 'Hafalan';

  @override
  String get onbSummaryTime => 'Waktu murajaah';

  @override
  String get onbSummaryNew => 'Hafalan baru';

  @override
  String get onbSummaryNone => 'Belum ada';

  @override
  String onbPerDay(String amount) {
    return '$amount sehari';
  }

  @override
  String get onbGoToday => 'Buka murajaah hari ini';

  @override
  String get onbNothingSelected =>
      'Pilih setidaknya satu juz, atau lewati langkah ini.';

  @override
  String todayTiers(String recent, String older) {
    return 'سبقي: $recent · منزل: $older';
  }

  @override
  String todaySession(String pages) {
    return '$pages untuk dimurajaah';
  }

  @override
  String todayAbout(String minutes) {
    return 'Sekitar $minutes';
  }

  @override
  String get todayStart => 'Mulai murajaah hari ini';

  @override
  String get todayContinue => 'Lanjutkan murajaah';

  @override
  String get todayDoneTitle => 'Murajaah hari ini selesai';

  @override
  String get todayDoneBlessing => 'Semoga Allah memberkahi hafalanmu.';

  @override
  String get todayExtra => 'Murajaah tambahan';

  @override
  String get todayEmptyTitle => 'Mulailah dengan memilih hafalanmu';

  @override
  String get todayEmptyBody =>
      'Kami menyusun murajaah harian dari yang sudah kamu hafal.';

  @override
  String get todayEmptyAction => 'Pilih hafalanmu';

  @override
  String get todayNewTitle => 'Hafalan baru';

  @override
  String todayNewDetail(String lines, String page) {
    return '$lines dari halaman $page';
  }

  @override
  String get todayOpenNew => 'Buka';

  @override
  String get statStreak => 'hari beruntun';

  @override
  String get statMemorized => 'halaman dihafal';

  @override
  String todayBacklog(String days) {
    return 'Ada banyak yang perlu dikejar, jadi kami membaginya dalam $days.';
  }

  @override
  String sessionPageOf(String x, String n) {
    return 'Halaman $x dari $n';
  }

  @override
  String get sessionNextPage => 'Halaman berikutnya';

  @override
  String get sessionFinish => 'Selesai';

  @override
  String get sessionFinishedTitle => 'Bagus sekali';

  @override
  String sessionFinishedBody(String pages) {
    return 'Kamu sudah memurajaah $pages hari ini.';
  }

  @override
  String ayahsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ayat',
    );
    return '$_temp0';
  }

  @override
  String todaySessionWithAyahs(String pages, String ayahs) {
    return '$pages dan $ayahs untuk dimurajaah';
  }

  @override
  String get statRetention => 'daya ingat';

  @override
  String sessionItemOf(String x, String n) {
    return '$x dari $n';
  }

  @override
  String get sessionRecent => 'Dihafal pekan ini';

  @override
  String get sessionOlder => 'منزل';

  @override
  String todayRatioHint(String review, String fresh, String ratio) {
    return 'اليوم $review صفحات مراجعة مقابل $fresh صفحة جديدة. الإيقاع المعتاد نحو $ratio صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.';
  }

  @override
  String get sessionRate => 'Nilai halaman ini';

  @override
  String get sessionRateAyah => 'Nilai ayat ini';

  @override
  String get mistakeSheetTitle => 'Jenis kesalahan';

  @override
  String get mistakeSheetBody => 'Pilih apa yang terjadi pada kata ini.';

  @override
  String get mistakeForgot => 'Lupa';

  @override
  String get mistakeMutashabih => 'Tertukar dengan ayat mirip';

  @override
  String get mistakeHesitation => 'Ragu-ragu';

  @override
  String get mistakePronunciation => 'Harakat atau pelafalan';

  @override
  String get mistakeAdded => 'Kata tambahan';

  @override
  String get mistakeMarked => 'Kesalahan';

  @override
  String mistakesCleared(String mistakes) {
    return '$mistakes dihapus setelah tiga murajaah tanpa kesalahan.';
  }

  @override
  String get modeRead => 'Baca';

  @override
  String get modeHide => 'Sembunyikan';

  @override
  String get modeFirstLetter => 'Huruf pertama';

  @override
  String get modeWordByWord => 'Kata demi kata';

  @override
  String get modeNextAyah => 'Ayat berikutnya';

  @override
  String get modeFillGap => 'Isi yang kosong';

  @override
  String get modeAyahEnding => 'Akhir ayat';

  @override
  String get hideByLine => 'Baris demi baris';

  @override
  String get hideByAyah => 'Ayat demi ayat';

  @override
  String get recallReveal => 'Tampilkan';

  @override
  String get recallRevealHint =>
      'Tarik ke bawah, atau ketuk bagian yang tersembunyi, untuk menampilkannya.';

  @override
  String get sessionDonePage => 'Halaman selesai';

  @override
  String get resultHints => 'Petunjuk';

  @override
  String get resultClean => 'Tanpa kesalahan';

  @override
  String get resultAccuracy => 'Ketepatan';

  @override
  String get setRecallMode => 'Mode murajaah';

  @override
  String get setGapRatio => 'Bagian kosong pada “Isi yang kosong”';

  @override
  String get setShowMistakes => 'Tampilkan kesalahanku di mushaf';

  @override
  String mutGroupsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n kelompok',
    );
    return '$_temp0';
  }

  @override
  String get mutEyebrow => 'Ayat-ayat mirip';

  @override
  String get mutWhereTitle => 'Dari mana ayat ini?';

  @override
  String get mutCompleteTitle => 'Lengkapi sesuai tempatnya';

  @override
  String get mutDifferenceTitle => 'Apa bedanya?';

  @override
  String get mutDifferenceBody =>
      'Ingat perbedaannya, lalu tampilkan dan beri nilai.';

  @override
  String get mutRevealDiff => 'Tampilkan perbedaannya';

  @override
  String get mutCorrect => 'Benar, di sinilah tempatnya.';

  @override
  String mutWrong(String place) {
    return 'Ayat ini dari $place';
  }

  @override
  String get mutNext => 'Berikutnya';

  @override
  String get mutPracticeGroup => 'Latih ayat-ayat ini';

  @override
  String mutHubSub(String groups) {
    return '$groups dalam hafalanmu';
  }

  @override
  String mutHubDue(String groups) {
    return '$groups untuk dilatih hari ini';
  }

  @override
  String get mutHubStart => 'Mulai latihan';

  @override
  String get mutHubEmpty =>
      'Belum ada ayat mirip dalam hafalanmu. Tambahkan hafalanmu agar tampil di sini.';

  @override
  String get mutHubByJuz => 'Per juz';

  @override
  String get mutMarkerLabel =>
      'Ayat ini memiliki ayat yang mirip; ketuk untuk melihatnya';

  @override
  String get reminderTitle => 'Murajaah hari ini';

  @override
  String reminderBody(String pages, String minutes) {
    return '$pages hari ini, sekitar $minutes.';
  }

  @override
  String reminderBodyShort(String minutes) {
    return 'Murajaah singkat beberapa ayat, sekitar $minutes.';
  }

  @override
  String get reminderChannel => 'Pengingat murajaah';

  @override
  String get reminderChannelDescription =>
      'Pengingat tenang pada waktu pilihanmu, hanya saat ada yang perlu dimurajaah.';

  @override
  String get setReminder => 'Pengingat harian';

  @override
  String get setReminderOff => 'Mati';

  @override
  String get setReminderBody =>
      'Kami mengingatkanmu pada waktu ini hanya saat ada yang perlu dimurajaah. Tidak ada yang keluar dari ponselmu.';

  @override
  String get setReminderOn => 'Nyalakan';

  @override
  String get setReminderStop => 'Matikan';

  @override
  String get setReminderTime => 'Ubah waktu';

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
  String get tourWelcomeTitle => 'Selamat datang';

  @override
  String get tourWelcomeBody =>
      'Ini tur singkat bagian-bagian utama aplikasi. Setiap langkah menunjuk tempatnya, lalu Anda lanjut sendiri.';

  @override
  String get tourTodayTitle => 'Hari ini';

  @override
  String get tourTodayBody =>
      'Rencana harian Anda: hafalan baru dan murajaah. Buka layar ini setiap hari untuk melihat apa yang harus dikerjakan.';

  @override
  String get tourMushafTitle => 'Mushaf';

  @override
  String get tourMushafBody => 'Ini Mushaf. Ketuk tab Mushaf untuk membukanya.';

  @override
  String get tourMistakeTitle => 'Mencatat kesalahan';

  @override
  String get tourMistakeBody =>
      'Di Mushaf: tekan lama sebuah kata untuk mencatat kesalahan, atau sebuah ayat untuk mendengarkannya atau melihat maknanya.';

  @override
  String get tourProgressTitle => 'Kemajuan';

  @override
  String get tourProgressBody =>
      'Di sini Anda melihat kemajuan: hari, statistik, dan pencapaian. Ketuk tab untuk membukanya.';

  @override
  String get tourMoreTitle => 'Lainnya';

  @override
  String get tourMoreBody =>
      'Di sini: dengar dan ulangi, permainan, ayat-ayat yang mirip, dan pengaturan. Ketuk tab untuk membukanya.';

  @override
  String get tourFinishTitle => 'Selesai';

  @override
  String get tourFinishBody =>
      'Anda bisa mengulang tur dari Lainnya, lalu Pengaturan. Semoga berhasil.';

  @override
  String get tourTapHint => 'Ketuk bagian yang disorot';

  @override
  String get tourNext => 'Berikutnya';

  @override
  String get tourFinish => 'Selesai';

  @override
  String get tourSkip => 'Lewati';

  @override
  String get settingsTour => 'Tur aplikasi';

  @override
  String get settingsTourSub => 'Tampilkan tur lagi';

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
      'Notifikasi tidak diizinkan. Kamu bisa mengizinkannya di pengaturan ponsel.';

  @override
  String get progressDailyTitle => '30 hari terakhir';

  @override
  String progressDailyCaption(String pages) {
    return 'Sekitar $pages sehari';
  }

  @override
  String get progressMistakesTitle => 'Kesalahan per pekan';

  @override
  String progressMistakesCaption(String mistakes) {
    return '$mistakes dalam 8 pekan terakhir';
  }

  @override
  String get progressTopTitle => 'Ayat yang paling sering salah';

  @override
  String get progressTopEmpty => 'Belum ada kesalahan yang tercatat.';

  @override
  String progressBarLabel(String date, String value) {
    return '$date: $value';
  }

  @override
  String get ratePrompt => 'Bagaimana halaman ini?';

  @override
  String get rateAyahPrompt => 'Bagaimana ayat ini?';

  @override
  String get rateAgain => 'Ada salah';

  @override
  String get rateHard => 'Butuh petunjuk';

  @override
  String get rateGood => 'Lancar';

  @override
  String get rateEasy => 'Mudah';

  @override
  String rateInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dalam $n hari',
      one: 'besok',
    );
    return '$_temp0';
  }

  @override
  String rateMistakes(String mistakes, String rating) {
    return 'Kamu menandai $mistakes di halaman ini, jadi nilai tertinggi adalah $rating.';
  }

  @override
  String get rateNoMistakes =>
      'Untuk menandai kesalahan, tekan lama kata itu sebelum memberi nilai.';

  @override
  String get weakAyahEyebrow => 'Ayat yang perlu dikuatkan';

  @override
  String get weakAyahBody =>
      'Bacalah dari hafalan, lalu tampilkan dan beri nilai.';

  @override
  String get weakAyahReveal => 'Tampilkan ayat';

  @override
  String get newDoneAction => 'Saya sudah menghafal bagian hari ini';

  @override
  String get newDoneToday => 'Bagian hari ini selesai';

  @override
  String newPageDone(String page) {
    return 'Halaman $page selesai. Halaman ini akan dimurajaah setiap hari pekan ini.';
  }

  @override
  String get progressTitle => 'Kemajuan';

  @override
  String get progressJuzTitle => 'Juz';

  @override
  String get progressLegendNone => 'Belum dihafal';

  @override
  String get progressLegendWeak => 'Perlu murajaah';

  @override
  String get progressLegendStrong => 'Kuat';

  @override
  String get progressMemorized => 'Dihafal';

  @override
  String get progressReviewedTotal => 'halaman dimurajaah';

  @override
  String get progressEmpty =>
      'Kemajuanmu akan tampil di sini setelah murajaah pertama.';

  @override
  String progressJuzMemorized(String n) {
    return 'Juz $n, sudah dihafal';
  }

  @override
  String progressJuzNotMemorized(String n) {
    return 'Juz $n, belum dihafal';
  }

  @override
  String get moreTitle => 'Lainnya';

  @override
  String get moreSectionStudy => 'Belajar';

  @override
  String get moreSectionApp => 'Aplikasi';

  @override
  String get moreMutashabihat => 'Ayat-ayat mirip';

  @override
  String get moreMutashabihatSub => 'Ayat-ayat mirip di setiap juz';

  @override
  String get moreMarked => 'Ayat bertanda';

  @override
  String get moreMarkedSub => 'Tempat yang kamu tandai untuk murajaah';

  @override
  String get moreBookmarks => 'Penanda';

  @override
  String get moreQuiz => 'Kuis singkat';

  @override
  String get moreQuizSub => 'Ayat berikutnya dan akhir ayat';

  @override
  String get moreSearch => 'Cari di Al-Qur\'an';

  @override
  String get moreSettings => 'Pengaturan';

  @override
  String get moreAbout => 'Tentang';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get setSectionAppearance => 'Tampilan';

  @override
  String get setSectionMushaf => 'Mushaf';

  @override
  String get setSectionReview => 'Murajaah';

  @override
  String get setSectionComfort => 'Kenyamanan';

  @override
  String get setSectionData => 'Data';

  @override
  String get setSectionAbout => 'Tentang';

  @override
  String get setTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get setReadingTheme => 'Warna halaman mushaf';

  @override
  String get readingAuto => 'Sama dengan aplikasi';

  @override
  String get readingPaper => 'Kertas';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingNight => 'Malam';

  @override
  String get setMushafLayout => 'Tata letak mushaf';

  @override
  String get mushafUthmani15 => 'Madinah, 15 baris';

  @override
  String get mushafIndopak16 => 'IndoPak, 16 baris';

  @override
  String get mushafIndopak15 => 'IndoPak, 15 baris';

  @override
  String get mushafIndopak13 => 'IndoPak, 13 baris';

  @override
  String get setReflow => 'Teks mengalir';

  @override
  String get setReflowSub =>
      'Memungkinkan teks lebih besar, tanpa tata letak halaman yang tetap.';

  @override
  String get setFontSize => 'Ukuran huruf';

  @override
  String get setFontSizeSub =>
      'Nyalakan \'Teks mengalir\' untuk mengubah ukuran.';

  @override
  String get setPageTransition => 'Pergantian halaman';

  @override
  String get transitionSlide => 'Geser';

  @override
  String get transitionTurn => 'Balik halaman';

  @override
  String get setDailyTime => 'Waktu murajaah harian';

  @override
  String get setRetention => 'Target daya ingat';

  @override
  String get setRetentionHelp =>
      'Target lebih tinggi berarti lebih banyak murajaah dan lebih sedikit lupa. 90% cocok untuk kebanyakan orang.';

  @override
  String get setMemorized => 'Hafalanku';

  @override
  String get setNewMemorization => 'Hafalan baru';

  @override
  String get setTapTranslation => 'Tekan lama menampilkan terjemahan';

  @override
  String get setTapTranslationSub =>
      'Jika mati, tekan lama menandai kata untuk murajaah.';

  @override
  String get setColorMutashabihat => 'Warnai ayat-ayat mirip';

  @override
  String get setTranslation => 'Terjemahan';

  @override
  String get setTranslationDefault => 'Muhammad Junagarhi (Urdu)';

  @override
  String get setHaptics => 'Getaran';

  @override
  String get setReduceMotion => 'Kurangi animasi';

  @override
  String get setLanguage => 'Bahasa';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get setBackup => 'Cadangkan';

  @override
  String get setBackupSub => 'Simpan salinan datamu ke sebuah file.';

  @override
  String get setBackupDone => 'Cadangan tersimpan';

  @override
  String get setRestore => 'Pulihkan cadangan';

  @override
  String get setRestoreSub => 'Kembalikan datamu dari file cadangan.';

  @override
  String setRestoreDone(String file) {
    return 'Dipulihkan dari $file';
  }

  @override
  String get setRestorePick => 'Pilih file cadangan';

  @override
  String get setRestoreConfirmTitle => 'Pulihkan cadangan ini?';

  @override
  String get setRestoreConfirmBody =>
      'File ini menggantikan data di ponsel ini: hafalan, murajaah, kesalahan, dan pengaturan.';

  @override
  String get setRestoreConfirm => 'Pulihkan';

  @override
  String get setRestoreTooNew =>
      'Cadangan ini berasal dari versi aplikasi yang lebih baru. Perbarui aplikasi, lalu coba lagi.';

  @override
  String get setRestoreUnknown => 'File ini bukan cadangan dari aplikasi ini.';

  @override
  String get setRestoreProfile => 'Ini file satu murid. Bukalah dari Halaqah.';

  @override
  String get setVersion => 'Versi';

  @override
  String get setLicenses => 'Lisensi & kredit';

  @override
  String get setLicensesSub => 'Huruf, data, dan pustaka yang digunakan';

  @override
  String get setSourceCode => 'Kode sumber';

  @override
  String get setPrivacy => 'Privasi';

  @override
  String get setPrivacyBody =>
      'Aplikasi ini tidak pernah terhubung ke internet. Semua datamu tetap di ponselmu.';

  @override
  String get trTitle => 'Ganti terjemahan';

  @override
  String get trBody =>
      'Kamu bisa memuat file terjemahan dari Tanzil berformat \'Text\' dengan tombol \'Muat\' di bawah.';

  @override
  String get trRestoreDefault => 'Kembalikan bawaan';

  @override
  String get trRestored => 'Terjemahan bawaan dikembalikan';

  @override
  String get trLoad => 'Muat…';

  @override
  String get trPick => 'Pilih file terjemahan';

  @override
  String get trInvalid => 'File terjemahan tidak valid';

  @override
  String get trLoaded => 'Terjemahan dimuat';

  @override
  String get readerIndex => 'Daftar isi';

  @override
  String get readerNextPage => 'Halaman berikutnya';

  @override
  String get readerPrevPage => 'Halaman sebelumnya';

  @override
  String get readerBookmark => 'Tandai halaman ini';

  @override
  String get readerFontSmaller => 'Teks lebih kecil';

  @override
  String get readerFontLarger => 'Teks lebih besar';

  @override
  String get readerFontReset => 'Ukuran bawaan';

  @override
  String readerPage(String n) {
    return 'Halaman $n';
  }

  @override
  String get tocJuz => 'Juz';

  @override
  String get tocSurah => 'Surah';

  @override
  String get tocAyah => 'Ayat';

  @override
  String get tocGoToAyah => 'Ke ayat';

  @override
  String juzN(String n) {
    return 'Juz $n';
  }

  @override
  String paraN(String n) {
    return 'Juz $n';
  }

  @override
  String get translation => 'Terjemahan';

  @override
  String get ruku => 'Ruku\'';

  @override
  String rukuInPara(String n) {
    return 'Ruku\' dalam juz: $n';
  }

  @override
  String rukuInSurah(String n) {
    return 'Ruku\' dalam surah: $n';
  }

  @override
  String get bookmarksTitle => 'Penanda';

  @override
  String get bookmarksEmpty => 'Belum ada penanda';

  @override
  String get bookmarksEmptyHint =>
      'Tambahkan penanda dari bilah mushaf untuk kembali ke suatu halaman.';

  @override
  String surahLabel(String name) {
    return 'Surah $name';
  }

  @override
  String markedTitle(String juz) {
    return 'Ayat bertanda · $juz';
  }

  @override
  String get markedNext => 'Juz berikutnya';

  @override
  String get markedPrev => 'Juz sebelumnya';

  @override
  String get markedEmpty => 'Tidak ada ayat bertanda di juz ini';

  @override
  String get mutTitle => 'Ayat-ayat mirip';

  @override
  String mutForJuz(String juz) {
    return 'Ayat-ayat mirip · $juz';
  }

  @override
  String get quizSelectTitle => 'Pilih juz untuk kuis';

  @override
  String get quizMode => 'Jenis kuis';

  @override
  String get quizModeNext => 'Ayat berikutnya';

  @override
  String get quizModeEnd => 'Akhir ayat';

  @override
  String get quizModeMix => 'Campuran';

  @override
  String get quizStart => 'Mulai kuis';

  @override
  String get searchTitle => 'Cari di Al-Qur\'an';

  @override
  String get searchHint => 'Ketik kata atau frasa…';

  @override
  String get searchWholeWord => 'Cocokkan seluruh kata';

  @override
  String get searchAction => 'Cari';

  @override
  String get searchNoResults => 'Tidak ada hasil';

  @override
  String get a11yMore => 'Opsi lainnya';

  @override
  String get a11yIncrease => 'Tambah';

  @override
  String get a11yDecrease => 'Kurangi';

  @override
  String get a11yDeleteSelected => 'Hapus yang dipilih';

  @override
  String get a11ySelectAll => 'Pilih semua';

  @override
  String get a11yGoTo => 'Buka';

  @override
  String get navHalaqa => 'Halaqah';

  @override
  String studentsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n murid',
    );
    return '$_temp0';
  }

  @override
  String get moreHalaqa => 'Halaqah';

  @override
  String get moreHalaqaSub =>
      'Untuk guru yang mendampingi murid, atau murid yang mengirim catatannya';

  @override
  String get setTeacherMode => 'Mode guru';

  @override
  String get setTeacherModeSub =>
      'Halaqah menggantikan Kemajuan di bilah bawah';

  @override
  String get halaqaIntroBody =>
      'Dampingi murid-muridmu di ponsel ini: masing-masing punya halaman, murajaah, dan kesalahannya sendiri. Dengarkan bacaan mereka dan tandai tempat mereka keliru; murajaah mereka dijadwalkan otomatis.';

  @override
  String get halaqaTurnOn => 'Nyalakan mode guru';

  @override
  String get halaqaForStudents => 'Jika kamu seorang murid';

  @override
  String get halaqaSendMine => 'Kirim catatanku ke guru';

  @override
  String get halaqaSendMineSub =>
      'Satu file berisi hafalan, murajaah, dan kesalahanmu';

  @override
  String get halaqaImport => 'Impor file murid';

  @override
  String get halaqaAddStudent => 'Tambah murid';

  @override
  String get halaqaEmptyTitle => 'Belum ada murid';

  @override
  String get halaqaEmptyBody =>
      'Tambahkan murid untuk mendampingi hafalan dan murajaahnya, atau impor file yang ia kirim.';

  @override
  String get halaqaMe => 'Kemajuanku';

  @override
  String get halaqaPeer => 'Saling menyimak';

  @override
  String get halaqaPeerSub => 'Dua orang bergantian di satu ponsel';

  @override
  String get halaqaArchived => 'Murid yang diarsipkan';

  @override
  String get halaqaStudents => 'Murid';

  @override
  String get halaqaTools => 'Alat';

  @override
  String studentDue(String pages, String minutes) {
    return '$pages hari ini, sekitar $minutes';
  }

  @override
  String get studentNothingDue => 'Tidak ada murajaah hari ini';

  @override
  String get studentDoneToday => 'Murajaah hari ini selesai';

  @override
  String get studentNoPages => 'Hafalan belum diatur';

  @override
  String get studentNameTitle => 'Nama murid';

  @override
  String get studentNameHint => 'Nama';

  @override
  String get studentUnnamed => 'Murid tanpa nama';

  @override
  String get studentListen => 'Simak bacaannya';

  @override
  String get studentSetPages => 'Atur hafalannya';

  @override
  String get studentMemorized => 'Halaman yang dihafal';

  @override
  String get studentNote => 'Catatan guru';

  @override
  String get studentNoteSub => 'Tampil di laporan pekanan';

  @override
  String get studentNoteEmpty => 'Tidak ada catatan';

  @override
  String get studentReport => 'Laporan pekanan';

  @override
  String get studentShare => 'Kirim file murid';

  @override
  String get studentShareSub => 'Lewat WhatsApp, Telegram, atau Bluetooth';

  @override
  String get studentRename => 'Ganti nama';

  @override
  String get studentArchive => 'Arsipkan murid';

  @override
  String studentArchiveTitle(String name) {
    return 'Arsipkan $name?';
  }

  @override
  String get studentArchiveBody =>
      'Ia keluar dari daftar; datanya tetap tersimpan dan bisa kamu kembalikan kapan saja.';

  @override
  String get studentArchiveConfirm => 'Arsipkan';

  @override
  String get studentUnarchive => 'Kembalikan';

  @override
  String get studentDelete => 'Hapus permanen';

  @override
  String studentDeleteTitle(String name) {
    return 'Hapus $name secara permanen?';
  }

  @override
  String get studentDeleteBody =>
      'Halaman, murajaah, dan kesalahannya dihapus dari ponsel ini. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get studentDeleteConfirm => 'Hapus';

  @override
  String get importTitle => 'File murid';

  @override
  String importNewBody(String name) {
    return 'File ini milik “$name”, yang belum ada di ponsel ini.';
  }

  @override
  String get importAsStudent => 'Tambahkan sebagai murid';

  @override
  String get importIntoMe => 'Gabungkan ke catatanku';

  @override
  String importMergedStudent(String name) {
    return 'Catatan $name diperbarui.';
  }

  @override
  String get importMergedMe => 'Catatanmu diperbarui.';

  @override
  String importAdded(String name) {
    return '$name bergabung dengan halaqah.';
  }

  @override
  String get importFullBackup =>
      'Ini cadangan lengkap; pulihkan dari Pengaturan.';

  @override
  String listenTitle(String name) {
    return '$name sedang membaca';
  }

  @override
  String get listenHint =>
      'Ketuk kata yang ia lupa; tekan lama untuk memilih jenis kesalahan.';

  @override
  String get peerBody =>
      'Pilih dua orang: satu membaca satu halaman, yang lain menyimak dan menandai kesalahan, lalu bergantian.';

  @override
  String get peerFirst => 'Pertama';

  @override
  String get peerSecond => 'Kedua';

  @override
  String get peerMe => 'Saya';

  @override
  String get peerPages => 'Halaman masing-masing';

  @override
  String get peerStart => 'Mulai';

  @override
  String peerNothing(String name) {
    return '$name belum punya halaman hafalan.';
  }

  @override
  String peerTurn(String name) {
    return 'Sedang membaca: $name';
  }

  @override
  String get peerTwoPeople => 'Pilih dua orang yang berbeda.';

  @override
  String reportWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportPages => 'halaman dimurajaah';

  @override
  String get reportMistakes => 'kesalahan';

  @override
  String get reportTrend => 'Kesalahan dalam delapan pekan';

  @override
  String get reportWeak => 'Ayat yang perlu perhatian';

  @override
  String get reportNoWeak => 'Tidak ada ayat yang sulit pekan ini';

  @override
  String get reportShare => 'Kirim laporan';

  @override
  String get shareFailed => 'Tidak bisa membuka menu berbagi.';

  @override
  String get halaqaReceive => 'Buka file dari guruku';

  @override
  String get halaqaReceiveSub => 'Catatan dari gurumu digabungkan ke catatanmu';

  @override
  String get modeFirstWord => 'Kata pertama';

  @override
  String get moreSurahTest => 'Tes surah';

  @override
  String get moreSurahTestSub => 'Ayat acak dari surah yang kamu hafal';

  @override
  String get surahTestPick => 'Pilih surah';

  @override
  String get surahTestPickSub => 'Dari surah yang sudah kamu hafal';

  @override
  String get surahTestNone =>
      'Belum ada surah yang dihafal. Atur hafalanmu di Pengaturan.';

  @override
  String get surahTestCue => 'Petunjuk';

  @override
  String get surahTestCueNone => 'Nomor ayat saja';

  @override
  String get surahTestCueFirstWord => 'Kata pertama';

  @override
  String get surahTestCuePrevious => 'Ayat sebelumnya';

  @override
  String get surahTestCount => 'Jumlah ayat';

  @override
  String get surahTestPart => 'الجزء من السورة';

  @override
  String get surahTestWhole => 'السورة كاملة';

  @override
  String get surahTestFirstHalf => 'النصف الأول';

  @override
  String get surahTestSecondHalf => 'النصف الثاني';

  @override
  String get surahTestStart => 'Mulai tes';

  @override
  String get surahTestRecite => 'Bacalah ayat dari hafalan, lalu tampilkan.';

  @override
  String get surahTestBefore => 'Sebelumnya:';

  @override
  String get surahTestStartsWith => 'Diawali dengan:';

  @override
  String get surahTestReveal => 'Tampilkan ayat';

  @override
  String get surahTestHow => 'Bagaimana hasilnya?';

  @override
  String get surahTestResultTitle => 'Hasil tes';

  @override
  String surahTestResultBody(String mastered, String total) {
    return 'Kamu lancar $mastered dari $total.';
  }

  @override
  String get surahTestWeakNote => 'Ayat yang keliru ditambahkan ke murajaahmu.';

  @override
  String get surahTestAllGood =>
      'Tidak ada yang perlu diulang, semoga Allah memberkahimu.';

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
  String get tourTodayPlanTitle => 'Hafalan baru';

  @override
  String get tourTodayPlanBody =>
      'Kartu pertama adalah hafalan hari ini. Ketuk untuk melihat ayatnya. Setelah menghafal, ketuk \"Saya sudah menghafal\" untuk mencatatnya.';

  @override
  String get tourTodayReviewTitle => 'Murajaah';

  @override
  String get tourTodayReviewBody =>
      'Di bawahnya, murajaah diurutkan menurut prioritas. Urutannya bisa diubah di Pengaturan: yang terlemah dulu, tersulit, atau termudah. Setelah tiap halaman, nilai diri Anda.';

  @override
  String get tourMushafToolsTitle => 'Alat Mushaf';

  @override
  String get tourMushafToolsBody =>
      'Di atas Mushaf: pencarian, ukuran huruf, penanda, dan daftar isi. Tampilan halaman bisa diubah di Pengaturan.';

  @override
  String get tourProgressDetailsTitle => 'Detail kemajuan';

  @override
  String get tourProgressDetailsBody =>
      'Kalender mewarnai setiap hari sesuai kualitas sesi. Siklus dan pencapaian ada di bawahnya. Semakin rajin murajaah, semakin berkembang.';

  @override
  String get tourMoreStudyTitle => 'Alat belajar';

  @override
  String get tourMoreStudyBody =>
      'Di sini: Halaqa (untuk guru atau mengirim catatan Anda), pemeriksaan bacaan, dengar dan ulangi, permainan, ayat-ayat mirip, ayat yang ditandai, penanda, dan kuis cepat.';

  @override
  String get tourMoreSettingsTitle => 'Pengaturan';

  @override
  String get tourMoreSettingsBody =>
      'Di Pengaturan Anda bisa mengubah: tampilan dan bahasa, tata letak Mushaf, waktu murajaah harian, pengingat, dan cadangan data. Tur ini bisa diulang dari sini.';

  @override
  String get tourTapSettingsTitle => 'Pengaturan';

  @override
  String get tourTapSettingsBody =>
      'Ketuk Pengaturan untuk membukanya. Di sini Anda bisa mengubah semuanya.';

  @override
  String get tourSettingsTranslationTitle => 'Terjemahan dan tafsir';

  @override
  String get tourSettingsTranslationBody =>
      'Ketuk Terjemahan dan pilih makna ayat dalam bahasa Anda. Ini muncul saat Anda menekan lama sebuah ayat di Mushaf.';

  @override
  String get tourSettingsTeacherTitle => 'Mode guru';

  @override
  String get tourSettingsTeacherBody =>
      'Jika Anda guru, aktifkan Mode guru: Halaqa menggantikan Kemajuan, dan Anda bisa memantau murid serta menilai bacaan mereka.';
}
