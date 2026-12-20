import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/database/daos/extensions/health_extension_cache.dart';
import 'package:luminous/core/database/daos/sync/pending_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

class _MockPendingSyncDao extends Mock implements PendingSyncDao {}

class _MockHealthExtensionCacheDao extends Mock
    implements HealthExtensionCacheDao {}

class _FakeSyncWorker extends SyncWorker {
  _FakeSyncWorker({required super.pendingSyncDao})
    : super(dio: Dio(), talker: talker_pkg.Talker());

  bool flushCalled = false;

  @override
  Future<SyncFlushResult> flush() async {
    flushCalled = true;
    return const SyncFlushResult();
  }
}

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

PendingSyncEntry _entry({
  required String entityType,
  required String payload,
  String? entityId = 'plan-1',
}) {
  return PendingSyncEntry(
    id: 'pending-1',
    entityType: entityType,
    entityId: entityId,
    operation: 'update',
    payload: payload,
    createdAt: DateTime(2026, 12, 19),
    retryCount: 0,
    maxRetry: 5,
  );
}

DioException _connectionError({Object? data}) {
  return DioException(
    requestOptions: RequestOptions(
      method: 'POST',
      path: '/api/v1/plans',
      data: data,
    ),
    type: DioExceptionType.connectionError,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HealthExtensionSync.isRetryableFailure', () {
    test('treats connectivity failures and timeouts as retryable', () {
      for (final type in <DioExceptionType>[
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          HealthExtensionSync.isRetryableFailure(
            DioException(
              requestOptions: RequestOptions(path: '/api/v1/plans'),
              type: type,
            ),
          ),
          isTrue,
          reason: '$type should be queueable',
        );
      }
    });

    test('treats transient HTTP statuses as retryable', () {
      for (final status in <int>[408, 429, 500, 502, 503, 504]) {
        expect(
          HealthExtensionSync.isRetryableFailure(
            DioException(
              requestOptions: RequestOptions(path: '/api/v1/plans'),
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: RequestOptions(path: '/api/v1/plans'),
                statusCode: status,
              ),
            ),
          ),
          isTrue,
          reason: '$status should be queueable',
        );
      }
    });

    test('never queues semantic rejections or non-retryable hints', () {
      expect(
        HealthExtensionSync.isRetryableFailure(
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/plans'),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/api/v1/plans'),
              statusCode: 400,
            ),
          ),
        ),
        isFalse,
      );
      expect(
        HealthExtensionSync.isRetryableFailure(
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/plans'),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/api/v1/plans'),
              statusCode: 503,
            ),
            error: const LucentFailure(
              kind: LucentFailureKind.server,
              message: 'retry disabled',
              retryable: false,
            ),
          ),
        ),
        isFalse,
      );
    });
  });

  group('enqueueHealthExtensionWriteFailure', () {
    late _MockPendingSyncDao dao;
    late _FakeSyncWorker worker;

    setUp(() {
      dao = _MockPendingSyncDao();
      worker = _FakeSyncWorker(pendingSyncDao: dao);
    });

    void stubEnqueue() {
      when(
        () => dao.enqueue(
          entityType: any(named: 'entityType'),
          entityId: any(named: 'entityId'),
          operation: any(named: 'operation'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => 'pending-id');
    }

    test('serializes the request, enqueues and triggers a flush', () async {
      stubEnqueue();

      await enqueueHealthExtensionWriteFailure(
        pendingSyncDao: dao,
        syncWorker: worker,
        entityType: HealthExtensionSync.planEntityType,
        entityId: 'plan-1',
        operation: 'update',
        error: _connectionError(
          data: jsonEncode(<String, dynamic>{'title': '晚饭'}),
        ),
      );

      final payload =
          verify(
                () => dao.enqueue(
                  entityType: 'health_plan',
                  entityId: 'plan-1',
                  operation: 'update',
                  payload: captureAny(named: 'payload'),
                ),
              ).captured.single
              as String;
      expect(jsonDecode(payload), <String, dynamic>{
        'method': 'POST',
        'path': '/api/v1/plans',
        'body': <String, dynamic>{'title': '晚饭'},
      });
      expect(worker.flushCalled, isTrue);
    });

    test('does not enqueue non-retryable failures', () async {
      await enqueueHealthExtensionWriteFailure(
        pendingSyncDao: dao,
        syncWorker: worker,
        entityType: HealthExtensionSync.planEntityType,
        operation: 'create',
        error: DioException(
          requestOptions: RequestOptions(path: '/api/v1/plans'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/api/v1/plans'),
            statusCode: 422,
          ),
        ),
      );

      verifyNever(
        () => dao.enqueue(
          entityType: any(named: 'entityType'),
          entityId: any(named: 'entityId'),
          operation: any(named: 'operation'),
          payload: any(named: 'payload'),
        ),
      );
      expect(worker.flushCalled, isFalse);
    });

    test('does nothing without a pending sync queue', () async {
      await enqueueHealthExtensionWriteFailure(
        pendingSyncDao: null,
        syncWorker: worker,
        entityType: HealthExtensionSync.planEntityType,
        operation: 'create',
        error: _connectionError(),
      );
      expect(worker.flushCalled, isFalse);
    });

    test(
      'enqueue failure is swallowed so the network error surfaces',
      () async {
        when(
          () => dao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenThrow(StateError('local db write failed'));

        await expectLater(
          enqueueHealthExtensionWriteFailure(
            pendingSyncDao: dao,
            syncWorker: worker,
            entityType: HealthExtensionSync.planEntityType,
            operation: 'create',
            error: _connectionError(),
          ),
          completes,
        );
        expect(worker.flushCalled, isFalse);
      },
    );
  });

  group('registerHealthExtensionSyncHandler', () {
    late _MockPendingSyncDao dao;
    late _MockHealthExtensionCacheDao cache;
    late Dio dio;
    late _RecordingAdapter adapter;
    late SyncWorker worker;

    setUp(() {
      dao = _MockPendingSyncDao();
      cache = _MockHealthExtensionCacheDao();
      adapter = _RecordingAdapter();
      dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..httpClientAdapter = adapter;
      worker = SyncWorker(
        pendingSyncDao: dao,
        dio: dio,
        talker: talker_pkg.Talker(),
      );
    });

    test(
      'replays the queued HTTP request and clears the cache prefix',
      () async {
        final entry = _entry(
          entityType: HealthExtensionSync.labEntityType,
          entityId: 'lab-1',
          payload: jsonEncode(<String, dynamic>{
            'method': 'PATCH',
            'path': '/api/v1/labs/lab-1',
            'body': <String, dynamic>{'title': '血常规'},
            'query': <String, dynamic>{'dryRun': '1'},
          }),
        );
        when(() => dao.fetchReady()).thenAnswer((_) async => [entry]);
        when(() => dao.markSyncing(any())).thenAnswer((_) async {});
        when(() => dao.remove(any())).thenAnswer((_) async {});
        when(() => cache.removeByPrefix(any())).thenAnswer((_) async {});

        registerHealthExtensionSyncHandler(
          syncWorker: worker,
          dio: dio,
          cache: cache,
          entityType: HealthExtensionSync.labEntityType,
        );
        final result = await worker.flush();

        expect(result.synced, 1);
        expect(adapter.requests, hasLength(1));
        final request = adapter.requests.single;
        expect(request.method, 'PATCH');
        expect(request.path, '/api/v1/labs/lab-1');
        expect(request.data, <String, dynamic>{'title': '血常规'});
        expect(request.queryParameters, <String, dynamic>{'dryRun': '1'});
        verify(() => cache.removeByPrefix('labs:')).called(1);
        verify(() => dao.remove('pending-1')).called(1);
      },
    );

    test('cache invalidation failure does not keep the entry queued', () async {
      final entry = _entry(
        entityType: HealthExtensionSync.cycleEntityType,
        entityId: null,
        payload: jsonEncode(<String, dynamic>{
          'method': 'POST',
          'path': '/api/v1/cycle',
          'body': <String, dynamic>{'type': 'period'},
        }),
      );
      when(() => dao.fetchReady()).thenAnswer((_) async => [entry]);
      when(() => dao.markSyncing(any())).thenAnswer((_) async {});
      when(() => dao.remove(any())).thenAnswer((_) async {});
      when(() => cache.removeByPrefix(any())).thenThrow(StateError('db gone'));

      registerHealthExtensionSyncHandler(
        syncWorker: worker,
        dio: dio,
        cache: cache,
        entityType: HealthExtensionSync.cycleEntityType,
      );
      final result = await worker.flush();

      expect(result.synced, 1);
      verify(() => cache.removeByPrefix('cycle:')).called(1);
      verify(() => dao.remove('pending-1')).called(1);
    });
  });
}
