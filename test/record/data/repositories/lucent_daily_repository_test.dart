import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/database/daos/records/daily_record.dart';
import 'package:luminous/core/database/daos/records/daily_record_summary.dart';
import 'package:luminous/core/database/daos/sync/pending_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/data/repositories/lucent_daily.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../helpers/task_either.dart';

void main() {
  late _FakeDailyRecordRemoteDataSource dataSource;
  late _MockDailyRecordDao dao;
  late _MockDailyRecordSummaryDao summaryDao;
  late _MockPendingSyncDao pendingSyncDao;
  late _FakeSyncWorker syncWorker;
  late LucentDailyRecordRepository repository;

  setUpAll(() {
    registerFallbackValue(_dummyCreateInput);
    registerFallbackValue(_dummyUpdateInput);
    registerFallbackValue(_dummyImageUploadInput);
  });

  setUp(() {
    dataSource = _FakeDailyRecordRemoteDataSource();
    dao = _MockDailyRecordDao();
    summaryDao = _MockDailyRecordSummaryDao();
    when(() => summaryDao.invalidate(any())).thenAnswer((_) async {});
    when(() => summaryDao.invalidateAll()).thenAnswer((_) async {});
    pendingSyncDao = _MockPendingSyncDao();
    syncWorker = _FakeSyncWorker(pendingSyncDao: pendingSyncDao);
    repository = LucentDailyRecordRepository(
      dataSource: dataSource,
      dao: dao,
      summaryDao: summaryDao,
      pendingSyncDao: pendingSyncDao,
      syncWorker: syncWorker,
    );
  });

  test('create invalidates cached summary for the affected day', () async {
    when(
      () => dao.insertOptimistic(any(), any()),
    ).thenAnswer((_) async => 'local');
    when(() => dao.confirmSync(any(), any())).thenAnswer((_) async {});

    await expectTaskRight(repository.create(_dummyCreateInput));

    verify(() => summaryDao.invalidate('2026-07-12')).called(2);
  });

  test('update and delete invalidate all cached summaries', () async {
    when(() => dao.updateData(any(), any())).thenAnswer((_) async {});
    when(() => dao.deleteById(any())).thenAnswer((_) async {});

    await expectTaskRight(repository.update('remote-1', _dummyUpdateInput));
    await expectTaskRight(repository.delete('remote-1'));

    verify(() => summaryDao.invalidateAll()).called(2);
  });

  group('LucentDailyRecordRepository — fetchRecords', () {
    test('returns cached items when cache is non-empty', () async {
      final cachedItem = _makeItem(id: 'cached-1');
      final cachedJson = jsonEncode(cachedItem.toJson());
      when(
        () => dao.fetchByDate('2026-07-12', kind: null),
      ).thenAnswer((_) async => [cachedJson]);

      final result = await expectTaskRight(
        repository.fetchRecords('2026-07-12'),
      );

      expect(result.items, hasLength(1));
      expect(result.items.first.id, 'cached-1');
      expect(result.total, 1);
      verify(() => dao.fetchByDate('2026-07-12', kind: null)).called(1);
    });

    test(
      'fetches from network when cache is empty and populates cache',
      () async {
        when(
          () => dao.fetchByDate('2026-07-12', kind: null),
        ).thenAnswer((_) async => []);
        when(
          () => dao.replaceByDate(
            '2026-07-12',
            kind: null,
            jsonItems: any(named: 'jsonItems'),
          ),
        ).thenAnswer((_) async {});

        final result = await expectTaskRight(
          repository.fetchRecords('2026-07-12'),
        );

        expect(result.items, hasLength(2));
        expect(result.items.first.id, 'remote-1');
        expect(result.total, 2);
        verify(
          () => dao.replaceByDate(
            '2026-07-12',
            kind: null,
            jsonItems: any(named: 'jsonItems'),
          ),
        ).called(1);
      },
    );

    test(
      'returns Left(network) when network fails and cache is empty',
      () async {
        when(
          () => dao.fetchByDate('2026-07-12', kind: null),
        ).thenAnswer((_) async => []);
        dataSource.fetchRecordsShouldFail = true;

        final failure = await expectTaskLeft(
          repository.fetchRecords('2026-07-12'),
        );

        expect(failure.kind, LucentFailureKind.network);
        expect(failure.networkErrorCode, NetworkErrorCode.connectionError);
      },
    );

    test(
      'returns Left(business, RECORD_NOT_FOUND) on 404 Problem Details',
      () async {
        when(
          () => dao.fetchByDate('2026-07-12', kind: null),
        ).thenAnswer((_) async => []);
        dataSource.fetchRecordsNotFound = true;

        final failure = await expectTaskLeft(
          repository.fetchRecords('2026-07-12'),
        );

        expect(failure.code, 'RECORD_NOT_FOUND');
        expect(failure.statusCode, 404);
        expect(failure.kind, LucentFailureKind.business);
      },
    );

    test('filters by kind when provided', () async {
      final cachedItem = _makeItem(id: 'water-1');
      when(
        () => dao.fetchByDate('2026-07-12', kind: 'water'),
      ).thenAnswer((_) async => [jsonEncode(cachedItem.toJson())]);

      final result = await expectTaskRight(
        repository.fetchRecords('2026-07-12', kind: 'water'),
      );

      expect(result.items.first.id, 'water-1');
      verify(() => dao.fetchByDate('2026-07-12', kind: 'water')).called(1);
    });
  });

  group('LucentDailyRecordRepository — fetchSummary', () {
    test(
      'cache miss falls back to the data source and writes through',
      () async {
        when(() => summaryDao.fetchByDate(any())).thenAnswer((_) async => null);
        when(
          () => summaryDao.replaceByDate(any(), any()),
        ).thenAnswer((_) async {});

        final result = await expectTaskRight(
          repository.fetchSummary('2026-07-12'),
        );
        expect(result.summaries, hasLength(1));
        expect(result.summaries.first.kind, DailyRecordKind.water);
        verify(() => summaryDao.replaceByDate('2026-07-12', any())).called(1);
      },
    );

    test('cache hit returns local data without awaiting the network', () async {
      const cached = DailyRecordSummaryData(
        summaries: [DailyRecordSummary(kind: DailyRecordKind.sleep, count: 2)],
      );
      when(
        () => summaryDao.fetchByDate('2026-07-12'),
      ).thenAnswer((_) async => jsonEncode(cached.toJson()));

      final result = await expectTaskRight(
        repository.fetchSummary('2026-07-12'),
      );
      expect(result.summaries.first.kind, DailyRecordKind.sleep);
      expect(result.summaries.first.count, 2);
    });
  });

  group('LucentDailyRecordRepository — get', () {
    test('delegates to data source', () async {
      final result = await expectTaskRight(repository.get('item-1'));
      expect(result.id, 'remote-get-1');
    });
  });

  group('LucentDailyRecordRepository — uploadImage', () {
    test('delegates to data source', () async {
      const input = DailyRecordImageUploadInput(
        bytes: [0, 1, 2],
        contentType: 'image/jpeg',
        sizeBytes: 3,
      );
      final result = await expectTaskRight(repository.uploadImage(input));
      expect(result.objectKey, 'test-key');
    });
  });

  group('LucentDailyRecordRepository — generateCandidates', () {
    test('delegates to data source', () async {
      final result = await expectTaskRight(
        repository.generateCandidates(text: '喝了一杯水', occurredAt: '2026-07-12'),
      );
      expect(result.locale, 'zh');
      expect(result.items, hasLength(1));
    });
  });

  group('LucentDailyRecordRepository — create', () {
    test(
      'inserts optimistic copy, creates remotely, and confirms sync',
      () async {
        when(
          () => dao.insertOptimistic(any(), any()),
        ).thenAnswer((_) async => 'local_temp');
        when(() => dao.confirmSync(any(), any())).thenAnswer((_) async {});

        final result = await expectTaskRight(
          repository.create(_dummyCreateInput),
        );

        expect(result.id, 'remote-create-1');
        verify(() => dao.insertOptimistic(any(), any())).called(1);
        verify(() => dao.confirmSync(any(), any())).called(1);
      },
    );

    test(
      'enqueues pending sync and returns Left(network) on network failure',
      () async {
        when(
          () => dao.insertOptimistic(any(), any()),
        ).thenAnswer((_) async => 'local_temp');
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => 'pending-id');

        dataSource.createShouldFail = true;

        final failure = await expectTaskLeft(
          repository.create(_dummyCreateInput),
        );

        expect(failure.kind, LucentFailureKind.network);
        verify(
          () => pendingSyncDao.enqueue(
            entityType: 'daily_record',
            entityId: any(named: 'entityId'),
            operation: 'create',
            payload: any(named: 'payload'),
          ),
        ).called(1);
        expect(syncWorker.flushCalled, isTrue);
      },
    );

    test(
      'queues the complete create input including attachment metadata',
      () async {
        when(
          () => dao.insertOptimistic(any(), any()),
        ).thenAnswer((_) async => 'local_temp');
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => 'pending-id');
        dataSource.createShouldFail = true;

        const input = DailyRecordCreateInput(
          kind: DailyRecordKind.meal,
          occurredAt: '2026-07-12',
          title: '午饭',
          note: '少辣',
          attachments: <DailyRecordAttachmentInput>[
            DailyRecordAttachmentInput(
              objectKey: 'uploads/photo.jpg',
              fileName: 'photo.jpg',
              contentType: 'image/jpeg',
              publicUrl: 'https://cdn.example/photo.jpg',
            ),
          ],
        );

        await expectTaskLeft(repository.create(input));

        final payload =
            verify(
                  () => pendingSyncDao.enqueue(
                    entityType: 'daily_record',
                    entityId: any(named: 'entityId'),
                    operation: 'create',
                    payload: captureAny(named: 'payload'),
                  ),
                ).captured.single
                as String;
        final decoded = jsonDecode(payload) as Map<String, dynamic>;
        expect(decoded['method'], 'POST');
        expect(decoded['path'], '/api/v1/daily-records');
        final body = decoded['body'] as Map<String, dynamic>;
        expect(body['title'], '午饭');
        expect(body['note'], '少辣');
        expect(body['attachments'], <dynamic>[
          <String, dynamic>{
            'kind': 'image',
            'objectKey': 'uploads/photo.jpg',
            'fileName': 'photo.jpg',
            'contentType': 'image/jpeg',
            'publicUrl': 'https://cdn.example/photo.jpg',
          },
        ]);
      },
    );

    test(
      'does not enqueue when pendingSyncDao is null and still returns Left',
      () async {
        repository = LucentDailyRecordRepository(
          dataSource: dataSource,
          dao: dao,
          summaryDao: summaryDao,
        );

        when(
          () => dao.insertOptimistic(any(), any()),
        ).thenAnswer((_) async => 'local_temp');
        dataSource.createShouldFail = true;

        final failure = await expectTaskLeft(
          repository.create(_dummyCreateInput),
        );

        expect(failure.kind, LucentFailureKind.network);
        verifyNever(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        );
      },
    );

    test(
      'enqueue failure does not mask the original network failure',
      () async {
        when(
          () => dao.insertOptimistic(any(), any()),
        ).thenAnswer((_) async => 'local_temp');
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenThrow(StateError('local db write failed'));

        dataSource.createShouldFail = true;

        final failure = await expectTaskLeft(
          repository.create(_dummyCreateInput),
        );

        // 入队（本地 DB 写）失败不得掩盖原始网络失败 kind。
        expect(failure.kind, LucentFailureKind.network);
        expect(failure.networkErrorCode, NetworkErrorCode.connectionError);
      },
    );
  });

  group('LucentDailyRecordRepository — update', () {
    test('updates cache with confirmed server response on success', () async {
      when(() => dao.updateData(any(), any())).thenAnswer((_) async {});

      final result = await expectTaskRight(
        repository.update('item-1', _dummyUpdateInput),
      );

      expect(result.id, 'remote-update-1');
      verify(() => dao.updateData('item-1', any())).called(1);
    });

    test(
      'enqueues pending sync and returns Left(network) on network failure',
      () async {
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => 'pending-id');

        dataSource.updateShouldFail = true;

        final failure = await expectTaskLeft(
          repository.update('item-1', _dummyUpdateInput),
        );

        expect(failure.kind, LucentFailureKind.network);
        verify(
          () => pendingSyncDao.enqueue(
            entityType: 'daily_record',
            entityId: 'item-1',
            operation: 'update',
            payload: any(named: 'payload'),
          ),
        ).called(1);
        expect(syncWorker.flushCalled, isTrue);
      },
    );

    test(
      'queues the original partial update input instead of only an id',
      () async {
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => 'pending-id');
        dataSource.updateShouldFail = true;

        await expectTaskLeft(repository.update('item-1', _dummyUpdateInput));

        final payload =
            verify(
                  () => pendingSyncDao.enqueue(
                    entityType: 'daily_record',
                    entityId: 'item-1',
                    operation: 'update',
                    payload: captureAny(named: 'payload'),
                  ),
                ).captured.single
                as String;
        final decoded = jsonDecode(payload) as Map<String, dynamic>;
        expect(decoded['method'], 'PATCH');
        expect(decoded['path'], '/api/v1/daily-records/item-1');
        expect(decoded['body'], <String, dynamic>{'title': 'Updated title'});
      },
    );

    test(
      'refuses to queue an update whose payload cannot be fully encoded',
      () async {
        dataSource.updateShouldFail = true;
        final input = DailyRecordUpdateInput(
          payload: <String, dynamic>{'timestamp': DateTime(2026, 7, 12)},
        );

        final failure = await expectTaskLeft(
          repository.update('item-1', input),
        );
        expect(failure.kind, LucentFailureKind.network);
        verifyNever(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        );
      },
    );
  });

  group('LucentDailyRecordRepository — delete', () {
    test('deletes from remote and cache on success', () async {
      when(() => dao.deleteById(any())).thenAnswer((_) async {});

      await expectTaskRight(repository.delete('item-1'));

      verify(() => dao.deleteById('item-1')).called(1);
    });

    test(
      'enqueues pending sync and returns Left(network) on network failure',
      () async {
        when(
          () => pendingSyncDao.enqueue(
            entityType: any(named: 'entityType'),
            entityId: any(named: 'entityId'),
            operation: any(named: 'operation'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => 'pending-id');

        dataSource.deleteShouldFail = true;

        final failure = await expectTaskLeft(repository.delete('item-1'));

        expect(failure.kind, LucentFailureKind.network);
        verify(
          () => pendingSyncDao.enqueue(
            entityType: 'daily_record',
            entityId: 'item-1',
            operation: 'delete',
            payload: any(named: 'payload'),
          ),
        ).called(1);
        expect(syncWorker.flushCalled, isTrue);
      },
    );
  });
}

// ---------------------------------------------------------------------------
// Fakes / Mocks
// ---------------------------------------------------------------------------

class _FakeDailyRecordRemoteDataSource extends DailyRecordRemoteDataSource {
  _FakeDailyRecordRemoteDataSource()
    : super(
        api: lucent.LucentApi(
          dio: Dio(BaseOptions(baseUrl: 'http://localhost')),
        ).getDailyRecordsApi(),
        dio: Dio(),
      );

  bool fetchRecordsShouldFail = false;
  bool fetchRecordsNotFound = false;
  bool createShouldFail = false;
  bool updateShouldFail = false;
  bool deleteShouldFail = false;

  @override
  Future<DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) async {
    if (fetchRecordsShouldFail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/daily-records'),
        type: DioExceptionType.connectionError,
      );
    }
    if (fetchRecordsNotFound) {
      throw _problemDetails404();
    }
    return DailyRecordListData(
      items: [
        _makeItem(id: 'remote-1'),
        _makeItem(id: 'remote-2'),
      ],
      total: 2,
    );
  }

  @override
  Future<DailyRecordSummaryData> fetchSummary(String date) async {
    return DailyRecordSummaryData(
      summaries: [
        DailyRecordSummary(
          kind: DailyRecordKind.water,
          count: 3,
          latest: _makeItem(id: 'latest-1'),
        ),
      ],
    );
  }

  @override
  Future<DailyRecordItem> get(String id) async {
    return _makeItem(id: 'remote-get-1');
  }

  @override
  Future<DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  ) async {
    return const DailyRecordAttachmentInput(objectKey: 'test-key');
  }

  @override
  Future<DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  }) async {
    return DailyRecordCandidateResult(
      locale: 'zh',
      generatedAt: '2026-07-12T10:00:00Z',
      confirmationHint: '确认',
      items: [
        DailyRecordCandidateItem(
          kind: DailyRecordKind.water,
          occurredAt: occurredAt,
          title: '喝水',
          value: '200',
          unit: 'ml',
          rationale: '用户输入',
        ),
      ],
    );
  }

  @override
  Future<DailyRecordItem> create(DailyRecordCreateInput input) async {
    if (createShouldFail) {
      final body = <String, dynamic>{
        'kind': input.kind.name,
        'occurredAt': input.occurredAt,
        if (input.title != null) 'title': input.title,
        if (input.note != null) 'note': input.note,
        if (input.attachments.isNotEmpty)
          'attachments': input.attachments
              .map(
                (attachment) => <String, dynamic>{
                  'kind': 'image',
                  'objectKey': attachment.objectKey,
                  if (attachment.fileName != null)
                    'fileName': attachment.fileName,
                  if (attachment.contentType != null)
                    'contentType': attachment.contentType,
                  if (attachment.publicUrl != null)
                    'publicUrl': attachment.publicUrl,
                },
              )
              .toList(),
      };
      throw DioException(
        requestOptions: RequestOptions(
          method: 'POST',
          path: '/api/v1/daily-records',
          data: body,
        ),
        type: DioExceptionType.connectionError,
      );
    }
    return _makeItem(id: 'remote-create-1', source: 'remote');
  }

  @override
  Future<DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  ) async {
    if (updateShouldFail) {
      final body = <String, dynamic>{};
      if (!identical(input.title, dailyRecordNoChange)) {
        body['title'] = input.title;
      }
      if (!identical(input.payload, dailyRecordNoChange)) {
        body['payload'] = input.payload;
      }
      throw DioException(
        requestOptions: RequestOptions(
          method: 'PATCH',
          path: '/api/v1/daily-records/$id',
          data: body,
        ),
        type: DioExceptionType.connectionError,
      );
    }
    return _makeItem(id: 'remote-update-1', source: 'remote');
  }

  @override
  Future<void> delete(String id) async {
    if (deleteShouldFail) {
      throw DioException(
        requestOptions: RequestOptions(
          method: 'DELETE',
          path: '/api/v1/daily-records/$id',
        ),
        type: DioExceptionType.connectionError,
      );
    }
  }
}

