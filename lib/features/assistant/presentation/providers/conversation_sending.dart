import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_local_runtime.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_streams.dart';
import 'package:luminous/features/assistant/presentation/providers/data_access.dart';
import 'package:luminous/features/assistant/presentation/providers/state/assistant_state.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Private-attachment limits mirrored from the backend contract. The server
/// re-validates; these keep the composer from staging an obviously invalid
/// batch.
const int assistantMaxImagesPerMessage = 4;
const int assistantMaxImageTotalBytes = 20 * 1024 * 1024;
const int assistantMaxImageBytes = 10 * 1024 * 1024;

const Set<String> assistantAllowedImageTypes = <String>{
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
};

mixin MessageSending
    on Notifier<AssistantState>, ConversationStreams, LocalRuntimeReply {
  Future<void> sendMessage(String input) async {
    await sendMessageInternal(input.trim(), appendUserMessage: true);
  }

  /// Stages a picked image and uploads it as a private attachment. Returns a
  /// rejection reason when the image cannot be added; upload failures stay in
  /// [AssistantState.pendingImages] as retryable failed items.
  Future<AssistantImageAddFailure?> addPendingImage({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final capabilities = state.capabilities;
    if (capabilities == null || !capabilities.supportsImages) {
      return AssistantImageAddFailure.unsupportedModel;
    }
    if (state.pendingImages.length >= assistantMaxImagesPerMessage) {
      return AssistantImageAddFailure.tooMany;
    }
    final currentTotal = state.pendingImages.fold<int>(
      0,
      (sum, image) => sum + image.sizeBytes,
    );
    if (currentTotal + bytes.length > assistantMaxImageTotalBytes ||
        bytes.length > assistantMaxImageBytes) {
      return AssistantImageAddFailure.tooLarge;
    }

    var uploadBytes = bytes;
    var uploadType = contentType;
    if (contentType != 'image/gif' && bytes.length > 2 * 1024 * 1024) {
      uploadBytes = await ref
          .read(imageCompressionProvider)
          .compressForUpload(bytes);
      uploadType = 'image/jpeg';
    }

    final localId =
        'img-${clock.now().microsecondsSinceEpoch}-${state.pendingImages.length}';
    final pending = AssistantPendingImage(
      localId: localId,
      bytes: uploadBytes,
      contentType: uploadType,
      status: AssistantPendingImageStatus.uploading,
    );
    state = state.copyWith(
      pendingImages: <AssistantPendingImage>[...state.pendingImages, pending],
    );
    await _uploadPendingImage(localId);
    return null;
  }

  Future<void> retryPendingImage(String localId) async {
    final target = state.pendingImages
        .where((image) => image.localId == localId)
        .firstOrNull;
    if (target == null ||
        target.status == AssistantPendingImageStatus.uploading) {
      return;
    }
    _replacePending(
      localId,
      target.copyWith(status: AssistantPendingImageStatus.uploading),
    );
    await _uploadPendingImage(localId);
  }

  void removePendingImage(String localId) {
    state = state.copyWith(
      pendingImages: state.pendingImages
          .where((image) => image.localId != localId)
          .toList(growable: false),
    );
  }

  void _replacePending(String localId, AssistantPendingImage next) {
    state = state.copyWith(
      pendingImages: state.pendingImages
          .map((image) => image.localId == localId ? next : image)
          .toList(growable: false),
    );
  }

  Future<void> _uploadPendingImage(String localId) async {
    final target = state.pendingImages
        .where((image) => image.localId == localId)
        .firstOrNull;
    if (target == null) return;
    final result = await ref
        .read(assistantAttachmentsRepositoryProvider)
        .uploadImageAttachment(
          bytes: target.bytes,
          contentType: target.contentType,
        )
        .run();
    if (!state.pendingImages.any((image) => image.localId == localId)) {
      return;
    }
    switch (result) {
      case Left(:final value):
        ref
            .read(talkerProvider)
            .warning(
              'AssistantController.uploadPendingImage failed: ${value.code}',
            );
        _replacePending(
          localId,
          target.copyWith(status: AssistantPendingImageStatus.failed),
        );
      case Right(:final value):
        _replacePending(
          localId,
          target.copyWith(
            status: AssistantPendingImageStatus.ready,
            attachmentId: value.id,
            url: value.url,
          ),
        );
    }
  }

  Future<void> sendMessageInternal(
    String trimmed, {
    required bool appendUserMessage,
  }) async {
    final capabilities = state.capabilities;
    if (capabilities == null || !capabilities.canSendMessages) {
      return;
    }
    final pending = state.pendingImages;
    final hasUploading = pending.any(
      (image) => image.status == AssistantPendingImageStatus.uploading,
    );
    final hasFailed = pending.any(
      (image) => image.status == AssistantPendingImageStatus.failed,
    );
    final readyImages = pending
        .where((image) => image.isReady)
        .toList(growable: false);
    final lastUserHasPendingRetry =
        !appendUserMessage &&
        state.messages.isNotEmpty &&
        state.messages.last.role == AssistantMessageRole.user &&
        state.messages.last.attachmentIds.isNotEmpty;
    if (state.isSending ||
        state.isLoadingConversation ||
        hasUploading ||
        hasFailed) {
      return;
    }
    if (readyImages.isNotEmpty && !capabilities.supportsImages) {
      return;
    }
    if (trimmed.isEmpty && readyImages.isEmpty && !lastUserHasPendingRetry) {
      return;
    }

    final attachmentViews = readyImages
        .map((image) => image.toAttachmentView())
        .whereType<AssistantAttachmentView>()
        .toList(growable: false);
    final attachmentIds = readyImages
        .map((image) => image.attachmentId)
        .whereType<String>()
        .toList(growable: false);

    final nextMessages = appendUserMessage
        ? <AssistantMessage>[
            ...state.messages,
            AssistantMessage(
              role: AssistantMessageRole.user,
              content: trimmed,
              createdAt: clock.now(),
              attachmentIds: attachmentIds,
              attachments: attachmentViews,
            ),
          ]
        : List<AssistantMessage>.of(state.messages);

    state = state.copyWith(
      messages: nextMessages,
      pendingImages: const <AssistantPendingImage>[],
      isSending: true,
      sendError: null,
      sendErrorType: null,
      lastFailedInput: null,
      streamingDraft: '',
    );

    try {
      if (readyImages.isEmpty && await tryLocalReply(nextMessages)) {
        return;
      }
      await for (final event
          in ref
              .read(assistantRepositoryProvider)
              .streamMessages(
                nextMessages,
                conversationId: state.conversationId,
              )) {
        switch (event) {
          case AssistantGenerationChunkEvent():
            state = state.copyWith(
              streamingDraft: '${state.streamingDraft}${event.content}',
            );
          case AssistantGenerationResultEvent():
            state = state.copyWith(
              isSending: false,
              streamingDraft: '',
              conversationId: event.conversationId.isEmpty
                  ? state.conversationId
                  : event.conversationId,
              messages: <AssistantMessage>[...state.messages, event.message],
            );
            await loadRecentConversations();
            return;
        }
      }

      state = state.copyWith(
        isSending: false,
        sendError: null,
        sendErrorType: AssistantSendErrorType.emptyResult,
        lastFailedInput: trimmed,
      );
    } catch (error) {
      ref
          .read(talkerProvider)
          .error('AssistantController.sendMessageInternal: failed: $error');
      final message = LucentErrorMapper.fromObject(error).message;
      final errorType = classifySendError(error);
      // F-3 断流补偿:当流因网络中断提前结束且已有残句时,把残句保留为
      // 一条失败的助手消息(内容可复制),错误条仍显示,用户可点击「继续生成」
      // 复用 lastFailedInput 重新发起。
      final draft = state.streamingDraft;
      final preserveDraft =
          errorType == AssistantSendErrorType.streamInterrupted &&
          draft.isNotEmpty;
      state = state.copyWith(
        isSending: false,
        sendError: message,
        sendErrorType: errorType,
        lastFailedInput: trimmed,
        streamingDraft: '',
        messages: preserveDraft
            ? <AssistantMessage>[
                ...state.messages,
                AssistantMessage(
                  role: AssistantMessageRole.assistant,
                  content: draft,
                  createdAt: clock.now(),
                ),
              ]
            : state.messages,
      );
    }
  }

  AssistantSendErrorType classifySendError(Object error) {
    if (error is LucentFailure) {
      // 网络层中断(连接断开/超时/取消)视为流中断,触发 F-3 残句保留。
      if (error.isNetworkConnectivityError ||
          error.networkErrorCode == NetworkErrorCode.cancelled) {
        return AssistantSendErrorType.streamInterrupted;
      }
      // 服务端把上游模型故障单列为 dependency(见 Lucent stream-orchestrator
      // 的 classifyProviderFailure):retryable 为 false 表示模型直接拒绝该请求,
      // 重试没有意义,不应再渲染「继续生成」;否则是暂时性故障,可提示重试。
      if (_dependencyCodes.contains(error.code)) {
        return error.retryable == false
            ? AssistantSendErrorType.modelRejected
            : AssistantSendErrorType.dependency;
      }
      return AssistantSendErrorType.server;
    }
    if (error is DioException) {
      // 运行时链上网络失败经 ErrorInterceptor 携带 LucentFailure 重新抛出。
      final embedded = error.error;
      if (embedded is LucentFailure) {
        return classifySendError(embedded);
      }
      return AssistantSendErrorType.unknown;
    }
    if (error is StateError || error is FormatException) {
      return AssistantSendErrorType.streamInterrupted;
    }
    return AssistantSendErrorType.unknown;
  }

  /// Problem Details codes that indicate the upstream model, not our server,
  /// failed. Emitted by the backend's provider-failure classifier.
  static const _dependencyCodes = {
    'DEPENDENCY_UNAVAILABLE',
    'DEPENDENCY_BAD_GATEWAY',
    'DEPENDENCY_TIMEOUT',
  };

  bool hasPendingUserMessage(String input) {
    if (state.messages.isEmpty) {
      return false;
    }
    final last = state.messages.last;
    return last.role == AssistantMessageRole.user && last.content == input;
  }
}
