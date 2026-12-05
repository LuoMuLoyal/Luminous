//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_skill_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateSkillRequest {
  /// Returns a new [UpdateSkillRequest] instance.
  UpdateSkillRequest({
    this.name,

    this.description,

    this.body,

    this.allowedTools,

    this.enabled,
  });

  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'body', required: false, includeIfNull: false)
  final String? body;

  @JsonKey(name: r'allowedTools', required: false, includeIfNull: false)
  final List<String>? allowedTools;

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateSkillRequest &&
          other.name == name &&
          other.description == description &&
          other.body == body &&
          other.allowedTools == allowedTools &&
          other.enabled == enabled;

  @override
  int get hashCode =>
      name.hashCode +
      description.hashCode +
      body.hashCode +
      (allowedTools == null ? 0 : allowedTools.hashCode) +
      enabled.hashCode;

  factory UpdateSkillRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateSkillRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateSkillRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
