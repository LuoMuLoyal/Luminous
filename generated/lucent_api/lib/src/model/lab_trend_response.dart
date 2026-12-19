//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/lab_trend_response_series.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_trend_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabTrendResponse {
  /// Returns a new [LabTrendResponse] instance.
  LabTrendResponse({required this.series, required this.total});

  @JsonKey(name: r'series', required: true, includeIfNull: false)
  final List<LabTrendResponseSeries> series;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabTrendResponse &&
          other.series == series &&
          other.total == total;

  @override
  int get hashCode => series.hashCode + total.hashCode;

  factory LabTrendResponse.fromJson(Map<String, dynamic> json) =>
      _$LabTrendResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LabTrendResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
