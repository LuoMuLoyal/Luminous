//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_attachment_upload_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateAttachmentUploadResponse {
  /// Returns a new [CreateAttachmentUploadResponse] instance.
  CreateAttachmentUploadResponse({
    required this.attachmentId,

    required this.contentType,

    required this.sizeBytes,

    required this.uploadUrl,

    required this.headers,

    required this.expiresAt,

    required this.maxSizeBytes,
  });

  @JsonKey(name: r'attachmentId', required: true, includeIfNull: false)
  final String attachmentId;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'uploadUrl', required: true, includeIfNull: false)
  final String uploadUrl;

  @JsonKey(name: r'headers', required: true, includeIfNull: false)
  final Map<String, String> headers;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'maxSizeBytes', required: true, includeIfNull: false)
  final int maxSizeBytes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateAttachmentUploadResponse &&
          other.attachmentId == attachmentId &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.uploadUrl == uploadUrl &&
          other.headers == headers &&
          other.expiresAt == expiresAt &&
          other.maxSizeBytes == maxSizeBytes;

  @override
  int get hashCode =>
      attachmentId.hashCode +
      contentType.hashCode +
      sizeBytes.hashCode +
      uploadUrl.hashCode +
      headers.hashCode +
      expiresAt.hashCode +
      maxSizeBytes.hashCode;

  factory CreateAttachmentUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateAttachmentUploadResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAttachmentUploadResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
