//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_knowledge_imports_summary_recent.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminKnowledgeImportsSummaryRecent {
  /// Returns a new [AdminKnowledgeImportsSummaryRecent] instance.
  AdminKnowledgeImportsSummaryRecent({
    required this.id,

    required this.sourceKey,

    required this.sourceName,

    required this.status,

    required this.importedRowCount,

    required this.rejectedRowCount,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'sourceKey', required: true, includeIfNull: false)
  final String sourceKey;

  @JsonKey(name: r'sourceName', required: true, includeIfNull: false)
  final String sourceName;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'importedRowCount', required: true, includeIfNull: true)
  final int? importedRowCount;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'rejectedRowCount', required: true, includeIfNull: true)
  final int? rejectedRowCount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminKnowledgeImportsSummaryRecent &&
          other.id == id &&
          other.sourceKey == sourceKey &&
          other.sourceName == sourceName &&
          other.status == status &&
          other.importedRowCount == importedRowCount &&
          other.rejectedRowCount == rejectedRowCount &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      sourceKey.hashCode +
      sourceName.hashCode +
      status.hashCode +
      (importedRowCount == null ? 0 : importedRowCount.hashCode) +
      (rejectedRowCount == null ? 0 : rejectedRowCount.hashCode) +
      createdAt.hashCode;

  factory AdminKnowledgeImportsSummaryRecent.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminKnowledgeImportsSummaryRecentFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminKnowledgeImportsSummaryRecentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
