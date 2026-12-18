//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/user_data_export_response_settings_assistant_context.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseSettings {
  /// Returns a new [UserDataExportResponseSettings] instance.
  UserDataExportResponseSettings({
    required this.digestEnabled,

    required this.dataSharingConsent,

    required this.assistantEnabled,

    required this.assistantMemoryEnabled,

    required this.assistantAgentMode,

    required this.waterTargetCount,

    required this.assistantContext,

    required this.updatedAt,

    required this.passwordReauthenticationRequired,
  });

  /// Whether AI summaries are enabled.
  @JsonKey(name: r'digestEnabled', required: true, includeIfNull: false)
  final bool digestEnabled;

  /// Consent to anonymized data sharing.
  @JsonKey(name: r'dataSharingConsent', required: true, includeIfNull: false)
  final bool dataSharingConsent;

  /// Whether the assistant is enabled.
  @JsonKey(name: r'assistantEnabled', required: true, includeIfNull: false)
  final bool assistantEnabled;

  /// Whether assistant memory is enabled.
  @JsonKey(
    name: r'assistantMemoryEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool assistantMemoryEnabled;

  /// Selected assistant agent mode.
  @JsonKey(
    name: r'assistantAgentMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue: UserDataExportResponseSettingsAssistantAgentModeEnum
        .unknownDefaultOpenApi,
  )
  final UserDataExportResponseSettingsAssistantAgentModeEnum assistantAgentMode;

  /// Daily water target in glasses.
  @JsonKey(name: r'waterTargetCount', required: true, includeIfNull: false)
  final num waterTargetCount;

  @JsonKey(name: r'assistantContext', required: true, includeIfNull: false)
  final UserDataExportResponseSettingsAssistantContext assistantContext;

  /// Last update time (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: true)
  final String? updatedAt;

  /// Whether sensitive actions require password re-entry.
  @JsonKey(
    name: r'passwordReauthenticationRequired',
    required: true,
    includeIfNull: false,
  )
  final bool passwordReauthenticationRequired;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseSettings &&
          other.digestEnabled == digestEnabled &&
          other.dataSharingConsent == dataSharingConsent &&
          other.assistantEnabled == assistantEnabled &&
          other.assistantMemoryEnabled == assistantMemoryEnabled &&
          other.assistantAgentMode == assistantAgentMode &&
          other.waterTargetCount == waterTargetCount &&
          other.assistantContext == assistantContext &&
          other.updatedAt == updatedAt &&
          other.passwordReauthenticationRequired ==
              passwordReauthenticationRequired;

  @override
  int get hashCode =>
      digestEnabled.hashCode +
      dataSharingConsent.hashCode +
      assistantEnabled.hashCode +
      assistantMemoryEnabled.hashCode +
      assistantAgentMode.hashCode +
      waterTargetCount.hashCode +
      assistantContext.hashCode +
      (updatedAt == null ? 0 : updatedAt.hashCode) +
      passwordReauthenticationRequired.hashCode;

  factory UserDataExportResponseSettings.fromJson(Map<String, dynamic> json) =>
      _$UserDataExportResponseSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataExportResponseSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Selected assistant agent mode.
enum UserDataExportResponseSettingsAssistantAgentModeEnum {
  @JsonValue(r'default')
  default_(r'default'),
  @JsonValue(r'graph')
  graph(r'graph'),
  @JsonValue(r'deepagents')
  deepagents(r'deepagents'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UserDataExportResponseSettingsAssistantAgentModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
