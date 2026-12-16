//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_admin_connector_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateAdminConnectorRequest {
  /// Returns a new [UpdateAdminConnectorRequest] instance.
  UpdateAdminConnectorRequest({this.enabled, this.displayName});

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateAdminConnectorRequest &&
          other.enabled == enabled &&
          other.displayName == displayName;

  @override
  int get hashCode => enabled.hashCode + displayName.hashCode;

  factory UpdateAdminConnectorRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateAdminConnectorRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAdminConnectorRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
