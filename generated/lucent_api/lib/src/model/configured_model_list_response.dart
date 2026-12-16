//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/configured_model_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelListResponse {
  /// Returns a new [ConfiguredModelListResponse] instance.
  ConfiguredModelListResponse({required this.items, required this.nextCursor});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ConfiguredModelListResponseItems> items;

  @JsonKey(name: r'nextCursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelListResponse &&
          other.items == items &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      items.hashCode + (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ConfiguredModelListResponse.fromJson(Map<String, dynamic> json) =>
      _$ConfiguredModelListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConfiguredModelListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
