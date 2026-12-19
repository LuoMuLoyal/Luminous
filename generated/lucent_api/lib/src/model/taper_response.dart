//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/taper_response_phases.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'taper_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaperResponse {
  /// Returns a new [TaperResponse] instance.
  TaperResponse({
    required this.medId,

    required this.startDate,

    required this.phases,
  });

  @JsonKey(name: r'medId', required: true, includeIfNull: false)
  final String medId;

  @JsonKey(name: r'startDate', required: true, includeIfNull: true)
  final String? startDate;

  @JsonKey(name: r'phases', required: true, includeIfNull: false)
  final List<TaperResponsePhases> phases;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaperResponse &&
          other.medId == medId &&
          other.startDate == startDate &&
          other.phases == phases;

  @override
  int get hashCode =>
      medId.hashCode +
      (startDate == null ? 0 : startDate.hashCode) +
      phases.hashCode;

  factory TaperResponse.fromJson(Map<String, dynamic> json) =>
      _$TaperResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TaperResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
