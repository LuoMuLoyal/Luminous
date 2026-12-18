import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:luminous/app/composition/auth/session_mapping.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/router/external_url_launcher.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/domain/entities/verification_code.dart';
import 'package:luminous/features/auth/presentation/controllers/wechat_oauth.dart';
import 'package:luminous/features/auth/presentation/providers/shared/data_access.dart';
import 'package:luminous/features/auth/presentation/providers/shared/form_mixin.dart';
import 'package:luminous/shared/domain/failure.dart';

part 'account.freezed.dart';

enum WechatIdentityLinkResult { completed, opened, unsupported }

/// 无用户会话时敏感动作返回的失败。
///
/// `message` 只进日志；上屏文案由 [ClientErrorCode.notSignedIn] 在展示层映射。
const _notSignedInFailure = LucentFailure(
  kind: LucentFailureKind.authentication,
  message: 'Not signed in.',
  clientErrorCode: ClientErrorCode.notSignedIn,
);

@freezed
abstract class AuthAccountState with _$AuthAccountState {
  const factory AuthAccountState({
    @Default(false) bool isSubmitting,
    @Default(false) bool isSendingCode,

    /// The failure behind the last action, kept as the object so the render
    /// site resolves copy through `userMessageFromError(error, l10n: l10n)`.
    LucentFailure? error,
    String? successMessage,
    int? lastCooldownSeconds,
  }) = _AuthAccountState;
}

