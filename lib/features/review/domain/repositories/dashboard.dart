import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Dashboard repository boundary.
///
/// Every expected recoverable failure (network, server business failure) is a
/// `TaskEither` Left produced via `LucentErrorMapper.fromObject`; a successful
/// response is a Right.
abstract interface class ReviewDashboardRepository {
  TaskEither<LucentFailure, ReviewDashboard> fetchDashboard(
    ReviewDashboardQuery query,
  );

  /// Persists the latest feedback the user left on a finding or pattern.
  TaskEither<LucentFailure, ReviewInsightFeedback> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  });

  /// Signed-out preview value is pure local data — stays a plain [Future]
  /// (today `signedOutDashboard` precedent).
  Future<ReviewDashboard> get signedOutDashboard;
}
