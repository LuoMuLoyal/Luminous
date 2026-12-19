//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/trail_response_points.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'trail_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrailResponse {
  /// Returns a new [TrailResponse] instance.
  TrailResponse({
    required this.recordId,

    required this.points,

    required this.pointCount,

    required this.startedAt,

    required this.endedAt,

    required this.createdAt,

    required this.updatedAt,
  });

  /// Owning activity record id.
  @JsonKey(name: r'recordId', required: true, includeIfNull: false)
  final String recordId;

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<TrailResponsePoints> points;

  /// Number of points in the trail.
  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'pointCount', required: true, includeIfNull: false)
  final int pointCount;

  /// First point timestamp (ISO 8601).
  @JsonKey(name: r'startedAt', required: true, includeIfNull: true)
  final String? startedAt;

  /// Last point timestamp (ISO 8601).
  @JsonKey(name: r'endedAt', required: true, includeIfNull: true)
  final String? endedAt;

  /// Created at (ISO 8601).
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Updated at (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrailResponse &&
          other.recordId == recordId &&
          other.points == points &&
          other.pointCount == pointCount &&
          other.startedAt == startedAt &&
          other.endedAt == endedAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      recordId.hashCode +
      points.hashCode +
      pointCount.hashCode +
      (startedAt == null ? 0 : startedAt.hashCode) +
      (endedAt == null ? 0 : endedAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory TrailResponse.fromJson(Map<String, dynamic> json) =>
      _$TrailResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TrailResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
