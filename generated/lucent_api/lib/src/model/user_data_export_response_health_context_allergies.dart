//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_health_context_allergies.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseHealthContextAllergies {
  /// Returns a new [UserDataExportResponseHealthContextAllergies] instance.
  UserDataExportResponseHealthContextAllergies({
    required this.id,

    required this.kind,

    required this.label,

    required this.reaction,

    required this.severity,

    required this.isActive,

    required this.note,

    required this.extras,

    required this.recordedAt,

    required this.createdAt,

    required this.updatedAt,
  });

  /// Allergy id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Allergy kind.
  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: UserDataExportResponseHealthContextAllergiesKindEnum
        .unknownDefaultOpenApi,
  )
  final UserDataExportResponseHealthContextAllergiesKindEnum kind;

  /// User-visible allergy label.
  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  /// Recorded reaction.
  @JsonKey(name: r'reaction', required: true, includeIfNull: true)
  final String? reaction;

  /// Severity level.
  @JsonKey(
    name: r'severity',
    required: true,
    includeIfNull: true,
    unknownEnumValue: UserDataExportResponseHealthContextAllergiesSeverityEnum
        .unknownDefaultOpenApi,
  )
  final UserDataExportResponseHealthContextAllergiesSeverityEnum? severity;

  /// Whether the allergy is currently active.
  @JsonKey(name: r'isActive', required: true, includeIfNull: false)
  final bool isActive;

  /// User note for the allergy.
  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  /// Sparse allergy extensions stored in jsonb.
  @JsonKey(name: r'extras', required: true, includeIfNull: true)
  final Object? extras;

  /// When this allergy was recorded.
  @JsonKey(name: r'recordedAt', required: true, includeIfNull: true)
  final String? recordedAt;

  /// Created time in ISO 8601 format.
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Updated time in ISO 8601 format.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseHealthContextAllergies &&
          other.id == id &&
          other.kind == kind &&
          other.label == label &&
          other.reaction == reaction &&
          other.severity == severity &&
          other.isActive == isActive &&
          other.note == note &&
          other.extras == extras &&
          other.recordedAt == recordedAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      label.hashCode +
      (reaction == null ? 0 : reaction.hashCode) +
      (severity == null ? 0 : severity.hashCode) +
      isActive.hashCode +
      (note == null ? 0 : note.hashCode) +
      (extras == null ? 0 : extras.hashCode) +
      (recordedAt == null ? 0 : recordedAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory UserDataExportResponseHealthContextAllergies.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseHealthContextAllergiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseHealthContextAllergiesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Allergy kind.
enum UserDataExportResponseHealthContextAllergiesKindEnum {
  @JsonValue(r'drug')
  drug(r'drug'),
  @JsonValue(r'food')
  food(r'food'),
  @JsonValue(r'environment')
  environment(r'environment'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UserDataExportResponseHealthContextAllergiesKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Severity level.
enum UserDataExportResponseHealthContextAllergiesSeverityEnum {
  @JsonValue(r'mild')
  mild(r'mild'),
  @JsonValue(r'moderate')
  moderate(r'moderate'),
  @JsonValue(r'severe')
  severe(r'severe'),
  @JsonValue(r'unknown')
  unknown(r'unknown'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UserDataExportResponseHealthContextAllergiesSeverityEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
