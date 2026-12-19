//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/lab_report_response_results.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_report_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabReportResponse {
  /// Returns a new [LabReportResponse] instance.
  LabReportResponse({
    required this.id,

    required this.title,

    required this.type,

    required this.lab,

    required this.occurredAt,

    required this.note,

    required this.source_,

    required this.results,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'type', required: true, includeIfNull: true)
  final String? type;

  @JsonKey(name: r'lab', required: true, includeIfNull: true)
  final String? lab;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final String occurredAt;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final String? source_;

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<LabReportResponseResults> results;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabReportResponse &&
          other.id == id &&
          other.title == title &&
          other.type == type &&
          other.lab == lab &&
          other.occurredAt == occurredAt &&
          other.note == note &&
          other.source_ == source_ &&
          other.results == results &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      (type == null ? 0 : type.hashCode) +
      (lab == null ? 0 : lab.hashCode) +
      occurredAt.hashCode +
      (note == null ? 0 : note.hashCode) +
      (source_ == null ? 0 : source_.hashCode) +
      results.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory LabReportResponse.fromJson(Map<String, dynamic> json) =>
      _$LabReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LabReportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
