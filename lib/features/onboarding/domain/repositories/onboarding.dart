/// Local first-launch onboarding state.
///
/// Completion is stored locally before any account exists; an authenticated
/// completion is additionally mirrored to the health profile by the app layer.
abstract interface class OnboardingRepository {
  /// Whether the user has completed (or skipped) the first-launch flow.
  bool get isCompleted;

  /// Marks the first-launch flow as completed.
  Future<void> markCompleted();
}
