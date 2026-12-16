//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_capabilities_sidecar_backends.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesCapabilitiesSidecarBackends {
  /// Returns a new [AdminDependenciesCapabilitiesSidecarBackends] instance.
  AdminDependenciesCapabilitiesSidecarBackends({
    required this.id,

    required this.label,

    required this.envKeys,

    this.note,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'envKeys', required: true, includeIfNull: false)
  final List<String> envKeys;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesCapabilitiesSidecarBackends &&
          other.id == id &&
          other.label == label &&
          other.envKeys == envKeys &&
          other.note == note;

  @override
  int get hashCode =>
      id.hashCode + label.hashCode + envKeys.hashCode + note.hashCode;

  factory AdminDependenciesCapabilitiesSidecarBackends.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminDependenciesCapabilitiesSidecarBackendsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminDependenciesCapabilitiesSidecarBackendsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
