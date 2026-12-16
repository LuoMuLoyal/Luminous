//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_lightrag_reindex_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminLightragReindexResponse {
  /// Returns a new [AdminLightragReindexResponse] instance.
  AdminLightragReindexResponse({
    required this.workspace,

    required this.dryRun,

    required this.reset,

    required this.deleted,

    required this.enqueued,

    required this.eligible,

    required this.generatedAt,
  });

  @JsonKey(
    name: r'workspace',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminLightragReindexResponseWorkspaceEnum.unknownDefaultOpenApi,
  )
  final AdminLightragReindexResponseWorkspaceEnum workspace;

  @JsonKey(name: r'dryRun', required: true, includeIfNull: false)
  final bool dryRun;

  @JsonKey(name: r'reset', required: true, includeIfNull: false)
  final bool reset;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'deleted', required: true, includeIfNull: false)
  final int deleted;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'enqueued', required: true, includeIfNull: false)
  final int enqueued;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'eligible', required: true, includeIfNull: false)
  final int eligible;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminLightragReindexResponse &&
          other.workspace == workspace &&
          other.dryRun == dryRun &&
          other.reset == reset &&
          other.deleted == deleted &&
          other.enqueued == enqueued &&
          other.eligible == eligible &&
          other.generatedAt == generatedAt;

  @override
  int get hashCode =>
      workspace.hashCode +
      dryRun.hashCode +
      reset.hashCode +
      deleted.hashCode +
      enqueued.hashCode +
      eligible.hashCode +
      generatedAt.hashCode;

  factory AdminLightragReindexResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminLightragReindexResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminLightragReindexResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminLightragReindexResponseWorkspaceEnum {
  @JsonValue(r'qa')
  qa(r'qa'),
  @JsonValue(r'leaflet')
  leaflet(r'leaflet'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminLightragReindexResponseWorkspaceEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
