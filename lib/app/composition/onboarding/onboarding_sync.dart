import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/features/health_context/domain/entities/write_inputs.dart';

/// Mirrors a local onboarding completion to the signed-in user's health profile.
///
/// Best-effort: the local flag already gates the flow, and a failed/offline
/// sync must never trap the user on the onboarding page.
typedef OnboardingBackendSync = Future<void> Function();

final onboardingBackendSyncProvider = Provider<OnboardingBackendSync>((ref) {
  return () async {
    final session = ref.read(authSessionProvider);
    if (!session.isAuthenticated) return;

    final result = await ref
        .read(healthContextRepositoryProvider)
        .updateProfile(
          const HealthProfileUpdateInput(onboardingCompleted: true),
        )
        .run();
    result.fold(
      (failure) =>
          appLog.warning('Onboarding completion sync failed: ${failure.code}'),
      (_) {},
    );
  };
});
