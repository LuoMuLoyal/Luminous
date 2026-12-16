//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'attachment_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AttachmentResponse {
  /// Returns a new [AttachmentResponse] instance.
  AttachmentResponse({
    required this.id,

    required this.contentType,

    required this.sizeBytes,

    required this.status,

    required this.url,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AttachmentResponseStatusEnum.unknownDefaultOpenApi,
  )
  final AttachmentResponseStatusEnum status;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttachmentResponse &&
          other.id == id &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.status == status &&
          other.url == url;

  @override
  int get hashCode =>
      id.hashCode +
      contentType.hashCode +
      sizeBytes.hashCode +
      status.hashCode +
      url.hashCode;

  factory AttachmentResponse.fromJson(Map<String, dynamic> json) =>
      _$AttachmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AttachmentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AttachmentResponseStatusEnum {
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AttachmentResponseStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
