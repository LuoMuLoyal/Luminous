import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
// gen_ai 尚未迁移 material_ui：其 `InputOptions.decoration` 期望 framework
// `InputDecoration`，此处 import framework widgets 获取它；其余 UI 符号
// （Text/Expanded 等）来自未弃用的 framework widgets 层。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show InputDecoration;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gen_ai_chat_ui/flutter_gen_ai_chat_ui.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:luminous/app/composition/models/chat_model_selector.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/router/external_url_launcher.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/assistant/presentation/widgets/chat_adapter.dart';
import 'package:luminous/features/assistant/presentation/widgets/composer/assistant_image_controls.dart';
import 'package:luminous/features/assistant/presentation/widgets/sections/above_composer.dart';
import 'package:luminous/features/assistant/presentation/widgets/shared/engine_pill.dart';
import 'package:luminous/features/assistant/presentation/widgets/views/empty_conversation.dart';
import 'package:luminous/l10n/app_localizations.dart';

/// The assistant conversation surface, rendered by `flutter_gen_ai_chat_ui`.
///
/// It watches the assistant controller state, maps it through
/// [AssistantChatAdapter], and drives one owned [ChatMessagesController] so
/// gen_ai can show the streaming caret while the SSE reply arrives. The
/// surrounding page keeps owning the input and scroll controllers.
class AssistantChatSurface extends ConsumerStatefulWidget {
  const AssistantChatSurface({
    super.key,
    required this.capabilities,
    required this.inputController,
    required this.scrollController,
    required this.onSend,
    required this.onConfirmProposal,
    required this.onDismissProposal,
    this.onRegenerateProposal,
    this.onDecideToolApproval,
    this.onRegenerate,
    this.onResend,
    this.onRetry,
    required this.onStarterPrompt,
    required this.showMemoryHint,
    required this.showDisclaimerExpanded,
  });

  final AssistantCapabilities capabilities;
  final TextEditingController inputController;
  final ScrollController scrollController;
  final Future<void> Function(String text) onSend;
  final Future<void> Function({
    required String messageId,
    required String proposalId,
  })
  onConfirmProposal;
  final void Function({required String messageId, required String proposalId})
  onDismissProposal;
  final void Function({required String messageId, required String proposalId})?
  onRegenerateProposal;
  final Future<void> Function({
    required String messageId,
    required String approvalId,
    required AssistantToolApprovalDecision decision,
  })?
  onDecideToolApproval;

  /// Regenerates the last assistant message (F-5b).
  final VoidCallback? onRegenerate;

  /// Re-sends an existing user message (「重新发送」).
  final void Function(String content)? onResend;
  final VoidCallback? onRetry;

  final ValueChanged<String> onStarterPrompt;
  final bool showMemoryHint;
  final bool showDisclaimerExpanded;

  @override
  ConsumerState<AssistantChatSurface> createState() =>
      _AssistantChatSurfaceState();
}

class _AssistantChatSurfaceState extends ConsumerState<AssistantChatSurface> {
  late final ChatMessagesController _chat;
  DateTime? _streamingStartedAt;

  /// Whether the engine options are showing above the composer.
  ///
  /// Owned here (not by the pill) because the capsule and the options occupy
  /// two different slots of the composer, and both need the same flag.
  bool _engineExpanded = false;

  /// Whether the model / effort options are showing above the composer.
  bool _modelExpanded = false;

  /// Whether files are being dragged over the composer drop zone.
  bool _dragHovering = false;

  void _toggleModel() {
    setState(() {
      _modelExpanded = !_modelExpanded;
      if (_modelExpanded) _engineExpanded = false;
    });
  }

  void _toggleEngine() {
    setState(() {
      _engineExpanded = !_engineExpanded;
      if (_engineExpanded) _modelExpanded = false;
    });
  }

