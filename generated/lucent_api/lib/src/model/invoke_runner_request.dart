//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoke_runner_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InvokeRunnerRequest {
  /// Returns a new [InvokeRunnerRequest] instance.
  InvokeRunnerRequest({required this.command, this.params, this.timeoutMs});

  @JsonKey(name: r'command', required: true, includeIfNull: false)
  final String command;

  @JsonKey(name: r'params', required: false, includeIfNull: false)
  final Map<String, Object>? params;

  // minimum: 0
  // maximum: 600000
  @JsonKey(name: r'timeoutMs', required: false, includeIfNull: false)
  final int? timeoutMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvokeRunnerRequest &&
          other.command == command &&
          other.params == params &&
          other.timeoutMs == timeoutMs;

  @override
  int get hashCode => command.hashCode + params.hashCode + timeoutMs.hashCode;

  factory InvokeRunnerRequest.fromJson(Map<String, dynamic> json) =>
      _$InvokeRunnerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$InvokeRunnerRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
