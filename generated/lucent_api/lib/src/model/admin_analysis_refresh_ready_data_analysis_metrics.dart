//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_metrics_observed_metric.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_analysis_refresh_ready_data_analysis_metrics.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnalysisRefreshReadyDataAnalysisMetrics {
  /// Returns a new [AdminAnalysisRefreshReadyDataAnalysisMetrics] instance.
  AdminAnalysisRefreshReadyDataAnalysisMetrics({
    required this.kind,

    required this.observedMetric,
  });

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminAnalysisRefreshReadyDataAnalysisMetricsKindEnum
        .unknownDefaultOpenApi,
  )
  final AdminAnalysisRefreshReadyDataAnalysisMetricsKindEnum kind;

  @JsonKey(name: r'observedMetric', required: true, includeIfNull: false)
  final AdminAnalysisRefreshReadyDataAnalysisMetricsObservedMetric
  observedMetric;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnalysisRefreshReadyDataAnalysisMetrics &&
          other.kind == kind &&
          other.observedMetric == observedMetric;

  @override
  int get hashCode => kind.hashCode + observedMetric.hashCode;

  factory AdminAnalysisRefreshReadyDataAnalysisMetrics.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnalysisRefreshReadyDataAnalysisMetricsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnalysisRefreshReadyDataAnalysisMetricsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnalysisRefreshReadyDataAnalysisMetricsKindEnum {
  @JsonValue(r'medication')
  medication(r'medication'),
  @JsonValue(r'water')
  water(r'water'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminAnalysisRefreshReadyDataAnalysisMetricsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
