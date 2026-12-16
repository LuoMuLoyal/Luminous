//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_discovery_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_discovery_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelDiscoveryResponse {
  /// Returns a new [ModelDiscoveryResponse] instance.
  ModelDiscoveryResponse({
    required this.supported,

    required this.ok,

    required this.classification,

    required this.items,

    required this.nextCursor,
  });

  @JsonKey(name: r'supported', required: true, includeIfNull: false)
  final bool supported;

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @JsonKey(name: r'classification', required: true, includeIfNull: true)
  final String? classification;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ModelDiscoveryResponseItems> items;

  @JsonKey(name: r'nextCursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelDiscoveryResponse &&
          other.supported == supported &&
          other.ok == ok &&
          other.classification == classification &&
          other.items == items &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      supported.hashCode +
      ok.hashCode +
      (classification == null ? 0 : classification.hashCode) +
      items.hashCode +
      (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ModelDiscoveryResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelDiscoveryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelDiscoveryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
