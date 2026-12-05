//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_catalog_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_catalog_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorCatalogResponse {
  /// Returns a new [ConnectorCatalogResponse] instance.
  ConnectorCatalogResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ConnectorCatalogResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorCatalogResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory ConnectorCatalogResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorCatalogResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorCatalogResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
