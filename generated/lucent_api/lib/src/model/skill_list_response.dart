//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/skill_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'skill_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkillListResponse {
  /// Returns a new [SkillListResponse] instance.
  SkillListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<SkillListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory SkillListResponse.fromJson(Map<String, dynamic> json) =>
      _$SkillListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SkillListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
