import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_local_runtime.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_management.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_proposals.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_regenerate.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_sending.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_streams.dart';
import 'package:luminous/features/assistant/presentation/providers/data_access.dart';
import 'package:luminous/features/assistant/presentation/providers/state/assistant_state.dart';

export 'package:luminous/features/assistant/presentation/providers/state/assistant_state.dart';

mixin CapabilitiesLoader on Notifier<AssistantState> {
  Future<void> loadCapabilities() async {
    final session = ref.read(authSessionProvider);
    if (!session.canAccessProtectedData) {
      state = state.copyWith(
        isLoadingCapabilities: false,
        capabilities: null,
        capabilityError: null,
        conversationId: null,
        recentConversations: const <AssistantConversationSummary>[],
        messages: const <AssistantMessage>[],
        streamingDraft: '',
        conversationError: null,
        recentConversationError: null,
      );
      return;
    }

    state = state.copyWith(isLoadingCapabilities: true, capabilityError: null);

    final result = await ref
        .read(assistantRepositoryProvider)
        .getCapabilities()
        .run();
    switch (result) {
      case Left(:final value):
        ref
            .read(talkerProvider)
            .error('AssistantController.loadCapabilities: failed: $value');
        state = state.copyWith(
          isLoadingCapabilities: false,
          capabilityError: value.message,
        );
      case Right(:final value):
        state = state.copyWith(
          isLoadingCapabilities: false,
          capabilities: value,
          capabilityError: null,
        );
    }
  }
}

class AssistantController extends Notifier<AssistantState>
    with
        CapabilitiesLoader,
        ConversationStreams,
        LocalRuntimeReply,
        MessageSending,
        MessageRegeneration,
        ConversationManagement,
        ProposalHandling {
  @override
  AssistantState build() {
    final session = ref.watch(authSessionProvider);
    if (!session.canAccessProtectedData) {
      return const AssistantState();
    }

    unawaited(Future<void>.microtask(_bootstrap));
    return const AssistantState(
      isLoadingCapabilities: true,
      isLoadingConversation: true,
      isLoadingRecentConversations: true,
    );
  }

  Future<void> _bootstrap() async {
    await Future.wait<void>([
      loadCapabilities(),
      loadLatestConversation(),
      loadRecentConversations(),
    ]);
  }
}

final assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantState>(
      AssistantController.new,
    );
