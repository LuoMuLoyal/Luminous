//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_deleted_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorDeletedResponse {
  /// Returns a new [ConnectorDeletedResponse] instance.
  ConnectorDeletedResponse({required this.deleted});

  @JsonKey(name: r'deleted', required: true, includeIfNull: false)
  final bool deleted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorDeletedResponse && other.deleted == deleted;

  @override
  int get hashCode => deleted.hashCode;

  factory ConnectorDeletedResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorDeletedResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorDeletedResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
