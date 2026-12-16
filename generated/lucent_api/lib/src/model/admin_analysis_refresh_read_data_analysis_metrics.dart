//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data_analysis_metrics_observed_metric.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_analysis_refresh_read_data_analysis_metrics.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnalysisRefreshReadDataAnalysisMetrics {
  /// Returns a new [AdminAnalysisRefreshReadDataAnalysisMetrics] instance.
  AdminAnalysisRefreshReadDataAnalysisMetrics({
    required this.kind,

    required this.observedMetric,
  });

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminAnalysisRefreshReadDataAnalysisMetricsKindEnum
        .unknownDefaultOpenApi,
  )
  final AdminAnalysisRefreshReadDataAnalysisMetricsKindEnum kind;

  @JsonKey(name: r'observedMetric', required: true, includeIfNull: false)
  final AdminAnalysisRefreshReadDataAnalysisMetricsObservedMetric
  observedMetric;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnalysisRefreshReadDataAnalysisMetrics &&
          other.kind == kind &&
          other.observedMetric == observedMetric;

  @override
  int get hashCode => kind.hashCode + observedMetric.hashCode;

  factory AdminAnalysisRefreshReadDataAnalysisMetrics.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnalysisRefreshReadDataAnalysisMetricsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnalysisRefreshReadDataAnalysisMetricsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnalysisRefreshReadDataAnalysisMetricsKindEnum {
  @JsonValue(r'medication')
  medication(r'medication'),
  @JsonValue(r'water')
  water(r'water'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminAnalysisRefreshReadDataAnalysisMetricsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
