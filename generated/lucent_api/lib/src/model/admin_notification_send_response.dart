//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_notification_send_response_results.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_notification_send_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminNotificationSendResponse {
  /// Returns a new [AdminNotificationSendResponse] instance.
  AdminNotificationSendResponse({required this.sentAt, required this.results});

  @JsonKey(name: r'sentAt', required: true, includeIfNull: false)
  final String sentAt;

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<AdminNotificationSendResponseResults> results;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminNotificationSendResponse &&
          other.sentAt == sentAt &&
          other.results == results;

  @override
  int get hashCode => sentAt.hashCode + results.hashCode;

  factory AdminNotificationSendResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminNotificationSendResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminNotificationSendResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
