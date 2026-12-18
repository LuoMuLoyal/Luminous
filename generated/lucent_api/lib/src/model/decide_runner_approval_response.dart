//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'decide_runner_approval_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DecideRunnerApprovalResponse {
  /// Returns a new [DecideRunnerApprovalResponse] instance.
  DecideRunnerApprovalResponse({
    required this.id,

    required this.decision,

    required this.kind,

    required this.toolName,

    required this.summary,

    required this.fingerprint,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'decision',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        DecideRunnerApprovalResponseDecisionEnum.unknownDefaultOpenApi,
  )
  final DecideRunnerApprovalResponseDecisionEnum decision;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        DecideRunnerApprovalResponseKindEnum.unknownDefaultOpenApi,
  )
  final DecideRunnerApprovalResponseKindEnum kind;

  @JsonKey(name: r'toolName', required: true, includeIfNull: false)
  final String toolName;

  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final String summary;

  @JsonKey(name: r'fingerprint', required: true, includeIfNull: false)
  final String fingerprint;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DecideRunnerApprovalResponse &&
          other.id == id &&
          other.decision == decision &&
          other.kind == kind &&
          other.toolName == toolName &&
          other.summary == summary &&
          other.fingerprint == fingerprint;

  @override
  int get hashCode =>
      id.hashCode +
      decision.hashCode +
      kind.hashCode +
      toolName.hashCode +
      summary.hashCode +
      fingerprint.hashCode;

  factory DecideRunnerApprovalResponse.fromJson(Map<String, dynamic> json) =>
      _$DecideRunnerApprovalResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DecideRunnerApprovalResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DecideRunnerApprovalResponseDecisionEnum {
  @JsonValue(r'allow-once')
  allowOnce(r'allow-once'),
  @JsonValue(r'allow-always')
  allowAlways(r'allow-always'),
  @JsonValue(r'deny')
  deny(r'deny'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DecideRunnerApprovalResponseDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum DecideRunnerApprovalResponseKindEnum {
  @JsonValue(r'runner')
  runner(r'runner'),
  @JsonValue(r'connector')
  connector(r'connector'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DecideRunnerApprovalResponseKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
