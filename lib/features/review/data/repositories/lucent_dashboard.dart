import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/database/cache_constants.dart';
import 'package:luminous/core/database/daos/review/review_dashboard.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/review/data/datasources/dashboard_remote.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/domain/repositories/dashboard.dart';
import 'package:luminous/shared/design/review_dashboard.dart';

// 文件级 typedef:生成的 dashboard metrics 来源枚举名过长
// (2026-09-03 审查 #4 纯可读性收口,不改行为)。
typedef _ObservedMetricSourcesEnum =
    lucent.ReportDashboardResponseMetricsObservedMetricSourcesEnum;

class LucentReviewDashboardRepository implements ReviewDashboardRepository {
  LucentReviewDashboardRepository({
    required this.dataSource,
    required this.dao,
    required this.style,
  });

  final ReviewDashboardRemoteDataSource dataSource;
  final ReviewDashboardDao dao;

  /// Design tokens for the dashboard view models; supplied by the composition
  /// root so this layer never imports `application/` or `core/design`.
  final ReviewDashboardTokens style;

  DateTime? _lastRefresh;

  @override
  TaskEither<LucentFailure, ReviewDashboard> fetchDashboard(
    ReviewDashboardQuery query,
  ) {
    return TaskEither.tryCatch(() async {
      final cacheKey = ReviewDashboardDao.cacheKey(
        range: query.range.name,
        startDate: query.startDate,
        endDate: query.endDate,
      );

      // 1. Check cache
      final cachedJson = await dao.fetch(cacheKey);
      if (cachedJson != null) {
        try {
          final dto = lucent.ReportDashboardResponse.fromJson(
            jsonDecode(cachedJson) as Map<String, dynamic>,
          );
          final dashboard = _mapDto(dto);
          // Background refresh (throttled) — best-effort.
          _refreshInBackground(query, cacheKey);
          return dashboard;
        } on FormatException catch (e, st) {
          appLog.warning(
            'Review dashboard cache parse failed, falling back to network',
            e,
            st,
          );
          // Fall through to network path below.
        } catch (e, st) {
          // Schema evolution (missing fields, type mismatches) throws
          // TypeError/RangeError — degrade to network instead of surfacing
          // an "unknown error" to the user.
          appLog.warning(
            'Review dashboard cache parse failed, falling back to network',
            e,
            st,
          );
          // Fall through to network path below.
        }
      }

      // 2. Cache empty → fetch from network.
      final dto = await dataSource.fetchDashboard(query);
      await dao.replace(cacheKey, jsonEncode(dto.toJson()));
      return _mapDto(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  ReviewDashboard _mapDto(lucent.ReportDashboardResponse dto) {
    final findings = dto.findings.map(_mapFinding).toList(growable: false);

    return ReviewDashboard(
      range: _mapRange(dto.range.value),
      startDate: dto.startDate,
      endDate: dto.endDate,
      generatedAt: dto.generatedAt,
      metrics: dto.metrics.map(_mapMetric).toList(growable: false),
      trends: dto.trends.map(_mapTrend).toList(growable: false),
      findings: findings,
      exportActions: style.exportActions,
      patterns: dto.patterns.map(_mapPattern).toList(growable: false),
      digestEnabled: dto.digestEnabled,
    );
  }

  void _refreshInBackground(ReviewDashboardQuery query, String cacheKey) {
    final now = DateTime.now();
    final lastRefresh = _lastRefresh;
    if (lastRefresh != null &&
        now.difference(lastRefresh) < backgroundRefreshThrottle) {
      return;
    }
    _lastRefresh = now;

    unawaited(
      Future(() async {
        try {
          final dto = await dataSource.fetchDashboard(query);
          await dao.replace(cacheKey, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Review dashboard background refresh failed: $e');
        }
      }),
    );
  }

  ReviewMetric _mapMetric(lucent.ReportDashboardResponseMetrics dto) {
    final kind = _mapDataKind(dto.kind.value);
    final observedMetric = dto.observedMetric;
    return ReviewMetric(
      kind: kind,
      iconName: _metricIconName(kind),
      color: _metricColor(kind),
      value: dto.value,
      unit: dto.unit,
      status: _mapStatus(dto.status.value),
      delta: dto.delta,
      direction: _mapDirection(dto.direction.value),
      sparkline: dto.sparkline.map((value) => value.toDouble()).toList(),
      observedMetric: observedMetric == null
          ? null
          : _mapObservedMetric(observedMetric),
    );
  }

  ReviewObservedMetric _mapObservedMetric(
    lucent.ReportDashboardResponseMetricsObservedMetric dto,
  ) {
    return ReviewObservedMetric(
      value: dto.value?.toDouble(),
      state: switch (dto.state.value) {
        'observed' => ReviewObservedMetricState.observed,
        _ => ReviewObservedMetricState.unknown,
      },
      coverage: switch (dto.coverage.value) {
        'sufficient' => ReviewObservedMetricCoverage.sufficient,
        'partial' => ReviewObservedMetricCoverage.partial,
        _ => ReviewObservedMetricCoverage.none,
      },
      sources: dto.sources.map(_mapObservedSource).toList(growable: false),
      observedCount: dto.observedCount.toInt(),
      expectedCount: dto.expectedCount?.toInt(),
      windowStart: dto.windowStart,
      windowEnd: dto.windowEnd,
    );
  }

  ReviewObservedMetricSource _mapObservedSource(
    _ObservedMetricSourcesEnum source,
  ) {
    return switch (source.value) {
      'manual' => ReviewObservedMetricSource.manual,
      'health_platform' => ReviewObservedMetricSource.healthPlatform,
      'reminder_plan' => ReviewObservedMetricSource.reminderPlan,
      'derived' => ReviewObservedMetricSource.derived,
      _ => ReviewObservedMetricSource.derived,
    };
  }

  ReviewTrendSeries _mapTrend(lucent.ReportDashboardResponseTrends dto) {
    final kind = _mapDataKind(dto.kind.value);
    final observedMetric = dto.observedMetric;
    return ReviewTrendSeries(
      kind: kind,
      color: style.metricColor(kind),
      unit: dto.unit,
      values: dto.values.map((value) => value.toDouble()).toList(),
      presence: dto.presence
          .map(
            (day) =>
                ReviewTrendPresence(date: day.date, recorded: day.recorded),
          )
          .toList(growable: false),
      currentValue: dto.currentValue,
      // 新客户端将 trends/metrics 的 observedMetric 提升为独立类型
      // （JSON 形状一致），经 JSON 往返复用 _mapObservedMetric。
      observedMetric: observedMetric == null
          ? null
          : _mapObservedMetric(
              lucent.ReportDashboardResponseMetricsObservedMetric.fromJson(
                observedMetric.toJson(),
              ),
            ),
    );
  }

  ReviewFinding _mapFinding(lucent.ReportDashboardResponseFindings dto) {
    final kind = _mapInsightKind(dto.kind.value);
    return ReviewFinding(
      id: dto.id,
      kind: kind,
      iconName: _insightIconName(kind),
      color: _insightColor(kind),
      title: dto.title,
      body: dto.body,
      evidence: dto.evidence
          .map(
            (ref) => ReviewEvidenceRef(
              kind: _mapDataKind(ref.kind.value),
              date: ref.date,
              recordId: ref.recordId,
            ),
          )
          .toList(growable: false),
      feedback: _mapInsightFeedback(dto.feedback?.value),
    );
  }

  ReviewPatternCard _mapPattern(lucent.ReportDashboardResponsePatterns dto) {
    final kind = _mapInsightKind(dto.kind.value);
    return ReviewPatternCard(
      id: dto.id,
      kind: kind,
      iconName: _insightIconName(kind),
      color: _insightColor(kind),
      title: dto.title,
      status: _mapStatus(dto.status.value),
      body: dto.body,
      sparkline: dto.sparkline.map((value) => value.toDouble()).toList(),
      evidence: dto.evidence
          .map(
            (ref) => ReviewEvidenceRef(
              kind: _mapDataKind(ref.kind.value),
              date: ref.date,
              recordId: ref.recordId,
            ),
          )
          .toList(growable: false),
      feedback: _mapInsightFeedback(dto.feedback?.value),
    );
  }

  ReviewInsightFeedback? _mapInsightFeedback(String? value) {
    return switch (value) {
      'useful' => ReviewInsightFeedback.useful,
      'not_applicable' => ReviewInsightFeedback.notApplicable,
      _ => null,
    };
  }

  ReviewDashboardRange _mapRange(String value) {
    return switch (value) {
      'last_7_days' => ReviewDashboardRange.last7Days,
      'last_30_days' => ReviewDashboardRange.last30Days,
      'custom' => ReviewDashboardRange.custom,
      _ => ReviewDashboardRange.last7Days,
    };
  }

  ReviewStatus _mapStatus(String value) {
    return switch (value) {
      'good' => ReviewStatus.good,
      'stable' => ReviewStatus.stable,
      'needs_attention' => ReviewStatus.needsAttention,
      'insufficient_data' => ReviewStatus.insufficientData,
      _ => ReviewStatus.unknown,
    };
  }

  ReviewMetricDirection _mapDirection(String value) {
    return switch (value) {
      'up' => ReviewMetricDirection.up,
      'down' => ReviewMetricDirection.down,
      'flat' => ReviewMetricDirection.flat,
      _ => ReviewMetricDirection.flat,
    };
  }

  ReviewDataKind _mapDataKind(String value) {
    return switch (value) {
      'medication' => ReviewDataKind.medication,
      'water' => ReviewDataKind.water,
      'sleep' => ReviewDataKind.sleep,
      'mood' => ReviewDataKind.mood,
      'symptom' => ReviewDataKind.symptom,
      'meal' => ReviewDataKind.meal,
      'activity' => ReviewDataKind.activity,
      _ => ReviewDataKind.general,
    };
  }

  ReviewInsightKind _mapInsightKind(String value) {
    return switch (value) {
      'medication' => ReviewInsightKind.medication,
      'hydration' => ReviewInsightKind.hydration,
      'sleep' => ReviewInsightKind.sleep,
      _ => ReviewInsightKind.general,
    };
  }

  String _metricIconName(ReviewDataKind kind) {
    return switch (kind) {
      ReviewDataKind.medication => 'tablets',
      ReviewDataKind.water => 'droplets',
      ReviewDataKind.sleep => 'moon-star',
      ReviewDataKind.mood => 'smile',
      ReviewDataKind.symptom => 'thermometer',
      ReviewDataKind.meal => 'utensils',
      ReviewDataKind.activity => 'activity',
      ReviewDataKind.general => 'heart-pulse',
    };
  }

  SemanticColor _metricColor(ReviewDataKind kind) {
    return switch (kind) {
      ReviewDataKind.medication => SemanticColor.primary,
      ReviewDataKind.water => SemanticColor.info,
      ReviewDataKind.sleep => SemanticColor.warning,
      ReviewDataKind.mood => SemanticColor.success,
      ReviewDataKind.symptom => SemanticColor.warning,
      ReviewDataKind.meal => SemanticColor.primary,
      ReviewDataKind.activity => SemanticColor.info,
      ReviewDataKind.general => SemanticColor.success,
    };
  }

  String _insightIconName(ReviewInsightKind kind) {
    return switch (kind) {
      ReviewInsightKind.medication => 'badge-check',
      ReviewInsightKind.hydration => 'droplets',
      ReviewInsightKind.sleep => 'moon-star',
      ReviewInsightKind.general => 'chart-line',
    };
  }

  SemanticColor _insightColor(ReviewInsightKind kind) {
    return switch (kind) {
      ReviewInsightKind.medication => SemanticColor.primary,
      ReviewInsightKind.hydration => SemanticColor.info,
      ReviewInsightKind.sleep => SemanticColor.warning,
      ReviewInsightKind.general => SemanticColor.success,
    };
  }

  @override
  TaskEither<LucentFailure, ReviewInsightFeedback> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) {
    return TaskEither.tryCatch(() async {
      await dataSource.submitInsightFeedback(
        targetType: targetType,
        targetId: targetId,
        feedback: feedback,
      );
      return feedback;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  Future<ReviewDashboard> get signedOutDashboard =>
      Future.value(ReviewDashboard.signedOut());
}
