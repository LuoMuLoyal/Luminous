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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatchRunnerRequest &&
          other.displayName == displayName &&
          other.permissionTier == permissionTier &&
          other.approvedCapabilities == approvedCapabilities;

  @override
  int get hashCode =>
      displayName.hashCode +
      permissionTier.hashCode +
      approvedCapabilities.hashCode;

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
