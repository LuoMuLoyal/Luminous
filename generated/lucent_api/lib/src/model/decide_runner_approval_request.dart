//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'decide_runner_approval_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DecideRunnerApprovalRequest {
  /// Returns a new [DecideRunnerApprovalRequest] instance.
  DecideRunnerApprovalRequest({required this.decision});

  @JsonKey(
    name: r'decision',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        DecideRunnerApprovalRequestDecisionEnum.unknownDefaultOpenApi,
  )
  final DecideRunnerApprovalRequestDecisionEnum decision;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DecideRunnerApprovalRequest && other.decision == decision;

  @override
  int get hashCode => decision.hashCode;

  factory DecideRunnerApprovalRequest.fromJson(Map<String, dynamic> json) =>
      _$DecideRunnerApprovalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DecideRunnerApprovalRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DecideRunnerApprovalRequestDecisionEnum {
  @JsonValue(r'allow-once')
  allowOnce(r'allow-once'),
  @JsonValue(r'allow-always')
  allowAlways(r'allow-always'),
  @JsonValue(r'deny')
  deny(r'deny'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DecideRunnerApprovalRequestDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
