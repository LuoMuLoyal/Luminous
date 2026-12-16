//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_admin_skill_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateAdminSkillRequest {
  /// Returns a new [UpdateAdminSkillRequest] instance.
  UpdateAdminSkillRequest({this.enabled, this.name, this.description});

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateAdminSkillRequest &&
          other.enabled == enabled &&
          other.name == name &&
          other.description == description;

  @override
  int get hashCode => enabled.hashCode + name.hashCode + description.hashCode;

  factory UpdateAdminSkillRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateAdminSkillRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAdminSkillRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
