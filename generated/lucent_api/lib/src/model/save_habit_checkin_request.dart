//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_habit_checkin_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveHabitCheckinRequest {
  /// Returns a new [SaveHabitCheckinRequest] instance.
  SaveHabitCheckinRequest({required this.count});

  // minimum: 0
  // maximum: 999
  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveHabitCheckinRequest && other.count == count;

  @override
  int get hashCode => count.hashCode;

  factory SaveHabitCheckinRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveHabitCheckinRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveHabitCheckinRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
