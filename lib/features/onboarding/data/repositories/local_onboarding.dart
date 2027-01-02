import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/features/onboarding/domain/repositories/onboarding.dart';

/// Local [KvStore]-backed onboarding state.
class LocalOnboardingRepository implements OnboardingRepository {
  const LocalOnboardingRepository(this._store);

  final KvStore _store;

  @override
  bool get isCompleted =>
      _store.get<bool>(PrefKeys.onboardingCompleted, fallback: false);

  @override
  Future<void> markCompleted() =>
      _store.set(PrefKeys.onboardingCompleted, true);
}

/// Wiring: interface → implementation.
///
/// Presentation re-exports this through
/// `presentation/providers/data_access.dart`; it never imports `data/`
/// directly.
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => LocalOnboardingRepository(ref.watch(kvStoreServiceProvider)),
);
