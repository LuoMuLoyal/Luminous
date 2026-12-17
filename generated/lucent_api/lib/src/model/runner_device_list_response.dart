//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/runner_device_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'runner_device_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunnerDeviceListResponse {
  /// Returns a new [RunnerDeviceListResponse] instance.
  RunnerDeviceListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<RunnerDeviceListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunnerDeviceListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory RunnerDeviceListResponse.fromJson(Map<String, dynamic> json) =>
      _$RunnerDeviceListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RunnerDeviceListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
