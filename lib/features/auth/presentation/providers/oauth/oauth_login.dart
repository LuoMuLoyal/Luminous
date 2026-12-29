import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/auth/session_mapping.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/auth/domain/entities/oauth_authorize.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';
import 'package:luminous/features/auth/presentation/providers/shared/data_access.dart';
import 'package:luminous/shared/domain/failure.dart';

/// State for the generic OIDC login flow (Logto / Pocket ID).
///
/// Kept as a plain Dart class (not freezed) to avoid build_runner churn.
class OAuthLoginState {
  const OAuthLoginState({
    this.providers = const <AuthProvider>[],
    this.providersLoading = false,
    this.providersLoaded = false,
    this.isStarting = false,
    this.isCompleting = false,
    this.activeProvider,
    this.error,
  });

  final List<AuthProvider> providers;
  final bool providersLoading;
  final bool providersLoaded;
  final bool isStarting;
  final bool isCompleting;
  final OAuthProviderId? activeProvider;

  /// The failure behind the last attempt; copy resolves at render time via
  /// `userMessageFromError(error, l10n: l10n)`.
  final LucentFailure? error;

  static const _sentinel = Object();

  OAuthLoginState copyWith({
    List<AuthProvider>? providers,
    bool? providersLoading,
    bool? providersLoaded,
    bool? isStarting,
    bool? isCompleting,
    Object? activeProvider = _sentinel,
    Object? error = _sentinel,
  }) {
    return OAuthLoginState(
      providers: providers ?? this.providers,
      providersLoading: providersLoading ?? this.providersLoading,
      providersLoaded: providersLoaded ?? this.providersLoaded,
      isStarting: isStarting ?? this.isStarting,
      isCompleting: isCompleting ?? this.isCompleting,
      activeProvider: activeProvider == _sentinel
          ? this.activeProvider
          : activeProvider as OAuthProviderId?,
      error: error == _sentinel ? this.error : error as LucentFailure?,
    );
  }
}

class OAuthLoginController extends Notifier<OAuthLoginState> {
  AuthRepository get _remote => ref.read(authRepositoryProvider);

  OAuthCallbackServer? _pendingLoopback;

  @override
  OAuthLoginState build() {
    ref.onDispose(() {
      final pending = _pendingLoopback;
      _pendingLoopback = null;
      if (pending != null) unawaited(pending.close());
    });
    return const OAuthLoginState();
  }

  /// Tracks the loopback callback server for the active browser login.
  void attachLoopbackServer(OAuthCallbackServer server) {
    final previous = _pendingLoopback;
    _pendingLoopback = server;
    if (previous != null && !identical(previous, server)) {
      unawaited(previous.close());
    }
  }

  /// Stops and forgets [server] after the callback or an error.
  Future<void> releaseLoopbackServer(OAuthCallbackServer server) async {
    if (identical(_pendingLoopback, server)) {
      _pendingLoopback = null;
    }
    await server.close();
  }

  /// Cancels a pending loopback login when leaving the login page.
  void cancelPendingLoopback() {
    final pending = _pendingLoopback;
    _pendingLoopback = null;
    if (pending != null) unawaited(pending.close());
  }

  Future<T> _resolve<T>(TaskEither<LucentFailure, T> task) async {
    final either = await task.run();
    return either.fold((failure) => throw failure, (value) => value);
  }

  LucentFailure _mapError(Object error, String tag) {
    ref.read(talkerProvider).error('$tag: failed: $error');
    return LucentErrorMapper.fromObject(error);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Loads the configured external providers once for the login screen.
  ///
  /// A failure leaves the external-login section hidden without blocking the
  /// local email/code sign-in path.
  Future<void> loadProviders() async {
    if (state.providersLoading || state.providersLoaded) return;
    state = state.copyWith(providersLoading: true);
    try {
      final providers = await _resolve(_remote.listAuthProviders());
      state = state.copyWith(
        providersLoading: false,
        providersLoaded: true,
        providers: providers,
      );
    } catch (error) {
      ref
          .read(talkerProvider)
          .debug('OAuthLoginController.loadProviders: failed: $error');
      state = state.copyWith(providersLoading: false, providers: const []);
    }
  }

  Future<OAuthAuthorizeData?> startOAuthLogin(
    OAuthProviderId provider, {
    String? callbackUri,
  }) async {
    state = state.copyWith(
      isStarting: true,
      error: null,
      activeProvider: provider,
    );
    try {
      final authorize = await _resolve(
        _remote.createOAuthAuthorizeUrl(provider, callbackUri: callbackUri),
      );
      await ref
          .read(oauthPendingStoreProvider)
          .save(OAuthPendingLogin(provider: provider, state: authorize.state));
      state = state.copyWith(isStarting: false);
      return authorize;
    } catch (error) {
      final failure = _mapError(error, 'OAuthLoginController.startOAuthLogin');
      state = state.copyWith(isStarting: false, error: failure);
      return null;
    }
  }

  Future<AuthSession?> completeOAuthLogin({
    required OAuthProviderId provider,
    required String code,
    required String state,
  }) async {
    final normalizedState = state.trim();
    final pending = ref.read(oauthPendingStoreProvider).read();
    if (pending == null ||
        pending.provider != provider ||
        pending.state != normalizedState) {
      final failure = _mapError(
        LucentFailure.client(
          clientErrorCode: ClientErrorCode.oauthStateMismatch,
          message: 'OAuth callback state does not match the pending login.',
        ),
        'OAuthLoginController.completeOAuthLogin',
      );
      this.state = this.state.copyWith(isCompleting: false, error: failure);
      return null;
    }

    this.state = this.state.copyWith(
      isCompleting: true,
      error: null,
      activeProvider: provider,
    );
    try {
      await ref.read(oauthPendingStoreProvider).clear();
      final session = await _resolve(
        _remote.loginWithOAuth(
          provider,
          code: code.trim(),
          state: normalizedState,
        ),
      );
      await ref
          .read(authSessionProvider.notifier)
          .applySession(session.toSessionSnapshot(), user: session.user);
      this.state = this.state.copyWith(isCompleting: false);
      return session;
    } catch (error) {
      final failure = _mapError(
        error,
        'OAuthLoginController.completeOAuthLogin',
      );
      this.state = this.state.copyWith(isCompleting: false, error: failure);
      return null;
    }
  }
}

final oauthLoginProvider =
    NotifierProvider<OAuthLoginController, OAuthLoginState>(
      OAuthLoginController.new,
    );
