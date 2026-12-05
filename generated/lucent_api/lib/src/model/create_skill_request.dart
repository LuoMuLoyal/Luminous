//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_skill_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateSkillRequest {
  /// Returns a new [CreateSkillRequest] instance.
  CreateSkillRequest({
    required this.slug,

    required this.name,

    required this.description,

    required this.body,

    this.allowedTools,
  });

  /// Tool-name prefix, unique per user.
  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @JsonKey(name: r'allowedTools', required: false, includeIfNull: false)
  final List<String>? allowedTools;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateSkillRequest &&
          other.slug == slug &&
          other.name == name &&
          other.description == description &&
          other.body == body &&
          other.allowedTools == allowedTools;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      description.hashCode +
      body.hashCode +
      (allowedTools == null ? 0 : allowedTools.hashCode);

  factory CreateSkillRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSkillRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateSkillRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
