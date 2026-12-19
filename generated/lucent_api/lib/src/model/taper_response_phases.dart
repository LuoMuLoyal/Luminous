//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'taper_response_phases.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaperResponsePhases {
  /// Returns a new [TaperResponsePhases] instance.
  TaperResponsePhases({
    required this.dose,

    required this.unit,

    required this.days,

    required this.startDate,

    required this.endDate,
  });

  @JsonKey(name: r'dose', required: true, includeIfNull: false)
  final num dose;

  @JsonKey(name: r'unit', required: true, includeIfNull: false)
  final String unit;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'days', required: true, includeIfNull: true)
  final int? days;

  @JsonKey(name: r'startDate', required: true, includeIfNull: true)
  final String? startDate;

  @JsonKey(name: r'endDate', required: true, includeIfNull: true)
  final String? endDate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaperResponsePhases &&
          other.dose == dose &&
          other.unit == unit &&
          other.days == days &&
          other.startDate == startDate &&
          other.endDate == endDate;

  @override
  int get hashCode =>
      dose.hashCode +
      unit.hashCode +
      (days == null ? 0 : days.hashCode) +
      (startDate == null ? 0 : startDate.hashCode) +
      (endDate == null ? 0 : endDate.hashCode);

  factory TaperResponsePhases.fromJson(Map<String, dynamic> json) =>
      _$TaperResponsePhasesFromJson(json);

  Map<String, dynamic> toJson() => _$TaperResponsePhasesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
