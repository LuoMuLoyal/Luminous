//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_import_response_items.dart';
import 'package:lucent_api/src/model/connector_import_response_rejected.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_import_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorImportResponse {
  /// Returns a new [ConnectorImportResponse] instance.
  ConnectorImportResponse({required this.items, required this.rejected});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ConnectorImportResponseItems> items;

  @JsonKey(name: r'rejected', required: true, includeIfNull: false)
  final List<ConnectorImportResponseRejected> rejected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorImportResponse &&
          other.items == items &&
          other.rejected == rejected;

  @override
  int get hashCode => items.hashCode + rejected.hashCode;

  factory ConnectorImportResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorImportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorImportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
