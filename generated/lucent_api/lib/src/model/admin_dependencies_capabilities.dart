//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_dependencies_capabilities_sidecar_backends.dart';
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

    required this.status,

    required this.operatorMessage,

    required this.userMessage,

    required this.enableHint,

    this.note,

    this.composeProfile,

    this.composeProfiles,

    this.nestModule,

    this.backendOwnership,

    this.choices,

    this.requires,

    this.conflicts,

    this.sidecarBackends,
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

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminDependenciesCapabilitiesStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesCapabilitiesStatusEnum status;

  /// Operator-facing explanation of the current posture.
  @JsonKey(name: r'operatorMessage', required: true, includeIfNull: false)
  final String operatorMessage;

  /// End-user hint when the off/degraded state is user-visible.
  @JsonKey(name: r'userMessage', required: true, includeIfNull: true)
  final String? userMessage;

  /// How to enable or leave degraded mode; null when healthy.
  @JsonKey(name: r'enableHint', required: true, includeIfNull: true)
  final String? enableHint;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(name: r'composeProfile', required: false, includeIfNull: false)
  final String? composeProfile;

  @JsonKey(name: r'composeProfiles', required: false, includeIfNull: false)
  final List<String>? composeProfiles;

  @JsonKey(name: r'nestModule', required: false, includeIfNull: false)
  final String? nestModule;

  @JsonKey(
    name: r'backendOwnership',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        AdminDependenciesCapabilitiesBackendOwnershipEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesCapabilitiesBackendOwnershipEnum? backendOwnership;

  @JsonKey(name: r'choices', required: false, includeIfNull: false)
  final List<String>? choices;

  @JsonKey(name: r'requires', required: false, includeIfNull: false)
  final List<String>? requires;

  @JsonKey(name: r'conflicts', required: false, includeIfNull: false)
  final List<String>? conflicts;

  @JsonKey(name: r'sidecarBackends', required: false, includeIfNull: false)
  final List<AdminDependenciesCapabilitiesSidecarBackends>? sidecarBackends;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesCapabilities &&
          other.id == id &&
          other.kind == kind &&
          other.label == label &&
          other.envKey == envKey &&
          other.declared == declared &&
          other.status == status &&
          other.operatorMessage == operatorMessage &&
          other.userMessage == userMessage &&
          other.enableHint == enableHint &&
          other.note == note &&
          other.composeProfile == composeProfile &&
          other.composeProfiles == composeProfiles &&
          other.nestModule == nestModule &&
          other.backendOwnership == backendOwnership &&
          other.choices == choices &&
          other.requires == requires &&
          other.conflicts == conflicts &&
          other.sidecarBackends == sidecarBackends;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      label.hashCode +
      envKey.hashCode +
      (declared == null ? 0 : declared.hashCode) +
      status.hashCode +
      operatorMessage.hashCode +
      (userMessage == null ? 0 : userMessage.hashCode) +
      (enableHint == null ? 0 : enableHint.hashCode) +
      note.hashCode +
      composeProfile.hashCode +
      composeProfiles.hashCode +
      nestModule.hashCode +
      backendOwnership.hashCode +
      choices.hashCode +
      requires.hashCode +
      conflicts.hashCode +
      sidecarBackends.hashCode;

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

enum AdminDependenciesCapabilitiesStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'inactive')
  inactive(r'inactive'),
  @JsonValue(r'degraded')
  degraded(r'degraded'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesCapabilitiesStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdminDependenciesCapabilitiesBackendOwnershipEnum {
  @JsonValue(r'lucent')
  lucent(r'lucent'),
  @JsonValue(r'sidecar')
  sidecar(r'sidecar'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesCapabilitiesBackendOwnershipEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
