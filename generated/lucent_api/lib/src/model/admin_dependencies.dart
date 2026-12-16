//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_dependencies_mem0.dart';
import 'package:lucent_api/src/model/admin_dependencies_capabilities.dart';
import 'package:lucent_api/src/model/admin_dependencies_health.dart';
import 'package:lucent_api/src/model/admin_dependencies_lightrag.dart';
import 'package:lucent_api/src/model/admin_dependencies_postgres_extensions.dart';
import 'package:lucent_api/src/model/admin_dependencies_semantica.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependencies {
  /// Returns a new [AdminDependencies] instance.
  AdminDependencies({
    required this.lightrag,

    required this.semantica,

    required this.mem0,

    required this.postgresExtensions,

    required this.capabilities,

    required this.health,

    required this.generatedAt,
  });

  @JsonKey(name: r'lightrag', required: true, includeIfNull: false)
  final AdminDependenciesLightrag lightrag;

  @JsonKey(name: r'semantica', required: true, includeIfNull: false)
  final AdminDependenciesSemantica semantica;

  @JsonKey(name: r'mem0', required: true, includeIfNull: false)
  final AdminDependenciesMem0 mem0;

  @JsonKey(name: r'postgresExtensions', required: true, includeIfNull: false)
  final AdminDependenciesPostgresExtensions postgresExtensions;

  /// Self-host capability catalog resolved against env / runtime snapshot.
  @JsonKey(name: r'capabilities', required: true, includeIfNull: false)
  final List<AdminDependenciesCapabilities> capabilities;

  @JsonKey(name: r'health', required: true, includeIfNull: false)
  final AdminDependenciesHealth health;

  /// Response generation time (ISO 8601).
  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependencies &&
          other.lightrag == lightrag &&
          other.semantica == semantica &&
          other.mem0 == mem0 &&
          other.postgresExtensions == postgresExtensions &&
          other.capabilities == capabilities &&
          other.health == health &&
          other.generatedAt == generatedAt;

  @override
  int get hashCode =>
      lightrag.hashCode +
      semantica.hashCode +
      mem0.hashCode +
      postgresExtensions.hashCode +
      capabilities.hashCode +
      health.hashCode +
      generatedAt.hashCode;

  factory AdminDependencies.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
