//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_catalog_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogListResponse {
  /// Returns a new [ModelCatalogListResponse] instance.
  ModelCatalogListResponse({required this.items, required this.nextCursor});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ModelCatalogListResponseItems> items;

  @JsonKey(name: r'nextCursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogListResponse &&
          other.items == items &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      items.hashCode + (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ModelCatalogListResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelCatalogListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelCatalogListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
