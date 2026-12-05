//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response_external_servers_tools.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponseExternalServersTools {
  /// Returns a new [AssistantCapabilitiesResponseExternalServersTools] instance.
  AssistantCapabilitiesResponseExternalServersTools({
    required this.name,

    required this.enabled,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponseExternalServersTools &&
          other.name == name &&
          other.enabled == enabled;

  @override
  int get hashCode => name.hashCode + enabled.hashCode;

  factory AssistantCapabilitiesResponseExternalServersTools.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantCapabilitiesResponseExternalServersToolsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantCapabilitiesResponseExternalServersToolsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
