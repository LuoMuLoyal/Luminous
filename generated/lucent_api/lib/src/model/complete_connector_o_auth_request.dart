//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'complete_connector_o_auth_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CompleteConnectorOAuthRequest {
  /// Returns a new [CompleteConnectorOAuthRequest] instance.
  CompleteConnectorOAuthRequest({required this.code, required this.state});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final String state;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompleteConnectorOAuthRequest &&
          other.code == code &&
          other.state == state;

  @override
  int get hashCode => code.hashCode + state.hashCode;

  factory CompleteConnectorOAuthRequest.fromJson(Map<String, dynamic> json) =>
      _$CompleteConnectorOAuthRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CompleteConnectorOAuthRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