class _MockDailyRecordDao extends Mock implements DailyRecordDao {}

class _MockDailyRecordSummaryDao extends Mock
    implements DailyRecordSummaryDao {}

class _MockPendingSyncDao extends Mock implements PendingSyncDao {}

class _FakeSyncWorker extends SyncWorker {
  _FakeSyncWorker({required super.pendingSyncDao})
    : super(dio: Dio(), talker: Talker());

  bool flushCalled = false;

  @override
  Future<SyncFlushResult> flush() async {
    flushCalled = true;
    return const SyncFlushResult();
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// A 404 RFC 9457 Problem Details body served with
/// `application/problem+json` (server business failure).
DioException _problemDetails404() {
  return DioException(
    requestOptions: RequestOptions(path: '/daily-records'),
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: RequestOptions(path: '/daily-records'),
      statusCode: 404,
      headers: Headers.fromMap({
        Headers.contentTypeHeader: ['application/problem+json'],
      }),
      data: {
        'type': 'https://api.lumos.example/problems/RECORD_NOT_FOUND',
        'title': 'Not found',
        'detail': '记录不存在',
        'code': 'RECORD_NOT_FOUND',
        'retryable': false,
      },
    ),
  );
}

DailyRecordItem _makeItem({required String id, String? source}) {
  return DailyRecordItem(
    id: id,
    kind: DailyRecordKind.water,
    occurredAt: '2026-07-12',
    occurredTime: '10:00',
    title: '喝水',
    value: '200',
    unit: 'ml',
    source: source,
    createdAt: '2026-07-12T10:00:00Z',
    updatedAt: '2026-07-12T10:00:00Z',
  );
}

const _dummyCreateInput = DailyRecordCreateInput(
  kind: DailyRecordKind.water,
  occurredAt: '2026-07-12',
  title: '喝水',
  value: '200',
  unit: 'ml',
);

const _dummyUpdateInput = DailyRecordUpdateInput(title: 'Updated title');

const _dummyImageUploadInput = DailyRecordImageUploadInput(
  bytes: [0, 1, 2],
  contentType: 'image/jpeg',
  sizeBytes: 3,
);
