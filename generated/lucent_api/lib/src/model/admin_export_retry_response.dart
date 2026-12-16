//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_export_retry_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminExportRetryResponse {
  /// Returns a new [AdminExportRetryResponse] instance.
  AdminExportRetryResponse({
    required this.id,

    required this.status,

    required this.queued,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  @JsonKey(name: r'queued', required: true, includeIfNull: false)
  final bool queued;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminExportRetryResponse &&
          other.id == id &&
          other.status == status &&
          other.queued == queued;

  @override
  int get hashCode => id.hashCode + status.hashCode + queued.hashCode;

  factory AdminExportRetryResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminExportRetryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminExportRetryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
