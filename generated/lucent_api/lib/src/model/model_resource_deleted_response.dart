//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_resource_deleted_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelResourceDeletedResponse {
  /// Returns a new [ModelResourceDeletedResponse] instance.
  ModelResourceDeletedResponse({required this.deleted});

  @JsonKey(name: r'deleted', required: true, includeIfNull: false)
  final bool deleted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelResourceDeletedResponse && other.deleted == deleted;

  @override
  int get hashCode => deleted.hashCode;

  factory ModelResourceDeletedResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelResourceDeletedResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelResourceDeletedResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
