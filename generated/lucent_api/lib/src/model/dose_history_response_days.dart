//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dose_history_response_days.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DoseHistoryResponseDays {
  /// Returns a new [DoseHistoryResponseDays] instance.
  DoseHistoryResponseDays({
    required this.date,

    required this.taken,

    required this.skipped,

    required this.missed,

    required this.planned,
  });

  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'taken', required: true, includeIfNull: false)
  final int taken;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'skipped', required: true, includeIfNull: false)
  final int skipped;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'missed', required: true, includeIfNull: false)
  final int missed;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'planned', required: true, includeIfNull: false)
  final int planned;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoseHistoryResponseDays &&
          other.date == date &&
          other.taken == taken &&
          other.skipped == skipped &&
          other.missed == missed &&
          other.planned == planned;

  @override
  int get hashCode =>
      date.hashCode +
      taken.hashCode +
      skipped.hashCode +
      missed.hashCode +
      planned.hashCode;

  factory DoseHistoryResponseDays.fromJson(Map<String, dynamic> json) =>
      _$DoseHistoryResponseDaysFromJson(json);

  Map<String, dynamic> toJson() => _$DoseHistoryResponseDaysToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
