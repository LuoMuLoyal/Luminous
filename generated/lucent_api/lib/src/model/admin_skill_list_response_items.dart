//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_skill_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSkillListResponseItems {
  /// Returns a new [AdminSkillListResponseItems] instance.
  AdminSkillListResponseItems({
    required this.id,

    required this.userId,

    required this.userEmail,

    required this.slug,

    required this.name,

    required this.description,

    required this.bodyChars,

    required this.enabled,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'userEmail', required: true, includeIfNull: true)
  final String? userEmail;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'bodyChars', required: true, includeIfNull: false)
  final int bodyChars;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminSkillListResponseItems &&
          other.id == id &&
          other.userId == userId &&
          other.userEmail == userEmail &&
          other.slug == slug &&
          other.name == name &&
          other.description == description &&
          other.bodyChars == bodyChars &&
          other.enabled == enabled &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      userId.hashCode +
      (userEmail == null ? 0 : userEmail.hashCode) +
      slug.hashCode +
      name.hashCode +
      description.hashCode +
      bodyChars.hashCode +
      enabled.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory AdminSkillListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$AdminSkillListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSkillListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
