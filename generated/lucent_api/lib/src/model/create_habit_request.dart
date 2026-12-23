//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_habit_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateHabitRequest {
  /// Returns a new [CreateHabitRequest] instance.
  CreateHabitRequest({required this.name, this.targetPerDay, this.active});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: 1
  // maximum: 50
  @JsonKey(name: r'targetPerDay', required: false, includeIfNull: false)
  final int? targetPerDay;

  @JsonKey(name: r'active', required: false, includeIfNull: false)
  final bool? active;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateHabitRequest &&
          other.name == name &&
          other.targetPerDay == targetPerDay &&
          other.active == active;

  @override
  int get hashCode => name.hashCode + targetPerDay.hashCode + active.hashCode;

  factory CreateHabitRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateHabitRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateHabitRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
