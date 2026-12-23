import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/shared/domain/failure.dart';

void main() {
  group('DailyRecordRemoteDataSource', () {
    late _FakeDailyRecordAdapter adapter;
    late DailyRecordRemoteDataSource dataSource;

    setUp(() {
      adapter = _FakeDailyRecordAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
      dio.httpClientAdapter = adapter;
      dataSource = DailyRecordRemoteDataSource(
        api: lucent.DailyRecordsApi(dio),
        dio: dio,
      );
    });

    test('create sends attachment metadata without leaking DTOs', () async {
      await dataSource.create(
        const DailyRecordCreateInput(
          kind: DailyRecordKind.meal,
          occurredAt: '2026-06-06',
          occurredTime: '09:45',
          title: 'Breakfast',
          attachments: <DailyRecordAttachmentInput>[
            DailyRecordAttachmentInput(
              objectKey: 'daily-records/u1/photo.jpg',
              bucket: 'bucket-1',
              provider: 'tencent-cos',
              fileName: 'photo.jpg',
              contentType: 'image/jpeg',
              sizeBytes: 3,
              publicUrl: 'https://cdn.example.test/photo.jpg',
            ),
          ],
        ),
      );

      final request = adapter.requestAt('POST', '/api/v1/user/record');
      expect(request.jsonBody['kind'], 'meal');
      expect(request.jsonBody['occurredTime'], '09:45');
      expect(request.jsonBody['title'], 'Breakfast');
      final attachments = request.jsonBody['attachments'] as List<Object?>;
      expect(attachments, hasLength(1));
      expect(
        attachments.single,
        containsPair('objectKey', 'daily-records/u1/photo.jpg'),
      );
      expect(attachments.single, containsPair('kind', 'image'));
      expect(attachments.single, containsPair('provider', 'tencent-cos'));
    });

    test('update omits attachments to keep existing metadata', () async {
      await dataSource.update(
        'record-1',
        const DailyRecordUpdateInput(title: 'Updated', occurredTime: '10:20'),
      );

      final request = adapter.requestAt(
        'PATCH',
        '/api/v1/user/record/record-1',
      );
      expect(request.jsonBody, containsPair('title', 'Updated'));
      expect(request.jsonBody, containsPair('occurredTime', '10:20'));
      expect(request.jsonBody.containsKey('attachments'), isFalse);
    });

    test('update sends empty attachments list to clear metadata', () async {
      await dataSource.update(
        'record-1',
        const DailyRecordUpdateInput(
          attachments: <DailyRecordAttachmentInput>[],
        ),
      );

      final request = adapter.requestAt(
        'PATCH',
        '/api/v1/user/record/record-1',
      );
      expect(request.jsonBody['attachments'], isEmpty);
    });

    test('update sends attachment list to replace metadata', () async {
      await dataSource.update(
        'record-1',
        const DailyRecordUpdateInput(
          attachments: <DailyRecordAttachmentInput>[
            DailyRecordAttachmentInput(
              objectKey: 'daily-records/u1/replacement.webp',
              contentType: 'image/webp',
              sizeBytes: 12,
            ),
          ],
        ),
      );

      final request = adapter.requestAt(
        'PATCH',
        '/api/v1/user/record/record-1',
      );
      final attachments = request.jsonBody['attachments'] as List<Object?>;
      expect(attachments, hasLength(1));
      expect(
        attachments.single,
        containsPair('objectKey', 'daily-records/u1/replacement.webp'),
      );
      expect(attachments.single, containsPair('contentType', 'image/webp'));
    });

    test('uploadImage presigns, PUTs bytes, and returns metadata', () async {
      final attachment = await dataSource.uploadImage(
        const DailyRecordImageUploadInput(
          bytes: <int>[1, 2, 3],
          contentType: 'image/jpeg',
          sizeBytes: 3,
          fileName: 'photo.jpg',
        ),
      );

      final presign = adapter.requestAt(
        'POST',
        '/api/v1/user/record/attachments/images/presign-upload',
      );
      expect(presign.jsonBody, {
        'contentType': 'image/jpeg',
        'sizeBytes': 3,
        'fileName': 'photo.jpg',
      });

      final upload = adapter.requestAt(
        'PUT',
        'https://cos.example.test/upload-object',
      );
      expect(upload.bodyBytes, <int>[1, 2, 3]);
      expect(upload.headers['content-type'], 'image/jpeg');
      expect(upload.headers['content-length'], '3');
      expect(upload.headers.containsKey('authorization'), isFalse);
      expect(upload.extra['skipAuthorization'], isTrue);
      expect(upload.extra['skipAuthRefresh'], isTrue);

      expect(attachment.objectKey, 'daily-records/u1/photo.jpg');
      expect(attachment.bucket, 'bucket-1');
      expect(attachment.provider, 'tencent-cos');
      expect(attachment.publicUrl, 'https://cdn.example.test/photo.jpg');
    });

    test(
      'fetchRecords maps meal analysis hot fields from generated DTOs',
      () async {
        final result = await dataSource.fetchRecords('2026-06-06');

        expect(result.total, 1);
        final item = result.items.single;
        expect(item.mealAnalysisStatus, 'analyzed');
        expect(item.mealAnalysisUpdatedAt, '2026-07-01T10:00:00.000Z');
        expect(item.mealAnalysisFailureReason, isNull);
        expect(item.mealHeadline, '一份米饭配鸡胸肉');
      },
    );

    test(
      'fetchSummary maps latest meal analysis hot fields from generated DTOs',
      () async {
        final result = await dataSource.fetchSummary('2026-06-06');

        expect(result.summaries, hasLength(1));
        final latest = result.summaries.single.latest;
        expect(latest, isNotNull);
        expect(latest!.mealAnalysisStatus, 'analyzed');
        expect(latest.mealAnalysisUpdatedAt, '2026-07-01T10:00:00.000Z');
        expect(latest.mealAnalysisFailureReason, isNull);
        expect(latest.mealHeadline, '一份米饭配鸡胸肉');
      },
    );

    test(
      'fetchTrends sends date/period and maps server trend aggregates',
      () async {
        final report = await dataSource.fetchTrends(
          date: '2026-07-07',
          period: RecordTrendPeriod.week,
        );

        final request = adapter.requestAt('GET', '/api/v1/user/record/trends');
        final query = Uri.parse(request.uri).queryParameters;
        expect(query['date'], '2026-07-07');
        expect(query['period'], 'week');
        expect(report.period, RecordTrendPeriod.week);
        expect(report.windowStart, DateTime(2026, 7, 1));
        expect(report.windowEnd, DateTime(2026, 7, 7));
        expect(report.previousWindowStart, DateTime(2026, 6, 24));
        expect(report.previousWindowEnd, DateTime(2026, 6, 30));
        expect(report.aggregates, hasLength(2));

        final water = report.aggregates.first;
        expect(water.kind, DailyRecordKind.water);
        expect(water.recordedDays, 1);
        expect(water.points, hasLength(2));
        expect(water.points.first.date, DateTime(2026, 7, 1));
        expect(water.points.first.recorded, isTrue);
        expect(water.points.first.value, 250);
        expect(water.points.last.recorded, isFalse);
        expect(water.points.last.value, isNull);
        expect(water.mean, 250);
        expect(water.previousMean, isNull);
        expect(water.delta, isNull);

        final sleep = report.aggregates.last;
        expect(sleep.kind, DailyRecordKind.sleep);
        expect(sleep.mean, closeTo(7.25, 0.0001));
      },
    );

    test(
      'generateCandidates forwards the yyyy-MM-dd day key as a plain string',
      () async {
        final result = await dataSource.generateCandidates(
          text: '喝了一杯水',
          occurredAt: '2026-07-12',
        );

        // 方案 A 日键 wire 形态:occurredAt 必须是纯 YYYY-MM-DD 字符串,不再经
        // DateTime 中转(回归锁:若有人把 occurredAt 塞回 DateTime,此处会断言
        // 失败,因为生成客户端序列化 DateTime 会带出时间部分)。
        final request = adapter.requestAt(
          'POST',
          '/api/v1/user/record/candidate-records/generate',
        );
        expect(request.jsonBody, containsPair('text', '喝了一杯水'));
        expect(request.jsonBody, containsPair('occurredAt', '2026-07-12'));
        expect(request.jsonBody['occurredAt'], isA<String>());
        expect(result.locale, 'zh');
        expect(result.items, isEmpty);
      },
    );

    test(
      'get preserves meal analysis hot fields from generated DTOs',
      () async {
        final item = await dataSource.get('record-1');

        expect(item.mealAnalysisStatus, 'analyzed');
        expect(item.mealAnalysisUpdatedAt, '2026-07-01T10:00:00.000Z');
        expect(item.mealAnalysisFailureReason, isNull);
        expect(item.mealHeadline, '一份米饭配鸡胸肉');
      },
    );

    test(
      'delete reports a badResponse LucentFailure on a non-204 status',
      () async {
        await expectLater(
          dataSource.delete('record-1'),
          throwsA(
            isA<LucentFailure>()
                .having((e) => e.kind, 'kind', LucentFailureKind.network)
                .having(
                  (e) => e.networkErrorCode,
                  'networkErrorCode',
                  NetworkErrorCode.badResponse,
                )
                .having(
                  (e) => e.message,
                  'message',
                  'Daily record delete returned 200.',
                ),
          ),
        );
      },
    );

    test(
      'get throws LucentFailure(emptyResponse) on an empty success body',
      () async {
        adapter.emptyBody = true;

        await expectLater(
          dataSource.get('record-1'),
          throwsA(
            isA<LucentFailure>()
                .having((e) => e.kind, 'kind', LucentFailureKind.network)
                .having(
                  (e) => e.networkErrorCode,
                  'networkErrorCode',
                  NetworkErrorCode.emptyResponse,
                ),
          ),
        );
      },
    );
  });
}

