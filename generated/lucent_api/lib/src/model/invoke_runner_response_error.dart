//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoke_runner_response_error.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InvokeRunnerResponseError {
  /// Returns a new [InvokeRunnerResponseError] instance.
  InvokeRunnerResponseError({required this.code, required this.message});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvokeRunnerResponseError &&
          other.code == code &&
          other.message == message;

  @override
  int get hashCode => code.hashCode + message.hashCode;

  factory InvokeRunnerResponseError.fromJson(Map<String, dynamic> json) =>
      _$InvokeRunnerResponseErrorFromJson(json);

  Map<String, dynamic> toJson() => _$InvokeRunnerResponseErrorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