  Future<void> _pasteClipboardImage() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final picked = await ref.read(assistantClipboardImageReaderProvider)();
      if (picked == null || !mounted) return;
      await addAssistantImageBytes(
        context,
        ref,
        bytes: picked.bytes,
        contentType: picked.contentType,
      );
    } catch (error) {
      if (!mounted) return;
      await Toast.show(context, l10n.assistantImagePickFailedToast);
    }
  }

  Future<void> _handleDroppedFiles(List<DropItem> files) async {
    for (final file in files) {
      if (!mounted) return;
      try {
        await addAssistantImageFile(context, ref, file);
      } catch (error) {
        if (!mounted) return;
        await Toast.show(
          context,
          AppLocalizations.of(context)!.assistantImagePickFailedToast,
        );
      }
    }
  }

  Widget _wrapComposer(
    BuildContext context,
    Widget child, {
    required bool imageEnabled,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (!imageEnabled || event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        final isPaste =
            event.logicalKey == LogicalKeyboardKey.keyV &&
            (HardwareKeyboard.instance.isControlPressed ||
                HardwareKeyboard.instance.isMetaPressed);
        if (isPaste) unawaited(_pasteClipboardImage());
        return KeyEventResult.ignored;
      },
      child: DropTarget(
        enable: imageEnabled,
        onDragEntered: (_) {
          if (!_dragHovering) setState(() => _dragHovering = true);
        },
        onDragExited: (_) {
          if (_dragHovering) setState(() => _dragHovering = false);
        },
        onDragDone: (details) {
          if (_dragHovering) setState(() => _dragHovering = false);
          unawaited(_handleDroppedFiles(details.files));
        },
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            if (_dragHovering)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.theme.colors.background.withValues(
                        alpha: 0.82,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: SemanticColor.primary.solid(context),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            FLucideIcons.imagePlus,
                            size: 28,
                            color: SemanticColor.primary.solid(context),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            l10n.assistantImageDropHint,
                            style: context.theme.typography.body.sm,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _chat = ChatMessagesController();
    final state = ref.read(assistantControllerProvider);
    _syncStreaming(
      streaming: state.isSending && state.streamingDraft.isNotEmpty,
    );
  }

  @override
  void dispose() {
    _chat.dispose();
    super.dispose();
  }

  void _syncStreaming({required bool streaming}) {
    if (streaming) {
      _streamingStartedAt ??= DateTime.now();
      _chat.setStreamingMessage(assistantStreamingMessageId);
    } else {
      _streamingStartedAt = null;
      _chat.stopStreamingMessage(assistantStreamingMessageId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final capabilities = widget.capabilities;

    final messages = ref.watch(
      assistantControllerProvider.select((s) => s.messages),
    );
    final streamingDraft = ref.watch(
      assistantControllerProvider.select((s) => s.streamingDraft),
    );
    final isSending = ref.watch(
      assistantControllerProvider.select((s) => s.isSending),
    );
    final isOpeningConversation = ref.watch(
      assistantControllerProvider.select((s) => s.isOpeningConversation),
    );
    final conversationId = ref.watch(
      assistantControllerProvider.select((s) => s.conversationId),
    );
    final sendError = ref.watch(
      assistantControllerProvider.select((s) => s.sendError),
    );
    final sendErrorType = ref.watch(
      assistantControllerProvider.select((s) => s.sendErrorType),
    );
    final lastFailedInput = ref.watch(
      assistantControllerProvider.select((s) => s.lastFailedInput),
    );
    final pendingImages = ref.watch(
      assistantControllerProvider.select((s) => s.pendingImages),
    );
    final pendingBlocked = pendingImages.any(
      (image) =>
          image.status == AssistantPendingImageStatus.uploading ||
          image.status == AssistantPendingImageStatus.failed,
    );
    final readyImages = pendingImages.where((image) => image.isReady).length;
    final canSendImages =
        capabilities.canSendMessages &&
        capabilities.supportsImages &&
        readyImages > 0 &&
        !pendingBlocked;

    // Mirror the SSE lifecycle onto gen_ai's open-stream bookkeeping, which is
    // what drives the streaming caret and hides the turn's action row. The
    // listener runs outside build; the initial sync is done in [initState].
    ref.listen(
      assistantControllerProvider.select(
        (s) =>
            (isStreaming: s.isSending, hasDraft: s.streamingDraft.isNotEmpty),
      ),
      (previous, next) =>
          _syncStreaming(streaming: next.isStreaming && next.hasDraft),
    );

    // F-4 链接契约:气泡先弹确认对话框,确认后经统一外部链接打开工具跳转。
    final openLink = ref.read(externalUrlLauncherProvider).open;

    final pending = isSending && streamingDraft.isEmpty;

    if (!capabilities.canSendMessages &&
        messages.isEmpty &&
        streamingDraft.isEmpty &&
        !pending &&
        !isOpeningConversation) {
      return StateMessageView(
        title: l10n.assistantConversationDisabledTitle,
        description: _disabledDescription(l10n, capabilities),
        icon: SemanticIcons.statusPaused,
        tone: StateTone.warning,
      );
    }

    final adapter = AssistantChatAdapter(
      onConfirmProposal: widget.onConfirmProposal,
      onDismissProposal: widget.onDismissProposal,
      onRegenerateProposal: widget.onRegenerateProposal,
      onDecideToolApproval: widget.onDecideToolApproval,
      onRegenerate: widget.onRegenerate,
      onResend: widget.onResend,
      onOpenLink: openLink,
    );

    final mapped = adapter.mapMessages(
      conversationId: conversationId ?? 'unscoped',
      messages: messages,
      thinkingLabel: l10n.assistantThinkingLabel,
      streamingDraft: streamingDraft,
      streamingDraftCreatedAt: _streamingStartedAt,
      isSending: isSending,
      pending: pending,
    );
    if (isOpeningConversation) {
      mapped.insert(
        0,
        adapter.mapLoading(
          l10n.assistantOpeningConversationLabel,
          id: assistantOpeningMessageId,
        ),
      );
    }
    if (sendError != null) {
      mapped.insert(
        0,
        ChatMessage.widget(
          user: chatAssistantUser,
          builder: (context) => AssistantAboveComposer(
            isOpeningConversation: false,
            sendError: sendError,
            sendErrorType: sendErrorType,
            onRetry: lastFailedInput != null
                ? () => ref
                      .read(assistantControllerProvider.notifier)
                      .retryLastMessage()
                : widget.onRetry,
          ),
        ),
      );
    }

    final chat = AiChatWidget(
      key: const Key('assistant-chat-surface'),
      currentUser: chatCurrentUser,
      aiUser: chatAssistantUser,
      controller: _chat,
      messages: mapped,
      readOnly: !capabilities.canSendMessages,
      scrollController: widget.scrollController,
      onSendMessage: (message) {
        // A send is the end of this composer interaction: leaving the options
        // expanded would push the next reply off-screen for a control the user
        // has already stopped looking at.
        if (_engineExpanded || _modelExpanded) {
          setState(() {
            _engineExpanded = false;
            _modelExpanded = false;
          });
        }
        // While a reply is generating the controller ignores new sends; keep
        // the user's text so it is not silently dropped by gen_ai's composer
        // (which clears itself before calling back).
        if (isSending) {
          widget.inputController.value = TextEditingValue(
            text: message.text,
            selection: TextSelection.collapsed(offset: message.text.length),
          );
          return;
        }
        unawaited(widget.onSend(message.text));
      },
      inputOptions: InputOptions(
        textController: widget.inputController,
        decoration: InputDecoration(
          hintText: l10n.assistantComposerPlaceholder,
        ),
        maxLines: 5,
        sendButtonBuilder: (onSend) {
          return ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.inputController,
            builder: (context, value, child) {
              final hasText = value.text.trim().isNotEmpty;
              final enabled =
                  capabilities.canSendMessages &&
                  !pendingBlocked &&
                  (hasText || canSendImages);
              return FTooltip(
                tipBuilder: (context, controller) =>
                    Text(l10n.assistantSendAction),
                child: HitTarget(
                  child: KeyedSubtree(
                    key: ValueKey(
                      enabled
                          ? 'send-stop-button-enabled'
                          : 'send-stop-button-disabled',
                    ),
                    child: FButton(
                      key: const Key('assistant-send-button'),
                      variant: FButtonVariant.primary,
                      size: FButtonSizeVariant.sm,
                      semanticsLabel: l10n.assistantSendAction,
                      onPress: !enabled
                          ? null
                          : () {
                              if (hasText) {
                                onSend();
                                return;
                              }
                              if (_engineExpanded || _modelExpanded) {
                                setState(() {
                                  _engineExpanded = false;
                                  _modelExpanded = false;
                                });
                              }
                              if (isSending) return;
                              unawaited(widget.onSend(''));
                            },
                      child: Icon(
                        FLucideIcons.arrowUp,
                        size: 18,
                        color: enabled
                            ? SemanticColor.primary.foreground(context)
                            : SemanticColor.neutral.solid(context),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        // The engine options render *above* the field: `attachmentPreviewBuilder`
        // is the only slot the package places between the message list and the
        // text field, so the expanded choices read as part of the composer.
        attachmentPreviewBuilder: (context) => AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.bottomLeft,
          child: !_engineExpanded && !_modelExpanded && pendingImages.isEmpty
              ? const SizedBox(width: double.infinity)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AssistantPendingImagesPreview(),
                    if (_modelExpanded) const AssistantModelOptions(),
                    if (_engineExpanded) const AssistantEngineOptions(),
                  ],
                ),
        ),
        // The model selector and engine capsule live in the row below the
        // field, next to the send control. A Wrap lets them stack cleanly at
        // large text sizes / narrow widths instead of squeezing the send key.
        inputToolbarBuilder: (context) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: Spacing.xs,
            runSpacing: Spacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AssistantImagePickerActions(),
              AssistantModelSelectorPill(
                expanded: _modelExpanded,
                onToggle: _toggleModel,
              ),
              AssistantEnginePill(
                expanded: _engineExpanded,
                onToggle: _toggleEngine,
              ),
            ],
          ),
        ),
      ),
      messageOptions: MessageOptions(
        showUserName: false,
        aiNameIcon: const SizedBox.shrink(),
        showCopyButton: false,
        showTime: false,
        markdownStyleSheet: MarkdownStyle.assistantGenerated(
          context,
          background: context.theme.colors.secondary,
        ),
        onTapLink: (text, href, title) => adapter.handleLinkTap(context, href),
        bubbleBuilder: adapter.buildBubble,
      ),
      welcomeMessageConfig: WelcomeMessageConfig(
        centerVertically: true,
        builder: () => AssistantEmptyConversation(
          onStarterPrompt: widget.onStarterPrompt,
          showMemoryHint: widget.showMemoryHint,
          showDisclaimerExpanded: widget.showDisclaimerExpanded,
        ),
      ),
    );

    final imageEnabled =
        capabilities.canSendMessages && capabilities.supportsImages;
    if (capabilities.canSendMessages) {
      return _wrapComposer(context, chat, imageEnabled: imageEnabled);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _wrapComposer(context, chat, imageEnabled: imageEnabled),
        ),
        Padding(
          padding: const EdgeInsets.only(top: Spacing.md),
          child: Row(
            children: [
              Icon(
                SemanticIcons.statusPaused,
                size: 14,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  l10n.assistantInputDisabledHint,
                  style: context.theme.typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _disabledDescription(
    AppLocalizations l10n,
    AssistantCapabilities capabilities,
  ) {
    if (!capabilities.assistantEnabled) {
      return l10n.assistantConversationDisabledByUserHint;
    }
    if (!capabilities.chatModelConfigured) {
      if (capabilities.model?.unavailableReason != null) {
        return l10n.modelsChatUnavailableHint;
      }
      return l10n.assistantConversationModelMissing;
    }
    return l10n.assistantConversationNotReady;
  }
}
