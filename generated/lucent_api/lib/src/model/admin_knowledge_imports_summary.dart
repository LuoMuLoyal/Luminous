//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_knowledge_imports_summary_recent.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_knowledge_imports_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminKnowledgeImportsSummary {
  /// Returns a new [AdminKnowledgeImportsSummary] instance.
  AdminKnowledgeImportsSummary({
    required this.total,

    required this.byStatus,

    required this.recent,

    required this.generatedAt,
  });

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @JsonKey(name: r'byStatus', required: true, includeIfNull: false)
  final Map<String, int> byStatus;

  @JsonKey(name: r'recent', required: true, includeIfNull: false)
  final List<AdminKnowledgeImportsSummaryRecent> recent;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminKnowledgeImportsSummary &&
          other.total == total &&
          other.byStatus == byStatus &&
          other.recent == recent &&
          other.generatedAt == generatedAt;

  @override
  int get hashCode =>
      total.hashCode +
      byStatus.hashCode +
      recent.hashCode +
      generatedAt.hashCode;

  factory AdminKnowledgeImportsSummary.fromJson(Map<String, dynamic> json) =>
      _$AdminKnowledgeImportsSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminKnowledgeImportsSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
