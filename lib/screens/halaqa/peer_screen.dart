import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/l10n.dart';
import '../../halaqa/halaqa.dart';
import '../../models/settings.dart';
import '../../review/review_context.dart';
import '../../review/review_store.dart';
import '../../review/session_builder.dart';
import '../../ui/components/components.dart';
import '../review/review_session_screen.dart';
import 'halaqa_files.dart';

/// Peer mode (PLAN 10.6): two people on one phone recite to each other.
/// One recites a page while the other follows the text and marks
/// mistakes; then they swap. Each one's ratings go to their own schedule.
class PeerScreen extends StatefulWidget {
  const PeerScreen({super.key});

  static Route<void> route(AppState app) => MaterialPageRoute<void>(
    builder: (_) => AppScope(state: app, child: const PeerScreen()),
  );

  /// Pages for one person: today's due pages first, then the memorized
  /// pages reviewed longest ago.
  static List<int> pagesFor({
    required TodaySession today,
    required List<int> memorized,
    required Map<int, DateTime> lastReviewed,
    required int count,
  }) {
    final out = <int>[
      for (final i in today.remaining)
        if (i is PageItem) i.page,
    ];
    final rest =
        memorized.where((p) => !out.contains(p)).toList()..sort((a, b) {
          final x = lastReviewed[a];
          final y = lastReviewed[b];
          if (x == null) return y == null ? a - b : -1;
          if (y == null) return 1;
          return x.compareTo(y);
        });
    return [...out, ...rest].take(count).toList();
  }

  /// A1, B1, A2, B2, … (a shorter list just stops giving turns).
  static List<(int, int)> interleave(List<int> a, List<int> b) => [
    for (var i = 0; i < a.length || i < b.length; i++) ...[
      if (i < a.length) (0, a[i]),
      if (i < b.length) (1, b[i]),
    ],
  ];

  @override
  State<PeerScreen> createState() => _PeerScreenState();
}

/// A person who can recite: the owner (null) or a student.
typedef _Who = Student?;

class _PeerScreenState extends State<PeerScreen> {
  _Who _first;
  _Who _second;
  bool _firstSet = false;
  bool _secondSet = false;
  int _count = 2;

  String _name(_Who w) =>
      w == null ? context.l10n.peerMe : studentName(context, w.name);

  List<int> _memorized(_Who w) =>
      w?.memorized ?? Settings.instance.memorizedPages;

  ReviewStore _reviews(_Who w) => w?.reviews ?? ReviewStore.instance;

  ReviewContext _ctx(_Who w) {
    if (w == null) {
      return ReviewContext.owner(
        AppScope.read(context).model,
        name: _name(w),
        listening: true,
      );
    }
    return ReviewContext(
      store: w.store,
      reviews: w.reviews,
      model: w.model,
      name: _name(w),
      listening: true,
    );
  }

  void _start() {
    final l = context.l10n;
    final a = _first;
    final b = _second;
    if (a == b) {
      AppToast.show(context, l.peerTwoPeople);
      return;
    }
    for (final w in [a, b]) {
      if (_memorized(w).isEmpty) {
        AppToast.show(context, l.peerNothing(_name(w)));
        return;
      }
    }
    final now = AppState.clock();
    List<int> pages(_Who w) => PeerScreen.pagesFor(
      today: _reviews(w).today(
        now: now,
        memorized: _memorized(w),
        dailyMinutes: w?.dailyMinutes ?? Settings.instance.dailyMinutes,
      ),
      memorized: _memorized(w),
      lastReviewed: {
        for (final log in _reviews(w).logs) log.unitPage - 1: log.reviewedAt,
      },
      count: _count,
    );
    final order = PeerScreen.interleave(pages(a), pages(b));
    final ctxA = _ctx(a);
    final ctxB = _ctx(b);
    final app = AppScope.read(context);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder:
            (_) => AppScope(
              state: app,
              child: ReviewSessionScreen(
                items: [
                  for (final (_, p) in order) PageItem(p, PageReason.due),
                ],
                turns: [ctxA, ctxB],
                peerOrder: [for (final (who, _) in order) who],
              ),
            ),
      ),
    );
  }

  Widget _picker(String label, _Who selected, bool set, ValueChanged<_Who> on) {
    final t = context.text;
    final people = <_Who>[null, ...Halaqa.instance.students];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: t.label),
        const Gap(AppSpace.s8),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final w in people)
              AppChip(
                label: _name(w),
                selected: set && w == selected,
                onTap: () => on(w),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = context.text;
    final ready = _firstSet && _secondSet;
    return AppScaffold(
      topBar: TopBar(
        title: l.halaqaPeer,
        onBack: () => Navigator.of(context).pop(),
        backLabel: l.back,
      ),
      bottomAction: PrimaryButton(
        label: l.peerStart,
        icon: AppIcons.microphone,
        onPressed: ready ? _start : null,
      ),
      body: ListView(
        children: [
          Text(l.peerBody, style: t.body.copyWith(color: c.inkMuted)),
          const Gap(AppSpace.s24),
          _picker(
            l.peerFirst,
            _first,
            _firstSet,
            (w) => setState(() {
              _first = w;
              _firstSet = true;
            }),
          ),
          const Gap(AppSpace.s20),
          _picker(
            l.peerSecond,
            _second,
            _secondSet,
            (w) => setState(() {
              _second = w;
              _secondSet = true;
            }),
          ),
          const Gap(AppSpace.s24),
          Text(l.peerPages, style: t.label),
          const Gap(AppSpace.s8),
          SegmentedControl<int>(
            segments: [
              for (final n in [1, 2, 3, 5]) Segment(n, context.num(n)),
            ],
            selected: _count,
            onChanged: (n) => setState(() => _count = n),
          ),
        ],
      ),
    );
  }
}
