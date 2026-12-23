//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'habit_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HabitListResponseItems {
  /// Returns a new [HabitListResponseItems] instance.
  HabitListResponseItems({
    required this.id,

    required this.name,

    required this.targetPerDay,

    required this.active,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'targetPerDay', required: true, includeIfNull: false)
  final int targetPerDay;

  @JsonKey(name: r'active', required: true, includeIfNull: false)
  final bool active;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitListResponseItems &&
          other.id == id &&
          other.name == name &&
          other.targetPerDay == targetPerDay &&
          other.active == active &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      targetPerDay.hashCode +
      active.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory HabitListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$HabitListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$HabitListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
