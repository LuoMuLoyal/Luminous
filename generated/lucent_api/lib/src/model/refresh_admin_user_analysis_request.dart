//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'refresh_admin_user_analysis_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RefreshAdminUserAnalysisRequest {
  /// Returns a new [RefreshAdminUserAnalysisRequest] instance.
  RefreshAdminUserAnalysisRequest({this.date});

  /// Target date in YYYY-MM-DD format. Defaults to backend current day when omitted.
  @JsonKey(name: r'date', required: false, includeIfNull: false)
  final String? date;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RefreshAdminUserAnalysisRequest && other.date == date;

  @override
  int get hashCode => date.hashCode;

  factory RefreshAdminUserAnalysisRequest.fromJson(Map<String, dynamic> json) =>
      _$RefreshAdminUserAnalysisRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$RefreshAdminUserAnalysisRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
