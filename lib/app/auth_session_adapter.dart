import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/auth/session_mapping.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/auth/session_snapshot.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';
import 'package:luminous/shared/domain/failure.dart';

export 'package:luminous/app/composition/auth/session_mapping.dart';
export 'package:luminous/core/auth/session_provider.dart';

// The app-side auth API (gateway override, snapshot adapters, and the typed
// `AuthSessionState.user` accessor) is re-exported so feature code has a single
// import and never needs to know which side of the core/feature seam a piece
// lives on.

/// [AuthSessionGateway] backed by the feature auth repository.
///
/// Only `lib/app/` may see both sides; `lib/core/auth` talks to the interface,
/// so `core_not_import_features` stays clean without touching feature code.
class FeatureAuthSessionGateway implements AuthSessionGateway {
  const FeatureAuthSessionGateway(this._repository);

  final AuthRepository _repository;

  @override
  TaskEither<LucentFailure, SessionUserSnapshot> fetchAccount() =>
      _repository.fetchAccount().map((user) => user.toSessionSnapshot());

  @override
  TaskEither<LucentFailure, SessionSnapshot> refreshSession({
    required String refreshToken,
  }) => _repository
      .refreshSession(refreshToken: refreshToken)
      .map((session) => session.toSessionSnapshot());

  @override
  TaskEither<LucentFailure, void> logout() => _repository.logout();
}