class _FakeDailyRecordAdapter implements HttpClientAdapter {
  final requests = <_CapturedRequest>[];

  /// When true, every request gets a JSON `null` body — decoded by Dio as
  /// `response.data == null`, the empty-success-body transport failure case.
  bool emptyBody = false;

  _CapturedRequest requestAt(String method, String uriOrPath) {
    return requests.singleWhere(
      (request) =>
          request.method == method &&
          (request.path == uriOrPath || request.uri == uriOrPath),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bodyBytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bodyBytes.addAll(chunk);
      }
    }

    requests.add(
      _CapturedRequest(
        method: options.method,
        uri: options.uri.toString(),
        path: options.path,
        headers: options.headers.map(
          (key, value) => MapEntry(key.toLowerCase(), value.toString()),
        ),
        extra: Map<String, Object?>.from(options.extra),
        bodyBytes: bodyBytes,
      ),
    );

    if (emptyBody) {
      return ResponseBody.fromString(
        'null',
        200,
        headers: const <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }

    if (options.uri.host == 'cos.example.test') {
      return ResponseBody.fromString('', 200);
    }

    if (options.path.endsWith('/attachments/images/presign-upload')) {
      return _jsonResponse(<String, Object?>{
        'provider': 'tencent-cos',
        'bucket': 'bucket-1',
        'objectKey': 'daily-records/u1/photo.jpg',
        'uploadUrl': 'https://cos.example.test/upload-object',
        'headers': <String, String>{'Content-Type': 'image/jpeg'},
        'publicUrl': 'https://cdn.example.test/photo.jpg',
        'expiresAt': '2026-06-06T00:10:00.000Z',
        'maxSizeBytes': 50000000,
      });
    }

    if (options.path == '/api/v1/user/record/trends') {
      return _jsonResponse(<String, Object?>{
        'period': 'week',
        'windowStart': '2026-07-01',
        'windowEnd': '2026-07-07',
        'previousWindowStart': '2026-06-24',
        'previousWindowEnd': '2026-06-30',
        'aggregates': <Object?>[
          <String, Object?>{
            'kind': 'water',
            'points': <Object?>[
              <String, Object?>{
                'date': '2026-07-01',
                'recorded': true,
                'value': 250,
              },
              <String, Object?>{
                'date': '2026-07-02',
                'recorded': false,
                'value': null,
              },
            ],
            'recordedDays': 1,
            'mean': 250,
            'previousMean': null,
            'delta': null,
          },
          <String, Object?>{
            'kind': 'sleep',
            'points': <Object?>[
              <String, Object?>{
                'date': '2026-07-01',
                'recorded': true,
                'value': 7.25,
              },
              <String, Object?>{
                'date': '2026-07-02',
                'recorded': false,
                'value': null,
              },
            ],
            'recordedDays': 1,
            'mean': 7.25,
            'previousMean': null,
            'delta': null,
          },
        ],
      });
    }

    if (options.path == '/api/v1/user/record/summary') {
      return _jsonResponse(<String, Object?>{
        'summaries': <Object?>[
          <String, Object?>{
            'kind': 'meal',
            'count': 1,
            'latest': _recordJson(attachments: const <Object?>[]),
          },
        ],
      });
    }

    if (options.path.endsWith(
      '/api/v1/user/record/candidate-records/generate',
    )) {
      return _jsonResponse(<String, Object?>{
        'locale': 'zh',
        'generatedAt': '2026-07-12T08:00:00.000Z',
        'confirmationHint': '请确认',
        'items': <Object?>[],
      });
    }

    if (options.method == 'GET' && options.path == '/api/v1/user/record') {
      return _jsonResponse(<String, Object?>{
        'items': <Object?>[
          _recordJson(attachments: _lastJsonAttachments() ?? const <Object?>[]),
        ],
        'total': 1,
      });
    }

    return _jsonResponse(
      _recordJson(attachments: _lastJsonAttachments() ?? const <Object?>[]),
    );
  }

