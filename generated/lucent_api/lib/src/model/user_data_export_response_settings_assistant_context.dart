//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_settings_assistant_context.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseSettingsAssistantContext {
  /// Returns a new [UserDataExportResponseSettingsAssistantContext] instance.
  UserDataExportResponseSettingsAssistantContext({
    required this.healthProfile,

    required this.records,

    required this.sleepRecords,

    required this.currentMedicines,
  });

  @JsonKey(name: r'healthProfile', required: true, includeIfNull: false)
  final bool healthProfile;

  @JsonKey(name: r'records', required: true, includeIfNull: false)
  final bool records;

  @JsonKey(name: r'sleepRecords', required: true, includeIfNull: false)
  final bool sleepRecords;

  @JsonKey(name: r'currentMedicines', required: true, includeIfNull: false)
  final bool currentMedicines;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseSettingsAssistantContext &&
          other.healthProfile == healthProfile &&
          other.records == records &&
          other.sleepRecords == sleepRecords &&
          other.currentMedicines == currentMedicines;

  @override
  int get hashCode =>
      healthProfile.hashCode +
      records.hashCode +
      sleepRecords.hashCode +
      currentMedicines.hashCode;

  factory UserDataExportResponseSettingsAssistantContext.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseSettingsAssistantContextFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseSettingsAssistantContextToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
