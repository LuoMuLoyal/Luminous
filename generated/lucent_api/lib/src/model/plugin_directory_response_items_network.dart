//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_network.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsNetwork {
  /// Returns a new [PluginDirectoryResponseItemsNetwork] instance.
  PluginDirectoryResponseItemsNetwork({required this.allowedDomains});

  @JsonKey(name: r'allowedDomains', required: true, includeIfNull: false)
  final List<String> allowedDomains;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsNetwork &&
          other.allowedDomains == allowedDomains;

  @override
  int get hashCode => allowedDomains.hashCode;

  factory PluginDirectoryResponseItemsNetwork.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsNetworkFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsNetworkToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