  @override
  void close({bool force = false}) {}

  List<Object?>? _lastJsonAttachments() {
    final jsonBody = requests.last.jsonBody;
    final attachments = jsonBody['attachments'];
    return attachments is List<Object?> ? attachments : null;
  }

  ResponseBody _jsonResponse(Map<String, Object?> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: const <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  Map<String, Object?> _recordJson({required List<Object?> attachments}) {
    return <String, Object?>{
      'id': 'record-1',
      'kind': 'meal',
      'healthEventId': null,
      'occurredAt': '2026-06-06',
      'occurredTime': '09:45',
      'title': 'Record',
      'value': null,
      'unit': null,
      'note': null,
      'source': 'manual',
      'payload': <String, Object?>{
        'mealAnalysis': <String, Object?>{
          'analysisStatus': 'analyzed',
          'calorieRange': <String, Object?>{
            'min': 520,
            'max': 780,
            'unit': 'kcal',
            'bucket': 'medium',
          },
          'dishes': <Object?>[
            <String, Object?>{'name': '米饭', 'source': 'model'},
            <String, Object?>{'name': '鸡胸肉', 'source': 'model'},
          ],
          'items': <Object?>[
            <String, Object?>{
              'rank': 1,
              'kind': 'protein',
              'polarity': 'good',
              'headline': '蛋白充足',
              'detail': '这一餐的蛋白质摄入充足',
            },
          ],
        },
      },
      'mealAnalysisStatus': 'analyzed',
      'mealAnalysisUpdatedAt': '2026-07-01T10:00:00.000Z',
      'mealAnalysisFailureReason': null,
      'mealHeadline': '一份米饭配鸡胸肉',
      'mealCalorieMin': 520,
      'mealCalorieMax': 780,
      'mealCalorieBucket': 'medium',
      'attachments': attachments.map((raw) {
        final attachment = raw as Map<String, Object?>;
        return <String, Object?>{
          'id': 'attachment-1',
          'kind': attachment['kind'] ?? 'image',
          'objectKey': attachment['objectKey'],
          'bucket': attachment['bucket'],
          'provider': attachment['provider'],
          'fileName': attachment['fileName'],
          'contentType': attachment['contentType'],
          'sizeBytes': attachment['sizeBytes'],
          'width': attachment['width'],
          'height': attachment['height'],
          'publicUrl': attachment['publicUrl'],
          'createdAt': '2026-06-06T00:00:00.000Z',
        };
      }).toList(),
      'createdAt': '2026-06-06T00:00:00.000Z',
      'updatedAt': '2026-06-06T00:00:00.000Z',
    };
  }
}

class _CapturedRequest {
  const _CapturedRequest({
    required this.method,
    required this.uri,
    required this.path,
    required this.headers,
    required this.extra,
    required this.bodyBytes,
  });

  final String method;
  final String uri;
  final String path;
  final Map<String, String> headers;
  final Map<String, Object?> extra;
  final List<int> bodyBytes;

  Map<String, dynamic> get jsonBody {
    if (bodyBytes.isEmpty) return const <String, dynamic>{};
    return jsonDecode(utf8.decode(bodyBytes)) as Map<String, dynamic>;
  }
}
