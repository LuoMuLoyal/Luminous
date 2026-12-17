//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'patch_runner_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PatchRunnerRequest {
  /// Returns a new [PatchRunnerRequest] instance.
  PatchRunnerRequest({
    this.displayName,

    this.permissionTier,

    this.approvedCapabilities,

    this.memoryMode,

    this.workspacePack,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(
    name: r'permissionTier',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        PatchRunnerRequestPermissionTierEnum.unknownDefaultOpenApi,
  )
  final PatchRunnerRequestPermissionTierEnum? permissionTier;

  @JsonKey(name: r'approvedCapabilities', required: false, includeIfNull: false)
  final List<String>? approvedCapabilities;

  @JsonKey(
    name: r'memoryMode',
    required: false,
    includeIfNull: false,
    unknownEnumValue: PatchRunnerRequestMemoryModeEnum.unknownDefaultOpenApi,
  )
  final PatchRunnerRequestMemoryModeEnum? memoryMode;

  @JsonKey(
    name: r'workspacePack',
    required: false,
    includeIfNull: false,
    unknownEnumValue: PatchRunnerRequestWorkspacePackEnum.unknownDefaultOpenApi,
  )
  final PatchRunnerRequestWorkspacePackEnum? workspacePack;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatchRunnerRequest &&
          other.displayName == displayName &&
          other.permissionTier == permissionTier &&
          other.approvedCapabilities == approvedCapabilities &&
          other.memoryMode == memoryMode &&
          other.workspacePack == workspacePack;

  @override
  int get hashCode =>
      displayName.hashCode +
      permissionTier.hashCode +
      approvedCapabilities.hashCode +
      memoryMode.hashCode +
      workspacePack.hashCode;

  factory PatchRunnerRequest.fromJson(Map<String, dynamic> json) =>
      _$PatchRunnerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PatchRunnerRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PatchRunnerRequestPermissionTierEnum {
  @JsonValue(r'full')
  full(r'full'),
  @JsonValue(r'ask')
  ask(r'ask'),
  @JsonValue(r'restricted')
  restricted(r'restricted'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PatchRunnerRequestPermissionTierEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PatchRunnerRequestMemoryModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'local')
  local(r'local'),
  @JsonValue(r'mem0')
  mem0(r'mem0'),
  @JsonValue(r'both')
  both(r'both'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PatchRunnerRequestMemoryModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PatchRunnerRequestWorkspacePackEnum {
  @JsonValue(r'openclaw')
  openclaw(r'openclaw'),
  @JsonValue(r'minimal')
  minimal(r'minimal'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PatchRunnerRequestWorkspacePackEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
