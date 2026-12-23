//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'habit_checkin_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HabitCheckinListResponseItems {
  /// Returns a new [HabitCheckinListResponseItems] instance.
  HabitCheckinListResponseItems({
    required this.habitId,

    required this.date,

    required this.count,
  });

  @JsonKey(name: r'habitId', required: true, includeIfNull: false)
  final String habitId;

  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'count', required: true, includeIfNull: false)
  final int count;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitCheckinListResponseItems &&
          other.habitId == habitId &&
          other.date == date &&
          other.count == count;

  @override
  int get hashCode => habitId.hashCode + date.hashCode + count.hashCode;

  factory HabitCheckinListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$HabitCheckinListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$HabitCheckinListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
