//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pair_runner_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairRunnerResponse {
  /// Returns a new [PairRunnerResponse] instance.
  PairRunnerResponse({
    required this.deviceId,

    required this.deviceToken,

    required this.protocolVersion,

    required this.approvedCapabilities,
  });

  @JsonKey(name: r'deviceId', required: true, includeIfNull: false)
  final String deviceId;

  @JsonKey(name: r'deviceToken', required: true, includeIfNull: false)
  final String deviceToken;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'protocolVersion', required: true, includeIfNull: false)
  final int protocolVersion;

  @JsonKey(name: r'approvedCapabilities', required: true, includeIfNull: false)
  final List<String> approvedCapabilities;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PairRunnerResponse &&
          other.deviceId == deviceId &&
          other.deviceToken == deviceToken &&
          other.protocolVersion == protocolVersion &&
          other.approvedCapabilities == approvedCapabilities;

  @override
  int get hashCode =>
      deviceId.hashCode +
      deviceToken.hashCode +
      protocolVersion.hashCode +
      approvedCapabilities.hashCode;

  factory PairRunnerResponse.fromJson(Map<String, dynamic> json) =>
      _$PairRunnerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PairRunnerResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
