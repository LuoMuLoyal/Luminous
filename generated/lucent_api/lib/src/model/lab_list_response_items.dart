//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabListResponseItems {
  /// Returns a new [LabListResponseItems] instance.
  LabListResponseItems({
    required this.id,

    required this.title,

    required this.type,

    required this.lab,

    required this.occurredAt,

    required this.source_,

    required this.resultCount,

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

  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final String? source_;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'resultCount', required: true, includeIfNull: false)
  final int resultCount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabListResponseItems &&
          other.id == id &&
          other.title == title &&
          other.type == type &&
          other.lab == lab &&
          other.occurredAt == occurredAt &&
          other.source_ == source_ &&
          other.resultCount == resultCount &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      (type == null ? 0 : type.hashCode) +
      (lab == null ? 0 : lab.hashCode) +
      occurredAt.hashCode +
      (source_ == null ? 0 : source_.hashCode) +
      resultCount.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory LabListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$LabListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$LabListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
