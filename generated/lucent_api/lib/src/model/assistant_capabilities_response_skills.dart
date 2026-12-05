//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response_skills.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponseSkills {
  /// Returns a new [AssistantCapabilitiesResponseSkills] instance.
  AssistantCapabilitiesResponseSkills({
    required this.slug,

    required this.name,

    required this.description,

    required this.enabled,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponseSkills &&
          other.slug == slug &&
          other.name == name &&
          other.description == description &&
          other.enabled == enabled;

  @override
  int get hashCode =>
      slug.hashCode + name.hashCode + description.hashCode + enabled.hashCode;

  factory AssistantCapabilitiesResponseSkills.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantCapabilitiesResponseSkillsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantCapabilitiesResponseSkillsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
