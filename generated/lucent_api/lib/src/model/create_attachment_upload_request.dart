//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_attachment_upload_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateAttachmentUploadRequest {
  /// Returns a new [CreateAttachmentUploadRequest] instance.
  CreateAttachmentUploadRequest({
    required this.contentType,

    required this.sizeBytes,
  });

  /// Declared image MIME type; re-verified from bytes on completion.
  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  /// Declared file size in bytes.
  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateAttachmentUploadRequest &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes;

  @override
  int get hashCode => contentType.hashCode + sizeBytes.hashCode;

  factory CreateAttachmentUploadRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateAttachmentUploadRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAttachmentUploadRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
