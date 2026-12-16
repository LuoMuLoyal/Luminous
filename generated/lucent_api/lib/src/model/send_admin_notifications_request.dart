//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'send_admin_notifications_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendAdminNotificationsRequest {
  /// Returns a new [SendAdminNotificationsRequest] instance.
  SendAdminNotificationsRequest({
    required this.userIds,

    required this.title,

    required this.content,

    this.action,

    this.actionPayload,

    this.push = true,
  });

  @JsonKey(name: r'userIds', required: true, includeIfNull: false)
  final List<String> userIds;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'content', required: true, includeIfNull: false)
  final String content;

  @JsonKey(name: r'action', required: false, includeIfNull: false)
  final String? action;

  @JsonKey(name: r'actionPayload', required: false, includeIfNull: false)
  final Object? actionPayload;

  @JsonKey(
    defaultValue: true,
    name: r'push',
    required: false,
    includeIfNull: false,
  )
  final bool? push;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SendAdminNotificationsRequest &&
          other.userIds == userIds &&
          other.title == title &&
          other.content == content &&
          other.action == action &&
          other.actionPayload == actionPayload &&
          other.push == push;

  @override
  int get hashCode =>
      userIds.hashCode +
      title.hashCode +
      content.hashCode +
      (action == null ? 0 : action.hashCode) +
      (actionPayload == null ? 0 : actionPayload.hashCode) +
      push.hashCode;

  factory SendAdminNotificationsRequest.fromJson(Map<String, dynamic> json) =>
      _$SendAdminNotificationsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SendAdminNotificationsRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
