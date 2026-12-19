//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/save_taper_request_phases.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_taper_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveTaperRequest {
  /// Returns a new [SaveTaperRequest] instance.
  SaveTaperRequest({required this.startDate, required this.phases});

  @JsonKey(name: r'startDate', required: true, includeIfNull: false)
  final String startDate;

  @JsonKey(name: r'phases', required: true, includeIfNull: false)
  final List<SaveTaperRequestPhases> phases;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveTaperRequest &&
          other.startDate == startDate &&
          other.phases == phases;

  @override
  int get hashCode => startDate.hashCode + phases.hashCode;

  factory SaveTaperRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveTaperRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveTaperRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
