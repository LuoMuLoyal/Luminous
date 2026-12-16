//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_retention_run_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminRetentionRunResponse {
  /// Returns a new [AdminRetentionRunResponse] instance.
  AdminRetentionRunResponse({
    required this.dryRun,

    required this.categories,

    required this.generatedAt,
  });

  @JsonKey(name: r'dryRun', required: true, includeIfNull: false)
  final bool dryRun;

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final Map<String, int> categories;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminRetentionRunResponse &&
          other.dryRun == dryRun &&
          other.categories == categories &&
          other.generatedAt == generatedAt;

  @override
  int get hashCode =>
      dryRun.hashCode + categories.hashCode + generatedAt.hashCode;

  factory AdminRetentionRunResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminRetentionRunResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminRetentionRunResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
