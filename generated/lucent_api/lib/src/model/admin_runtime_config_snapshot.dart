//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_runtime_config_snapshot.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminRuntimeConfigSnapshot {
  /// Returns a new [AdminRuntimeConfigSnapshot] instance.
  AdminRuntimeConfigSnapshot({
    required this.version,

    required this.source_,

    required this.revision,

    required this.seq,

    required this.values,

    required this.promptFingerprints,

    required this.generatedAt,
  });

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminRuntimeConfigSnapshotSource_Enum.unknownDefaultOpenApi,
  )
  final AdminRuntimeConfigSnapshotSource_Enum source_;

  @JsonKey(name: r'revision', required: true, includeIfNull: true)
  final String? revision;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final int seq;

  @JsonKey(name: r'values', required: true, includeIfNull: false)
  final Map<String, Object> values;

  @JsonKey(name: r'promptFingerprints', required: true, includeIfNull: false)
  final Map<String, String?> promptFingerprints;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminRuntimeConfigSnapshot &&
          other.version == version &&
          other.source_ == source_ &&
          other.revision == revision &&
          other.seq == seq &&
          other.values == values &&
          other.promptFingerprints == promptFingerprints &&
          other.generatedAt == generatedAt;

  @override
  int get hashCode =>
      version.hashCode +
      source_.hashCode +
      (revision == null ? 0 : revision.hashCode) +
      seq.hashCode +
      values.hashCode +
      promptFingerprints.hashCode +
      generatedAt.hashCode;

  factory AdminRuntimeConfigSnapshot.fromJson(Map<String, dynamic> json) =>
      _$AdminRuntimeConfigSnapshotFromJson(json);

  Map<String, dynamic> toJson() => _$AdminRuntimeConfigSnapshotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminRuntimeConfigSnapshotSource_Enum {
  @JsonValue(r'env')
  env(r'env'),
  @JsonValue(r'remote')
  remote(r'remote'),
  @JsonValue(r'local-cache')
  localCache(r'local-cache'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminRuntimeConfigSnapshotSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
