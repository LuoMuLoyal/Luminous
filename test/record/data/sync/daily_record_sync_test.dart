import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/data/repositories/lucent_daily.dart';
import 'package:luminous/features/record/data/sync/daily_record_sync.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../helpers/task_either.dart';

/// Fake transport at the HTTP boundary: records the real requests built by
/// [DailyRecordRemoteDataSource], fails offline when [offline] is true, and
/// serves the server record shape when online.
class _ReplayAdapter implements HttpClientAdapter {
  bool offline = true;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    requests.add(options);
    if (options.method == 'DELETE') {
      return ResponseBody.fromBytes(
        const <int>[],
        204,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    final body = _decodeBody(options.data);
    final map = body is Map ? body : const <String, dynamic>{};
    final isCreate = options.method == 'POST';
    final id = isCreate ? 'remote-create-1' : options.path.split('/').last;
    final attachmentsRaw = map['attachments'];
    final attachments = <Map<String, dynamic>>[];
    if (attachmentsRaw is List) {
      for (var index = 0; index < attachmentsRaw.length; index++) {
        final item = attachmentsRaw[index];
        if (item is! Map) continue;
        final attachment = item.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        attachments.add(<String, dynamic>{
          'id': 'remote-attachment-$index',
          'kind': 'image',
          'objectKey': attachment['objectKey'],
          'bucket': attachment['bucket'],
          'provider': attachment['provider'],
          'fileName': attachment['fileName'],
          'contentType': attachment['contentType'],
          'sizeBytes': attachment['sizeBytes'],
          'width': attachment['width'],
          'height': attachment['height'],
          'publicUrl': attachment['publicUrl'],
          'createdAt': '2026-07-12T10:00:00Z',
        });
      }
    }
    final record = <String, dynamic>{
      'id': id,
      'kind': map['kind'] ?? 'water',
      'healthEventId': null,
      'occurredAt': map['occurredAt'] ?? '2026-07-12',
      'occurredTime': map['occurredTime'],
      'title': map['title'],
      'value': map['value'] ?? '750',
      'unit': map['unit'] ?? 'ml',
      'note': map['note'] ?? 'remote note',
      'source': 'remote',
      'payload': map['payload'],
      'mealAnalysisStatus': null,
      'mealAnalysisUpdatedAt': null,
      'mealAnalysisFailureReason': null,
      'mealHeadline': null,
      'mealCalorieMin': null,
      'mealCalorieMax': null,
      'mealCalorieBucket': null,
      'attachments': attachments,
      'createdAt': '2026-07-12T10:00:00Z',
      'updatedAt': '2026-07-12T11:00:00Z',
    };
    return ResponseBody.fromString(
      jsonEncode(record),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Object? _decodeBody(Object? data) {
  if (data is String) {
    if (data.isEmpty) return null;
    try {
      return jsonDecode(data);
    } on FormatException {
      return data;
    }
  }
  return data;
}

const _attachmentInput = DailyRecordAttachmentInput(
  objectKey: 'uploads/photo.jpg',
  bucket: 'media',
  provider: 's3',
  fileName: 'photo.jpg',
  contentType: 'image/jpeg',
  sizeBytes: 2048,
  width: 800,
  height: 600,
  publicUrl: 'https://cdn.example/photo.jpg',
);

const _createInput = DailyRecordCreateInput(
  kind: DailyRecordKind.meal,
  occurredAt: '2026-07-12',
  occurredTime: '12:30',
  title: '午饭',
  note: '少辣',
  payload: <String, dynamic>{
    'items': <String>['米饭', '青菜'],
  },
  attachments: <DailyRecordAttachmentInput>[_attachmentInput],
);

DailyRecordItem _localItem({
  String id = 'item-1',
  String title = '喝水',
  String note = 'old note',
}) {
  return DailyRecordItem(
    id: id,
    kind: DailyRecordKind.water,
    occurredAt: '2026-07-12',
    occurredTime: '10:00',
    title: title,
    value: '200',
    unit: 'ml',
    note: note,
    source: 'remote',
    createdAt: '2026-07-12T10:00:00Z',
    updatedAt: '2026-07-12T10:00:00Z',
  );
}

Future<void> _seedLocal(AppDatabase db, DailyRecordItem item) async {
  await db.dailyRecordDao.replaceByDate(
    '2026-07-12',
    jsonItems: <String>[jsonEncode(item.toJson())],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('daily_record request capture', () {
    test(
      'captures the complete request body verbatim including attachments',
      () {
        final options = RequestOptions(
          method: 'POST',
          path: '/api/v1/daily-records',
          data: <String, dynamic>{
            'kind': 'meal',
            'occurredAt': '2026-07-12',
            'attachments': <Map<String, dynamic>>[
              <String, dynamic>{
                'kind': 'image',
                'objectKey': 'uploads/photo.jpg',
                'fileName': 'photo.jpg',
              },
            ],
          },
        );

        final decoded =
            jsonDecode(encodeDailyRecordRequest(options))
                as Map<String, dynamic>;
        expect(decoded, <String, dynamic>{
          'method': 'POST',
          'path': '/api/v1/daily-records',
          'body': <String, dynamic>{
            'kind': 'meal',
            'occurredAt': '2026-07-12',
            'attachments': <dynamic>[
              <String, dynamic>{
                'kind': 'image',
                'objectKey': 'uploads/photo.jpg',
                'fileName': 'photo.jpg',
              },
            ],
          },
        });
      },
    );

    test('refuses to capture a write request without a body', () {
      expect(
        () => encodeDailyRecordRequest(
          RequestOptions(method: 'PATCH', path: '/api/v1/daily-records/1'),
        ),
        throwsFormatException,
      );
      expect(
        () => encodeDailyRecordRequest(
          RequestOptions(
            method: 'PATCH',
            path: '/api/v1/daily-records/1',
            data: const <String, dynamic>{},
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => encodeDailyRecordRequest(
          RequestOptions(method: '', path: '/api/v1/daily-records'),
        ),
        throwsFormatException,
      );
    });
  });

  group('daily_record offline write replay roundtrips', () {
    late AppDatabase db;
    late Dio dio;
    late _ReplayAdapter adapter;
    late DailyRecordRemoteDataSource dataSource;
    late SyncWorker worker;
    late LucentDailyRecordRepository repository;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      adapter = _ReplayAdapter();
      dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..httpClientAdapter = adapter;
      dataSource = DailyRecordRemoteDataSource(
        api: lucent.LucentApi(
          dio: Dio(BaseOptions(baseUrl: 'http://localhost')),
        ).getDailyRecordsApi(),
        dio: dio,
      );
      worker = SyncWorker(
        pendingSyncDao: db.pendingSyncDao,
        dio: dio,
        talker: Talker(),
      );
      registerDailyRecordSyncHandler(
        syncWorker: worker,
        dio: dio,
        dataSource: dataSource,
        dao: db.dailyRecordDao,
      );
      repository = LucentDailyRecordRepository(
        dataSource: dataSource,
        dao: db.dailyRecordDao,
        summaryDao: db.dailyRecordSummaryDao,
        pendingSyncDao: db.pendingSyncDao,
      );
    });

    tearDown(() => db.close());

    test('offline create with attachment replays the full request and syncs '
        'local row with server result', () async {
      final failure = await expectTaskLeft(repository.create(_createInput));
      expect(failure.kind, LucentFailureKind.network);

      final queued = await db.pendingSyncDao.fetchReady();
      expect(queued, hasLength(1));
      expect(queued.single.operation, 'create');
      expect(queued.single.entityType, dailyRecordSyncEntityType);
      final queuedPayload =
          jsonDecode(queued.single.payload) as Map<String, dynamic>;
      expect(queuedPayload['method'], 'POST');
      final queuedBody = queuedPayload['body'] as Map<String, dynamic>;
      expect(queuedBody['attachments'], hasLength(1));
      expect(
        (queuedBody['attachments'] as List).single,
        containsPair('objectKey', 'uploads/photo.jpg'),
      );

      // Optimistic local row keeps the attachment and is marked pending.
      final localBefore = await db.dailyRecordDao.fetchByDate('2026-07-12');
      expect(localBefore, hasLength(1));
      final optimistic = DailyRecordItem.fromJson(
        jsonDecode(localBefore.single) as Map<String, dynamic>,
      );
      expect(optimistic.attachments, hasLength(1));
      expect(optimistic.attachments.single.objectKey, 'uploads/photo.jpg');

      adapter.offline = false;
      final result = await worker.flush();
      expect(result.synced, 1);
      expect(adapter.requests, hasLength(1));
      final replayed = adapter.requests.single;
      expect(replayed.method, 'POST');
      final replayedBody = _decodeBody(replayed.data) as Map;
      expect(replayedBody['title'], '午饭');
      expect(replayedBody['note'], '少辣');
      expect(replayedBody['payload'], <String, Object?>{
        'items': <Object?>['米饭', '青菜'],
      });
      final replayedAttachment =
          (replayedBody['attachments'] as List).single as Map;
      expect(replayedAttachment['objectKey'], 'uploads/photo.jpg');
      expect(replayedAttachment['publicUrl'], 'https://cdn.example/photo.jpg');
      expect(await db.pendingSyncDao.fetchReady(), isEmpty);

      final localAfter = await db.dailyRecordDao.fetchByDate('2026-07-12');
      expect(localAfter, hasLength(1));
      final synced = DailyRecordItem.fromJson(
        jsonDecode(localAfter.single) as Map<String, dynamic>,
      );
      expect(synced.id, 'remote-create-1');
      expect(synced.title, '午饭');
      expect(synced.attachments, hasLength(1));
      expect(synced.attachments.single.objectKey, 'uploads/photo.jpg');
      expect(
        synced.attachments.single.publicUrl,
        'https://cdn.example/photo.jpg',
      );
    });

    test('offline update replays the original PATCH and updates the local row '
        'instead of deleting it', () async {
      await _seedLocal(db, _localItem());
      const update = DailyRecordUpdateInput(title: 'Updated title');

      await expectTaskLeft(repository.update('item-1', update));

      final queued = await db.pendingSyncDao.fetchReady();
      expect(queued, hasLength(1));
      expect(queued.single.operation, 'update');
      final queuedPayload =
          jsonDecode(queued.single.payload) as Map<String, dynamic>;
      expect(queuedPayload['method'], 'PATCH');
      expect(queuedPayload['path'], '/api/v1/user/record/item-1');
      expect(queuedPayload['body'], <String, dynamic>{
        'title': 'Updated title',
      });

      adapter.offline = false;
      final result = await worker.flush();
      expect(result.synced, 1);
      expect(adapter.requests, hasLength(1));
      final replayed = adapter.requests.single;
      expect(replayed.method, 'PATCH');
      expect(_decodeBody(replayed.data), <String, dynamic>{
        'title': 'Updated title',
      });

      final local = await db.dailyRecordDao.fetchByDate('2026-07-12');
      expect(local, hasLength(1));
      final updated = DailyRecordItem.fromJson(
        jsonDecode(local.single) as Map<String, dynamic>,
      );
      expect(updated.id, 'item-1');
      expect(updated.title, 'Updated title');
      expect(updated.value, '750');
      expect(updated.note, 'remote note');
    });

    test('a failed update replay does not delete the local row', () async {
      await _seedLocal(db, _localItem());

      await expectTaskLeft(
        repository.update(
          'item-1',
          const DailyRecordUpdateInput(title: 'Will fail'),
        ),
      );

      final result = await worker.flush();
      expect(result.synced, 0);
      expect(result.retryable, 1);

      final local = await db.dailyRecordDao.fetchByDate('2026-07-12');
      expect(local, hasLength(1));
      final preserved = DailyRecordItem.fromJson(
        jsonDecode(local.single) as Map<String, dynamic>,
      );
      expect(preserved.id, 'item-1');
      expect(preserved.title, '喝水');
    });

    test(
      'offline delete replays remote delete then removes local row',
      () async {
        await _seedLocal(db, _localItem());

        await expectTaskLeft(repository.delete('item-1'));

        final queued = await db.pendingSyncDao.fetchReady();
        expect(queued, hasLength(1));
        expect(queued.single.operation, 'delete');
        final queuedPayload =
            jsonDecode(queued.single.payload) as Map<String, dynamic>;
        expect(queuedPayload['method'], 'DELETE');
        expect(queuedPayload['path'], '/api/v1/user/record/item-1');
        // Failed write still keeps the local row until replay succeeds.
        expect(await db.dailyRecordDao.fetchByDate('2026-07-12'), hasLength(1));

        adapter.offline = false;
        final result = await worker.flush();
        expect(result.synced, 1);
        expect(adapter.requests.single.method, 'DELETE');
        expect(await db.dailyRecordDao.fetchByDate('2026-07-12'), isEmpty);
      },
    );

    test('failed delete replay keeps the local row', () async {
      await _seedLocal(db, _localItem());

      await expectTaskLeft(repository.delete('item-1'));
      final result = await worker.flush();

      expect(result.synced, 0);
      expect(result.retryable, 1);
      expect(await db.dailyRecordDao.fetchByDate('2026-07-12'), hasLength(1));
    });
  });
}