class AuthAccountNotifier extends Notifier<AuthAccountState>
    with CooldownTimerMixin<AuthAccountState> {
  @override
  AuthAccountState build() {
    ref.onDispose(disposeCooldown);
    return const AuthAccountState();
  }

  Future<bool> sendVerificationCode({
    required String email,
    required AuthVerificationScene scene,
  }) async {
    state = state.copyWith(
      isSendingCode: true,
      error: null,
      successMessage: null,
      lastCooldownSeconds: null,
    );
    final result = await ref
        .read(authRepositoryProvider)
        .sendVerificationCode(email: email, scene: scene)
        .run();
    return switch (result) {
      Left(:final value) => _failSendCode(value),
      Right(:final value) => _succeedSendCode(value),
    };
  }

  bool _failSendCode(LucentFailure failure) {
    ref
        .read(talkerProvider)
        .error('AuthAccountNotifier.sendVerificationCode: failed: $failure');
    state = state.copyWith(
      isSendingCode: false,
      error: failure,
      successMessage: null,
    );
    return false;
  }

  bool _succeedSendCode(VerificationCooldown result) {
    state = state.copyWith(
      isSendingCode: false,
      successMessage: result.message,
    );
    startCooldown(
      result.cooldownSeconds,
      getCooldownSeconds: () => state.lastCooldownSeconds,
      setCooldownSeconds: (value) =>
          state = state.copyWith(lastCooldownSeconds: value),
    );
    return true;
  }

  Future<bool> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    String? nickname,
  }) async {
    final user = ref.read(authSessionProvider).user as AuthUser?;
    if (user == null) {
      return _fail(_notSignedInFailure);
    }
    final uploader = ref.read(avatarUploaderProvider);
    UploadedAvatar? uploaded;
    try {
      uploaded = await uploader.upload(
        userId: user.id,
        bytes: bytes,
        contentType: contentType,
        fileName: fileName,
      );
      final saved = await updateProfile(
        nickname: nickname,
        avatar: uploaded.url,
      );
      if (!saved) {
        await uploader.discard(uploaded.objectKey);
      }
      return saved;
    } catch (error) {
      if (uploaded != null) {
        await uploader.discard(uploaded.objectKey);
      }
      return _fail(error);
    }
  }

  Future<bool> updateProfile({String? nickname, String? avatar}) async {
    return _run(
      ref
          .read(authRepositoryProvider)
          .updateAccountProfile(nickname: nickname, avatar: avatar),
      (user) => ref
          .read(authSessionProvider.notifier)
          .applyUser(user.toSessionSnapshot(), entity: user),
    );
  }

  Future<bool> changeEmail({
    required String newEmail,
    required String code,
    required String password,
  }) async {
    final currentUser = ref.read(authSessionProvider).user as AuthUser?;
    if (currentUser == null) {
      state = state.copyWith(
        isSubmitting: false,
        error: _notSignedInFailure,
        successMessage: null,
      );
      return false;
    }

    return _run(
      ref
          .read(authRepositoryProvider)
          .changeEmail(
            newEmail: newEmail,
            code: code,
            password: password,
            currentUser: currentUser,
          ),
      (user) => ref
          .read(authSessionProvider.notifier)
          .applyUser(user.toSessionSnapshot(), entity: user),
    );
  }

  Future<bool> changePassword({
    required String password,
    required String newPassword,
  }) async {
    return _run(
      ref
          .read(authRepositoryProvider)
          .changePassword(password: password, newPassword: newPassword),
      (_) => ref.read(authSessionProvider.notifier).clearLocalSession(),
    );
  }

  Future<bool> deleteAccount({String? password, String? code}) async {
    return _run(
      ref
          .read(authRepositoryProvider)
          .deleteAccount(password: password, code: code),
      (_) => ref.read(authSessionProvider.notifier).clearLocalSession(),
    );
  }

  Future<bool> unlinkIdentity({
    required String identityId,
    required String password,
  }) async {
    return _run(
      ref
          .read(authRepositoryProvider)
          .unlinkIdentity(identityId: identityId, password: password),
      (user) => ref
          .read(authSessionProvider.notifier)
          .applyUser(user.toSessionSnapshot(), entity: user),
    );
  }

  /// Starts the WeChat identity linking flow.
  ///
  /// Delegates platform detection (mobile → desktop → web) to
  /// [WechatOAuthService], then calls the appropriate linking API.
  Future<WechatIdentityLinkResult?> startWechatIdentityLink({
    String? webCallbackUri,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      error: null,
      successMessage: null,
    );

    final wechat = ref.read(wechatOAuthServiceProvider);
    final remote = ref.read(authRepositoryProvider);

    // 1. Try mobile SDK
    try {
      final code = await wechat.tryMobileAuth();
      if (code != null) {
        final result = await remote.linkWechatMobileIdentity(code: code).run();
        switch (result) {
          case Left(:final value):
            // 失败统一交给下面这个 catch 的 [_failWithResult]：状态落到 error
            // 对象，调用方拿到 null（= 未完成）。走 failure 通道而不是裸抛。
            throw LucentFailureException(value);
          case Right(:final value):
            ref
                .read(authSessionProvider.notifier)
                .applyUser(value.toSessionSnapshot(), entity: value);
            state = state.copyWith(isSubmitting: false, successMessage: '');
            return WechatIdentityLinkResult.completed;
        }
      }
    } catch (error) {
      ref
          .read(talkerProvider)
          .error(
            'AuthAccountNotifier.startWechatIdentityLink.mobile: failed: $error',
          );
      return _failWithResult(error);
    }

    // 2. Try desktop loopback (only if supported)
    final desktopListener = ref.read(
      wechatDesktopOAuthCallbackListenerProvider,
    );
    if (desktopListener.isSupported) {
      try {
        final result = await wechat.tryDesktopAuth(forIdentityLink: true);
        if (result != null) {
          final linkResult = await remote
              .linkWechatWebIdentity(code: result.code, state: result.state)
              .run();
          switch (linkResult) {
            case Left(:final value):
              // 同 mobile 分支：失败落到 catch 的 [_failWithResult]。
              throw LucentFailureException(value);
            case Right(:final value):
              ref
                  .read(authSessionProvider.notifier)
                  .applyUser(value.toSessionSnapshot(), entity: value);
              state = state.copyWith(isSubmitting: false, successMessage: '');
              return WechatIdentityLinkResult.completed;
          }
        }
        // Desktop supported but failed (browser or state mismatch)
        state = state.copyWith(isSubmitting: false);
        return WechatIdentityLinkResult.unsupported;
      } catch (error) {
        ref
            .read(talkerProvider)
            .error(
              'AuthAccountNotifier.startWechatIdentityLink.desktop: failed: $error',
            );
        return _failWithResult(error);
      }
    }

    // 3. Web fallback
    if (webCallbackUri == null || webCallbackUri.trim().isEmpty) {
      state = state.copyWith(isSubmitting: false);
      return WechatIdentityLinkResult.unsupported;
    }

    try {
      final authorize = await wechat.createWebAuthorizeUrl(
        callbackUri: webCallbackUri,
        forIdentityLink: true,
      );
      final opened = await ref
          .read(externalUrlLauncherProvider)
          .open(Uri.parse(authorize.authorizeUrl));
      state = state.copyWith(isSubmitting: false);
      return opened
          ? WechatIdentityLinkResult.opened
          : WechatIdentityLinkResult.unsupported;
    } catch (error) {
      ref
          .read(talkerProvider)
          .error(
            'AuthAccountNotifier.startWechatIdentityLink.web: failed: $error',
          );
      return _failWithResult(error);
    }
  }

  Future<bool> completeWechatWebIdentityLink({
    required String code,
    required String state,
  }) async {
    return _run(
      ref
          .read(authRepositoryProvider)
          .linkWechatWebIdentity(code: code, state: state),
      (user) => ref
          .read(authSessionProvider.notifier)
          .applyUser(user.toSessionSnapshot(), entity: user),
    );
  }

  /// Runs a [TaskEither] from the repository and applies [onSuccess]
  /// to the Right value. Left maps directly to error state via [_fail] —
  /// no throw needed.
  Future<bool> _run<T>(
    TaskEither<LucentFailure, T> task,
    FutureOr<void> Function(T value) onSuccess,
  ) async {
    state = state.copyWith(
      isSubmitting: true,
      error: null,
      successMessage: null,
    );
    final result = await task.run();
    if (result is Left<LucentFailure, T>) {
      return _fail(result.value);
    }
    final right = result as Right<LucentFailure, T>;
    await onSuccess(right.value);
    state = state.copyWith(isSubmitting: false, successMessage: '');
    return true;
  }

  bool _fail(Object error) {
    ref
        .read(talkerProvider)
        .error('AuthAccountNotifier: action failed: $error');
    final apiError = LucentErrorMapper.fromObject(error);
    state = state.copyWith(
      isSubmitting: false,
      isSendingCode: false,
      error: apiError,
      successMessage: null,
    );
    return false;
  }

  WechatIdentityLinkResult? _failWithResult(Object error) {
    _fail(error);
    return null;
  }
}

final authAccountProvider =
    NotifierProvider<AuthAccountNotifier, AuthAccountState>(
      AuthAccountNotifier.new,
    );
