//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_mem0.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesMem0 {
  /// Returns a new [AdminDependenciesMem0] instance.
  AdminDependenciesMem0({required this.enabled});

  /// Whether MEM0_ENABLED is on for this process.
  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesMem0 && other.enabled == enabled;

  @override
  int get hashCode => enabled.hashCode;

  factory AdminDependenciesMem0.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesMem0FromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesMem0ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
