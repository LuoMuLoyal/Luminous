//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/trail_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'trail_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrailListResponse {
  /// Returns a new [TrailListResponse] instance.
  TrailListResponse({required this.items, required this.total});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<TrailListResponseItems> items;

  /// Total matching trails before the limit is applied.
  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrailListResponse &&
          other.items == items &&
          other.total == total;

  @override
  int get hashCode => items.hashCode + total.hashCode;

  factory TrailListResponse.fromJson(Map<String, dynamic> json) =>
      _$TrailListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TrailListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
