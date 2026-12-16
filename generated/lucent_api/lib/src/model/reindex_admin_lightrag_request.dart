//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'reindex_admin_lightrag_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReindexAdminLightragRequest {
  /// Returns a new [ReindexAdminLightragRequest] instance.
  ReindexAdminLightragRequest({
    this.workspace = const ReindexAdminLightragRequestWorkspaceEnum._('qa'),

    this.reset = false,

    this.dryRun = false,

    this.limit,
  });

  @JsonKey(
    defaultValue: 'qa',
    name: r'workspace',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        ReindexAdminLightragRequestWorkspaceEnum.unknownDefaultOpenApi,
  )
  final ReindexAdminLightragRequestWorkspaceEnum? workspace;

  @JsonKey(
    defaultValue: false,
    name: r'reset',
    required: false,
    includeIfNull: false,
  )
  final bool? reset;

  @JsonKey(
    defaultValue: false,
    name: r'dryRun',
    required: false,
    includeIfNull: false,
  )
  final bool? dryRun;

  // minimum: 1
  // maximum: 50000
  @JsonKey(name: r'limit', required: false, includeIfNull: false)
  final int? limit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReindexAdminLightragRequest &&
          other.workspace == workspace &&
          other.reset == reset &&
          other.dryRun == dryRun &&
          other.limit == limit;

  @override
  int get hashCode =>
      workspace.hashCode + reset.hashCode + dryRun.hashCode + limit.hashCode;

  factory ReindexAdminLightragRequest.fromJson(Map<String, dynamic> json) =>
      _$ReindexAdminLightragRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ReindexAdminLightragRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ReindexAdminLightragRequestWorkspaceEnum {
  @JsonValue(r'qa')
  qa(r'qa'),
  @JsonValue(r'leaflet')
  leaflet(r'leaflet'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReindexAdminLightragRequestWorkspaceEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
