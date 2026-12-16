//
// Hand-extended for capability-off notices (regenerate with OpenAPI later).
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response_deployment_notices.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponseDeploymentNotices {
  AssistantCapabilitiesResponseDeploymentNotices({
    required this.code,
    required this.message,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponseDeploymentNotices &&
          other.code == code &&
          other.message == message;

  @override
  int get hashCode => code.hashCode + message.hashCode;

  factory AssistantCapabilitiesResponseDeploymentNotices.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantCapabilitiesResponseDeploymentNoticesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantCapabilitiesResponseDeploymentNoticesToJson(this);

  @override
  String toString() => toJson().toString();
}
