//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_runner_pairing_code_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateRunnerPairingCodeRequest {
  /// Returns a new [CreateRunnerPairingCodeRequest] instance.
  CreateRunnerPairingCodeRequest({this.approvedCapabilities});

  @JsonKey(name: r'approvedCapabilities', required: false, includeIfNull: false)
  final List<String>? approvedCapabilities;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateRunnerPairingCodeRequest &&
          other.approvedCapabilities == approvedCapabilities;

  @override
  int get hashCode => approvedCapabilities.hashCode;

  factory CreateRunnerPairingCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateRunnerPairingCodeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateRunnerPairingCodeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
