//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorListResponse {
  /// Returns a new [ConnectorListResponse] instance.
  ConnectorListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ConnectorListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory ConnectorListResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
