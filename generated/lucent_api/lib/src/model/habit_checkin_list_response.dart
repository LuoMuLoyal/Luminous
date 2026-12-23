//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/habit_checkin_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'habit_checkin_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HabitCheckinListResponse {
  /// Returns a new [HabitCheckinListResponse] instance.
  HabitCheckinListResponse({required this.items, required this.total});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<HabitCheckinListResponseItems> items;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitCheckinListResponse &&
          other.items == items &&
          other.total == total;

  @override
  int get hashCode => items.hashCode + total.hashCode;

  factory HabitCheckinListResponse.fromJson(Map<String, dynamic> json) =>
      _$HabitCheckinListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HabitCheckinListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
