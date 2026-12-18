import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:luminous/shared/domain/semantic.dart';

part 'dashboard.freezed.dart';

enum ReviewDashboardRange {
  last7Days('last_7_days'),
  last30Days('last_30_days'),
  custom('custom');

  const ReviewDashboardRange(this.apiValue);

  final String apiValue;
}

enum ReviewObservedMetricState { observed, unknown }

enum ReviewObservedMetricCoverage { sufficient, partial, none }

enum ReviewObservedMetricSource {
  manual,
  healthPlatform,
  reminderPlan,
  derived,
}

class ReviewObservedMetric {
  const ReviewObservedMetric({
    required this.value,
    required this.state,
    required this.coverage,
    required this.sources,
    required this.observedCount,
    required this.expectedCount,
    required this.windowStart,
    required this.windowEnd,
  });

  final double? value;
  final ReviewObservedMetricState state;
  final ReviewObservedMetricCoverage coverage;
  final List<ReviewObservedMetricSource> sources;
  final int observedCount;
  final int? expectedCount;
  final String windowStart;
  final String windowEnd;
}

@freezed
abstract class ReviewDashboardQuery with _$ReviewDashboardQuery {
  const factory ReviewDashboardQuery({
    required ReviewDashboardRange range,
    DateTime? startDate,
    DateTime? endDate,
  }) = _ReviewDashboardQuery;

  const ReviewDashboardQuery._();

  bool get isCustom => range == ReviewDashboardRange.custom;
}

@freezed
abstract class ReviewDashboard with _$ReviewDashboard {
  const factory ReviewDashboard({
    required ReviewDashboardRange range,
    required String startDate,
    required String endDate,
    required String generatedAt,
    required List<ReviewMetric> metrics,
    required List<ReviewTrendSeries> trends,
    required List<ReviewFinding> findings,
    required List<ReviewExportAction> exportActions,
    required List<ReviewPatternCard> patterns,
    required bool digestEnabled,
  }) = _ReviewDashboard;

  /// A minimal dashboard for signed-out users with no real or mock data.
  static ReviewDashboard signedOut() => const ReviewDashboard(
    range: ReviewDashboardRange.last7Days,
    startDate: '----.--.--',
    endDate: '----.--.--',
    generatedAt: '',
    metrics: <ReviewMetric>[],
    trends: <ReviewTrendSeries>[],
    findings: <ReviewFinding>[],
    exportActions: <ReviewExportAction>[],
    patterns: <ReviewPatternCard>[],
    digestEnabled: false,
  );
}

/// One auditable reference behind a finding or pattern.
@immutable
class ReviewEvidenceRef {
  const ReviewEvidenceRef({
    required this.kind,
    required this.date,
    this.recordId,
  });

  /// Tracked dimension the evidence belongs to.
  final ReviewDataKind kind;

  /// Calendar date of the observation (`YYYY-MM-DD`).
  final String date;

  /// Daily record id when the evidence comes from a daily record; null for
  /// plan-derived evidence such as dose slots.
  final String? recordId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewEvidenceRef &&
          other.kind == kind &&
          other.date == date &&
          other.recordId == recordId;

  @override
  int get hashCode => Object.hash(kind, date, recordId);
}

/// Whether one calendar day in a trend window has an observation.
@immutable
class ReviewTrendPresence {
  const ReviewTrendPresence({required this.date, required this.recorded});

  final String date;
  final bool recorded;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewTrendPresence &&
          other.date == date &&
          other.recorded == recorded;

  @override
  int get hashCode => Object.hash(date, recorded);
}

@freezed
abstract class ReviewMetric with _$ReviewMetric {
  const factory ReviewMetric({
    required ReviewDataKind kind,
    required String iconName,
    required SemanticColor color,
    required String value,
    required String unit,
    required ReviewStatus status,
    required String delta,
    required ReviewMetricDirection direction,
    required List<double> sparkline,
    ReviewObservedMetric? observedMetric,
  }) = _ReviewMetric;
}

enum ReviewMetricDirection { up, down, flat }

@freezed
abstract class ReviewTrendSeries with _$ReviewTrendSeries {
  const factory ReviewTrendSeries({
    required ReviewDataKind kind,
    required SemanticColor color,
    required String unit,
    required List<double> values,
    required String currentValue,

    /// One entry per calendar day in the requested window; empty for legacy
    /// local fixtures that predate presence support.
    required List<ReviewTrendPresence> presence,
    ReviewObservedMetric? observedMetric,
  }) = _ReviewTrendSeries;
}

@freezed
abstract class ReviewFinding with _$ReviewFinding {
  const factory ReviewFinding({
    /// 后端的**稳定规则标识**（`hydration_low` / `medication_stable` /
    /// `sleep_insufficient`）。跨请求、跨语言不变，可安全引用。
    ///
    /// 生成式 UI 的 `finding` catalog item 只接受这个 id：agent 能选「展示哪
    /// 一条」，文案仍由这里的 [title] / [body] 原样提供。**不要用 [kind] 代替**
    /// ——多条规则共用同一个 kind，kind 无法唯一标识一条 finding。
    required String id,
    required ReviewInsightKind kind,
    required String iconName,
    required SemanticColor color,
    required String title,
    required String body,
    required List<ReviewEvidenceRef> evidence,
    ReviewInsightFeedback? feedback,
  }) = _ReviewFinding;
}

@freezed
abstract class ReviewExportAction with _$ReviewExportAction {
  const factory ReviewExportAction({
    required ReviewExportKind kind,
    required String iconName,
    required SemanticColor color,
  }) = _ReviewExportAction;
}

@freezed
abstract class ReviewPatternCard with _$ReviewPatternCard {
  const factory ReviewPatternCard({
    /// Stable identifier of this pattern, e.g. `hydration_trend`.
    required String id,
    required ReviewInsightKind kind,
    required String iconName,
    required SemanticColor color,
    required String title,
    required ReviewStatus status,
    required String body,
    required List<double> sparkline,
    required List<ReviewEvidenceRef> evidence,
    ReviewInsightFeedback? feedback,
  }) = _ReviewPatternCard;
}

enum ReviewStatus { good, stable, needsAttention, insufficientData, unknown }

enum ReviewDataKind {
  medication,
  water,
  sleep,
  mood,
  symptom,
  meal,
  activity,
  general,
}

enum ReviewInsightKind { medication, hydration, sleep, general }

enum ReviewExportKind { hospital, monthly, print, clinicShare }

/// Whether feedback targets a finding or a pattern.
enum ReviewInsightTargetType { finding, pattern }

/// Durable feedback the user can leave on a finding or pattern.
enum ReviewInsightFeedback { useful, notApplicable }
