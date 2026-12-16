import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/features/assistant/data/repositories/lucent.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_sending.dart';

import '../auth/test_helpers.dart';
import '../helpers/kv_test_store.dart';
import 'controller_test_helpers.dart';

final _bytes = Uint8List.fromList(<int>[137, 80, 78, 71, 1, 2, 3, 4]);

ProviderContainer _container({
  required FakeAssistantRepository repo,
  required FakeAssistantAttachmentsRepository attachments,
}) {
  final container = ProviderContainer(
    overrides: [
      authSessionProvider.overrideWith(() => SignedInAuthSessionNotifier()),
      assistantRepositoryProvider.overrideWithValue(repo),
      assistantAttachmentsRepositoryProvider.overrideWithValue(attachments),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('AssistantController image attachments', () {
    test(
      'uploads an image, sends it without caption, clears the draft',
      () async {
        KvTestStore.install();
        final repo = FakeAssistantRepository(
          inputModalities: const <String>['text', 'image'],
          streamOverride: Stream.fromIterable(<AssistantGenerationEvent>[
            AssistantGenerationResultEvent(
              conversationId: 'c1',
              message: AssistantMessage(
                role: AssistantMessageRole.assistant,
                content: 'seen',
                createdAt: DateTime(2026, 12, 16),
              ),
            ),
          ]),
        );
        final attachments = FakeAssistantAttachmentsRepository();
        final container = _container(repo: repo, attachments: attachments);
        final controller = container.read(assistantControllerProvider.notifier);
        await controller.loadCapabilities();
        await Future<void>.delayed(Duration.zero);

        final rejection = await controller.addPendingImage(
          bytes: _bytes,
          contentType: 'image/png',
        );
        expect(rejection, isNull);
        var state = container.read(assistantControllerProvider);
        expect(state.pendingImages, hasLength(1));
        expect(state.pendingImages.single.isReady, isTrue);
        expect(attachments.uploadCalls, 1);

        await controller.sendMessage('');
        state = container.read(assistantControllerProvider);
        expect(state.pendingImages, isEmpty);
        final sentUser = repo.lastStreamMessages!.lastWhere(
          (message) => message.role == AssistantMessageRole.user,
        );
        expect(sentUser.content, isEmpty);
        expect(sentUser.attachmentIds, <String>['att-1']);
        expect(sentUser.attachments.single.url, contains('att-1'));
      },
    );

    test('failed upload stays retryable and blocks sending', () async {
      KvTestStore.install();
      final repo = FakeAssistantRepository(
        inputModalities: const <String>['text', 'image'],
      );
      final attachments = FakeAssistantAttachmentsRepository(failNext: true);
      final container = _container(repo: repo, attachments: attachments);
      final controller = container.read(assistantControllerProvider.notifier);
      await controller.loadCapabilities();
      await Future<void>.delayed(Duration.zero);

      await controller.addPendingImage(bytes: _bytes, contentType: 'image/png');
      var state = container.read(assistantControllerProvider);
      expect(
        state.pendingImages.single.status,
        AssistantPendingImageStatus.failed,
      );

      await controller.sendMessage('hello');
      expect(repo.streamMessagesCallCount, 0);

      final id = state.pendingImages.single.localId;
      await controller.retryPendingImage(id);
      state = container.read(assistantControllerProvider);
      expect(state.pendingImages.single.isReady, isTrue);

      controller.removePendingImage(id);
      state = container.read(assistantControllerProvider);
      expect(state.pendingImages, isEmpty);
    });

    test(
      'rejects images when the model is text-only or limits are hit',
      () async {
        KvTestStore.install();
        final repo = FakeAssistantRepository();
        final attachments = FakeAssistantAttachmentsRepository();
        final container = _container(repo: repo, attachments: attachments);
        final controller = container.read(assistantControllerProvider.notifier);
        await controller.loadCapabilities();
        await Future<void>.delayed(Duration.zero);

        expect(
          await controller.addPendingImage(
            bytes: _bytes,
            contentType: 'image/png',
          ),
          AssistantImageAddFailure.unsupportedModel,
        );
        expect(attachments.uploadCalls, 0);
      },
    );

    test('enforces the per-message image count limit', () async {
      KvTestStore.install();
      final repo = FakeAssistantRepository(
        inputModalities: const <String>['text', 'image'],
      );
      final attachments = FakeAssistantAttachmentsRepository();
      final container = _container(repo: repo, attachments: attachments);
      final controller = container.read(assistantControllerProvider.notifier);
      await controller.loadCapabilities();
      await Future<void>.delayed(Duration.zero);

      for (var i = 0; i < assistantMaxImagesPerMessage; i++) {
        expect(
          await controller.addPendingImage(
            bytes: _bytes,
            contentType: 'image/png',
          ),
          isNull,
        );
      }
      expect(
        await controller.addPendingImage(
          bytes: _bytes,
          contentType: 'image/png',
        ),
        AssistantImageAddFailure.tooMany,
      );
    });
  });
}
