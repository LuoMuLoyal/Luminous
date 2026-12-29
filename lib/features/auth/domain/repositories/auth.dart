import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/oauth_authorize.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/domain/entities/verification_code.dart';
import 'package:luminous/shared/domain/failure.dart';

abstract interface class AuthRepository {
  TaskEither<LucentFailure, AuthSession> login({
    required String email,
    String? password,
    String? code,
  });

  TaskEither<LucentFailure, AuthSession> register({
    required String email,
    required String password,
    required String code,
    String? nickname,
  });

  TaskEither<LucentFailure, void> logout();

  TaskEither<LucentFailure, AuthUser> fetchAccount();

  TaskEither<LucentFailure, AuthSession> refreshSession({
    required String refreshToken,
  });

  TaskEither<LucentFailure, List<AuthProvider>> listAuthProviders();

  TaskEither<LucentFailure, OAuthAuthorizeData> createOAuthAuthorizeUrl(
    OAuthProviderId provider, {
    String? callbackUri,
  });

  TaskEither<LucentFailure, AuthSession> loginWithOAuth(
    OAuthProviderId provider, {
    required String code,
    required String state,
  });

  TaskEither<LucentFailure, VerificationCooldown> sendVerificationCode({
    required String email,
    required AuthVerificationScene scene,
  });

  TaskEither<LucentFailure, void> resetPassword({
    required String email,
    required String code,
    required String password,
  });

  TaskEither<LucentFailure, VerificationCooldown> forgotPassword({
    required String email,
  });

  TaskEither<LucentFailure, AuthUser> updateAccountProfile({
    String? nickname,
    String? avatar,
  });

  TaskEither<LucentFailure, void> changePassword({
    required String password,
    required String newPassword,
  });

  TaskEither<LucentFailure, AuthUser> changeEmail({
    required String newEmail,
    required String code,
    required String password,
    required AuthUser currentUser,
  });

  TaskEither<LucentFailure, void> deleteAccount({
    String? password,
    String? code,
  });

  TaskEither<LucentFailure, AuthUser> unlinkIdentity({
    required String identityId,
    required String password,
  });

  TaskEither<LucentFailure, ExportRequestData> requestDataExport({
    required CreateRequestRequestKindEnum kind,
    required CreateRequestRequestFormatEnum format,
    required CreateRequestRequestRangeEnum range,
    required String password,
  });
}
