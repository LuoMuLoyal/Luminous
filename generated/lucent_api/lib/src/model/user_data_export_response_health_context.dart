//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/user_data_export_response_health_context_conditions.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_archived_medicines.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_summary.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_allergies.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_profile.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_current_medicines.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_health_context.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseHealthContext {
  /// Returns a new [UserDataExportResponseHealthContext] instance.
  UserDataExportResponseHealthContext({
    required this.summary,

    required this.profile,

    required this.allergies,

    required this.conditions,

    required this.currentMedicines,

    required this.archivedMedicines,
  });

  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final UserDataExportResponseHealthContextSummary summary;

  @JsonKey(name: r'profile', required: true, includeIfNull: false)
  final UserDataExportResponseHealthContextProfile profile;

  @JsonKey(name: r'allergies', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthContextAllergies> allergies;

  @JsonKey(name: r'conditions', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthContextConditions> conditions;

  @JsonKey(name: r'currentMedicines', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthContextCurrentMedicines>
  currentMedicines;

  /// Stopped/archived medicines kept for history, newest first.
  @JsonKey(name: r'archivedMedicines', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthContextArchivedMedicines>
  archivedMedicines;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseHealthContext &&
          other.summary == summary &&
          other.profile == profile &&
          other.allergies == allergies &&
          other.conditions == conditions &&
          other.currentMedicines == currentMedicines &&
          other.archivedMedicines == archivedMedicines;

  @override
  int get hashCode =>
      summary.hashCode +
      profile.hashCode +
      allergies.hashCode +
      conditions.hashCode +
      currentMedicines.hashCode +
      archivedMedicines.hashCode;

  factory UserDataExportResponseHealthContext.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseHealthContextFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseHealthContextToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
