//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_import_response_rejected.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorImportResponseRejected {
  /// Returns a new [ConnectorImportResponseRejected] instance.
  ConnectorImportResponseRejected({required this.name, required this.reason});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorImportResponseRejected &&
          other.name == name &&
          other.reason == reason;

  @override
  int get hashCode => name.hashCode + reason.hashCode;

  factory ConnectorImportResponseRejected.fromJson(Map<String, dynamic> json) =>
      _$ConnectorImportResponseRejectedFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConnectorImportResponseRejectedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
