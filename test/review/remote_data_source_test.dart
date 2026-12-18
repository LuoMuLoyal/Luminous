import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/review/data/datasources/dashboard_remote.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/shared/domain/failure.dart';

void main() {
  group('ReviewDashboardRemoteDataSource', () {
    late _FakeReportAdapter adapter;
    late ReviewDashboardRemoteDataSource dataSource;

    setUp(() {
      adapter = _FakeReportAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
      dio.httpClientAdapter = adapter;
      dataSource = ReviewDashboardRemoteDataSource(
        api: lucent.ReportsApi(dio),
        dio: dio,
      );
    });

    test(
      'fetchDashboard requests dashboard endpoint and parses the resource',
      () async {
        final dashboard = await dataSource.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        );

        final request = adapter.requestAt(
          'GET',
          '/api/v1/user/reports/dashboard',
        );
        expect(request.queryParameters, containsPair('range', 'last_7_days'));
        expect(
          dashboard.range,
          lucent.ReportDashboardResponseRangeEnum.last7Days,
        );
        expect(dashboard.startDate, '2026-06-06');
        expect(dashboard.endDate, '2026-06-12');
        expect(dashboard.digestEnabled, isTrue);
        expect(
          dashboard.metrics.single.kind,
          lucent.ReportDashboardResponseMetricsKindEnum.water,
        );
        expect(dashboard.trends.single.currentValue, '1.8L');
        expect(dashboard.trends.single.presence, hasLength(7));
        expect(dashboard.findings.single.title, '饮水改善');
        expect(
          dashboard.findings.single.evidence.single.recordId,
          'rec-water-1',
        );
        expect(dashboard.findings.single.feedback?.value, 'useful');
        expect(dashboard.patterns.single.id, 'hydration_trend');
        expect(dashboard.patterns.single.title, '饮水正在回升');
      },
    );

    test(
      'submitInsightFeedback posts target and feedback to the endpoint',
      () async {
        adapter.responseData = <String, Object?>{
          'targetType': 'finding',
          'targetId': 'hydration_low',
          'feedback': 'useful',
          'updatedAt': '2026-06-12T10:00:00.000Z',
        };

        await dataSource.submitInsightFeedback(
          targetType: ReviewInsightTargetType.finding,
          targetId: 'hydration_low',
          feedback: ReviewInsightFeedback.useful,
        );

        final request = adapter.requestAt(
          'POST',
          '/api/v1/user/reports/insights/feedback',
        );
        expect(request.body, isA<String>());
        final body = jsonDecode(request.body as String) as Map<String, Object?>;
        expect(body['targetType'], 'finding');
        expect(body['targetId'], 'hydration_low');
        expect(body['feedback'], 'useful');
      },
    );

    test('throws emptyResponse failure on an empty success body', () async {
      adapter.responseData = null;

      await expectLater(
        dataSource.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        ),
        throwsA(
          isA<LucentFailure>().having(
            (failure) => failure.networkErrorCode,
            'networkErrorCode',
            NetworkErrorCode.emptyResponse,
          ),
        ),
      );
    });
  });
}

class _FakeReportAdapter implements HttpClientAdapter {
  final requests = <_CapturedReportRequest>[];

  /// Null → empty success body (the emptyResponse contract test).
  Object? responseData = <String, Object?>{
    'range': 'last_7_days',
    'startDate': '2026-06-06',
    'endDate': '2026-06-12',
    'generatedAt': '2026-06-12T10:00:00.000Z',
    'metrics': <Object?>[
      <String, Object?>{
        'kind': 'water',
        'value': '1.8',
        'unit': 'L',
        'status': 'good',
        'delta': '+0.4L',
        'direction': 'up',
        'sparkline': <num>[1.2, 1.5, 1.7, 1.6, 1.8, 1.9, 1.8],
      },
    ],
    'trends': <Object?>[
      <String, Object?>{
        'kind': 'water',
        'unit': 'L',
        'currentValue': '1.8L',
        'values': <num>[1.2, 1.5, 1.7, 1.6, 1.8, 1.9, 1.8],
        'presence': <Object?>[
          for (var day = 1; day <= 7; day++)
            <String, Object?>{'date': '2026-06-0$day', 'recorded': true},
        ],
      },
    ],
    'findings': <Object?>[
      <String, Object?>{
        'id': 'hydration_low',
        'kind': 'hydration',
        'title': '饮水改善',
        'body': '最近 7 天饮水量较前期更稳定。',
        'evidence': <Object?>[
          <String, Object?>{
            'kind': 'water',
            'date': '2026-06-08',
            'recordId': 'rec-water-1',
          },
        ],
        'feedback': 'useful',
      },
    ],
    'patterns': <Object?>[
      <String, Object?>{
        'id': 'hydration_trend',
        'kind': 'hydration',
        'title': '饮水正在回升',
        'status': 'good',
        'body': '工作日下午的补水频率更稳定。',
        'sparkline': <num>[30, 34, 38, 36, 42, 44, 43],
        'evidence': <Object?>[
          <String, Object?>{
            'kind': 'water',
            'date': '2026-06-08',
            'recordId': 'rec-water-1',
          },
        ],
        'feedback': null,
      },
    ],
    'digestEnabled': true,
  };

  _CapturedReportRequest requestAt(String method, String path) {
    return requests.singleWhere(
      (request) => request.method == method && request.path == path,
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      _CapturedReportRequest(
        method: options.method,
        path: options.path,
        queryParameters: Map<String, Object?>.from(options.queryParameters),
        body: options.data,
      ),
    );

    final body = responseData != null ? jsonEncode(responseData) : '';

    return ResponseBody.fromString(
      body,
      200,
      headers: const <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CapturedReportRequest {
  const _CapturedReportRequest({
    required this.method,
    required this.path,
    required this.queryParameters,
    this.body,
  });

  final String method;
  final String path;
  final Map<String, Object?> queryParameters;
  final Object? body;
}
