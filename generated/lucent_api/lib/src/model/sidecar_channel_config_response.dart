//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/sidecar_channel_config_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sidecar_channel_config_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SidecarChannelConfigResponse {
  /// Returns a new [SidecarChannelConfigResponse] instance.
  SidecarChannelConfigResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<SidecarChannelConfigResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SidecarChannelConfigResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory SidecarChannelConfigResponse.fromJson(Map<String, dynamic> json) =>
      _$SidecarChannelConfigResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SidecarChannelConfigResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
