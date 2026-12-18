//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pair_runner_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairRunnerRequest {
  /// Returns a new [PairRunnerRequest] instance.
  PairRunnerRequest({
    required this.code,

    required this.displayName,

    required this.platform,

    this.capabilities,

    this.approvedCapabilities,

    this.protocolVersion,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final String platform;

  @JsonKey(name: r'capabilities', required: false, includeIfNull: false)
  final List<String>? capabilities;

  @JsonKey(name: r'approvedCapabilities', required: false, includeIfNull: false)
  final List<String>? approvedCapabilities;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'protocolVersion', required: false, includeIfNull: false)
  final int? protocolVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PairRunnerRequest &&
          other.code == code &&
          other.displayName == displayName &&
          other.platform == platform &&
          other.capabilities == capabilities &&
          other.approvedCapabilities == approvedCapabilities &&
          other.protocolVersion == protocolVersion;

  @override
  int get hashCode =>
      code.hashCode +
      displayName.hashCode +
      platform.hashCode +
      capabilities.hashCode +
      approvedCapabilities.hashCode +
      protocolVersion.hashCode;

  factory PairRunnerRequest.fromJson(Map<String, dynamic> json) =>
      _$PairRunnerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PairRunnerRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
