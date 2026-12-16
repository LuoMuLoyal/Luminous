//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_analysis_refresh_data_metrics_observed_metric.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_analysis_refresh_data_metrics.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnalysisRefreshDataMetrics {
  /// Returns a new [AdminAnalysisRefreshDataMetrics] instance.
  AdminAnalysisRefreshDataMetrics({
    required this.kind,

    required this.observedMetric,
  });

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminAnalysisRefreshDataMetricsKindEnum.unknownDefaultOpenApi,
  )
  final AdminAnalysisRefreshDataMetricsKindEnum kind;

  @JsonKey(name: r'observedMetric', required: true, includeIfNull: false)
  final AdminAnalysisRefreshDataMetricsObservedMetric observedMetric;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnalysisRefreshDataMetrics &&
          other.kind == kind &&
          other.observedMetric == observedMetric;

  @override
  int get hashCode => kind.hashCode + observedMetric.hashCode;

  factory AdminAnalysisRefreshDataMetrics.fromJson(Map<String, dynamic> json) =>
      _$AdminAnalysisRefreshDataMetricsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnalysisRefreshDataMetricsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminAnalysisRefreshDataMetricsKindEnum {
  @JsonValue(r'medication')
  medication(r'medication'),
  @JsonValue(r'water')
  water(r'water'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminAnalysisRefreshDataMetricsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
