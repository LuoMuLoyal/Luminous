//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_taper_request_phases.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveTaperRequestPhases {
  /// Returns a new [SaveTaperRequestPhases] instance.
  SaveTaperRequestPhases({required this.dose, required this.unit, this.days});

  // minimum: 0.00010
  // maximum: 10000
  @JsonKey(name: r'dose', required: true, includeIfNull: false)
  final num dose;

  @JsonKey(name: r'unit', required: true, includeIfNull: false)
  final String unit;

  /// Duration in days; null/omitted means ongoing.
  // minimum: 1
  // maximum: 365
  @JsonKey(name: r'days', required: false, includeIfNull: false)
  final int? days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveTaperRequestPhases &&
          other.dose == dose &&
          other.unit == unit &&
          other.days == days;

  @override
  int get hashCode =>
      dose.hashCode + unit.hashCode + (days == null ? 0 : days.hashCode);

  factory SaveTaperRequestPhases.fromJson(Map<String, dynamic> json) =>
      _$SaveTaperRequestPhasesFromJson(json);

  Map<String, dynamic> toJson() => _$SaveTaperRequestPhasesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
