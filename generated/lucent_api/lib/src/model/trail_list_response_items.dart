//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'trail_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrailListResponseItems {
  /// Returns a new [TrailListResponseItems] instance.
  TrailListResponseItems({
    required this.recordId,

    required this.occurredAt,

    required this.pointCount,

    required this.startedAt,

    required this.endedAt,

    required this.updatedAt,
  });

  /// Owning activity record id.
  @JsonKey(name: r'recordId', required: true, includeIfNull: false)
  final String recordId;

  /// Activity record date in YYYY-MM-DD format.
  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final String occurredAt;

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

  /// Updated at (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrailListResponseItems &&
          other.recordId == recordId &&
          other.occurredAt == occurredAt &&
          other.pointCount == pointCount &&
          other.startedAt == startedAt &&
          other.endedAt == endedAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      recordId.hashCode +
      occurredAt.hashCode +
      pointCount.hashCode +
      (startedAt == null ? 0 : startedAt.hashCode) +
      (endedAt == null ? 0 : endedAt.hashCode) +
      updatedAt.hashCode;

  factory TrailListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$TrailListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$TrailListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
