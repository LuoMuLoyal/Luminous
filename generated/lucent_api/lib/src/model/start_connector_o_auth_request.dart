//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_connector_o_auth_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartConnectorOAuthRequest {
  /// Returns a new [StartConnectorOAuthRequest] instance.
  StartConnectorOAuthRequest({
    required this.connectorId,

    required this.callbackUri,
  });

  @JsonKey(name: r'connectorId', required: true, includeIfNull: false)
  final String connectorId;

  @JsonKey(name: r'callbackUri', required: true, includeIfNull: false)
  final String callbackUri;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StartConnectorOAuthRequest &&
          other.connectorId == connectorId &&
          other.callbackUri == callbackUri;

  @override
  int get hashCode => connectorId.hashCode + callbackUri.hashCode;

  factory StartConnectorOAuthRequest.fromJson(Map<String, dynamic> json) =>
      _$StartConnectorOAuthRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StartConnectorOAuthRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
