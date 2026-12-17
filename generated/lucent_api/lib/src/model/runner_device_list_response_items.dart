//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'runner_device_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunnerDeviceListResponseItems {
  /// Returns a new [RunnerDeviceListResponseItems] instance.
  RunnerDeviceListResponseItems({
    required this.id,

    required this.displayName,

    required this.platform,

    required this.protocolVersion,

    required this.capabilities,

    required this.approvedCapabilities,

    required this.permissionTier,

    required this.lastSeenAt,

    required this.createdAt,

    required this.online,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final String platform;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'protocolVersion', required: true, includeIfNull: false)
  final int protocolVersion;

  @JsonKey(name: r'capabilities', required: true, includeIfNull: false)
  final List<String> capabilities;

  @JsonKey(name: r'approvedCapabilities', required: true, includeIfNull: false)
  final List<String> approvedCapabilities;

  @JsonKey(
    name: r'permissionTier',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        RunnerDeviceListResponseItemsPermissionTierEnum.unknownDefaultOpenApi,
  )
  final RunnerDeviceListResponseItemsPermissionTierEnum permissionTier;

  @JsonKey(name: r'lastSeenAt', required: true, includeIfNull: true)
  final String? lastSeenAt;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'online', required: true, includeIfNull: false)
  final bool online;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunnerDeviceListResponseItems &&
          other.id == id &&
          other.displayName == displayName &&
          other.platform == platform &&
          other.protocolVersion == protocolVersion &&
          other.capabilities == capabilities &&
          other.approvedCapabilities == approvedCapabilities &&
          other.permissionTier == permissionTier &&
          other.lastSeenAt == lastSeenAt &&
          other.createdAt == createdAt &&
          other.online == online;

  @override
  int get hashCode =>
      id.hashCode +
      displayName.hashCode +
      platform.hashCode +
      protocolVersion.hashCode +
      capabilities.hashCode +
      approvedCapabilities.hashCode +
      permissionTier.hashCode +
      (lastSeenAt == null ? 0 : lastSeenAt.hashCode) +
      createdAt.hashCode +
      online.hashCode;

  factory RunnerDeviceListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$RunnerDeviceListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$RunnerDeviceListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum RunnerDeviceListResponseItemsPermissionTierEnum {
  @JsonValue(r'full')
  full(r'full'),
  @JsonValue(r'ask')
  ask(r'ask'),
  @JsonValue(r'restricted')
  restricted(r'restricted'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const RunnerDeviceListResponseItemsPermissionTierEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
