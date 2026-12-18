import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/providers/data_access.dart';

/// In-memory state for one finding/pattern feedback target.
@immutable
class ReviewInsightFeedbackEntry {
  const ReviewInsightFeedbackEntry({this.feedback, this.inFlight = false});

  final ReviewInsightFeedback? feedback;
  final bool inFlight;
}

/// Feedback overlays keyed by target type + target id.
///
/// The dashboard payload already carries the latest persisted feedback. This
/// state only overlays submissions made in the current session so every card
/// referencing the same insight updates together without refetching the whole
/// dashboard.
@immutable
class ReviewInsightFeedbackState {
  const ReviewInsightFeedbackState({
    this.entries = const <String, ReviewInsightFeedbackEntry>{},
  });

  final Map<String, ReviewInsightFeedbackEntry> entries;

  static String keyFor(ReviewInsightTargetType targetType, String targetId) =>
      '${targetType.name}:$targetId';

  ReviewInsightFeedbackEntry? entryFor(
    ReviewInsightTargetType targetType,
    String targetId,
  ) => entries[keyFor(targetType, targetId)];

  ReviewInsightFeedback? resolve(
    ReviewInsightTargetType targetType,
    String targetId,
    ReviewInsightFeedback? fallback,
  ) => entryFor(targetType, targetId)?.feedback ?? fallback;

  ReviewInsightFeedbackState withEntry(
    String key,
    ReviewInsightFeedbackEntry entry,
  ) {
    return ReviewInsightFeedbackState(
      entries: <String, ReviewInsightFeedbackEntry>{...entries, key: entry},
    );
  }
}

class ReviewInsightFeedbackNotifier
    extends Notifier<ReviewInsightFeedbackState> {
  @override
  ReviewInsightFeedbackState build() {
    // Feedback is scoped to the signed-in account; clear overlays when the
    // user identity changes.
    ref.watch(authSessionProvider.select((session) => session.userId));
    return const ReviewInsightFeedbackState();
  }

  Future<void> submit({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) async {
    if (targetId.isEmpty) return;
    final key = ReviewInsightFeedbackState.keyFor(targetType, targetId);
    final previous = state.entries[key];
    if (previous?.inFlight == true) return;

    state = state.withEntry(
      key,
      ReviewInsightFeedbackEntry(feedback: previous?.feedback, inFlight: true),
    );

    final result = await ref
        .read(reviewDashboardRepositoryProvider)
        .submitInsightFeedback(
          targetType: targetType,
          targetId: targetId,
          feedback: feedback,
        )
        .run();

    return result.fold(
      (failure) {
        state = state.withEntry(
          key,
          ReviewInsightFeedbackEntry(feedback: previous?.feedback),
        );
        throw failure;
      },
      (saved) {
        state = state.withEntry(
          key,
          ReviewInsightFeedbackEntry(feedback: saved),
        );
      },
    );
  }
}

final reviewInsightFeedbackProvider =
    NotifierProvider<ReviewInsightFeedbackNotifier, ReviewInsightFeedbackState>(
      ReviewInsightFeedbackNotifier.new,
    );
