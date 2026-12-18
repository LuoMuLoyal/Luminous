import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/app/composition/tokens/review_style.dart';
import 'package:luminous/core/database/daos/review/review_dashboard.dart';
import 'package:luminous/features/review/data/datasources/dashboard_remote.dart';
import 'package:luminous/features/review/data/repositories/lucent_dashboard.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/task_either.dart';

void main() {
  test(
    'Lucent report repository maps insufficient sleep data into domain state',
    () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _FakeReviewDashboardRemoteDataSource(
          _dashboardDto(
            digestEnabled: false,
            findings: [
              lucent.ReportDashboardResponseFindings(
                id: 'sleep_insufficient',
                kind: lucent.ReportDashboardResponseFindingsKindEnum.sleep,
                title: '睡眠数据不足',
                body: '最近 7 天还没有睡眠记录。',
                evidence: const [],
                feedback: null,
              ),
            ],
            metrics: [
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.sleep,
                value: '--',
                unit: 'h',
                status: lucent
                    .ReportDashboardResponseMetricsStatusEnum
                    .insufficientData,
                delta: '--',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.flat,
                sparkline: [0, 0, 0, 0, 0, 0, 0],
              ),
            ],
            patterns: [
              lucent.ReportDashboardResponsePatterns(
                id: 'sleep_insufficient',
                kind: lucent.ReportDashboardResponsePatternsKindEnum.sleep,
                title: '等待睡眠数据',
                status: lucent
                    .ReportDashboardResponsePatternsStatusEnum
                    .insufficientData,
                body: '补齐睡眠合同后再输出睡眠模式。',
                sparkline: [0, 0, 0, 0, 0, 0, 0],
                evidence: const [],
                feedback: null,
              ),
            ],
            trends: [
              lucent.ReportDashboardResponseTrends(
                kind: lucent.ReportDashboardResponseTrendsKindEnum.sleep,
                unit: 'h',
                currentValue: '--',
                values: [0, 0, 0, 0, 0, 0, 0],
                presence: const [],
              ),
            ],
          ),
        ),
      );

      final dashboard = await expectTaskRight(
        repository.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        ),
      );

      expect(dashboard.metrics.single.kind, ReviewDataKind.sleep);
      expect(dashboard.metrics.single.status, ReviewStatus.insufficientData);
      expect(dashboard.metrics.single.direction, ReviewMetricDirection.flat);
      expect(dashboard.trends.single.kind, ReviewDataKind.sleep);
      expect(dashboard.trends.single.currentValue, '--');
      expect(dashboard.findings.single.kind, ReviewInsightKind.sleep);
      expect(dashboard.patterns.single.status, ReviewStatus.insufficientData);
      expect(dashboard.digestEnabled, isFalse);
    },
  );

  test(
    'Lucent report repository uses ai summary mode and truncates summary findings',
    () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _FakeReviewDashboardRemoteDataSource(
          _dashboardDto(
            digestEnabled: true,
            findings: [
              for (var index = 1; index <= 4; index += 1)
                lucent.ReportDashboardResponseFindings(
                  id: 'hydration_low_$index',
                  kind:
                      lucent.ReportDashboardResponseFindingsKindEnum.hydration,
                  title: '发现$index',
                  body: '正文$index',
                  evidence: const [],
                  feedback: null,
                ),
            ],
            metrics: [
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.medication,
                value: '93',
                unit: '%',
                status: lucent.ReportDashboardResponseMetricsStatusEnum.good,
                delta: '9%',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.up,
                sparkline: [80, 88, 92, 89, 93, 88, 93],
              ),
            ],
            patterns: [
              lucent.ReportDashboardResponsePatterns(
                id: 'medication_stable',
                kind: lucent.ReportDashboardResponsePatternsKindEnum.medication,
                title: '用药依从性稳定',
                status: lucent.ReportDashboardResponsePatternsStatusEnum.good,
                body: '近 7 天按计划完成率较高。',
                sparkline: [48, 50, 47, 52, 49, 51, 58],
                evidence: const [],
                feedback: null,
              ),
            ],
            trends: [
              lucent.ReportDashboardResponseTrends(
                kind: lucent.ReportDashboardResponseTrendsKindEnum.medication,
                unit: '%',
                currentValue: '93%',
                values: [80, 88, 92, 89, 93, 88, 93],
                presence: const [],
              ),
            ],
          ),
        ),
      );

      final dashboard = await expectTaskRight(
        repository.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        ),
      );

      expect(dashboard.digestEnabled, isTrue);
      expect(
        dashboard.exportActions.map((action) => action.kind).toList(),
        const [
          ReviewExportKind.hospital,
          ReviewExportKind.monthly,
          ReviewExportKind.print,
          ReviewExportKind.clinicShare,
        ],
      );
      expect(dashboard.metrics.single.status, ReviewStatus.good);
      expect(dashboard.metrics.single.direction, ReviewMetricDirection.up);
      expect(dashboard.patterns.single.kind, ReviewInsightKind.medication);
    },
  );

  test('Lucent report repository prefers generated observed metric', () async {
    final repository = LucentReviewDashboardRepository(
      style: const ReviewDashboardStyle(),
      dao: _FakeReviewDashboardDao(),
      dataSource: _FakeReviewDashboardRemoteDataSource(
        _dashboardDto(
          digestEnabled: false,
          findings: const [],
          patterns: const [],
          trends: const [],
          metrics: [
            lucent.ReportDashboardResponseMetrics(
              kind: lucent.ReportDashboardResponseMetricsKindEnum.water,
              value: '999',
              unit: 'ml',
              status: lucent.ReportDashboardResponseMetricsStatusEnum.good,
              delta: '999',
              direction: lucent.ReportDashboardResponseMetricsDirectionEnum.up,
              sparkline: [999],
              observedMetric: lucent.ReportDashboardResponseMetricsObservedMetric(
                value: 0,
                state: lucent
                    .ReportDashboardResponseMetricsObservedMetricStateEnum
                    .observed,
                coverage: lucent
                    .ReportDashboardResponseMetricsObservedMetricCoverageEnum
                    .sufficient,
                sources: [
                  lucent
                      .ReportDashboardResponseMetricsObservedMetricSourcesEnum
                      .manual,
                ],
                observedCount: 1,
                expectedCount: null,
                windowStart: '2026-08-05',
                windowEnd: '2026-08-11',
              ),
            ),
          ],
        ),
      ),
    );

    final dashboard = await expectTaskRight(
      repository.fetchDashboard(
        const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
      ),
    );

    final metric = dashboard.metrics.single;
    expect(metric.value, '999');
    expect(metric.observedMetric?.value, 0);
    expect(
      metric.observedMetric?.coverage,
      ReviewObservedMetricCoverage.sufficient,
    );
  });

  test(
    'Lucent report repository keeps scalar fallback when observed metric is absent',
    () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _FakeReviewDashboardRemoteDataSource(
          _dashboardDto(
            digestEnabled: false,
            findings: const [],
            patterns: const [],
            trends: const [],
            metrics: [
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.water,
                value: '500',
                unit: 'ml',
                status: lucent.ReportDashboardResponseMetricsStatusEnum.good,
                delta: '10%',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.up,
                sparkline: [500],
              ),
            ],
          ),
        ),
      );

      final dashboard = await expectTaskRight(
        repository.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        ),
      );

      expect(dashboard.metrics.single.value, '500');
      expect(dashboard.metrics.single.observedMetric, isNull);
    },
  );

  test(
    'maps expanded dimensions, daily presence, evidence and feedback',
    () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _FakeReviewDashboardRemoteDataSource(
          _dashboardDto(
            digestEnabled: false,
            metrics: [
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.mood,
                value: '4.2',
                unit: '/5',
                status: lucent.ReportDashboardResponseMetricsStatusEnum.good,
                delta: '+0.3',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.up,
                sparkline: [3.9, 4.0, 4.2],
              ),
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.symptom,
                value: '2',
                unit: '/3',
                status: lucent
                    .ReportDashboardResponseMetricsStatusEnum
                    .needsAttention,
                delta: '-1',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.down,
                sparkline: [3, 2, 2],
              ),
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.meal,
                value: '2',
                unit: '次',
                status: lucent.ReportDashboardResponseMetricsStatusEnum.stable,
                delta: '0',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.flat,
                sparkline: [1, 2, 2],
              ),
              lucent.ReportDashboardResponseMetrics(
                kind: lucent.ReportDashboardResponseMetricsKindEnum.activity,
                value: '3',
                unit: '次',
                status: lucent.ReportDashboardResponseMetricsStatusEnum.good,
                delta: '+1',
                direction:
                    lucent.ReportDashboardResponseMetricsDirectionEnum.up,
                sparkline: [2, 2, 3],
              ),
            ],
            trends: [
              lucent.ReportDashboardResponseTrends(
                kind: lucent.ReportDashboardResponseTrendsKindEnum.mood,
                unit: '/5',
                currentValue: '4.2',
                values: [4.0, 4.2],
                presence: [
                  lucent.ReportDashboardResponseTrendsPresence(
                    date: '2026-06-06',
                    recorded: false,
                  ),
                  lucent.ReportDashboardResponseTrendsPresence(
                    date: '2026-06-07',
                    recorded: true,
                  ),
                  lucent.ReportDashboardResponseTrendsPresence(
                    date: '2026-06-08',
                    recorded: false,
                  ),
                  lucent.ReportDashboardResponseTrendsPresence(
                    date: '2026-06-09',
                    recorded: true,
                  ),
                ],
              ),
            ],
            findings: [
              lucent.ReportDashboardResponseFindings(
                id: 'hydration_low',
                kind: lucent.ReportDashboardResponseFindingsKindEnum.hydration,
                title: '饮水偏低',
                body: '有几天未达到目标。',
                evidence: [
                  lucent.ReportDashboardResponseFindingsEvidence(
                    kind: lucent
                        .ReportDashboardResponseFindingsEvidenceKindEnum
                        .water,
                    date: '2026-06-08',
                    recordId: 'rec-water-1',
                  ),
                ],
                feedback:
                    lucent.ReportDashboardResponseFindingsFeedbackEnum.useful,
              ),
            ],
            patterns: [
              lucent.ReportDashboardResponsePatterns(
                id: 'hydration_trend',
                kind: lucent.ReportDashboardResponsePatternsKindEnum.hydration,
                title: '饮水回升',
                status: lucent.ReportDashboardResponsePatternsStatusEnum.good,
                body: '近期饮水更稳定。',
                sparkline: [1, 2, 3],
                evidence: [
                  lucent.ReportDashboardResponsePatternsEvidence(
                    kind: lucent
                        .ReportDashboardResponsePatternsEvidenceKindEnum
                        .medication,
                    date: '2026-06-09',
                    recordId: null,
                  ),
                ],
                feedback: lucent
                    .ReportDashboardResponsePatternsFeedbackEnum
                    .notApplicable,
              ),
            ],
          ),
        ),
      );

      final dashboard = await expectTaskRight(
        repository.fetchDashboard(
          const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
        ),
      );

      expect(dashboard.metrics.map((metric) => metric.kind).toList(), const [
        ReviewDataKind.mood,
        ReviewDataKind.symptom,
        ReviewDataKind.meal,
        ReviewDataKind.activity,
      ]);
      expect(dashboard.metrics.first.iconName, 'smile');
      expect(dashboard.metrics[1].iconName, 'thermometer');
      expect(dashboard.metrics[2].iconName, 'utensils');
      expect(dashboard.metrics[3].iconName, 'activity');

      final trend = dashboard.trends.single;
      expect(trend.kind, ReviewDataKind.mood);
      expect(trend.presence, const [
        ReviewTrendPresence(date: '2026-06-06', recorded: false),
        ReviewTrendPresence(date: '2026-06-07', recorded: true),
        ReviewTrendPresence(date: '2026-06-08', recorded: false),
        ReviewTrendPresence(date: '2026-06-09', recorded: true),
      ]);

      final finding = dashboard.findings.single;
      expect(finding.id, 'hydration_low');
      expect(finding.evidence, const [
        ReviewEvidenceRef(
          kind: ReviewDataKind.water,
          date: '2026-06-08',
          recordId: 'rec-water-1',
        ),
      ]);
      expect(finding.feedback, ReviewInsightFeedback.useful);

      final pattern = dashboard.patterns.single;
      expect(pattern.id, 'hydration_trend');
      expect(pattern.evidence, const [
        ReviewEvidenceRef(
          kind: ReviewDataKind.medication,
          date: '2026-06-09',
          recordId: null,
        ),
      ]);
      expect(pattern.feedback, ReviewInsightFeedback.notApplicable);
    },
  );

  group('submitInsightFeedback', () {
    test(
      'delegates target and feedback through the remote data source',
      () async {
        final remote = _RecordingFeedbackRemoteDataSource();
        final repository = LucentReviewDashboardRepository(
          style: const ReviewDashboardStyle(),
          dao: _FakeReviewDashboardDao(),
          dataSource: remote,
        );

        final saved = await expectTaskRight(
          repository.submitInsightFeedback(
            targetType: ReviewInsightTargetType.pattern,
            targetId: 'hydration_trend',
            feedback: ReviewInsightFeedback.notApplicable,
          ),
        );

        expect(saved, ReviewInsightFeedback.notApplicable);
        expect(remote.targetType, ReviewInsightTargetType.pattern);
        expect(remote.targetId, 'hydration_trend');
        expect(remote.feedback, ReviewInsightFeedback.notApplicable);
      },
    );

    test('maps transport failures to Left(unknown)', () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _RecordingFeedbackRemoteDataSource(
          error: StateError('offline'),
        ),
      );

      final failure = await expectTaskLeft(
        repository.submitInsightFeedback(
          targetType: ReviewInsightTargetType.finding,
          targetId: 'hydration_low',
          feedback: ReviewInsightFeedback.useful,
        ),
      );

      expect(failure.kind, LucentFailureKind.unknown);
      expect(failure.cause, isA<StateError>());
    });
  });

  group('LucentReviewDashboardRepository – failure branches', () {
    const query = ReviewDashboardQuery(range: ReviewDashboardRange.last7Days);

    test('network failure maps to Left(network)', () async {
      final repository = LucentReviewDashboardRepository(
        style: const ReviewDashboardStyle(),
        dao: _FakeReviewDashboardDao(),
        dataSource: _FakeReviewDashboardRemoteDataSource(
          _dashboardDto(
            digestEnabled: false,
            metrics: const [],
            trends: const [],
            findings: const [],
            patterns: const [],
          ),
          error: DioException(
            requestOptions: RequestOptions(
              path: '/api/v1/user/reports/dashboard',
            ),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final failure = await expectTaskLeft(repository.fetchDashboard(query));
      expect(failure.kind, LucentFailureKind.network);
      expect(failure.networkErrorCode, NetworkErrorCode.connectionTimeout);
    });

    test(
      'server business failure keeps Problem Details code and status',
      () async {
        final repository = LucentReviewDashboardRepository(
          style: const ReviewDashboardStyle(),
          dao: _FakeReviewDashboardDao(),
          dataSource: _FakeReviewDashboardRemoteDataSource(
            _dashboardDto(
              digestEnabled: false,
              metrics: const [],
              trends: const [],
              findings: const [],
              patterns: const [],
            ),
            error: DioException(
              requestOptions: RequestOptions(
                path: '/api/v1/user/reports/dashboard',
              ),
              response: Response(
                requestOptions: RequestOptions(
                  path: '/api/v1/user/reports/dashboard',
                ),
                statusCode: 404,
                headers: Headers.fromMap({
                  Headers.contentTypeHeader: ['application/problem+json'],
                }),
                data: <String, Object?>{
                  'type': 'about:blank',
                  'title': 'Not Found',
                  'status': 404,
                  'detail': '报告不存在',
                  'code': 'REPORT_NOT_FOUND',
                },
              ),
              type: DioExceptionType.badResponse,
            ),
          ),
        );

        final failure = await expectTaskLeft(repository.fetchDashboard(query));
        expect(failure.code, 'REPORT_NOT_FOUND');
        expect(failure.statusCode, 404);
        expect(failure.kind, LucentFailureKind.business);
      },
    );

    test(
      'empty success response body maps to Left(network/emptyResponse)',
      () async {
        final repository = LucentReviewDashboardRepository(
          style: const ReviewDashboardStyle(),
          dao: _FakeReviewDashboardDao(),
          dataSource: _FakeReviewDashboardRemoteDataSource(
            _dashboardDto(
              digestEnabled: false,
              metrics: const [],
              trends: const [],
              findings: const [],
              patterns: const [],
            ),
            error: LucentFailure.network(
              message: 'API 返回空响应体（fetchDashboard）',
              networkErrorCode: NetworkErrorCode.emptyResponse,
            ),
          ),
        );

        final failure = await expectTaskLeft(repository.fetchDashboard(query));
        expect(failure.kind, LucentFailureKind.network);
        expect(failure.networkErrorCode, NetworkErrorCode.emptyResponse);
      },
    );

    test(
      'non problem+json error body keeps FormatException from .run()',
      () async {
        final repository = LucentReviewDashboardRepository(
          style: const ReviewDashboardStyle(),
          dao: _FakeReviewDashboardDao(),
          dataSource: _FakeReviewDashboardRemoteDataSource(
            _dashboardDto(
              digestEnabled: false,
              metrics: const [],
              trends: const [],
              findings: const [],
              patterns: const [],
            ),
            error: DioException(
              requestOptions: RequestOptions(
                path: '/api/v1/user/reports/dashboard',
              ),
              response: Response(
                requestOptions: RequestOptions(
                  path: '/api/v1/user/reports/dashboard',
                ),
                statusCode: 500,
                headers: Headers.fromMap({
                  Headers.contentTypeHeader: ['text/html'],
                }),
                data: '<html>oops</html>',
              ),
              type: DioExceptionType.badResponse,
            ),
          ),
        );

        await expectLater(
          repository.fetchDashboard(query).run(),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test(
      'unexpected exception maps to Left(unknown) with cause preserved',
      () async {
        final repository = LucentReviewDashboardRepository(
          style: const ReviewDashboardStyle(),
          dao: _FakeReviewDashboardDao(),
          dataSource: _FakeReviewDashboardRemoteDataSource(
            _dashboardDto(
              digestEnabled: false,
              metrics: const [],
              trends: const [],
              findings: const [],
              patterns: const [],
            ),
            error: StateError('boom'),
          ),
        );

        final failure = await expectTaskLeft(repository.fetchDashboard(query));
        expect(failure.kind, LucentFailureKind.unknown);
        expect(failure.cause, isA<StateError>());
      },
    );
  });
}

class _FakeReviewDashboardDao implements ReviewDashboardDao {
  @override
  Future<String?> fetch(String cacheKey) async => null;

  @override
  Future<void> replace(String cacheKey, String jsonData) async {}

  @override
  Future<void> clear() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReviewDashboardRemoteDataSource
    extends ReviewDashboardRemoteDataSource {
  _FakeReviewDashboardRemoteDataSource(this._dto, {this.error})
    : super(
        api: lucent.ReportsApi(Dio(BaseOptions())),
        dio: Dio(BaseOptions()),
      );

  final lucent.ReportDashboardResponse _dto;
  Object? error;

  @override
  Future<lucent.ReportDashboardResponse> fetchDashboard(
    ReviewDashboardQuery query,
  ) async {
    if (error != null) {
      // ignore: only_throw_errors
      throw error!;
    }
    return _dto;
  }
}

class _RecordingFeedbackRemoteDataSource
    extends _FakeReviewDashboardRemoteDataSource {
  _RecordingFeedbackRemoteDataSource({super.error})
    : super(
        _dashboardDto(
          digestEnabled: false,
          metrics: const [],
          trends: const [],
          findings: const [],
          patterns: const [],
        ),
      );

  ReviewInsightTargetType? targetType;
  String? targetId;
  ReviewInsightFeedback? feedback;

  @override
  Future<void> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) async {
    if (error != null) {
      // ignore: only_throw_errors
      throw error!;
    }
    this.targetType = targetType;
    this.targetId = targetId;
    this.feedback = feedback;
  }
}

lucent.ReportDashboardResponse _dashboardDto({
  required bool digestEnabled,
  required List<lucent.ReportDashboardResponseMetrics> metrics,
  required List<lucent.ReportDashboardResponseTrends> trends,
  required List<lucent.ReportDashboardResponseFindings> findings,
  required List<lucent.ReportDashboardResponsePatterns> patterns,
}) {
  return lucent.ReportDashboardResponse(
    range: lucent.ReportDashboardResponseRangeEnum.last7Days,
    startDate: '2026-06-06',
    endDate: '2026-06-12',
    generatedAt: '2026-06-12T10:00:00.000Z',
    metrics: metrics,
    trends: trends,
    findings: findings,
    patterns: patterns,
    digestEnabled: digestEnabled,
  );
}
