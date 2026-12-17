//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'runner_pairing_code_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunnerPairingCodeResponse {
  /// Returns a new [RunnerPairingCodeResponse] instance.
  RunnerPairingCodeResponse({required this.code, required this.expiresAt});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunnerPairingCodeResponse &&
          other.code == code &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode => code.hashCode + expiresAt.hashCode;

  factory RunnerPairingCodeResponse.fromJson(Map<String, dynamic> json) =>
      _$RunnerPairingCodeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RunnerPairingCodeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
