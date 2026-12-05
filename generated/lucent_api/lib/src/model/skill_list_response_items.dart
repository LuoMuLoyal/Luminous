//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'skill_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkillListResponseItems {
  /// Returns a new [SkillListResponseItems] instance.
  SkillListResponseItems({
    required this.id,

    required this.slug,

    required this.name,

    required this.description,

    required this.body,

    required this.allowedTools,

    required this.enabled,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  @JsonKey(name: r'allowedTools', required: true, includeIfNull: true)
  final List<String>? allowedTools;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillListResponseItems &&
          other.id == id &&
          other.slug == slug &&
          other.name == name &&
          other.description == description &&
          other.body == body &&
          other.allowedTools == allowedTools &&
          other.enabled == enabled &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      name.hashCode +
      description.hashCode +
      body.hashCode +
      (allowedTools == null ? 0 : allowedTools.hashCode) +
      enabled.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory SkillListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$SkillListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$SkillListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
