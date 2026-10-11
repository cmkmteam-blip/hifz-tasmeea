import '../data/hifz_store.dart';
import '../models/ayat.dart';
import 'review_store.dart';

/// Whose review a session records: the device owner's (default), or a
/// student's that the teacher listens to (halaqa, PLAN 10.3).
class ReviewContext {
  const ReviewContext({
    required this.store,
    required this.reviews,
    required this.model,
    this.name,
    this.listening = false,
  });

  /// The owner's own review, with the app's marked-word model.
  ReviewContext.owner(
    ParaAyatModel model, {
    String? name,
    bool listening = false,
  }) : this(
         store: HifzStore.instance,
         reviews: ReviewStore.instance,
         model: model,
         name: name,
         listening: listening,
       );

  final HifzStore store;
  final ReviewStore reviews;

  /// Marked words of this profile, drawn on the page.
  final ParaAyatModel model;

  /// Who recites, shown in the session; null for the owner alone.
  final String? name;

  /// Someone else listens and marks: a tap marks a word forgotten.
  final bool listening;
}
