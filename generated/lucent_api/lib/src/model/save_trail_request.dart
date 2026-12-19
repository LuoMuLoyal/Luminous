//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/save_trail_request_points.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_trail_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveTrailRequest {
  /// Returns a new [SaveTrailRequest] instance.
  SaveTrailRequest({required this.points});

  /// Ordered trail points (1-5000), non-decreasing timestamps.
  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<SaveTrailRequestPoints> points;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveTrailRequest && other.points == points;

  @override
  int get hashCode => points.hashCode;

  factory SaveTrailRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveTrailRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveTrailRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
