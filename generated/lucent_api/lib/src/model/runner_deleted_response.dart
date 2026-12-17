//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'runner_deleted_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunnerDeletedResponse {
  /// Returns a new [RunnerDeletedResponse] instance.
  RunnerDeletedResponse({required this.deleted});

  @JsonKey(name: r'deleted', required: true, includeIfNull: false)
  final bool deleted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunnerDeletedResponse && other.deleted == deleted;

  @override
  int get hashCode => deleted.hashCode;

  factory RunnerDeletedResponse.fromJson(Map<String, dynamic> json) =>
      _$RunnerDeletedResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RunnerDeletedResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
