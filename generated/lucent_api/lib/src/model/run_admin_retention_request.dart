//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'run_admin_retention_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunAdminRetentionRequest {
  /// Returns a new [RunAdminRetentionRequest] instance.
  RunAdminRetentionRequest({this.dryRun = true});

  @JsonKey(
    defaultValue: true,
    name: r'dryRun',
    required: false,
    includeIfNull: false,
  )
  final bool? dryRun;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunAdminRetentionRequest && other.dryRun == dryRun;

  @override
  int get hashCode => dryRun.hashCode;

  factory RunAdminRetentionRequest.fromJson(Map<String, dynamic> json) =>
      _$RunAdminRetentionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RunAdminRetentionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
