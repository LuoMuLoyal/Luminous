//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_capabilities.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesCapabilities {
  /// Returns a new [AdminDependenciesCapabilities] instance.
  AdminDependenciesCapabilities({
    required this.id,

    required this.kind,

    required this.label,

    required this.envKey,

    required this.declared,

    this.composeProfile,

    this.nestModule,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminDependenciesCapabilitiesKindEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesCapabilitiesKindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'envKey', required: true, includeIfNull: false)
  final String envKey;

  @JsonKey(name: r'declared', required: true, includeIfNull: true)
  final Object? declared;

  @JsonKey(name: r'composeProfile', required: false, includeIfNull: false)
  final String? composeProfile;

  @JsonKey(name: r'nestModule', required: false, includeIfNull: false)
  final String? nestModule;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesCapabilities &&
          other.id == id &&
          other.kind == kind &&
          other.label == label &&
          other.envKey == envKey &&
          other.declared == declared &&
          other.composeProfile == composeProfile &&
          other.nestModule == nestModule;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      label.hashCode +
      envKey.hashCode +
      (declared == null ? 0 : declared.hashCode) +
      composeProfile.hashCode +
      nestModule.hashCode;

  factory AdminDependenciesCapabilities.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesCapabilitiesFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesCapabilitiesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesCapabilitiesKindEnum {
  @JsonValue(r'toggle')
  toggle(r'toggle'),
  @JsonValue(r'choice')
  choice(r'choice'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesCapabilitiesKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
