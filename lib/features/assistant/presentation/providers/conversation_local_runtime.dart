import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:llama_native/llama_native.dart';
import 'package:luminous/app/composition/settings/local_model_assistant.dart';
import 'package:luminous/core/config/feature_flags.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/settings/data/local_model/assistant.dart';

/// Optional on-device assistant turn.
///
/// When the `onDeviceRuntime` flag is on and a local model is loaded (or the
/// selected downloaded model can be loaded), the turn runs through
/// [LocalAssistant] instead of the Lucent SSE backend. Any load/inference
/// failure falls back to the remote path without surfacing a failed turn.
mixin LocalRuntimeReply on Notifier<AssistantState> {
  Future<bool> tryLocalReply(List<AssistantMessage> messages) async {
    final flags = ref.read(featureFlagsControllerProvider).asData?.value;
    if (flags == null || !flags.onDeviceRuntime) return false;

    final assistant = await _resolveReadyAssistant();
    if (assistant == null) return false;

    final chat = messages
        .where((message) => message.content.trim().isNotEmpty)
        .map(
          (message) => message.role == AssistantMessageRole.user
              ? ChatMessage.user(message.content)
              : ChatMessage.assistant(message.content),
        )
        .toList(growable: false);
    if (chat.isEmpty) return false;

    try {
      final prompt = await assistant.buildPrompt(chat);
      if (prompt == null) return false;
      final buffer = StringBuffer();
      await for (final piece in assistant.generate(prompt)) {
        buffer.write(piece);
        state = state.copyWith(streamingDraft: buffer.toString());
      }
      final content = buffer.toString().trim();
      if (content.isEmpty) {
        state = state.copyWith(streamingDraft: '');
        return false;
      }
      final model = assistant.loadedModel;
      state = state.copyWith(
        isSending: false,
        streamingDraft: '',
        sendError: null,
        sendErrorType: null,
        lastFailedInput: null,
        messages: <AssistantMessage>[
          ...state.messages,
          AssistantMessage(
            role: AssistantMessageRole.assistant,
            content: content,
            createdAt: clock.now(),
            generatedBy: model == null
                ? null
                : AssistantGeneratedBy(
                    providerName: 'local',
                    modelId: model.id,
                    modelName: model.name,
                    reasoningEffort: null,
                  ),
          ),
        ],
      );
      return true;
    } catch (error) {
      ref
          .read(talkerProvider)
          .warning(
            'AssistantController.localRuntime failed, falling back to Lucent: $error',
          );
      state = state.copyWith(streamingDraft: '');
      return false;
    }
  }

  Future<LocalAssistant?> _resolveReadyAssistant() async {
    final assistant = ref.read(localAssistantProvider);
    if (assistant.isReady) return assistant;

    final source = ref.read(localModelSelectionProvider);
    if (source == null) return null;
    try {
      final model = await ref.read(modelSourceResolverProvider).resolve(source);
      if (!assistant.isDownloaded(model)) return null;
      await assistant.load(model);
      return assistant;
    } catch (error) {
      ref
          .read(talkerProvider)
          .warning(
            'AssistantController.localRuntime could not load model: $error',
          );
      return null;
    }
  }
}
