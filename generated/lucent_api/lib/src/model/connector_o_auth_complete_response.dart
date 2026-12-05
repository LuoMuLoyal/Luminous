//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_o_auth_complete_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorOAuthCompleteResponse {
  /// Returns a new [ConnectorOAuthCompleteResponse] instance.
  ConnectorOAuthCompleteResponse({
    required this.connected,

    required this.connectorId,
  });

  @JsonKey(name: r'connected', required: true, includeIfNull: false)
  final bool connected;

  @JsonKey(name: r'connectorId', required: true, includeIfNull: false)
  final String connectorId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorOAuthCompleteResponse &&
          other.connected == connected &&
          other.connectorId == connectorId;

  @override
  int get hashCode => connected.hashCode + connectorId.hashCode;

  factory ConnectorOAuthCompleteResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorOAuthCompleteResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorOAuthCompleteResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
