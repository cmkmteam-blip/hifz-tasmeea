import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_id.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ha'),
    Locale('id'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والتسميع الذكي'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get start;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطٍّ'**
  String get skip;

  /// No description provided for @change.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get change;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ'**
  String get copied;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إكمال ذلك. حاول مرة أخرى.'**
  String get errorGeneric;

  /// No description provided for @errorWithDetail.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إكمال ذلك: {detail}'**
  String errorWithDetail(String detail);

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorTitle;

  /// No description provided for @tryAgain.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get tryAgain;

  /// No description provided for @navToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navToday;

  /// No description provided for @navMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get navMushaf;

  /// No description provided for @navProgress.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get navProgress;

  /// No description provided for @navMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navMore;

  /// No description provided for @hijriMonth1.
  ///
  /// In ar, this message translates to:
  /// **'محرّم'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In ar, this message translates to:
  /// **'صفر'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In ar, this message translates to:
  /// **'ربيع الأول'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In ar, this message translates to:
  /// **'ربيع الآخر'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In ar, this message translates to:
  /// **'جمادى الأولى'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In ar, this message translates to:
  /// **'جمادى الآخرة'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In ar, this message translates to:
  /// **'رجب'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In ar, this message translates to:
  /// **'شعبان'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In ar, this message translates to:
  /// **'رمضان'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In ar, this message translates to:
  /// **'شوّال'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In ar, this message translates to:
  /// **'ذو القعدة'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In ar, this message translates to:
  /// **'ذو الحجة'**
  String get hijriMonth12;

  /// No description provided for @hijriDate.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year} هـ'**
  String hijriDate(String day, String month, String year);

  /// No description provided for @greetMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير'**
  String get greetMorning;

  /// No description provided for @greetAfternoon.
  ///
  /// In ar, this message translates to:
  /// **'طاب يومك'**
  String get greetAfternoon;

  /// No description provided for @greetEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير'**
  String get greetEvening;

  /// No description provided for @pagesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة واحدة} =2{صفحتان} few{{n} صفحات} many{{n} صفحة} other{{n} صفحة}}'**
  String pagesCount(int count, String n);

  /// No description provided for @minutesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دقيقة واحدة} =2{دقيقتان} few{{n} دقائق} many{{n} دقيقة} other{{n} دقيقة}}'**
  String minutesCount(int count, String n);

  /// No description provided for @juzCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جزء واحد} =2{جزآن} few{{n} أجزاء} many{{n} جزءًا} other{{n} جزءًا}}'**
  String juzCount(int count, String n);

  /// No description provided for @surahCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سورة واحدة} =2{سورتان} few{{n} سور} many{{n} سورة} other{{n} سورة}}'**
  String surahCount(int count, String n);

  /// No description provided for @linesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سطر واحد} =2{سطران} few{{n} أسطر} many{{n} سطرًا} other{{n} سطرًا}}'**
  String linesCount(int count, String n);

  /// No description provided for @daysCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد} =2{يومان} few{{n} أيام} many{{n} يومًا} other{{n} يومًا}}'**
  String daysCount(int count, String n);

  /// No description provided for @mistakesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{خطأ واحد} =2{خطآن} few{{n} أخطاء} many{{n} خطأً} other{{n} خطأً}}'**
  String mistakesCount(int count, String n);

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والتسميع'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'خطة يومية هادئة لحفظ جديد ومراجعة ما حفظت، وتسمع تلاوتك على هاتفك دون إنترنت.'**
  String get onbWelcomeBody;

  /// No description provided for @onbMemorizedTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تحفظ من القرآن؟'**
  String get onbMemorizedTitle;

  /// No description provided for @onbMemorizedBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر ما تحفظه، ويمكنك تعديله لاحقًا من الإعدادات.'**
  String get onbMemorizedBody;

  /// No description provided for @onbByJuz.
  ///
  /// In ar, this message translates to:
  /// **'بالجزء'**
  String get onbByJuz;

  /// No description provided for @onbBySurah.
  ///
  /// In ar, this message translates to:
  /// **'بالسورة'**
  String get onbBySurah;

  /// No description provided for @onbAll.
  ///
  /// In ar, this message translates to:
  /// **'القرآن كاملًا'**
  String get onbAll;

  /// No description provided for @onbClear.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التحديد'**
  String get onbClear;

  /// No description provided for @onbSelected.
  ///
  /// In ar, this message translates to:
  /// **'المحدَّد: {amount}'**
  String onbSelected(String amount);

  /// No description provided for @onbTimeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كم دقيقة للمراجعة يوميًا؟'**
  String get onbTimeTitle;

  /// No description provided for @onbTimeBody.
  ///
  /// In ar, this message translates to:
  /// **'نوزّع المراجعة على هذا الوقت، ولا نطلب أكثر منه.'**
  String get onbTimeBody;

  /// No description provided for @onbMinutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{n} د'**
  String onbMinutesShort(String n);

  /// No description provided for @onbNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تحفظ جديدًا هذه الأيام؟'**
  String get onbNewTitle;

  /// No description provided for @onbNewBody.
  ///
  /// In ar, this message translates to:
  /// **'أخبرنا أين وصلت وكم تحفظ في اليوم، فنضيف له مراجعة قريبة.'**
  String get onbNewBody;

  /// No description provided for @onbNewNo.
  ///
  /// In ar, this message translates to:
  /// **'لا، أراجع فقط'**
  String get onbNewNo;

  /// No description provided for @onbNewYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أحفظ جديدًا'**
  String get onbNewYes;

  /// No description provided for @onbNewWhere.
  ///
  /// In ar, this message translates to:
  /// **'أين وصلت؟'**
  String get onbNewWhere;

  /// No description provided for @onbNewPerDay.
  ///
  /// In ar, this message translates to:
  /// **'كم تحفظ في اليوم؟'**
  String get onbNewPerDay;

  /// No description provided for @onbReadyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم جاهزة'**
  String get onbReadyTitle;

  /// No description provided for @onbReadyBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه خطتك، ويمكنك تعديلها في أي وقت.'**
  String get onbReadyBody;

  /// No description provided for @onbSummaryMemorized.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ'**
  String get onbSummaryMemorized;

  /// No description provided for @onbSummaryTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت المراجعة'**
  String get onbSummaryTime;

  /// No description provided for @onbSummaryNew.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get onbSummaryNew;

  /// No description provided for @onbSummaryNone.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد'**
  String get onbSummaryNone;

  /// No description provided for @onbPerDay.
  ///
  /// In ar, this message translates to:
  /// **'{amount} يوميًا'**
  String onbPerDay(String amount);

  /// No description provided for @onbGoToday.
  ///
  /// In ar, this message translates to:
  /// **'افتح مراجعة اليوم'**
  String get onbGoToday;

  /// No description provided for @onbNothingSelected.
  ///
  /// In ar, this message translates to:
  /// **'اختر جزءًا واحدًا على الأقل، أو تخطَّ هذه الخطوة.'**
  String get onbNothingSelected;

  /// No description provided for @todayTiers.
  ///
  /// In ar, this message translates to:
  /// **'سبقي: {recent} · منزل: {older}'**
  String todayTiers(String recent, String older);

  /// No description provided for @todaySession.
  ///
  /// In ar, this message translates to:
  /// **'{pages} للمراجعة'**
  String todaySession(String pages);

  /// No description provided for @todayAbout.
  ///
  /// In ar, this message translates to:
  /// **'نحو {minutes}'**
  String todayAbout(String minutes);

  /// No description provided for @todayStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ مراجعة اليوم'**
  String get todayStart;

  /// No description provided for @todayContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع المراجعة'**
  String get todayContinue;

  /// No description provided for @todayDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'أتممت مراجعة اليوم'**
  String get todayDoneTitle;

  /// No description provided for @todayDoneBlessing.
  ///
  /// In ar, this message translates to:
  /// **'بارك الله في حفظك.'**
  String get todayDoneBlessing;

  /// No description provided for @todayExtra.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة إضافية'**
  String get todayExtra;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بتحديد ما تحفظه'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'نبني لك مراجعة يومية من محفوظك.'**
  String get todayEmptyBody;

  /// No description provided for @todayEmptyAction.
  ///
  /// In ar, this message translates to:
  /// **'اختر المحفوظ'**
  String get todayEmptyAction;

  /// No description provided for @todayNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get todayNewTitle;

  /// No description provided for @todayNewDetail.
  ///
  /// In ar, this message translates to:
  /// **'{lines} من صفحة {page}'**
  String todayNewDetail(String lines, String page);

  /// No description provided for @todayOpenNew.
  ///
  /// In ar, this message translates to:
  /// **'افتح'**
  String get todayOpenNew;

  /// No description provided for @statStreak.
  ///
  /// In ar, this message translates to:
  /// **'أيام متتالية'**
  String get statStreak;

  /// No description provided for @statMemorized.
  ///
  /// In ar, this message translates to:
  /// **'صفحات محفوظة'**
  String get statMemorized;

  /// No description provided for @todayBacklog.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة المتأخرة كثيرة، فوزّعناها على {days} بهدوء.'**
  String todayBacklog(String days);

  /// No description provided for @sessionPageOf.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {x} من {n}'**
  String sessionPageOf(String x, String n);

  /// No description provided for @sessionNextPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get sessionNextPage;

  /// No description provided for @sessionFinish.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get sessionFinish;

  /// No description provided for @sessionFinishedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت'**
  String get sessionFinishedTitle;

  /// No description provided for @sessionFinishedBody.
  ///
  /// In ar, this message translates to:
  /// **'راجعت {pages} اليوم.'**
  String sessionFinishedBody(String pages);

  /// No description provided for @ayahsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية واحدة} =2{آيتان} few{{n} آيات} many{{n} آية} other{{n} آية}}'**
  String ayahsCount(int count, String n);

  /// No description provided for @todaySessionWithAyahs.
  ///
  /// In ar, this message translates to:
  /// **'{pages} و{ayahs} للمراجعة'**
  String todaySessionWithAyahs(String pages, String ayahs);

  /// No description provided for @statRetention.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التذكّر'**
  String get statRetention;

  /// No description provided for @sessionItemOf.
  ///
  /// In ar, this message translates to:
  /// **'{x} من {n}'**
  String sessionItemOf(String x, String n);

  /// No description provided for @sessionRecent.
  ///
  /// In ar, this message translates to:
  /// **'حفظ هذا الأسبوع'**
  String get sessionRecent;

  /// No description provided for @sessionOlder.
  ///
  /// In ar, this message translates to:
  /// **'منزل'**
  String get sessionOlder;

  /// No description provided for @todayRatioHint.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {review} صفحات مراجعة مقابل {fresh} صفحة جديدة. الإيقاع المعتاد نحو {ratio} صفحات مراجعة لكل صفحة جديدة، وهذا اقتراح فقط.'**
  String todayRatioHint(String review, String fresh, String ratio);

  /// No description provided for @sessionRate.
  ///
  /// In ar, this message translates to:
  /// **'قيّم الصفحة'**
  String get sessionRate;

  /// No description provided for @sessionRateAyah.
  ///
  /// In ar, this message translates to:
  /// **'قيّم الآية'**
  String get sessionRateAyah;

  /// No description provided for @mistakeSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'نوع الخطأ'**
  String get mistakeSheetTitle;

  /// No description provided for @mistakeSheetBody.
  ///
  /// In ar, this message translates to:
  /// **'النوع يظهر في ملخص الصفحة وعلى شكل الكلمة في المصحف، ولا يغيّر التقييم ولا موعد المراجعة.'**
  String get mistakeSheetBody;

  /// No description provided for @mistakeForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيان'**
  String get mistakeForgot;

  /// No description provided for @mistakeMutashabih.
  ///
  /// In ar, this message translates to:
  /// **'خلط بآية متشابهة'**
  String get mistakeMutashabih;

  /// No description provided for @mistakeHesitation.
  ///
  /// In ar, this message translates to:
  /// **'تردّد'**
  String get mistakeHesitation;

  /// No description provided for @mistakePronunciation.
  ///
  /// In ar, this message translates to:
  /// **'نطق وتشكيل'**
  String get mistakePronunciation;

  /// No description provided for @mistakeAdded.
  ///
  /// In ar, this message translates to:
  /// **'زيادة'**
  String get mistakeAdded;

  /// No description provided for @mistakeMarked.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get mistakeMarked;

  /// No description provided for @mistakesCleared.
  ///
  /// In ar, this message translates to:
  /// **'أُزيل {mistakes} بعد ثلاث مراجعات صحيحة.'**
  String mistakesCleared(String mistakes);

  /// No description provided for @modeRead.
  ///
  /// In ar, this message translates to:
  /// **'قراءة'**
  String get modeRead;

  /// No description provided for @modeHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get modeHide;

  /// No description provided for @modeFirstLetter.
  ///
  /// In ar, this message translates to:
  /// **'الحرف الأول'**
  String get modeFirstLetter;

  /// No description provided for @modeWordByWord.
  ///
  /// In ar, this message translates to:
  /// **'كلمة كلمة'**
  String get modeWordByWord;

  /// No description provided for @modeNextAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get modeNextAyah;

  /// No description provided for @modeFillGap.
  ///
  /// In ar, this message translates to:
  /// **'املأ الفراغ'**
  String get modeFillGap;

  /// No description provided for @modeAyahEnding.
  ///
  /// In ar, this message translates to:
  /// **'خاتمة الآية'**
  String get modeAyahEnding;

  /// No description provided for @hideByLine.
  ///
  /// In ar, this message translates to:
  /// **'سطرًا سطرًا'**
  String get hideByLine;

  /// No description provided for @hideByAyah.
  ///
  /// In ar, this message translates to:
  /// **'آيةً آية'**
  String get hideByAyah;

  /// No description provided for @recallReveal.
  ///
  /// In ar, this message translates to:
  /// **'اكشف'**
  String get recallReveal;

  /// No description provided for @recallRevealHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب للأسفل أو اضغط على المخفي لتكشفه.'**
  String get recallRevealHint;

  /// No description provided for @sessionDonePage.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت الصفحة'**
  String get sessionDonePage;

  /// No description provided for @resultHints.
  ///
  /// In ar, this message translates to:
  /// **'تلميحات'**
  String get resultHints;

  /// No description provided for @resultClean.
  ///
  /// In ar, this message translates to:
  /// **'بلا أخطاء'**
  String get resultClean;

  /// No description provided for @resultAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'دقة التسميع'**
  String get resultAccuracy;

  /// No description provided for @setRecallMode.
  ///
  /// In ar, this message translates to:
  /// **'طريقة المراجعة'**
  String get setRecallMode;

  /// No description provided for @setGapRatio.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الفراغات'**
  String get setGapRatio;

  /// No description provided for @setShowMistakes.
  ///
  /// In ar, this message translates to:
  /// **'إظهار أخطائي في المصحف'**
  String get setShowMistakes;

  /// No description provided for @mutGroupsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مجموعة واحدة} =2{مجموعتان} few{{n} مجموعات} many{{n} مجموعة} other{{n} مجموعة}}'**
  String mutGroupsCount(int count, String n);

  /// No description provided for @mutEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'آيات متشابهة'**
  String get mutEyebrow;

  /// No description provided for @mutWhereTitle.
  ///
  /// In ar, this message translates to:
  /// **'من أين هذه الآية؟'**
  String get mutWhereTitle;

  /// No description provided for @mutCompleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الآية في موضعها'**
  String get mutCompleteTitle;

  /// No description provided for @mutDifferenceTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الفرق بينهما؟'**
  String get mutDifferenceTitle;

  /// No description provided for @mutDifferenceBody.
  ///
  /// In ar, this message translates to:
  /// **'تذكّر الفروق، ثم اكشفها وقيّم.'**
  String get mutDifferenceBody;

  /// No description provided for @mutRevealDiff.
  ///
  /// In ar, this message translates to:
  /// **'اكشف الفروق'**
  String get mutRevealDiff;

  /// No description provided for @mutCorrect.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، هذا هو الموضع.'**
  String get mutCorrect;

  /// No description provided for @mutWrong.
  ///
  /// In ar, this message translates to:
  /// **'هذه الآية من {place}'**
  String mutWrong(String place);

  /// No description provided for @mutNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get mutNext;

  /// No description provided for @mutPracticeGroup.
  ///
  /// In ar, this message translates to:
  /// **'تدرّب على هذه الآيات'**
  String get mutPracticeGroup;

  /// No description provided for @mutHubSub.
  ///
  /// In ar, this message translates to:
  /// **'{groups} فيما تحفظ'**
  String mutHubSub(String groups);

  /// No description provided for @mutHubDue.
  ///
  /// In ar, this message translates to:
  /// **'{groups} للتدريب اليوم'**
  String mutHubDue(String groups);

  /// No description provided for @mutHubStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التدريب'**
  String get mutHubStart;

  /// No description provided for @mutHubEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا متشابهات فيما تحفظ بعد. أضف ما تحفظه لتظهر هنا.'**
  String get mutHubEmpty;

  /// No description provided for @mutHubByJuz.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجزء'**
  String get mutHubByJuz;

  /// No description provided for @mutMarkerLabel.
  ///
  /// In ar, this message translates to:
  /// **'آية لها متشابه، اضغط لعرضه'**
  String get mutMarkerLabel;

  /// No description provided for @reminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك {pages} اليوم، نحو {minutes}.'**
  String reminderBody(String pages, String minutes);

  /// No description provided for @reminderBodyShort.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة قصيرة لبعض الآيات، نحو {minutes}.'**
  String reminderBodyShort(String minutes);

  /// No description provided for @reminderChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير المراجعة'**
  String get reminderChannel;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'تذكير هادئ في الوقت الذي تختاره، فقط حين تكون لديك مراجعة.'**
  String get reminderChannelDescription;

  /// No description provided for @setReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get setReminder;

  /// No description provided for @setReminderOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get setReminderOff;

  /// No description provided for @setReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك في هذا الوقت فقط حين تكون لديك مراجعة. لا يخرج شيء من هاتفك.'**
  String get setReminderBody;

  /// No description provided for @setReminderOn.
  ///
  /// In ar, this message translates to:
  /// **'شغّل التذكير'**
  String get setReminderOn;

  /// No description provided for @setReminderStop.
  ///
  /// In ar, this message translates to:
  /// **'أوقف التذكير'**
  String get setReminderStop;

  /// No description provided for @setReminderTime.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الوقت'**
  String get setReminderTime;

  /// No description provided for @setReviewOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب المراجعة'**
  String get setReviewOrder;

  /// No description provided for @setReviewOrderHelp.
  ///
  /// In ar, this message translates to:
  /// **'كيف تُرتَّب الصفحات المستحقة في تبويب اليوم.'**
  String get setReviewOrderHelp;

  /// No description provided for @orderWeakest.
  ///
  /// In ar, this message translates to:
  /// **'الأضعف أولًا'**
  String get orderWeakest;

  /// No description provided for @orderHardest.
  ///
  /// In ar, this message translates to:
  /// **'الأصعب أولًا'**
  String get orderHardest;

  /// No description provided for @orderEasiest.
  ///
  /// In ar, this message translates to:
  /// **'الأسهل أولًا'**
  String get orderEasiest;

  /// No description provided for @progressDayQualityTitle.
  ///
  /// In ar, this message translates to:
  /// **'جودة كل يوم هذا الشهر'**
  String get progressDayQualityTitle;

  /// No description provided for @dayQualityExcellent.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز'**
  String get dayQualityExcellent;

  /// No description provided for @dayQualityGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد'**
  String get dayQualityGood;

  /// No description provided for @dayQualityFair.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get dayQualityFair;

  /// No description provided for @dayQualityNeedsWork.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج تمرينًا'**
  String get dayQualityNeedsWork;

  /// No description provided for @progressCycleTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدورات'**
  String get progressCycleTitle;

  /// No description provided for @progressCycleHistory.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدورات المكتملة'**
  String get progressCycleHistory;

  /// No description provided for @progressCycleStatus.
  ///
  /// In ar, this message translates to:
  /// **'أكملت {completed} دورة · الدورة الحالية {percent}'**
  String progressCycleStatus(String completed, String percent);

  /// No description provided for @progressAchievements.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get progressAchievements;

  /// No description provided for @achFirstPage.
  ///
  /// In ar, this message translates to:
  /// **'أول صفحة'**
  String get achFirstPage;

  /// No description provided for @achTenPages.
  ///
  /// In ar, this message translates to:
  /// **'١٠ صفحات'**
  String get achTenPages;

  /// No description provided for @achFiftyPages.
  ///
  /// In ar, this message translates to:
  /// **'٥٠ صفحة'**
  String get achFiftyPages;

  /// No description provided for @achHundredPages.
  ///
  /// In ar, this message translates to:
  /// **'١٠٠ صفحة'**
  String get achHundredPages;

  /// No description provided for @achWeek.
  ///
  /// In ar, this message translates to:
  /// **'سلسلة ٧ أيام'**
  String get achWeek;

  /// No description provided for @achMonth.
  ///
  /// In ar, this message translates to:
  /// **'سلسلة ٣٠ يومًا'**
  String get achMonth;

  /// No description provided for @achFirstCycle.
  ///
  /// In ar, this message translates to:
  /// **'أول دورة كاملة'**
  String get achFirstCycle;

  /// No description provided for @moreListen.
  ///
  /// In ar, this message translates to:
  /// **'الترديد من القارئ'**
  String get moreListen;

  /// No description provided for @moreListenSub.
  ///
  /// In ar, this message translates to:
  /// **'اسمع الآية وكررها، ثم ردّدها من الذاكرة'**
  String get moreListenSub;

  /// No description provided for @audioListenTitle.
  ///
  /// In ar, this message translates to:
  /// **'الترديد من القارئ'**
  String get audioListenTitle;

  /// No description provided for @listenIntro.
  ///
  /// In ar, this message translates to:
  /// **'استورد ملفات القارئ (ملف مضغوط فيه ملف لكل آية)، واختر المقطع، ثم استمع وردّد.'**
  String get listenIntro;

  /// No description provided for @listenNoAudio.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات قارئ بعد. استورد ملف ZIP فيه ملفات الآيات (مثل 002255.mp3).'**
  String get listenNoAudio;

  /// No description provided for @listenImport.
  ///
  /// In ar, this message translates to:
  /// **'استورد ملف القارئ'**
  String get listenImport;

  /// No description provided for @listenReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get listenReciter;

  /// No description provided for @listenFrom.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get listenFrom;

  /// No description provided for @listenTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى الآية'**
  String get listenTo;

  /// No description provided for @listenEach.
  ///
  /// In ar, this message translates to:
  /// **'كل آية تتكرر'**
  String get listenEach;

  /// No description provided for @listenRange.
  ///
  /// In ar, this message translates to:
  /// **'المقطع كله يتكرر'**
  String get listenRange;

  /// No description provided for @listenNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن: الآية {ayah}'**
  String listenNow(String ayah);

  /// No description provided for @listenRecite.
  ///
  /// In ar, this message translates to:
  /// **'ردّد الآية {ayah} من الذاكرة'**
  String listenRecite(String ayah);

  /// No description provided for @listenMissing.
  ///
  /// In ar, this message translates to:
  /// **'بعض الآيات في المقطع غير موجودة في ملفات هذا القارئ.'**
  String get listenMissing;

  /// No description provided for @listenPlay.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get listenPlay;

  /// No description provided for @listenStop.
  ///
  /// In ar, this message translates to:
  /// **'أوقف'**
  String get listenStop;

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك'**
  String get tourWelcomeTitle;

  /// No description provided for @tourWelcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'هذي جولة قصيرة تعرّفك على أهم أجزاء التطبيق. كل خطوة بتأشر لك على المكان، وبعدها تكمل لحالك.'**
  String get tourWelcomeBody;

  /// No description provided for @tourTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tourTodayTitle;

  /// No description provided for @tourTodayBody.
  ///
  /// In ar, this message translates to:
  /// **'هنا خطة يومك: الحفظ الجديد والمراجعة. افتح هذي الشاشة كل يوم وتعرف شو المطلوب منك.'**
  String get tourTodayBody;

  /// No description provided for @tourMushafTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get tourMushafTitle;

  /// No description provided for @tourMushafBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا هو المصحف. اضغط على تبويب المصحف لتفتحه.'**
  String get tourMushafBody;

  /// No description provided for @tourMistakeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الأخطاء'**
  String get tourMistakeTitle;

  /// No description provided for @tourMistakeBody.
  ///
  /// In ar, this message translates to:
  /// **'في المصحف: اضغط ضغط مطوّل على كلمة لتسجّل خطأ فيها، أو على آية لتسمعها أو تشوف تفسيرها.'**
  String get tourMistakeBody;

  /// No description provided for @tourProgressTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقدم'**
  String get tourProgressTitle;

  /// No description provided for @tourProgressBody.
  ///
  /// In ar, this message translates to:
  /// **'هنا تشوف تقدمك: الأيام والإحصائيات والإنجازات. اضغط على التبويب لتفتحه.'**
  String get tourProgressBody;

  /// No description provided for @tourMoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get tourMoreTitle;

  /// No description provided for @tourMoreBody.
  ///
  /// In ar, this message translates to:
  /// **'هنا الترديد من القارئ، والألعاب، والآيات المتشابهة، والإعدادات. اضغط على التبويب لتفتحه.'**
  String get tourMoreBody;

  /// No description provided for @tourFinishTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجولة'**
  String get tourFinishTitle;

  /// No description provided for @tourFinishBody.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تعيد الجولة من المزيد ← الإعدادات. بالتوفيق.'**
  String get tourFinishBody;

  /// No description provided for @tourTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على المكان المحدد'**
  String get tourTapHint;

  /// No description provided for @tourNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get tourNext;

  /// No description provided for @tourFinish.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get tourFinish;

  /// No description provided for @tourSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطّي'**
  String get tourSkip;

  /// No description provided for @settingsTour.
  ///
  /// In ar, this message translates to:
  /// **'جولة التطبيق'**
  String get settingsTour;

  /// No description provided for @settingsTourSub.
  ///
  /// In ar, this message translates to:
  /// **'اعرض الجولة من جديد'**
  String get settingsTourSub;

  /// No description provided for @mushafListenAyah.
  ///
  /// In ar, this message translates to:
  /// **'استمع'**
  String get mushafListenAyah;

  /// No description provided for @listenCredit.
  ///
  /// In ar, this message translates to:
  /// **'القارئ: سعد الغامدي (ملكية عامة حسب مصدر الملفات). التوقيت: Qur\'anic Universal Audio، رخصة CC BY 4.0.'**
  String get listenCredit;

  /// No description provided for @listenImportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم أجد ملفات آيات في الملف المختار.'**
  String get listenImportEmpty;

  /// No description provided for @listenBundledName.
  ///
  /// In ar, this message translates to:
  /// **'سعد الغامدي (مع التطبيق)'**
  String get listenBundledName;

  /// No description provided for @mistakeLogTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطاؤك في هذه المجموعة'**
  String get mistakeLogTitle;

  /// No description provided for @mistakeWordLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة الخاطئة'**
  String get mistakeWordLabel;

  /// No description provided for @mistakeWordNone.
  ///
  /// In ar, this message translates to:
  /// **'لم أحدّد كلمة'**
  String get mistakeWordNone;

  /// No description provided for @mistakeGroupNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة على هذه المجموعة'**
  String get mistakeGroupNote;

  /// No description provided for @mistakeLogEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجّل أخطاء هنا بعد.'**
  String get mistakeLogEmpty;

  /// No description provided for @mistakeLogAction.
  ///
  /// In ar, this message translates to:
  /// **'سجّل خطأً في هذه الآية'**
  String get mistakeLogAction;

  /// No description provided for @mistakeRepeatTitle.
  ///
  /// In ar, this message translates to:
  /// **'آيات تكررت فيها أخطاؤك'**
  String get mistakeRepeatTitle;

  /// No description provided for @mistakeRepeatItem.
  ///
  /// In ar, this message translates to:
  /// **'{ref} · {count} أخطاء'**
  String mistakeRepeatItem(String ref, String count);

  /// No description provided for @mistakeLogAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية {number}'**
  String mistakeLogAyah(String number);

  /// No description provided for @setReminderSlot1.
  ///
  /// In ar, this message translates to:
  /// **'الوقت الأول'**
  String get setReminderSlot1;

  /// No description provided for @setReminderSlot2.
  ///
  /// In ar, this message translates to:
  /// **'الوقت الثاني'**
  String get setReminderSlot2;

  /// No description provided for @setReminderAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف وقتًا ثانيًا'**
  String get setReminderAdd;

  /// No description provided for @setReminderRemove.
  ///
  /// In ar, this message translates to:
  /// **'احذف الوقت الثاني'**
  String get setReminderRemove;

  /// No description provided for @setReminderAdvice.
  ///
  /// In ar, this message translates to:
  /// **'المقترح: بعد صلاة الفجر أو بعد المغرب.'**
  String get setReminderAdvice;

  /// No description provided for @setReminderDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالإشعارات. يمكنك السماح بها من إعدادات الهاتف.'**
  String get setReminderDenied;

  /// No description provided for @progressDailyTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر ٣٠ يومًا'**
  String get progressDailyTitle;

  /// No description provided for @progressDailyCaption.
  ///
  /// In ar, this message translates to:
  /// **'نحو {pages} في اليوم'**
  String progressDailyCaption(String pages);

  /// No description provided for @progressMistakesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء أسبوعًا بأسبوع'**
  String get progressMistakesTitle;

  /// No description provided for @progressMistakesCaption.
  ///
  /// In ar, this message translates to:
  /// **'{mistakes} في آخر ٨ أسابيع'**
  String progressMistakesCaption(String mistakes);

  /// No description provided for @progressTopTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الآيات خطأً'**
  String get progressTopTitle;

  /// No description provided for @progressTopEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أخطاء مسجّلة بعد.'**
  String get progressTopEmpty;

  /// No description provided for @progressBarLabel.
  ///
  /// In ar, this message translates to:
  /// **'{date}: {value}'**
  String progressBarLabel(String date, String value);

  /// No description provided for @ratePrompt.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت هذه الصفحة؟'**
  String get ratePrompt;

  /// No description provided for @rateAyahPrompt.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت هذه الآية؟'**
  String get rateAyahPrompt;

  /// No description provided for @rateAgain.
  ///
  /// In ar, this message translates to:
  /// **'أخطأت'**
  String get rateAgain;

  /// No description provided for @rateHard.
  ///
  /// In ar, this message translates to:
  /// **'احتجت تلميحًا'**
  String get rateHard;

  /// No description provided for @rateGood.
  ///
  /// In ar, this message translates to:
  /// **'أتقنتها'**
  String get rateGood;

  /// No description provided for @rateEasy.
  ///
  /// In ar, this message translates to:
  /// **'سهلة'**
  String get rateEasy;

  /// No description provided for @rateInDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{غدًا} =2{بعد يومين} few{بعد {n} أيام} many{بعد {n} يومًا} other{بعد {n} يوم}}'**
  String rateInDays(int count, String n);

  /// No description provided for @rateMistakes.
  ///
  /// In ar, this message translates to:
  /// **'علّمت {mistakes} في هذه الصفحة، فأعلى تقييم متاح هو «{rating}».'**
  String rateMistakes(String mistakes, String rating);

  /// No description provided for @rateNoMistakes.
  ///
  /// In ar, this message translates to:
  /// **'لتعليم خطأ، اضغط مطوّلًا على الكلمة قبل التقييم.'**
  String get rateNoMistakes;

  /// No description provided for @weakAyahEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'آية تحتاج تثبيتًا'**
  String get weakAyahEyebrow;

  /// No description provided for @weakAyahBody.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها من حفظك، ثم اكشفها وقيّم.'**
  String get weakAyahBody;

  /// No description provided for @weakAyahReveal.
  ///
  /// In ar, this message translates to:
  /// **'اكشف الآية'**
  String get weakAyahReveal;

  /// No description provided for @newDoneAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظت ورد اليوم'**
  String get newDoneAction;

  /// No description provided for @newDoneToday.
  ///
  /// In ar, this message translates to:
  /// **'أتممت حفظ اليوم'**
  String get newDoneToday;

  /// No description provided for @newPageDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الصفحة {page}، وستُراجَع يوميًا هذا الأسبوع.'**
  String newPageDone(String page);

  /// No description provided for @progressTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get progressTitle;

  /// No description provided for @progressJuzTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get progressJuzTitle;

  /// No description provided for @progressLegendNone.
  ///
  /// In ar, this message translates to:
  /// **'غير محفوظ'**
  String get progressLegendNone;

  /// No description provided for @progressLegendWeak.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get progressLegendWeak;

  /// No description provided for @progressLegendStrong.
  ///
  /// In ar, this message translates to:
  /// **'ثابت'**
  String get progressLegendStrong;

  /// No description provided for @progressMemorized.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ'**
  String get progressMemorized;

  /// No description provided for @progressReviewedTotal.
  ///
  /// In ar, this message translates to:
  /// **'صفحات روجعت'**
  String get progressReviewedTotal;

  /// No description provided for @progressEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر تقدّمك هنا بعد أول مراجعة.'**
  String get progressEmpty;

  /// No description provided for @progressJuzMemorized.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}، محفوظ'**
  String progressJuzMemorized(String n);

  /// No description provided for @progressJuzNotMemorized.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}، غير محفوظ'**
  String progressJuzNotMemorized(String n);

  /// No description provided for @moreTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get moreTitle;

  /// No description provided for @moreSectionStudy.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get moreSectionStudy;

  /// No description provided for @moreSectionApp.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get moreSectionApp;

  /// No description provided for @moreMutashabihat.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get moreMutashabihat;

  /// No description provided for @moreMutashabihatSub.
  ///
  /// In ar, this message translates to:
  /// **'الآيات المتشابهة في كل جزء'**
  String get moreMutashabihatSub;

  /// No description provided for @moreMarked.
  ///
  /// In ar, this message translates to:
  /// **'الآيات المعلّمة'**
  String get moreMarked;

  /// No description provided for @moreMarkedSub.
  ///
  /// In ar, this message translates to:
  /// **'المواضع التي علّمتها للمراجعة'**
  String get moreMarkedSub;

  /// No description provided for @moreBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get moreBookmarks;

  /// No description provided for @moreQuiz.
  ///
  /// In ar, this message translates to:
  /// **'اختبار سريع'**
  String get moreQuiz;

  /// No description provided for @moreQuizSub.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية ونهاية الآية'**
  String get moreQuizSub;

  /// No description provided for @moreSearch.
  ///
  /// In ar, this message translates to:
  /// **'البحث في المصحف'**
  String get moreSearch;

  /// No description provided for @moreSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get moreSettings;

  /// No description provided for @moreAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get moreAbout;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @setSectionAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get setSectionAppearance;

  /// No description provided for @setSectionMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get setSectionMushaf;

  /// No description provided for @setSectionReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get setSectionReview;

  /// No description provided for @setSectionComfort.
  ///
  /// In ar, this message translates to:
  /// **'الراحة'**
  String get setSectionComfort;

  /// No description provided for @setSectionData.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get setSectionData;

  /// No description provided for @setSectionAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get setSectionAbout;

  /// No description provided for @setTheme.
  ///
  /// In ar, this message translates to:
  /// **'السمة'**
  String get setTheme;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجهاز'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتحة'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكنة'**
  String get themeDark;

  /// No description provided for @setReadingTheme.
  ///
  /// In ar, this message translates to:
  /// **'لون صفحة المصحف'**
  String get setReadingTheme;

  /// No description provided for @readingAuto.
  ///
  /// In ar, this message translates to:
  /// **'مثل التطبيق'**
  String get readingAuto;

  /// No description provided for @readingPaper.
  ///
  /// In ar, this message translates to:
  /// **'ورقي'**
  String get readingPaper;

  /// No description provided for @readingSepia.
  ///
  /// In ar, this message translates to:
  /// **'دافئ'**
  String get readingSepia;

  /// No description provided for @readingNight.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get readingNight;

  /// No description provided for @setMushafLayout.
  ///
  /// In ar, this message translates to:
  /// **'نوع المصحف'**
  String get setMushafLayout;

  /// No description provided for @mushafUthmani15.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة، ١٥ سطرًا'**
  String get mushafUthmani15;

  /// No description provided for @mushafIndopak16.
  ///
  /// In ar, this message translates to:
  /// **'الخط الهندي، ١٦ سطرًا'**
  String get mushafIndopak16;

  /// No description provided for @mushafIndopak15.
  ///
  /// In ar, this message translates to:
  /// **'الخط الهندي، ١٥ سطرًا'**
  String get mushafIndopak15;

  /// No description provided for @mushafIndopak13.
  ///
  /// In ar, this message translates to:
  /// **'الخط الهندي، ١٣ سطرًا'**
  String get mushafIndopak13;

  /// No description provided for @setReflow.
  ///
  /// In ar, this message translates to:
  /// **'نص متدفّق'**
  String get setReflow;

  /// No description provided for @setReflowSub.
  ///
  /// In ar, this message translates to:
  /// **'يتيح تكبير الخط، ولا يلتزم بتخطيط الصفحة.'**
  String get setReflowSub;

  /// No description provided for @setFontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get setFontSize;

  /// No description provided for @setFontSizeSub.
  ///
  /// In ar, this message translates to:
  /// **'فعّل «نص متدفّق» لتغيير الحجم.'**
  String get setFontSizeSub;

  /// No description provided for @setPageTransition.
  ///
  /// In ar, this message translates to:
  /// **'تقليب الصفحات'**
  String get setPageTransition;

  /// No description provided for @transitionSlide.
  ///
  /// In ar, this message translates to:
  /// **'انزلاق'**
  String get transitionSlide;

  /// No description provided for @transitionTurn.
  ///
  /// In ar, this message translates to:
  /// **'قلب الصفحة'**
  String get transitionTurn;

  /// No description provided for @setDailyTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت المراجعة اليومي'**
  String get setDailyTime;

  /// No description provided for @setRetention.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التذكّر المستهدفة'**
  String get setRetention;

  /// No description provided for @setRetentionHelp.
  ///
  /// In ar, this message translates to:
  /// **'كلما ارتفعت النسبة زادت المراجعة وقلّ النسيان. ٩٠٪ توازن مناسب لمعظم الحفّاظ.'**
  String get setRetentionHelp;

  /// No description provided for @setMemorized.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ'**
  String get setMemorized;

  /// No description provided for @setNewMemorization.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get setNewMemorization;

  /// No description provided for @setTapTranslation.
  ///
  /// In ar, this message translates to:
  /// **'الضغط المطوّل يعرض الترجمة'**
  String get setTapTranslation;

  /// No description provided for @setTapTranslationSub.
  ///
  /// In ar, this message translates to:
  /// **'عند إيقافه، يعلّم الضغط المطوّل الكلمة للمراجعة.'**
  String get setTapTranslationSub;

  /// No description provided for @setColorMutashabihat.
  ///
  /// In ar, this message translates to:
  /// **'تلوين الآيات المتشابهة'**
  String get setColorMutashabihat;

  /// No description provided for @setTranslation.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة'**
  String get setTranslation;

  /// No description provided for @setTranslationDefault.
  ///
  /// In ar, this message translates to:
  /// **'محمد جوناگڑھی (أردو)'**
  String get setTranslationDefault;

  /// No description provided for @setHaptics.
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز'**
  String get setHaptics;

  /// No description provided for @setReduceMotion.
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة'**
  String get setReduceMotion;

  /// No description provided for @setLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get setLanguage;

  /// No description provided for @langArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get langArabic;

  /// No description provided for @langEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @setBackup.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get setBackup;

  /// No description provided for @setBackupSub.
  ///
  /// In ar, this message translates to:
  /// **'احفظ نسخة من بياناتك في ملف.'**
  String get setBackupSub;

  /// No description provided for @setBackupDone.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت النسخة الاحتياطية'**
  String get setBackupDone;

  /// No description provided for @setRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة نسخة'**
  String get setRestore;

  /// No description provided for @setRestoreSub.
  ///
  /// In ar, this message translates to:
  /// **'استرجع بياناتك من ملف نسخة سابقة.'**
  String get setRestoreSub;

  /// No description provided for @setRestoreDone.
  ///
  /// In ar, this message translates to:
  /// **'استُعيدت البيانات من {file}'**
  String setRestoreDone(String file);

  /// No description provided for @setRestorePick.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف النسخة الاحتياطية'**
  String get setRestorePick;

  /// No description provided for @setRestoreConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة هذه النسخة؟'**
  String get setRestoreConfirmTitle;

  /// No description provided for @setRestoreConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'ستحلّ بيانات الملف محلّ ما على هذا الهاتف: المحفوظ والمراجعات والأخطاء والإعدادات.'**
  String get setRestoreConfirmBody;

  /// No description provided for @setRestoreConfirm.
  ///
  /// In ar, this message translates to:
  /// **'استعد النسخة'**
  String get setRestoreConfirm;

  /// No description provided for @setRestoreTooNew.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة من إصدار أحدث من التطبيق. حدّث التطبيق ثم أعد المحاولة.'**
  String get setRestoreTooNew;

  /// No description provided for @setRestoreUnknown.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف ليس نسخة احتياطية من التطبيق.'**
  String get setRestoreUnknown;

  /// No description provided for @setRestoreProfile.
  ///
  /// In ar, this message translates to:
  /// **'هذا ملف طالب واحد، ويُفتح من الحلقة.'**
  String get setRestoreProfile;

  /// No description provided for @setVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get setVersion;

  /// No description provided for @setLicenses.
  ///
  /// In ar, this message translates to:
  /// **'التراخيص والشكر'**
  String get setLicenses;

  /// No description provided for @setLicensesSub.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط والبيانات والمكتبات المستخدمة'**
  String get setLicensesSub;

  /// No description provided for @setSourceCode.
  ///
  /// In ar, this message translates to:
  /// **'الشيفرة المصدرية'**
  String get setSourceCode;

  /// No description provided for @setPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get setPrivacy;

  /// No description provided for @setPrivacyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يتصل التطبيق بالإنترنت، وتبقى بياناتك كلها على هاتفك.'**
  String get setPrivacyBody;

  /// No description provided for @trTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الترجمة'**
  String get trTitle;

  /// No description provided for @trBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تحميل ملف ترجمة من موقع تنزيل بصيغة «نص» (Text) باستخدام زر «تحميل» أدناه.'**
  String get trBody;

  /// No description provided for @trRestoreDefault.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة الافتراضية'**
  String get trRestoreDefault;

  /// No description provided for @trRestored.
  ///
  /// In ar, this message translates to:
  /// **'عادت الترجمة الافتراضية'**
  String get trRestored;

  /// No description provided for @trLoad.
  ///
  /// In ar, this message translates to:
  /// **'تحميل…'**
  String get trLoad;

  /// No description provided for @trPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف الترجمة'**
  String get trPick;

  /// No description provided for @trInvalid.
  ///
  /// In ar, this message translates to:
  /// **'ملف الترجمة غير صالح'**
  String get trInvalid;

  /// No description provided for @trLoaded.
  ///
  /// In ar, this message translates to:
  /// **'حُمّلت الترجمة'**
  String get trLoaded;

  /// No description provided for @readerIndex.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس'**
  String get readerIndex;

  /// No description provided for @readerNextPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get readerNextPage;

  /// No description provided for @readerPrevPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get readerPrevPage;

  /// No description provided for @readerBookmark.
  ///
  /// In ar, this message translates to:
  /// **'علامة على هذه الصفحة'**
  String get readerBookmark;

  /// No description provided for @readerFontSmaller.
  ///
  /// In ar, this message translates to:
  /// **'تصغير الخط'**
  String get readerFontSmaller;

  /// No description provided for @readerFontLarger.
  ///
  /// In ar, this message translates to:
  /// **'تكبير الخط'**
  String get readerFontLarger;

  /// No description provided for @readerFontReset.
  ///
  /// In ar, this message translates to:
  /// **'الحجم الافتراضي'**
  String get readerFontReset;

  /// No description provided for @readerPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {n}'**
  String readerPage(String n);

  /// No description provided for @tocJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get tocJuz;

  /// No description provided for @tocSurah.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get tocSurah;

  /// No description provided for @tocAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get tocAyah;

  /// No description provided for @tocGoToAyah.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى الآية'**
  String get tocGoToAyah;

  /// No description provided for @juzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String juzN(String n);

  /// No description provided for @paraN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String paraN(String n);

  /// No description provided for @translation.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة'**
  String get translation;

  /// No description provided for @ruku.
  ///
  /// In ar, this message translates to:
  /// **'الركوع'**
  String get ruku;

  /// No description provided for @rukuInPara.
  ///
  /// In ar, this message translates to:
  /// **'رقم الركوع في الجزء: {n}'**
  String rukuInPara(String n);

  /// No description provided for @rukuInSurah.
  ///
  /// In ar, this message translates to:
  /// **'رقم الركوع في السورة: {n}'**
  String rukuInSurah(String n);

  /// No description provided for @bookmarksTitle.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get bookmarksTitle;

  /// No description provided for @bookmarksEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا علامات بعد'**
  String get bookmarksEmpty;

  /// No description provided for @bookmarksEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف علامة من شريط المصحف لتعود إلى الصفحة لاحقًا.'**
  String get bookmarksEmptyHint;

  /// No description provided for @surahLabel.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahLabel(String name);

  /// No description provided for @markedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الآيات المعلّمة · {juz}'**
  String markedTitle(String juz);

  /// No description provided for @markedNext.
  ///
  /// In ar, this message translates to:
  /// **'الجزء التالي'**
  String get markedNext;

  /// No description provided for @markedPrev.
  ///
  /// In ar, this message translates to:
  /// **'الجزء السابق'**
  String get markedPrev;

  /// No description provided for @markedEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات معلّمة في هذا الجزء'**
  String get markedEmpty;

  /// No description provided for @mutTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get mutTitle;

  /// No description provided for @mutForJuz.
  ///
  /// In ar, this message translates to:
  /// **'متشابهات {juz}'**
  String mutForJuz(String juz);

  /// No description provided for @quizSelectTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة والآيات'**
  String get quizSelectTitle;

  /// No description provided for @quizMode.
  ///
  /// In ar, this message translates to:
  /// **'نوع الاختبار'**
  String get quizMode;

  /// No description provided for @quizModeNext.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get quizModeNext;

  /// No description provided for @quizModeEnd.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الآية'**
  String get quizModeEnd;

  /// No description provided for @quizModeMix.
  ///
  /// In ar, this message translates to:
  /// **'مزيج'**
  String get quizModeMix;

  /// No description provided for @quizStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار'**
  String get quizStart;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث في المصحف'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة أو عبارة…'**
  String get searchHint;

  /// No description provided for @searchWholeWord.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة كاملة'**
  String get searchWholeWord;

  /// No description provided for @searchAction.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get searchAction;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get searchNoResults;

  /// No description provided for @a11yMore.
  ///
  /// In ar, this message translates to:
  /// **'خيارات أخرى'**
  String get a11yMore;

  /// No description provided for @a11yIncrease.
  ///
  /// In ar, this message translates to:
  /// **'زيادة'**
  String get a11yIncrease;

  /// No description provided for @a11yDecrease.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص'**
  String get a11yDecrease;

  /// No description provided for @a11yDeleteSelected.
  ///
  /// In ar, this message translates to:
  /// **'حذف المحدَّد'**
  String get a11yDeleteSelected;

  /// No description provided for @a11ySelectAll.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get a11ySelectAll;

  /// No description provided for @a11yGoTo.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إليها'**
  String get a11yGoTo;

  /// No description provided for @navHalaqa.
  ///
  /// In ar, this message translates to:
  /// **'الحلقة'**
  String get navHalaqa;

  /// No description provided for @studentsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{طالب واحد} =2{طالبان} few{{n} طلاب} many{{n} طالبًا} other{{n} طالب}}'**
  String studentsCount(int count, String n);

  /// No description provided for @moreHalaqa.
  ///
  /// In ar, this message translates to:
  /// **'الحلقة'**
  String get moreHalaqa;

  /// No description provided for @moreHalaqaSub.
  ///
  /// In ar, this message translates to:
  /// **'لمعلّم يتابع طلابه، أو لطالب يرسل سجلّه إلى معلّمه'**
  String get moreHalaqaSub;

  /// No description provided for @setTeacherMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع المعلّم'**
  String get setTeacherMode;

  /// No description provided for @setTeacherModeSub.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الحلقة في الشريط السفلي مكان التقدّم'**
  String get setTeacherModeSub;

  /// No description provided for @halaqaIntroBody.
  ///
  /// In ar, this message translates to:
  /// **'تابِع طلابك على هذا الهاتف: لكل طالب صفحاته ومراجعته وأخطاؤه. استمع إلى تسميعه وعلّم مواضع الخطأ، فتُجدوَل مراجعته تلقائيًا.'**
  String get halaqaIntroBody;

  /// No description provided for @halaqaTurnOn.
  ///
  /// In ar, this message translates to:
  /// **'فعّل وضع المعلّم'**
  String get halaqaTurnOn;

  /// No description provided for @halaqaForStudents.
  ///
  /// In ar, this message translates to:
  /// **'إن كنت طالبًا'**
  String get halaqaForStudents;

  /// No description provided for @halaqaSendMine.
  ///
  /// In ar, this message translates to:
  /// **'أرسل سجلّي إلى معلّمي'**
  String get halaqaSendMine;

  /// No description provided for @halaqaSendMineSub.
  ///
  /// In ar, this message translates to:
  /// **'ملف واحد فيه صفحاتك ومراجعاتك وأخطاؤك'**
  String get halaqaSendMineSub;

  /// No description provided for @halaqaImport.
  ///
  /// In ar, this message translates to:
  /// **'استورد ملف طالب'**
  String get halaqaImport;

  /// No description provided for @halaqaAddStudent.
  ///
  /// In ar, this message translates to:
  /// **'أضف طالبًا'**
  String get halaqaAddStudent;

  /// No description provided for @halaqaEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا طلاب بعد'**
  String get halaqaEmptyTitle;

  /// No description provided for @halaqaEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف طالبًا لتتابع حفظه ومراجعته، أو استورد ملفًا أرسله إليك.'**
  String get halaqaEmptyBody;

  /// No description provided for @halaqaMe.
  ///
  /// In ar, this message translates to:
  /// **'تقدّمي'**
  String get halaqaMe;

  /// No description provided for @halaqaPeer.
  ///
  /// In ar, this message translates to:
  /// **'التسميع المتبادل'**
  String get halaqaPeer;

  /// No description provided for @halaqaPeerSub.
  ///
  /// In ar, this message translates to:
  /// **'اثنان يسمّع كلٌّ منهما للآخر على هاتف واحد'**
  String get halaqaPeerSub;

  /// No description provided for @halaqaArchived.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب المؤرشفون'**
  String get halaqaArchived;

  /// No description provided for @halaqaStudents.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get halaqaStudents;

  /// No description provided for @halaqaTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات'**
  String get halaqaTools;

  /// No description provided for @studentDue.
  ///
  /// In ar, this message translates to:
  /// **'{pages} اليوم، نحو {minutes}'**
  String studentDue(String pages, String minutes);

  /// No description provided for @studentNothingDue.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة اليوم'**
  String get studentNothingDue;

  /// No description provided for @studentDoneToday.
  ///
  /// In ar, this message translates to:
  /// **'أتمّ مراجعة اليوم'**
  String get studentDoneToday;

  /// No description provided for @studentNoPages.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدَّد محفوظاته بعد'**
  String get studentNoPages;

  /// No description provided for @studentNameTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب'**
  String get studentNameTitle;

  /// No description provided for @studentNameHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get studentNameHint;

  /// No description provided for @studentUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'طالب بلا اسم'**
  String get studentUnnamed;

  /// No description provided for @studentListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى تسميعه'**
  String get studentListen;

  /// No description provided for @studentSetPages.
  ///
  /// In ar, this message translates to:
  /// **'حدّد صفحاته المحفوظة'**
  String get studentSetPages;

  /// No description provided for @studentMemorized.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات المحفوظة'**
  String get studentMemorized;

  /// No description provided for @studentNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المعلّم'**
  String get studentNote;

  /// No description provided for @studentNoteSub.
  ///
  /// In ar, this message translates to:
  /// **'تظهر في التقرير الأسبوعي'**
  String get studentNoteSub;

  /// No description provided for @studentNoteEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظة'**
  String get studentNoteEmpty;

  /// No description provided for @studentReport.
  ///
  /// In ar, this message translates to:
  /// **'التقرير الأسبوعي'**
  String get studentReport;

  /// No description provided for @studentShare.
  ///
  /// In ar, this message translates to:
  /// **'أرسل ملف الطالب'**
  String get studentShare;

  /// No description provided for @studentShareSub.
  ///
  /// In ar, this message translates to:
  /// **'عبر واتساب أو تيليجرام أو البلوتوث'**
  String get studentShareSub;

  /// No description provided for @studentRename.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الاسم'**
  String get studentRename;

  /// No description provided for @studentArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشِف الطالب'**
  String get studentArchive;

  /// No description provided for @studentArchiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة {name}؟'**
  String studentArchiveTitle(String name);

  /// No description provided for @studentArchiveBody.
  ///
  /// In ar, this message translates to:
  /// **'يختفي من القائمة وتبقى بياناته، ويمكنك إعادته متى شئت.'**
  String get studentArchiveBody;

  /// No description provided for @studentArchiveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أرشِف'**
  String get studentArchiveConfirm;

  /// No description provided for @studentUnarchive.
  ///
  /// In ar, this message translates to:
  /// **'أعِده إلى الحلقة'**
  String get studentUnarchive;

  /// No description provided for @studentDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف نهائيًا'**
  String get studentDelete;

  /// No description provided for @studentDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name} نهائيًا؟'**
  String studentDeleteTitle(String name);

  /// No description provided for @studentDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف صفحاته ومراجعاته وأخطاؤه من هذا الهاتف، ولا يمكن التراجع.'**
  String get studentDeleteBody;

  /// No description provided for @studentDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get studentDeleteConfirm;

  /// No description provided for @importTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف طالب'**
  String get importTitle;

  /// No description provided for @importNewBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف لـ«{name}»، وليس على هذا الهاتف بعد.'**
  String importNewBody(String name);

  /// No description provided for @importAsStudent.
  ///
  /// In ar, this message translates to:
  /// **'أضِفه طالبًا'**
  String get importAsStudent;

  /// No description provided for @importIntoMe.
  ///
  /// In ar, this message translates to:
  /// **'ادمجه في سجلّي'**
  String get importIntoMe;

  /// No description provided for @importMergedStudent.
  ///
  /// In ar, this message translates to:
  /// **'حُدِّث سجلّ {name}.'**
  String importMergedStudent(String name);

  /// No description provided for @importMergedMe.
  ///
  /// In ar, this message translates to:
  /// **'حُدِّث سجلّك.'**
  String get importMergedMe;

  /// No description provided for @importAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف {name} إلى الحلقة.'**
  String importAdded(String name);

  /// No description provided for @importFullBackup.
  ///
  /// In ar, this message translates to:
  /// **'هذا ملف نسخة احتياطية كاملة، استعِده من الإعدادات.'**
  String get importFullBackup;

  /// No description provided for @listenTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسميع {name}'**
  String listenTitle(String name);

  /// No description provided for @listenHint.
  ///
  /// In ar, this message translates to:
  /// **'المس الكلمة التي نسيها، والمس مطوّلًا لتختار نوع الخطأ.'**
  String get listenHint;

  /// No description provided for @peerBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر اثنين: يسمّع الأول صفحة والثاني يستمع ويعلّم الأخطاء، ثم يتبادلان.'**
  String get peerBody;

  /// No description provided for @peerFirst.
  ///
  /// In ar, this message translates to:
  /// **'الأول'**
  String get peerFirst;

  /// No description provided for @peerSecond.
  ///
  /// In ar, this message translates to:
  /// **'الثاني'**
  String get peerSecond;

  /// No description provided for @peerMe.
  ///
  /// In ar, this message translates to:
  /// **'أنا'**
  String get peerMe;

  /// No description provided for @peerPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات لكلٍّ منهما'**
  String get peerPages;

  /// No description provided for @peerStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسميع'**
  String get peerStart;

  /// No description provided for @peerNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا صفحات محفوظة عند {name} بعد.'**
  String peerNothing(String name);

  /// No description provided for @peerTurn.
  ///
  /// In ar, this message translates to:
  /// **'يسمّع الآن: {name}'**
  String peerTurn(String name);

  /// No description provided for @peerTwoPeople.
  ///
  /// In ar, this message translates to:
  /// **'اختر شخصين مختلفين.'**
  String get peerTwoPeople;

  /// No description provided for @reportWeekRange.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String reportWeekRange(String from, String to);

  /// No description provided for @reportPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات روجعت'**
  String get reportPages;

  /// No description provided for @reportMistakes.
  ///
  /// In ar, this message translates to:
  /// **'أخطاء'**
  String get reportMistakes;

  /// No description provided for @reportTrend.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء في ثمانية أسابيع'**
  String get reportTrend;

  /// No description provided for @reportWeak.
  ///
  /// In ar, this message translates to:
  /// **'آيات تحتاج عناية'**
  String get reportWeak;

  /// No description provided for @reportNoWeak.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات متعثّرة هذا الأسبوع'**
  String get reportNoWeak;

  /// No description provided for @reportShare.
  ///
  /// In ar, this message translates to:
  /// **'أرسل التقرير'**
  String get reportShare;

  /// No description provided for @shareFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح نافذة الإرسال.'**
  String get shareFailed;

  /// No description provided for @halaqaReceive.
  ///
  /// In ar, this message translates to:
  /// **'استلم ملفًّا من معلّمي'**
  String get halaqaReceive;

  /// No description provided for @halaqaReceiveSub.
  ///
  /// In ar, this message translates to:
  /// **'يُدمج في سجلّك ما سجّله لك المعلّم'**
  String get halaqaReceiveSub;

  /// No description provided for @modeFirstWord.
  ///
  /// In ar, this message translates to:
  /// **'أول كلمة'**
  String get modeFirstWord;

  /// No description provided for @moreSurahTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبار في سورة'**
  String get moreSurahTest;

  /// No description provided for @moreSurahTestSub.
  ///
  /// In ar, this message translates to:
  /// **'آيات عشوائية من سورة تحفظها'**
  String get moreSurahTestSub;

  /// No description provided for @surahTestPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة'**
  String get surahTestPick;

  /// No description provided for @surahTestPickSub.
  ///
  /// In ar, this message translates to:
  /// **'من السور التي تحفظها'**
  String get surahTestPickSub;

  /// No description provided for @surahTestNone.
  ///
  /// In ar, this message translates to:
  /// **'لا سور محفوظة بعد. حدّد محفوظاتك من الإعدادات.'**
  String get surahTestNone;

  /// No description provided for @surahTestCue.
  ///
  /// In ar, this message translates to:
  /// **'التلميح'**
  String get surahTestCue;

  /// No description provided for @surahTestCueNone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآية فقط'**
  String get surahTestCueNone;

  /// No description provided for @surahTestCueFirstWord.
  ///
  /// In ar, this message translates to:
  /// **'أول كلمة'**
  String get surahTestCueFirstWord;

  /// No description provided for @surahTestCuePrevious.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get surahTestCuePrevious;

  /// No description provided for @surahTestCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الآيات'**
  String get surahTestCount;

  /// No description provided for @surahTestPart.
  ///
  /// In ar, this message translates to:
  /// **'الجزء من السورة'**
  String get surahTestPart;

  /// No description provided for @surahTestWhole.
  ///
  /// In ar, this message translates to:
  /// **'السورة كاملة'**
  String get surahTestWhole;

  /// No description provided for @surahTestFirstHalf.
  ///
  /// In ar, this message translates to:
  /// **'النصف الأول'**
  String get surahTestFirstHalf;

  /// No description provided for @surahTestSecondHalf.
  ///
  /// In ar, this message translates to:
  /// **'النصف الثاني'**
  String get surahTestSecondHalf;

  /// No description provided for @surahTestStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار'**
  String get surahTestStart;

  /// No description provided for @surahTestRecite.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية من حفظك، ثم أظهرها.'**
  String get surahTestRecite;

  /// No description provided for @surahTestBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبلها:'**
  String get surahTestBefore;

  /// No description provided for @surahTestStartsWith.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ بـ:'**
  String get surahTestStartsWith;

  /// No description provided for @surahTestReveal.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الآية'**
  String get surahTestReveal;

  /// No description provided for @surahTestHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت؟'**
  String get surahTestHow;

  /// No description provided for @surahTestResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة الاختبار'**
  String get surahTestResultTitle;

  /// No description provided for @surahTestResultBody.
  ///
  /// In ar, this message translates to:
  /// **'أتقنت {mastered} من {total}.'**
  String surahTestResultBody(String mastered, String total);

  /// No description provided for @surahTestWeakNote.
  ///
  /// In ar, this message translates to:
  /// **'الآيات التي أخطأت فيها أُضيفت إلى مراجعتك.'**
  String get surahTestWeakNote;

  /// No description provided for @surahTestAllGood.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات تحتاج إعادة، بارك الله فيك.'**
  String get surahTestAllGood;

  /// No description provided for @tasmeeTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get tasmeeTitle;

  /// No description provided for @tasmeeIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة والمدى، ثم سمّع من حفظك. يكتشف المدقق الكلمات الصحيحة والناقصة والمبدّلة، ويعرض التقييم لكل آية. الصوت يبقى على هاتفك ولا يُحفظ ولا يُرسل.'**
  String get tasmeeIntro;

  /// No description provided for @tasmeeNotInstalledTitle.
  ///
  /// In ar, this message translates to:
  /// **'يلزم ملف النموذج أولًا'**
  String get tasmeeNotInstalledTitle;

  /// No description provided for @tasmeeNotInstalledBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحمَّل النموذج من متجر Google Play مرة واحدة، عندما تضغط الزر. يتحقق التطبيق من بصمة الملف قبل استخدامه، والتطبيق نفسه لا يتصل بالإنترنت.'**
  String get tasmeeNotInstalledBody;

  /// No description provided for @tasmeeDownloadModel.
  ///
  /// In ar, this message translates to:
  /// **'تحميل النموذج (132 ميغابايت)'**
  String get tasmeeDownloadModel;

  /// No description provided for @randomRecitationButton.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة عشوائية (سعد الغامدي)'**
  String get randomRecitationButton;

  /// No description provided for @randomRecitationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة عشوائية'**
  String get randomRecitationTitle;

  /// No description provided for @randomRecitationPlay.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get randomRecitationPlay;

  /// No description provided for @randomRecitationStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get randomRecitationStop;

  /// No description provided for @randomRecitationNext.
  ///
  /// In ar, this message translates to:
  /// **'سورة أخرى'**
  String get randomRecitationNext;

  /// No description provided for @randomRecitationNoAudio.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحمَّل التلاوة بعد. حمّلها من شاشة الاستماع، ثم ارجع هنا.'**
  String get randomRecitationNoAudio;

  /// No description provided for @randomRecitationOpenListen.
  ///
  /// In ar, this message translates to:
  /// **'افتح شاشة الاستماع'**
  String get randomRecitationOpenListen;

  /// No description provided for @listenDownloadAudio.
  ///
  /// In ar, this message translates to:
  /// **'تحميل تلاوة سعد الغامدي (162 ميغابايت)'**
  String get listenDownloadAudio;

  /// No description provided for @tasmeeImportModel.
  ///
  /// In ar, this message translates to:
  /// **'اختيار ملف النموذج'**
  String get tasmeeImportModel;

  /// No description provided for @tasmeeWrongFile.
  ///
  /// In ar, this message translates to:
  /// **'هذا ليس ملف النموذج الصحيح.'**
  String get tasmeeWrongFile;

  /// No description provided for @tasmeeHashMismatch.
  ///
  /// In ar, this message translates to:
  /// **'بصمة الملف لا تطابق النموذج المعتمد، ولم يُنسخ شيء.'**
  String get tasmeeHashMismatch;

  /// No description provided for @tasmeeSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get tasmeeSurah;

  /// No description provided for @tasmeeAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get tasmeeAyah;

  /// No description provided for @tasmeeRecord.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسميع'**
  String get tasmeeRecord;

  /// No description provided for @tasmeeStop.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ التسميع'**
  String get tasmeeStop;

  /// No description provided for @tasmeeListening.
  ///
  /// In ar, this message translates to:
  /// **'أستمع إليك…'**
  String get tasmeeListening;

  /// No description provided for @tasmeeProcessing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق…'**
  String get tasmeeProcessing;

  /// No description provided for @tasmeePermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إذن الميكروفون'**
  String get tasmeePermissionTitle;

  /// No description provided for @tasmeePermissionBody.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج الميكروفون لسماع تلاوتك. يُعالج الصوت على هاتفك فقط، ولا يُرسل إلى أي مكان، ولا يُحفظ.'**
  String get tasmeePermissionBody;

  /// No description provided for @tasmeePermissionContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get tasmeePermissionContinue;

  /// No description provided for @tasmeePermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُمنح إذن الميكروفون.'**
  String get tasmeePermissionDenied;

  /// No description provided for @tasmeeCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get tasmeeCancel;

  /// No description provided for @tasmeeClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get tasmeeClose;

  /// No description provided for @tasmeeEmptyTranscript.
  ///
  /// In ar, this message translates to:
  /// **'لم أسمع شيئًا، حاول مرة أخرى بصوت أوضح.'**
  String get tasmeeEmptyTranscript;

  /// No description provided for @tasmeeFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من التلاوة.'**
  String get tasmeeFailed;

  /// No description provided for @tasmeeModelLicence.
  ///
  /// In ar, this message translates to:
  /// **'رخصة النموذج'**
  String get tasmeeModelLicence;

  /// No description provided for @tasmeeResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get tasmeeResultTitle;

  /// No description provided for @tasmeeAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'دقة التلاوة {percent}٪'**
  String tasmeeAccuracy(String percent);

  /// No description provided for @tasmeeCountCorrect.
  ///
  /// In ar, this message translates to:
  /// **'صحيحة'**
  String get tasmeeCountCorrect;

  /// No description provided for @tasmeeCountMissing.
  ///
  /// In ar, this message translates to:
  /// **'ناقصة'**
  String get tasmeeCountMissing;

  /// No description provided for @tasmeeCountSubstituted.
  ///
  /// In ar, this message translates to:
  /// **'مبدّلة'**
  String get tasmeeCountSubstituted;

  /// No description provided for @tasmeeCountAdded.
  ///
  /// In ar, this message translates to:
  /// **'زائدة'**
  String get tasmeeCountAdded;

  /// No description provided for @tasmeeDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'المدقق مساعد ولا يغني عن المعلم. يعمل مع رواية حفص فقط.'**
  String get tasmeeDisclaimer;

  /// No description provided for @tasmeeFrom.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get tasmeeFrom;

  /// No description provided for @tasmeeTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى الآية'**
  String get tasmeeTo;

  /// No description provided for @tasmeeHiddenNote.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك. النص مخفي أثناء التسميع، والتقييم يظهر بعد أن تنهي.'**
  String get tasmeeHiddenNote;

  /// No description provided for @tasmeeLiveAlert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: خطأ في الآية {ayah}، الكلمة «{word}»'**
  String tasmeeLiveAlert(String ayah, String word);

  /// No description provided for @tasmeeEvaluationTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get tasmeeEvaluationTitle;

  /// No description provided for @tasmeeDoubtNote.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات المميزة بـ«شك» لا تُحسب خطأ إلا إذا أكّدتها بالضغط عليها.'**
  String get tasmeeDoubtNote;

  /// No description provided for @tasmeeRepeatsNote.
  ///
  /// In ar, this message translates to:
  /// **'كررت المقطع {count} مرات متتالية، وتم فحص المرة الأولى فقط.'**
  String tasmeeRepeatsNote(String count);

  /// No description provided for @tasmeeOpenAyah.
  ///
  /// In ar, this message translates to:
  /// **'افتح في المصحف'**
  String get tasmeeOpenAyah;

  /// No description provided for @tasmeeAyahHeader.
  ///
  /// In ar, this message translates to:
  /// **'الآية {n}'**
  String tasmeeAyahHeader(String n);

  /// No description provided for @tasmeeRestart.
  ///
  /// In ar, this message translates to:
  /// **'تسميع جديد'**
  String get tasmeeRestart;

  /// No description provided for @mistakeForgotHint.
  ///
  /// In ar, this message translates to:
  /// **'نسيت الكلمة. خط متصل تحتها.'**
  String get mistakeForgotHint;

  /// No description provided for @mistakeMutashabihHint.
  ///
  /// In ar, this message translates to:
  /// **'قلتها من آية أخرى تشبهها. خط مزدوج تحتها.'**
  String get mistakeMutashabihHint;

  /// No description provided for @mistakeHesitationHint.
  ///
  /// In ar, this message translates to:
  /// **'توقفت أو تلعثمت دون أن تنسى. خط متقطّع تحتها.'**
  String get mistakeHesitationHint;

  /// No description provided for @mistakePronunciationHint.
  ///
  /// In ar, this message translates to:
  /// **'نطقتها خطأ أو أخطأت في الحركات. خط منقّط تحتها.'**
  String get mistakePronunciationHint;

  /// No description provided for @mistakeAddedHint.
  ///
  /// In ar, this message translates to:
  /// **'قلت كلمة ليست في الآية. خط متموّج تحتها.'**
  String get mistakeAddedHint;

  /// No description provided for @practiceSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get practiceSurah;

  /// No description provided for @practiceFrom.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get practiceFrom;

  /// No description provided for @practiceTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى الآية'**
  String get practiceTo;

  /// No description provided for @practicePickFirst.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة أولًا'**
  String get practicePickFirst;

  /// No description provided for @practiceNote.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات الصفحات تعرض الصفحات التي فيها هذه الآيات. اختبار السورة يسأل الآيات المحددة فقط.'**
  String get practiceNote;

  /// No description provided for @moreGames.
  ///
  /// In ar, this message translates to:
  /// **'ميني جيم'**
  String get moreGames;

  /// No description provided for @moreGamesSub.
  ///
  /// In ar, this message translates to:
  /// **'ألعاب قصيرة تنشّط الذاكرة قبل الحفظ'**
  String get moreGamesSub;

  /// No description provided for @gamesIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة ثم لعبة. الآيات تظهر هنا للتنشيط فقط، وليست اختبارًا.'**
  String get gamesIntro;

  /// No description provided for @gamesMixed.
  ///
  /// In ar, this message translates to:
  /// **'خليط من الألعاب'**
  String get gamesMixed;

  /// No description provided for @gamesStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ اللعب'**
  String get gamesStart;

  /// No description provided for @gamesRoundsNote.
  ///
  /// In ar, this message translates to:
  /// **'خمس جولات في كل لعبة'**
  String get gamesRoundsNote;

  /// No description provided for @gamesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'هذه السورة قصيرة جدًا لهذه اللعبة. اختر سورة أطول أو لعبة أخرى.'**
  String get gamesEmpty;

  /// No description provided for @gameReorderTitle.
  ///
  /// In ar, this message translates to:
  /// **'رتّب الكلمات'**
  String get gameReorderTitle;

  /// No description provided for @gameReorderSub.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات مخلوطة، رتّبها كما في الآية'**
  String get gameReorderSub;

  /// No description provided for @gameReorderHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط الكلمات بالترتيب. اضغط الكلمة في الأعلى لإرجاعها.'**
  String get gameReorderHint;

  /// No description provided for @gameFillTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الفراغ'**
  String get gameFillTitle;

  /// No description provided for @gameFillSub.
  ///
  /// In ar, this message translates to:
  /// **'كلمة ناقصة، اختر الصحيحة'**
  String get gameFillSub;

  /// No description provided for @gameNextTitle.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get gameNextTitle;

  /// No description provided for @gameNextSub.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية، واختر الآية التي بعدها كاملة'**
  String get gameNextSub;

  /// No description provided for @gameLastNextTitle.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get gameLastNextTitle;

  /// No description provided for @gameLastNextSub.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية، واختر الآية التي جاءت قبلها كاملة'**
  String get gameLastNextSub;

  /// No description provided for @gameWhichTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآية'**
  String get gameWhichTitle;

  /// No description provided for @gameWhichSub.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ بداية الآية، واختر رقمها'**
  String get gameWhichSub;

  /// No description provided for @gameOpeningTitle.
  ///
  /// In ar, this message translates to:
  /// **'من هي الآية؟'**
  String get gameOpeningTitle;

  /// No description provided for @gameOpeningSub.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآية أمامك، اختر نصها الكامل'**
  String get gameOpeningSub;

  /// No description provided for @gamesCheck.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get gamesCheck;

  /// No description provided for @gamesNextRound.
  ///
  /// In ar, this message translates to:
  /// **'الجولة التالية'**
  String get gamesNextRound;

  /// No description provided for @gamesResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get gamesResultTitle;

  /// No description provided for @gamesCorrect.
  ///
  /// In ar, this message translates to:
  /// **'صحيح'**
  String get gamesCorrect;

  /// No description provided for @gamesWrong.
  ///
  /// In ar, this message translates to:
  /// **'ليس هذا'**
  String get gamesWrong;

  /// No description provided for @gamesCorrectAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الصحيح:'**
  String get gamesCorrectAnswer;

  /// No description provided for @gamesPlayAgain.
  ///
  /// In ar, this message translates to:
  /// **'العب مرة أخرى'**
  String get gamesPlayAgain;

  /// No description provided for @gamesDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get gamesDone;

  /// No description provided for @gamesReset.
  ///
  /// In ar, this message translates to:
  /// **'امسح الترتيب'**
  String get gamesReset;

  /// No description provided for @gamesQuestionFill.
  ///
  /// In ar, this message translates to:
  /// **'ما الكلمة الناقصة؟'**
  String get gamesQuestionFill;

  /// No description provided for @gamesQuestionNext.
  ///
  /// In ar, this message translates to:
  /// **'ما بداية الآية التالية؟'**
  String get gamesQuestionNext;

  /// No description provided for @gamesQuestionLastNext.
  ///
  /// In ar, this message translates to:
  /// **'ما الآية التي قبل هذه؟'**
  String get gamesQuestionLastNext;

  /// No description provided for @gamesQuestionWhich.
  ///
  /// In ar, this message translates to:
  /// **'ما رقم هذه الآية؟'**
  String get gamesQuestionWhich;

  /// No description provided for @gamesQuestionOpening.
  ///
  /// In ar, this message translates to:
  /// **'أي نص هذه الآية؟'**
  String get gamesQuestionOpening;

  /// No description provided for @gamesQuestionReorder.
  ///
  /// In ar, this message translates to:
  /// **'رتّب الكلمات'**
  String get gamesQuestionReorder;

  /// No description provided for @gamesPoints.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get gamesPoints;

  /// No description provided for @gamesBestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول سلسلة صحيحة'**
  String get gamesBestStreak;

  /// No description provided for @onbNoneYet.
  ///
  /// In ar, this message translates to:
  /// **'لم أحفظ شيئًا بعد'**
  String get onbNoneYet;

  /// No description provided for @onbReadyEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'حفظك يبدأ من هنا'**
  String get onbReadyEmptyTitle;

  /// No description provided for @onbReadyEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر أول جزء تحفظه من تبويب اليوم. إلى أن تفعل، لا توجد مراجعة مستحقة.'**
  String get onbReadyEmptyBody;

  /// No description provided for @onbByPage.
  ///
  /// In ar, this message translates to:
  /// **'بالصفحة'**
  String get onbByPage;

  /// No description provided for @onbStartTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تحفظ أولًا؟'**
  String get onbStartTitle;

  /// No description provided for @onbStartBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة التي تبدأ بها. نضيف لك حفظًا جديدًا قصيرًا كل يوم، ثم مراجعة له.'**
  String get onbStartBody;

  /// No description provided for @onbStartAction.
  ///
  /// In ar, this message translates to:
  /// **'حدّد أين تبدأ'**
  String get onbStartAction;

  /// No description provided for @todayConfirmDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل حفظت ورد اليوم؟'**
  String get todayConfirmDoneTitle;

  /// No description provided for @todayConfirmDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ مراجعتها غدًا.'**
  String get todayConfirmDoneBody;

  /// No description provided for @todayConfirmYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، حفظتها'**
  String get todayConfirmYes;

  /// No description provided for @todayConfirmNot.
  ///
  /// In ar, this message translates to:
  /// **'ليس بعد'**
  String get todayConfirmNot;

  /// No description provided for @todayNoReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة بعد'**
  String get todayNoReviewTitle;

  /// No description provided for @todayNoReviewBody.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ المراجعة بعد أن تحفظ ورد اليوم أدناه.'**
  String get todayNoReviewBody;

  /// No description provided for @todayNoReviewDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ ورد اليوم. تبدأ المراجعة غدًا.'**
  String get todayNoReviewDoneBody;

  /// No description provided for @moreTasmeeSub.
  ///
  /// In ar, this message translates to:
  /// **'سمّع من حفظك واحصل على تقييم لكل آية'**
  String get moreTasmeeSub;

  /// No description provided for @onbNewWhereStart.
  ///
  /// In ar, this message translates to:
  /// **'من أين تبدأ؟'**
  String get onbNewWhereStart;

  /// No description provided for @onbReadyStartBody.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم ينتظرك في تبويب اليوم. تبدأ المراجعة بعد أول حفظ.'**
  String get onbReadyStartBody;

  /// No description provided for @onbStartMemorizing.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الحفظ'**
  String get onbStartMemorizing;

  /// No description provided for @onbGoTodayTab.
  ///
  /// In ar, this message translates to:
  /// **'افتح تبويب اليوم'**
  String get onbGoTodayTab;

  /// No description provided for @tourTodayPlanTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get tourTodayPlanTitle;

  /// No description provided for @tourTodayPlanBody.
  ///
  /// In ar, this message translates to:
  /// **'البطاقة الأولى هي حفظ اليوم. اضغط عليها لترى الآيات، وبعد الحفظ اضغط «حفظت هذا» لتسجيله.'**
  String get tourTodayPlanBody;

  /// No description provided for @tourTodayReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get tourTodayReviewTitle;

  /// No description provided for @tourTodayReviewBody.
  ///
  /// In ar, this message translates to:
  /// **'تحت الحفظ، المراجعة مرتبة حسب الأولوية. ترتيبها تغيّره من الإعدادات: الأضعف أولاً، أو الأصعب، أو الأسهل. بعد كل صفحة قيّم نفسك.'**
  String get tourTodayReviewBody;

  /// No description provided for @tourMushafToolsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوات المصحف'**
  String get tourMushafToolsTitle;

  /// No description provided for @tourMushafToolsBody.
  ///
  /// In ar, this message translates to:
  /// **'فوق المصحف: البحث، حجم الخط، الإشارات المرجعية، والفهرس. شكل الصفحة تغيّره من الإعدادات.'**
  String get tourMushafToolsBody;

  /// No description provided for @tourProgressDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل التقدم'**
  String get tourProgressDetailsTitle;

  /// No description provided for @tourProgressDetailsBody.
  ///
  /// In ar, this message translates to:
  /// **'التقويم يلوّن كل يوم حسب جودة الجلسة، والدورات والإنجازات تحته. كل ما راجعت أكثر، يكبر تقدمك.'**
  String get tourProgressDetailsBody;

  /// No description provided for @tourMoreStudyTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوات الدراسة'**
  String get tourMoreStudyTitle;

  /// No description provided for @tourMoreStudyBody.
  ///
  /// In ar, this message translates to:
  /// **'فيها: الحلقة (للمعلم أو لإرسال سجلك)، فحص التلاوة، الاستماع والترديد، الألعاب، الآيات المتشابهة، الآيات المعلَّمة، الإشارات المرجعية، والاختبار السريع.'**
  String get tourMoreStudyBody;

  /// No description provided for @tourMoreSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get tourMoreSettingsTitle;

  /// No description provided for @tourMoreSettingsBody.
  ///
  /// In ar, this message translates to:
  /// **'من الإعدادات تغيّر: المظهر واللغة، شكل المصحف، وقت المراجعة اليومي، التذكير، ونسخ بياناتك احتياطياً. ومنها تعيد هذه الجولة.'**
  String get tourMoreSettingsBody;

  /// No description provided for @tourTapSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get tourTapSettingsTitle;

  /// No description provided for @tourTapSettingsBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على «الإعدادات» لتفتحها. هنا تشوف كل شي تقدر تغيّره.'**
  String get tourTapSettingsBody;

  /// No description provided for @tourSettingsTranslationTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفسير والترجمة'**
  String get tourSettingsTranslationTitle;

  /// No description provided for @tourSettingsTranslationBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على «الترجمة» واختار تفسير الآية بلغتك. هذا يظهر لما تضغط ضغط مطوّل على آية في المصحف.'**
  String get tourSettingsTranslationBody;

  /// No description provided for @tourSettingsTeacherTitle.
  ///
  /// In ar, this message translates to:
  /// **'وضع المدرس'**
  String get tourSettingsTeacherTitle;

  /// No description provided for @tourSettingsTeacherBody.
  ///
  /// In ar, this message translates to:
  /// **'إذا كنت معلماً، فعّل «وضع المدرس»: يصير تبويب الحلقة مكان التقدم، وتتابع طلابك وتقيّم تسميعهم.'**
  String get tourSettingsTeacherBody;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'ha',
    'id',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return L10nAr();
    case 'en':
      return L10nEn();
    case 'ha':
      return L10nHa();
    case 'id':
      return L10nId();
    case 'tr':
      return L10nTr();
    case 'ur':
      return L10nUr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
