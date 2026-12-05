//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_connector_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateConnectorRequest {
  /// Returns a new [UpdateConnectorRequest] instance.
  UpdateConnectorRequest({
    this.displayName,

    this.enabled,

    this.toolAllowList,

    this.requireConfirm,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @JsonKey(name: r'toolAllowList', required: false, includeIfNull: false)
  final List<String>? toolAllowList;

  @JsonKey(name: r'requireConfirm', required: false, includeIfNull: false)
  final bool? requireConfirm;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateConnectorRequest &&
          other.displayName == displayName &&
          other.enabled == enabled &&
          other.toolAllowList == toolAllowList &&
          other.requireConfirm == requireConfirm;

  @override
  int get hashCode =>
      displayName.hashCode +
      enabled.hashCode +
      (toolAllowList == null ? 0 : toolAllowList.hashCode) +
      requireConfirm.hashCode;

  factory UpdateConnectorRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateConnectorRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateConnectorRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
