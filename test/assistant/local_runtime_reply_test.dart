import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llama_native/llama_native.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/settings/local_model_assistant.dart';
import 'package:luminous/core/config/feature_flags.dart';
import 'package:luminous/features/assistant/data/repositories/lucent.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/settings/data/local_model/assistant.dart';
import 'package:luminous/features/settings/data/local_model/resolver.dart';
import 'package:luminous/features/settings/data/local_model/store.dart';
import 'package:luminous/features/settings/domain/local_model/catalog.dart';

import '../auth/test_helpers.dart';
import '../helpers/kv_test_store.dart';
import 'controller_test_helpers.dart';

const _model = LocalModel(
  id: 'local/test.gguf',
  name: 'Test Local',
  fileName: 'test.gguf',
  downloadUrl: 'https://example.invalid/test.gguf',
  sha256: '0000000000000000000000000000000000000000000000000000000000000000',
  sizeBytes: 4,
  contextLength: 4096,
  minDeviceMemoryGb: 4,
  note: '',
);

class _FakeBridge implements LlamaBridge {
  static const _pieces = ['local ', 'reply'];

  @override
  Future<Object> loadSession({
    required String modelPath,
    required EngineOptions options,
  }) async => Object();

  @override
  Future<ModelInfo> sessionInfo(Object session) async => const ModelInfo(
    architecture: 'llama',
    name: 'Test Local',
    trainedContextLength: 4096,
    embeddingSize: 16,
    layerCount: 1,
    hasChatTemplate: true,
  );

  @override
  Future<String?> formatChatPrompt({
    required Object session,
    required List<ChatMessage> messages,
  }) async => 'prompt';

  @override
  Stream<TokenEvent> generate({
    required Object session,
    required String prompt,
    required GenerationOptions options,
  }) => Stream<TokenEvent>.fromIterable(_pieces.map(TokenEvent.piece));

  @override
  Future<String> jsonSchemaToGrammar(String schemaJson) async =>
      'root ::= "{}"';

  @override
  Future<void> releaseSession(Object session) async {}
}

class _BrokenEngineBridge extends _FakeBridge {
  @override
  Stream<TokenEvent> generate({
    required Object session,
    required String prompt,
    required GenerationOptions options,
  }) => Stream<TokenEvent>.error(
    const LlamaFailure(kind: LlamaFailureKind.decodeFailed, message: 'boom'),
  );
}

Future<LocalAssistant> _readyAssistant(LlamaBridge bridge) async {
  final dir = await Directory.systemTemp.createTemp('luminous-local-test');
  addTearDown(() => dir.delete(recursive: true));
  final store = ModelStore.forTesting(
    (url, path, {onReceiveProgress}) async {},
    dir,
    digestOf: (file) async => _model.sha256,
  );
  final path = store.pathOf(_model);
  await Directory(File(path).parent.path).create(recursive: true);
  await File(path).writeAsBytes(const [1, 2, 3, 4]);
  final assistant = LocalAssistant(
    store: store,
    resolver: _StaticResolver(),
    bridge: bridge,
  );
  await assistant.load(_model);
  return assistant;
}

class _StaticResolver implements ModelSourceResolver {
  @override
  Future<LocalModel> resolve(ModelSource source) async => _model;
}

ProviderContainer _container({
  required FakeAssistantRepository repository,
  required LocalAssistant localAssistant,
}) {
  final container = ProviderContainer(
    overrides: [
      authSessionProvider.overrideWith(() => SignedInAuthSessionNotifier()),
      assistantRepositoryProvider.overrideWithValue(repository),
      localAssistantProvider.overrideWithValue(localAssistant),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('uses local assistant when onDeviceRuntime is enabled', () async {
    KvTestStore.install(
      seed: const <String, Object>{'featureFlags.onDeviceRuntime': true},
    );
    final repo = FakeAssistantRepository(
      streamOverride: Stream<AssistantGenerationEvent>.fromIterable([
        AssistantGenerationResultEvent(
          conversationId: 'remote',
          message: buildAssistantMessage(content: 'remote reply'),
        ),
      ]),
    );
    final local = await _readyAssistant(_FakeBridge());
    final container = _container(repository: repo, localAssistant: local);

    await container.read(featureFlagsControllerProvider.future);
    final controller = container.read(assistantControllerProvider.notifier);
    await controller.loadCapabilities();
    await controller.loadLatestConversation();
    await controller.sendMessage('hi');

    final state = container.read(assistantControllerProvider);
    expect(state.isSending, isFalse);
    expect(state.messages.last.content, 'local reply');
    expect(state.messages.last.generatedBy?.providerName, 'local');
    expect(state.messages.last.generatedBy?.modelName, 'Test Local');
    expect(repo.streamMessagesCallCount, 0);
  });

  test('falls back to Lucent backend when local generation fails', () async {
    KvTestStore.install(
      seed: const <String, Object>{'featureFlags.onDeviceRuntime': true},
    );
    final repo = FakeAssistantRepository(
      streamOverride: Stream<AssistantGenerationEvent>.fromIterable([
        AssistantGenerationResultEvent(
          conversationId: 'remote',
          message: buildAssistantMessage(content: 'remote reply'),
        ),
      ]),
    );
    final local = await _readyAssistant(_BrokenEngineBridge());
    final container = _container(repository: repo, localAssistant: local);

    await container.read(featureFlagsControllerProvider.future);
    final controller = container.read(assistantControllerProvider.notifier);
    await controller.loadCapabilities();
    await controller.loadLatestConversation();
    await controller.sendMessage('hi');

    final state = container.read(assistantControllerProvider);
    expect(state.isSending, isFalse);
    expect(state.messages.last.content, 'remote reply');
    expect(state.streamingDraft, isEmpty);
    expect(repo.streamMessagesCallCount, 1);
  });
}
