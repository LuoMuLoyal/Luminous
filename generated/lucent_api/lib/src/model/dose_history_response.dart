//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/dose_history_response_days.dart';
import 'package:lucent_api/src/model/dose_history_response_totals.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dose_history_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DoseHistoryResponse {
  /// Returns a new [DoseHistoryResponse] instance.
  DoseHistoryResponse({
    required this.month,

    required this.days,

    required this.totals,

    required this.adherence,
  });

  @JsonKey(name: r'month', required: true, includeIfNull: false)
  final String month;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<DoseHistoryResponseDays> days;

  @JsonKey(name: r'totals', required: true, includeIfNull: false)
  final DoseHistoryResponseTotals totals;

  @JsonKey(name: r'adherence', required: true, includeIfNull: true)
  final num? adherence;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoseHistoryResponse &&
          other.month == month &&
          other.days == days &&
          other.totals == totals &&
          other.adherence == adherence;

  @override
  int get hashCode =>
      month.hashCode +
      days.hashCode +
      totals.hashCode +
      (adherence == null ? 0 : adherence.hashCode);

  factory DoseHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$DoseHistoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DoseHistoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
