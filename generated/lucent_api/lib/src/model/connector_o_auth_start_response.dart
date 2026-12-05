//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_o_auth_start_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorOAuthStartResponse {
  /// Returns a new [ConnectorOAuthStartResponse] instance.
  ConnectorOAuthStartResponse({
    required this.authorizationUrl,

    required this.state,
  });

  @JsonKey(name: r'authorizationUrl', required: true, includeIfNull: false)
  final String authorizationUrl;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final String state;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorOAuthStartResponse &&
          other.authorizationUrl == authorizationUrl &&
          other.state == state;

  @override
  int get hashCode => authorizationUrl.hashCode + state.hashCode;

  factory ConnectorOAuthStartResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorOAuthStartResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorOAuthStartResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
