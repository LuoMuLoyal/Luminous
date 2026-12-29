import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/client/dio_client.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/auth/data/mappers/auth.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/oauth_authorize.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/domain/entities/verification_code.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';

class LucentAuthRepository implements AuthRepository {
  const LucentAuthRepository(
    this._client,
    this._sessionStore,
    this._refreshSession,
  );

  final LucentClient _client;
  final LucentSessionStore _sessionStore;

  /// Performs the actual token rotation and returns the fresh tokens.
  ///
  /// Injected from the Dio client's coalesced refresh path
  /// (`LucentDioClient.refreshSession`) so this explicit refresh shares one
  /// in-flight call with the auth interceptor's automatic 401 refresh. Calling
  /// `POST /auth/refresh` directly here would race the interceptor for the same
  /// single-use refresh token, and the loser's 401 would sign the user out of a
  /// live session.
  final Future<LucentSessionTokens> Function() _refreshSession;

  /// Persists [session] tokens to the local session store.
  ///
  /// Extracted to eliminate the duplicated `writeSession` calls across all
  /// login methods ([login], [loginWithOAuth]).
  Future<void> _persistSession(AuthSession session) async {
    await _sessionStore.write(
      LucentSessionTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      ),
    );
  }

  /// Extracts the response body, throwing a network failure if null.
  ///
  /// Replaces `response.data!` to avoid `NullPointerException` when
  /// the server returns an empty body (500 error, network timeout, CDN
  /// interception). [operation] names the API call so production errors
  /// carry request context. Follows the `TodayBriefingRemoteDataSource` precedent:
  /// an empty body is a transport-level failure, not a protocol invariant.
  T _requireBody<T>(T? body, String operation) {
    if (body == null) {
      throw LucentFailure.network(
        message: 'Empty response body ($operation)',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return body;
  }

  /// Trims [value]; returns null when the result is empty.
  ///
  /// Consolidates the repeated `x?.trim()` + `== null || isEmpty` pattern
  /// across OAuth/account methods so trim policy lives in one place.
  static String? _trimOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  SendVerificationCodeRequestSceneEnum _toDtoScene(
    AuthVerificationScene scene,
  ) {
    return switch (scene) {
      AuthVerificationScene.register =>
        SendVerificationCodeRequestSceneEnum.register,
      AuthVerificationScene.login => SendVerificationCodeRequestSceneEnum.login,
      AuthVerificationScene.setPassword =>
        SendVerificationCodeRequestSceneEnum.setPassword,
      AuthVerificationScene.changeEmail =>
        SendVerificationCodeRequestSceneEnum.changeEmail,
      AuthVerificationScene.deleteAccount =>
        SendVerificationCodeRequestSceneEnum.deleteAccount,
      AuthVerificationScene.forgotPassword =>
        SendVerificationCodeRequestSceneEnum.forgotPassword,
    };
  }

  @override
  TaskEither<LucentFailure, AuthSession> login({
    required String email,
    String? password,
    String? code,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.login(
        loginRequest: LoginRequest(
          email: email.trim(),
          password: _trimOrNull(password),
          code: _trimOrNull(code),
        ),
      );
      final session = AuthMapper.toSessionFromLogin(
        _requireBody(response.data, 'login'),
      );
      await _persistSession(session);
      return session;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<AuthProvider>> listAuthProviders() {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.listAuthProviders();
      final body = _requireBody(response.data, 'listAuthProviders');
      final providers = <AuthProvider>[];
      for (final item in body.providers) {
        final id = switch (item.id) {
          AuthProvidersResponseProvidersIdEnum.logto => OAuthProviderId.logto,
          AuthProvidersResponseProvidersIdEnum.pocketId =>
            OAuthProviderId.pocketId,
          AuthProvidersResponseProvidersIdEnum.unknownDefaultOpenApi => null,
        };
        if (id == null) continue;
        providers.add(
          AuthProvider(
            id: id,
            kind: item.kind == AuthProvidersResponseProvidersKindEnum.passkey
                ? AuthProviderKind.passkey
                : AuthProviderKind.oauth,
          ),
        );
      }
      return providers;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, OAuthAuthorizeData> createOAuthAuthorizeUrl(
    OAuthProviderId provider, {
    String? callbackUri,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.createOAuthAuthorizeUrl(
        provider: provider.wireValue,
        createOAuthAuthorizeUrlRequest: CreateOAuthAuthorizeUrlRequest(
          callbackUri: _trimOrNull(callbackUri),
        ),
      );
      return _mapAuthorizeData(
        _requireBody(response.data, 'createOAuthAuthorizeUrl'),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthSession> loginWithOAuth(
    OAuthProviderId provider, {
    required String code,
    required String state,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.loginWithOAuth(
        provider: provider.wireValue,
        loginWithOAuthRequest: LoginWithOAuthRequest(
          code: code.trim(),
          state: state.trim(),
        ),
      );
      final session = AuthMapper.toSessionFromLogin(
        _requireBody(response.data, 'loginWithOAuth'),
      );
      await _persistSession(session);
      return session;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthSession> register({
    required String email,
    required String password,
    required String code,
    String? nickname,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.register(
        registerRequest: RegisterRequest(
          email: email.trim(),
          password: password.trim(),
          code: code.trim(),
          nickname: _trimOrNull(nickname),
        ),
      );
      return AuthMapper.toSessionFromRegister(
        _requireBody(response.data, 'register'),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> logout() {
    return TaskEither.tryCatch(() async {
      final refreshToken = await _sessionStore.readRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _client.auth.logout(
          logoutRequest: LogoutRequest(refreshToken: refreshToken),
        );
      }
      // 远程注销成功（或无 refresh token 可注销）才清本地 session；
      // 远程注销失败时 tryCatch 已把失败转为 Left，此处不会执行，
      // 本地尚未确认的 session 被保留，也不写 token holder。
      await _sessionStore.clear();
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthUser> fetchAccount() {
    return TaskEither.tryCatch(() async {
      final response = await _client.account.getAccount();
      return _authUserFromAccount(_requireBody(response.data, 'fetchAccount'));
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthSession> refreshSession({
    required String refreshToken,
  }) {
    // Step 1: rotate tokens through the shared coalesced refresh path (the
    // interceptor owns the single-use refresh token; see [_refreshSession]).
    // The returned tokens are persisted here, then step 2 composes the
    // session — no throw inside step 2.
    final refreshedTokens =
        TaskEither<LucentFailure, LucentSessionTokens>.tryCatch(() async {
          final trimmed = refreshToken.trim();
          if (trimmed.isEmpty) {
            // The caller passed no token: nothing to rotate. Fail fast instead
            // of letting the interceptor read a token the caller did not mean
            // to spend.
            throw LucentFailure.network(
              message: 'Empty refresh token',
              networkErrorCode: NetworkErrorCode.emptyResponse,
            );
          }
          final tokens = await _refreshSession();
          await _sessionStore.write(tokens);
          return tokens;
        }, (error, stackTrace) => LucentErrorMapper.fromObject(error));

    // Step 2: fetch account and compose the session — no throw inside.
    return refreshedTokens.flatMap(
      (tokens) => fetchAccount().map(
        (user) => AuthSession(
          user: user,
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
          // The refresh endpoint's `expiresIn` is not retained by the
          // interceptor's token pair; access-token expiry is carried by the
          // JWT itself, so the reported lifetime is informational only.
          expiresInSeconds: kDefaultAccessTokenTtlSeconds,
        ),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, VerificationCooldown> sendVerificationCode({
    required String email,
    required AuthVerificationScene scene,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.sendVerificationCode(
        sendVerificationCodeRequest: SendVerificationCodeRequest(
          email: email.trim(),
          scene: _toDtoScene(scene),
        ),
      );
      final dto = _requireBody(response.data, 'sendVerificationCode');
      return _mapCooldown(dto.message, dto.cooldown);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    return TaskEither.tryCatch(() async {
      await _client.auth.resetPassword(
        resetPasswordRequest: ResetPasswordRequest(
          email: email.trim(),
          code: code.trim(),
          password: password.trim(),
        ),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, VerificationCooldown> forgotPassword({
    required String email,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.auth.forgotPassword(
        forgotPasswordRequest: ForgotPasswordRequest(email: email.trim()),
      );
      final dto = _requireBody(response.data, 'forgotPassword');
      return _mapCooldown(dto.message, dto.cooldown);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthUser> updateAccountProfile({
    String? nickname,
    String? avatar,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.account.updateAccount(
        updateAccountRequest: UpdateAccountRequest(
          nickname: _trimOrNull(nickname),
          avatar: _trimOrNull(avatar),
        ),
      );
      return _authUserFromAccount(
        _requireBody(response.data, 'updateAccountProfile'),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> changePassword({
    required String password,
    required String newPassword,
  }) {
    return TaskEither.tryCatch(() async {
      await _client.account.changePassword(
        changePasswordRequest: ChangePasswordRequest(
          password: password.trim(),
          newPassword: newPassword.trim(),
        ),
      );
      await _sessionStore.clear();
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthUser> changeEmail({
    required String newEmail,
    required String code,
    required String password,
    required AuthUser currentUser,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.account.changeEmail(
        changeEmailRequest: ChangeEmailRequest(
          newEmail: newEmail.trim(),
          code: code.trim(),
          password: password.trim(),
        ),
      );
      final body = _requireBody(response.data, 'changeEmail');
      return currentUser.copyWith(
        email: body.email,
        emailVerifiedAt: parseDateTimeOrNull(body.emailVerifiedAt),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteAccount({
    String? password,
    String? code,
  }) {
    return TaskEither.tryCatch(() async {
      await _client.account.deleteAccount(
        deleteAccountRequest: DeleteAccountRequest(
          password: _trimOrNull(password),
          code: _trimOrNull(code),
        ),
      );
      await _sessionStore.clear();
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AuthUser> unlinkIdentity({
    required String identityId,
    required String password,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.account.unlinkIdentity(
        identityId: identityId,
        unlinkIdentityRequest: UnlinkIdentityRequest(password: password.trim()),
      );
      return _authUserFromAccount(
        _requireBody(response.data, 'unlinkIdentity'),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ExportRequestData> requestDataExport({
    required CreateRequestRequestKindEnum kind,
    required CreateRequestRequestFormatEnum format,
    required CreateRequestRequestRangeEnum range,
    required String password,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _client.dataExport.createRequest(
        createRequestRequest: CreateRequestRequest(
          kind: kind,
          format: format,
          range: range,
          password: password.trim(),
        ),
      );
      final body = _requireBody(response.data, 'requestDataExport');
      return ExportRequestData.fromJson(body.toJson());
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  AuthUser _authUserFromAccount(AccountResponse user) {
    return AuthUser(
      id: user.id,
      email: user.email?.toString(),
      nickname: user.nickname?.toString(),
      avatar: user.avatar?.toString(),
      emailVerifiedAt: parseDateTimeOrNull(user.emailVerifiedAt),
      hasPassword: user.hasPassword,
      lastLoginAt: parseDateTimeOrNull(user.lastLoginAt),
      linkedIdentities: user.linkedIdentities
          .map(
            (identity) => AuthLinkedIdentity(
              id: identity.id,
              provider: identity.provider,
              email: identity.email?.toString(),
              emailVerifiedAt: parseDateTimeOrNull(identity.emailVerifiedAt),
              linkedAt: parseDateTimeOrEpoch(identity.linkedAt),
            ),
          )
          .toList(),
      createdAt: parseDateTimeOrEpoch(user.createdAt),
      updatedAt: parseDateTimeOrEpoch(user.updatedAt),
    );
  }

  OAuthAuthorizeData _mapAuthorizeData(OAuthAuthorizeResponse dto) {
    return OAuthAuthorizeData(
      authorizeUrl: dto.authorizeUrl,
      state: dto.state,
      expiresInSeconds: dto.expiresIn.toInt(),
      callbackUri: dto.callbackUri,
    );
  }

  VerificationCooldown _mapCooldown(String message, num cooldown) {
    return VerificationCooldown(
      message: message,
      cooldownSeconds: cooldown.toInt(),
    );
  }
}
