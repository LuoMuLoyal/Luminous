import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/assistant/data/datasources/assistant.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Adapter that returns a JSON response with configurable body.
class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter() : statusCode = 200, responseBody = null;

  Object? responseBody;
  int statusCode;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = jsonEncode(responseBody);

    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  group('AssistantRemoteDataSource — non-stream methods', () {
    late _JsonAdapter adapter;
    late Dio dio;
    late lucent.AssistantApi api;

    setUp(() {
      adapter = _JsonAdapter();
      dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
      dio.httpClientAdapter = adapter;
      api = lucent.AssistantApi(dio);
    });

    test('getCapabilities returns data', () async {
      adapter.responseBody = {
        'phase': 'foundation',
        'assistantEnabled': true,
        'assistantMemoryEnabled': true,
        'memoryAvailable': false,
        'memoryUnavailableReason': null,
        'deploymentNotices': [],
        'assistantContext': {
          'healthProfile': true,
          'records': true,
          'sleepRecords': false,
          'currentMedicines': true,
        },
        'chatModelConfigured': true,
        'interactiveChatReady': true,
        'model': null,
        'inputModalities': <String>[],
        'langGraphReady': true,
        'streamingSupported': true,
        'streamingTransport': 'sse',
        'markdownRenderingRecommended': true,
        'ragEnabled': false,
        'tools': [],
        'externalServers': [],
        'skills': [],
        'updatedAt': '2026-07-11T08:00:00.000Z',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.getCapabilities();

      expect(
        result.phase,
        lucent.AssistantCapabilitiesResponsePhaseEnum.foundation,
      );
      expect(result.assistantEnabled, isTrue);
      expect(result.assistantMemoryEnabled, isTrue);
      expect(result.memoryAvailable, isFalse);
      expect(result.memoryUnavailableReason, isNull);
      expect(result.deploymentNotices, isEmpty);
    });

    test('getLatestConversation returns data', () async {
      adapter.responseBody = {
        'id': 'conv-1',
        'title': 'Test Conversation',
        'status': 'active',
        'messages': [],
        'lastMessageAt': '2026-07-11T09:00:00.000Z',
        'createdAt': '2026-07-11T08:00:00.000Z',
        'updatedAt': '2026-07-11T09:00:00.000Z',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.getLatestConversation();

      expect(result, isNotNull);
      expect(result!.id, 'conv-1');
    });

    test(
      'getLatestConversation returns null when no conversation exists',
      () async {
        // The backend answers 200 with a `null` body when the user has no
        // persisted conversation; that is a valid resource state, not an
        // empty-response failure.
        adapter.responseBody = null;

        final ds = AssistantRemoteDataSource(api: api, dio: dio);
        final result = await ds.getLatestConversation();

        expect(result, isNull);
      },
    );

    test('listRecentConversations returns list', () async {
      adapter.responseBody = [
        {
          'id': 'conv-1',
          'title': 'Conv 1',
          'status': 'active',
          'lastMessageAt': '2026-07-11T09:00:00.000Z',
          'createdAt': '2026-07-11T08:00:00.000Z',
          'updatedAt': '2026-07-11T09:00:00.000Z',
        },
        {
          'id': 'conv-2',
          'title': 'Conv 2',
          'status': 'active',
          'lastMessageAt': '2026-07-11T10:00:00.000Z',
          'createdAt': '2026-07-11T10:00:00.000Z',
          'updatedAt': '2026-07-11T11:00:00.000Z',
        },
      ];

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.listRecentConversations();

      expect(result.length, 2);
      expect(result[0].id, 'conv-1');
      expect(result[1].id, 'conv-2');
    });

    test('openConversation passes conversationId', () async {
      adapter.responseBody = {
        'id': 'conv-1',
        'title': 'Test',
        'status': 'active',
        'messages': [],
        'lastMessageAt': '2026-07-11T09:00:00.000Z',
        'createdAt': '2026-07-11T08:00:00.000Z',
        'updatedAt': '2026-07-11T09:00:00.000Z',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.openConversation('conv-1');

      expect(result.id, 'conv-1');
    });

    test('clearLatestConversation returns cleared flag', () async {
      adapter.responseBody = {
        'cleared': true,
        'archivedConversationId': 'conv-archived-1',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.clearLatestConversation();

      expect(result, isTrue);
    });

    test('renameConversation returns the updated conversation', () async {
      adapter.responseBody = {
        'id': 'conv-1',
        'title': '新标题',
        'status': 'active',
        'messages': [
          {
            'role': 'user',
            'content': 'hello',
            'usedTools': <String>[],
            'generatedBy': null,
            'attachmentIds': <String>[],
            'attachments': <Object>[],
            'createdAt': '2026-07-01T10:00:00Z',
          },
        ],
        'lastMessageAt': '2026-07-01T10:00:00Z',
        'createdAt': '2026-07-01T09:00:00Z',
        'updatedAt': '2026-07-01T10:00:00Z',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      final result = await ds.renameConversation(
        conversationId: 'conv-1',
        title: '新标题',
      );

      expect(result.id, 'conv-1');
      expect(result.title, '新标题');
    });

    test('deleteConversation resolves without payload requirements', () async {
      adapter.responseBody = {
        'id': 'conv-1',
        'title': '旧标题',
        'status': 'deleted',
        'messages': <Object?>[],
        'lastMessageAt': null,
        'createdAt': '2026-07-01T09:00:00Z',
        'updatedAt': '2026-07-01T10:00:00Z',
      };

      final ds = AssistantRemoteDataSource(api: api, dio: dio);
      await expectLater(ds.deleteConversation('conv-1'), completes);
    });

    test(
      'empty success body is a LucentFailure.network(emptyResponse)',
      () async {
        adapter.responseBody = null;

        final ds = AssistantRemoteDataSource(api: api, dio: dio);
        await expectLater(
          ds.getCapabilities(),
          throwsA(
            isA<LucentFailure>()
                .having(
                  (failure) => failure.networkErrorCode,
                  'networkErrorCode',
                  NetworkErrorCode.emptyResponse,
                )
                .having(
                  (failure) => failure.kind,
                  'kind',
                  LucentFailureKind.network,
                ),
          ),
        );
      },
    );
  });
}
