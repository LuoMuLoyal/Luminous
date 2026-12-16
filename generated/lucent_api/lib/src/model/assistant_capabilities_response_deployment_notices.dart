//
// AUTO-GENERATED FILE, DO NOT MODIFY!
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
  /// Returns a new [AssistantCapabilitiesResponseDeploymentNotices] instance.
  AssistantCapabilitiesResponseDeploymentNotices({
    required this.code,

    required this.message,
  });

  /// Stable notice code for client l10n.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  /// English fallback prose; not a substitute for client l10n.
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
  String toString() {
    return toJson().toString();
  }
}
