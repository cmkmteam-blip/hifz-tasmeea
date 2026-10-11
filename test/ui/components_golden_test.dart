import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/components/components.dart';

import '../helpers/fonts.dart';
import '../helpers/golden.dart';

/// Golden test for every component in PLAN 3.7, ar/en × light/dark.
/// Sample strings are placeholders; real copy comes from the ARB files.
void main() {
  setUpAll(loadAppFonts);

  goldenTest(
    'buttons',
    (v) {
      return Specimen(
        children: [
          PrimaryButton(
            label: v.t('ابدأ مراجعة اليوم', "Start today's review"),
            icon: AppIcons.play,
            onPressed: () {},
          ),
          PrimaryButton(label: v.t('غير متاح', 'Unavailable')),
          SecondaryButton(
            label: v.t('مراجعة إضافية', 'Extra review'),
            onPressed: () {},
          ),
          Row(
            children: [
              GhostButton(label: v.t('تخطٍّ', 'Skip'), onPressed: () {}),
              const Spacer(),
              IconButtonRound(
                icon: AppIcons.back,
                semanticLabel: 'back',
                onPressed: () {},
              ),
              IconButtonRound(
                icon: AppIcons.bookmark,
                semanticLabel: 'bookmark',
                filled: true,
                onPressed: () {},
              ),
              IconButtonRound(
                icon: AppIcons.eye,
                semanticLabel: 'eye',
                selected: true,
                onPressed: () {},
              ),
            ],
          ),
          const PrimaryButton(label: '', loading: true),
        ],
      );
    },
    size: const Size(400, 420),
    settle: false,
  );

  goldenTest('top_bar', (v) {
    return Column(
      children: [
        TopBar(title: v.t('اليوم', 'Today'), ornament: true),
        const Divider(),
        TopBar(
          title: v.t('سورة البقرة', 'Al-Baqarah'),
          subtitle: v.t('الجزء الأول · الصفحة ٢', 'Juz 1 · Page 2'),
          onBack: () {},
          actions: [
            IconButtonRound(
              icon: AppIcons.search,
              semanticLabel: 'search',
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }, size: const Size(400, 200));

  Widget sessionCards(GoldenVariant v) => Specimen(
    children: [
      SessionCard(
        eyebrow: v.t('السبت ٢٠ ربيع الآخر', 'Saturday, 11 October'),
        title: v.t('٨ صفحات للمراجعة', '8 pages to review'),
        detail: v.t('نحو ٢٠ دقيقة', 'About 20 minutes'),
        progress: 0.375,
        progressLabel: v.t('٣/٨', '3/8'),
        actionLabel: v.t('ابدأ مراجعة اليوم', "Start today's review"),
        onStart: () {},
      ),
      Row(
        children: [
          Expanded(
            child: StatTile(
              icon: AppIcons.streakFill,
              value: v.t('١٢', '12'),
              label: v.t('يومًا متتاليًا', 'day streak'),
              accent: true,
            ),
          ),
          const Gap(AppSpace.s12),
          Expanded(
            child: StatTile(
              icon: AppIcons.target,
              value: v.t('٩٢٪', '92%'),
              label: v.t('نسبة التذكّر', 'retention'),
            ),
          ),
        ],
      ),
      AppCard(
        onTap: () {},
        child: Text(
          v.t('بطاقة بسيطة بحدود رفيعة', 'A plain card with a hairline'),
          style: const TextStyle(),
        ),
      ),
    ],
  );

  goldenTest('cards', sessionCards, size: const Size(400, 560));
  goldenTest(
    'cards',
    sessionCards,
    size: const Size(400, 680),
    variants: const [GoldenVariant(true, AppPalette.paper)],
    textScale: 1.3,
  );

  goldenTest('progress', (v) {
    final values = <double?>[
      for (var i = 0; i < 30; i++)
        i < 4
            ? 0.95
            : i < 9
            ? 0.8
            : i < 13
            ? 0.55
            : i < 16
            ? 0.3
            : i < 18
            ? 0.1
            : null,
    ];
    return Specimen(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ProgressRing(value: 0.25, label: v.t('٢/٨', '2/8')),
            const ProgressRing(value: 0.7, size: 88),
            ProgressRing(value: 1, label: v.t('٨/٨', '8/8')),
          ],
        ),
        JuzHeatmap(values: values, onTap: (_) {}),
      ],
    );
  }, size: const Size(400, 480));

  goldenTest('controls', (v) {
    return Specimen(
      children: [
        SegmentedControl<int>(
          segments: [
            Segment(10, v.t('١٠ د', '10 min')),
            Segment(20, v.t('٢٠ د', '20 min')),
            Segment(30, v.t('٣٠ د', '30 min')),
            Segment(45, v.t('٤٥ د', '45 min')),
          ],
          selected: 20,
          onChanged: (_) {},
        ),
        SegmentedControl<int>(
          segments: [
            Segment(0, v.t('ورقي', 'Paper'), icon: AppIcons.palette),
            Segment(1, v.t('ليلي', 'Night'), icon: AppIcons.moon),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
        Builder(
          builder:
              (context) => Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                children: [
                  AppChip(
                    label: v.t('بالسورة', 'By surah'),
                    selected: true,
                    onTap: () {},
                  ),
                  AppChip(label: v.t('بالجزء', 'By juz'), onTap: () {}),
                  AppChip(
                    label: v.t('نسيان', 'Forgot'),
                    dotColor: context.colors.mistake,
                  ),
                  AppChip(
                    label: v.t('متشابه', 'Similar verse'),
                    dotColor: context.colors.mutashabih,
                  ),
                ],
              ),
        ),
      ],
    );
  }, size: const Size(400, 300));

  goldenTest('overlays', (v) {
    return Builder(
      builder:
          (context) => ColoredBox(
            color: context.colors.scrim,
            child: Column(
              children: [
                AppDialog(
                  title: v.t('حذف الطالب؟', 'Remove student?'),
                  message: v.t(
                    'ستُحذف سجلات المراجعة لهذا الطالب من هذا الجهاز.',
                    "This student's review history will be removed from this device.",
                  ),
                  confirmLabel: v.t('حذف الطالب', 'Remove student'),
                  cancelLabel: v.t('إلغاء', 'Cancel'),
                  destructive: true,
                ),
                const Spacer(),
                Padding(
                  padding: AppSpace.screen,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.ink,
                      borderRadius: AppRadius.buttonAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s16,
                        vertical: AppSpace.s12,
                      ),
                      child: AppToastContent(
                        message: v.t('حُفظت المراجعة', 'Review saved'),
                        icon: AppIcons.check,
                      ),
                    ),
                  ),
                ),
                const Gap(AppSpace.s16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: AppRadius.sheetTop,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s24),
                    child: AppBottomSheet(
                      title: v.t('نوع الخطأ', 'Mistake type'),
                      subtitle: v.t(
                        'اختر ما حدث في هذه الكلمة',
                        'Choose what happened with this word',
                      ),
                      child: Wrap(
                        spacing: AppSpace.s8,
                        runSpacing: AppSpace.s8,
                        children: [
                          AppChip(
                            label: v.t('نسيان', 'Forgot'),
                            dotColor: context.colors.mistake,
                            onTap: () {},
                          ),
                          AppChip(
                            label: v.t('تشابه', 'Similar'),
                            dotColor: context.colors.mutashabih,
                            onTap: () {},
                          ),
                          AppChip(
                            label: v.t('تردّد', 'Hesitation'),
                            dotColor: context.colors.hesitation,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }, size: const Size(400, 720));

  goldenTest('rows', (v) {
    return Builder(
      builder:
          (context) => ListView(
            children: [
              SectionHeader(v.t('المظهر', 'Appearance')),
              SettingsRow(
                icon: AppIcons.palette,
                title: v.t('السمة', 'Theme'),
                value: v.t('ورقي', 'Paper'),
                onTap: () {},
              ),
              SettingsRow(
                icon: AppIcons.vibrate,
                title: v.t('الاهتزاز', 'Haptics'),
                control: Switch(value: true, onChanged: (_) {}),
              ),
              const Divider(indent: AppSpace.gutter),
              ListTileRow(
                title: v.t('سورة الملك', 'Al-Mulk'),
                subtitle: v.t('٣٠ آية · مكية', '30 ayahs · Makki'),
                navigates: true,
                onTap: () {},
              ),
              SizedBox(
                height: 300,
                child: EmptyState(
                  message: v.t('لا أخطاء محفوظة بعد', 'No saved mistakes yet'),
                  detail: v.t(
                    'علّم الكلمات بالضغط المطوّل أثناء المراجعة.',
                    'Long-press a word during review to mark it.',
                  ),
                  actionLabel: v.t('افتح المصحف', 'Open the mushaf'),
                  onAction: () {},
                ),
              ),
            ],
          ),
    );
  }, size: const Size(400, 600));

  goldenTest('mushaf', (v) {
    // Al-Fatihah 1:2 from the bundled Uthmani text (upstream data).
    const words = ['ٱلْحَمْدُ', 'لِلَّهِ', 'رَبِّ', 'ٱلْعَٰلَمِينَ'];
    Widget line(List<WordState> states, {MistakeMark? type}) => Wrap(
      spacing: 10,
      textDirection: TextDirection.rtl,
      children: [
        for (var i = 0; i < words.length; i++)
          WordToken(word: words[i], state: states[i], mistakeType: type),
      ],
    );
    const n = WordState.normal;
    return MushafPageFrame(
      pageNumber: 1,
      surahName: 'سورة الفاتحة',
      juzLabel: v.t('الجزء ١', 'Juz 1'),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            line(const [n, n, n, n]),
            line(const [WordState.hidden, WordState.hidden, n, n]),
            line(const [
              WordState.firstLetter,
              WordState.firstLetter,
              WordState.firstLetter,
              WordState.revealed,
            ]),
            line(const [n, WordState.mistake, n, n], type: MistakeMark.forgot),
            line(const [n, n, WordState.mistake, n], type: MistakeMark.similar),
            line(const [
              WordState.mistake,
              n,
              n,
              WordState.mistake,
            ], type: MistakeMark.hesitation),
            line(const [
              WordState.asrCorrect,
              WordState.asrMissing,
              WordState.asrSubstituted,
              WordState.asrCorrect,
            ]),
          ],
        ),
      ),
    );
  }, size: const Size(400, 600));

  goldenTest(
    'recitation',
    (v) {
      return Builder(
        builder:
            (context) => Specimen(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    RecordButton(
                      state: RecordState.idle,
                      semanticLabel: 'idle',
                      size: 64,
                    ),
                    RecordButton(
                      state: RecordState.listening,
                      level: 0.6,
                      semanticLabel: 'listening',
                      size: 64,
                    ),
                    RecordButton(
                      state: RecordState.processing,
                      semanticLabel: 'processing',
                      size: 64,
                    ),
                  ],
                ),
                AppCard(
                  child: ResultSummary(
                    title: v.t('أحسنت', 'Well done'),
                    accuracy: 0.92,
                    counts: [
                      ResultCount(
                        v.t('نسيان', 'Forgot'),
                        2,
                        context.colors.mistake,
                      ),
                      ResultCount(
                        v.t('تشابه', 'Similar'),
                        1,
                        context.colors.mutashabih,
                      ),
                    ],
                    ratingPrompt: v.t(
                      'كيف كانت هذه الصفحة؟',
                      'How did this page go?',
                    ),
                    ratings: [
                      RatingOption(v.t('أعد', 'Again')),
                      RatingOption(v.t('صعبة', 'Hard')),
                      RatingOption(v.t('جيدة', 'Good'), enabled: false),
                      RatingOption(v.t('سهلة', 'Easy'), enabled: false),
                    ],
                    selectedRating: 1,
                    onRate: (_) {},
                    note: v.t(
                      'مع ثلاثة أخطاء، أعلى تقييم متاح هو «صعبة».',
                      'With three mistakes, the highest rating is Hard.',
                    ),
                  ),
                ),
              ],
            ),
      );
    },
    size: const Size(400, 520),
    settle: false,
  );

  goldenTest('onboarding', (v) {
    return OnboardingStep(
      step: 0,
      stepCount: 4,
      ornament: true,
      title: v.t('الحفظ والتسميع', 'Hifz & Tasmeea'),
      message: v.t(
        'خطة مراجعة يومية هادئة تحفظ ما حفظت، وتسمع تلاوتك على هاتفك دون إنترنت.',
        'A calm daily review that keeps what you have memorized, and listens to your recitation on your phone, offline.',
      ),
      action: PrimaryButton(label: v.t('ابدأ', 'Start'), onPressed: () {}),
    );
  }, size: const Size(400, 720));

  goldenTest('monogram', (v) {
    return Specimen(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (name, seed) in [
              ('عبد الله', 'a1'),
              ('مريم', 'b2'),
              ('يوسف', 'c3'),
              ('الحسن', 'd4'),
              ('Sara', 'e5'),
              ('', 'f6'),
            ])
              Monogram(name: name, seed: seed),
          ],
        ),
        Monogram(name: v.t('مريم', 'Maryam'), seed: 'b2', size: 64),
        Sparkline(values: const [3, 5, 2, 6, 4, 1, 2, 0]),
      ],
    );
  }, size: const Size(400, 260));
}
