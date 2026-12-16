//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_discovery_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelDiscoveryResponseItems {
  /// Returns a new [ModelDiscoveryResponseItems] instance.
  ModelDiscoveryResponseItems({required this.id, required this.displayName});

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'displayName', required: true, includeIfNull: true)
  final String? displayName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelDiscoveryResponseItems &&
          other.id == id &&
          other.displayName == displayName;

  @override
  int get hashCode =>
      id.hashCode + (displayName == null ? 0 : displayName.hashCode);

  factory ModelDiscoveryResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ModelDiscoveryResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ModelDiscoveryResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
