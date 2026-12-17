//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/invoke_runner_response_error.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoke_runner_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InvokeRunnerResponse {
  /// Returns a new [InvokeRunnerResponse] instance.
  InvokeRunnerResponse({
    required this.id,

    required this.ok,

    this.result,

    this.error,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @JsonKey(name: r'result', required: false, includeIfNull: false)
  final Object? result;

  @JsonKey(name: r'error', required: false, includeIfNull: false)
  final InvokeRunnerResponseError? error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvokeRunnerResponse &&
          other.id == id &&
          other.ok == ok &&
          other.result == result &&
          other.error == error;

  @override
  int get hashCode =>
      id.hashCode +
      ok.hashCode +
      (result == null ? 0 : result.hashCode) +
      error.hashCode;

  factory InvokeRunnerResponse.fromJson(Map<String, dynamic> json) =>
      _$InvokeRunnerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$InvokeRunnerResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
