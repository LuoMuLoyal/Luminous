//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_channel_bot_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveChannelBotRequest {
  /// Returns a new [SaveChannelBotRequest] instance.
  SaveChannelBotRequest({
    required this.enabled,

    this.secrets,

    this.clearSecrets,

    this.config,
  });

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'secrets', required: false, includeIfNull: false)
  final Map<String, String>? secrets;

  @JsonKey(name: r'clearSecrets', required: false, includeIfNull: false)
  final bool? clearSecrets;

  @JsonKey(name: r'config', required: false, includeIfNull: false)
  final Map<String, Object>? config;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveChannelBotRequest &&
          other.enabled == enabled &&
          other.secrets == secrets &&
          other.clearSecrets == clearSecrets &&
          other.config == config;

  @override
  int get hashCode =>
      enabled.hashCode +
      secrets.hashCode +
      clearSecrets.hashCode +
      (config == null ? 0 : config.hashCode);

  factory SaveChannelBotRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveChannelBotRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveChannelBotRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
