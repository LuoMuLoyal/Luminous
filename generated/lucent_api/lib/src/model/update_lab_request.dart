//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/update_lab_request_results.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_lab_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateLabRequest {
  /// Returns a new [UpdateLabRequest] instance.
  UpdateLabRequest({
    this.title,

    this.type,

    this.lab,

    this.occurredAt,

    this.note,

    this.source_,

    this.results,
  });

  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  @JsonKey(name: r'type', required: false, includeIfNull: false)
  final String? type;

  @JsonKey(name: r'lab', required: false, includeIfNull: false)
  final String? lab;

  @JsonKey(name: r'occurredAt', required: false, includeIfNull: false)
  final String? occurredAt;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(name: r'source', required: false, includeIfNull: false)
  final String? source_;

  @JsonKey(name: r'results', required: false, includeIfNull: false)
  final List<UpdateLabRequestResults>? results;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateLabRequest &&
          other.title == title &&
          other.type == type &&
          other.lab == lab &&
          other.occurredAt == occurredAt &&
          other.note == note &&
          other.source_ == source_ &&
          other.results == results;

  @override
  int get hashCode =>
      title.hashCode +
      (type == null ? 0 : type.hashCode) +
      (lab == null ? 0 : lab.hashCode) +
      occurredAt.hashCode +
      (note == null ? 0 : note.hashCode) +
      (source_ == null ? 0 : source_.hashCode) +
      results.hashCode;

  factory UpdateLabRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateLabRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateLabRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
