import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'plugin.freezed.dart';
part 'plugin.g.dart';

/// Official / community / private publisher tier from the plugin directory.
enum PluginTier { official, community, private, unknown }

/// Builtin (compiled host), declarative package, or Lucent-side tools.
enum PluginKind { builtin, declarative, server, unknown }

@immutable
class PluginPermission {
  const PluginPermission({
    required this.scope,
    required this.reason,
    this.resources = const [],
  });

  final String scope;
  final String reason;
  final List<String> resources;
}

@freezed
abstract class PluginComponentContribution with _$PluginComponentContribution {
  const factory PluginComponentContribution({
    required String id,
    @Default(<String>[]) List<String> surfaces,
    @Default(<String>[]) List<String> sizes,
    Map<String, Object?>? render,
    String? configSchema,
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> data,
  }) = _PluginComponentContribution;

  factory PluginComponentContribution.fromJson(Map<String, Object?> json) =>
      _$PluginComponentContributionFromJson(json);
}

@freezed
abstract class PluginLayoutTemplateContribution
    with _$PluginLayoutTemplateContribution {
  const factory PluginLayoutTemplateContribution({
    required String id,
    required String surface,
    required String path,
  }) = _PluginLayoutTemplateContribution;

  factory PluginLayoutTemplateContribution.fromJson(
    Map<String, Object?> json,
  ) => _$PluginLayoutTemplateContributionFromJson(json);
}

@freezed
abstract class PluginSkillContribution with _$PluginSkillContribution {
  const factory PluginSkillContribution({required String path}) =
      _PluginSkillContribution;

  factory PluginSkillContribution.fromJson(Map<String, Object?> json) =>
      _$PluginSkillContributionFromJson(json);
}

@freezed
abstract class PluginConnectorContribution with _$PluginConnectorContribution {
  const factory PluginConnectorContribution({
    required String slug,
    required String displayName,
    required String url,
    required String authMode,
    String? transport,
  }) = _PluginConnectorContribution;

  factory PluginConnectorContribution.fromJson(Map<String, Object?> json) =>
      _$PluginConnectorContributionFromJson(json);
}

@freezed
abstract class PluginToolContribution with _$PluginToolContribution {
  const factory PluginToolContribution({
    required String name,
    required String description,
    required Map<String, Object?> inputSchema,
  }) = _PluginToolContribution;

  factory PluginToolContribution.fromJson(Map<String, Object?> json) =>
      _$PluginToolContributionFromJson(json);
}

@freezed
abstract class PluginRuleContribution with _$PluginRuleContribution {
  const factory PluginRuleContribution({
    String? id,
    String? path,
    @Default(<String>[]) List<String> ruleIds,
  }) = _PluginRuleContribution;

  factory PluginRuleContribution.fromJson(Map<String, Object?> json) =>
      _$PluginRuleContributionFromJson(json);
}

@freezed
abstract class PluginNetworkDeclaration with _$PluginNetworkDeclaration {
  const factory PluginNetworkDeclaration({
    @Default(<String>[]) List<String> allowedDomains,
  }) = _PluginNetworkDeclaration;

  factory PluginNetworkDeclaration.fromJson(Map<String, Object?> json) =>
      _$PluginNetworkDeclarationFromJson(json);
}

/// Full `contributes` block resolved by Lucent from the plugin manifest.
@freezed
abstract class PluginContributions with _$PluginContributions {
  const factory PluginContributions({
    @Default(<PluginComponentContribution>[])
    List<PluginComponentContribution> components,
    @Default(<PluginLayoutTemplateContribution>[])
    List<PluginLayoutTemplateContribution> layoutTemplates,
    @Default(<PluginSkillContribution>[]) List<PluginSkillContribution> skills,
    @Default(<PluginConnectorContribution>[])
    List<PluginConnectorContribution> connectors,
    @Default(<PluginToolContribution>[]) List<PluginToolContribution> tools,
    @Default(<PluginRuleContribution>[]) List<PluginRuleContribution> rules,
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> settings,
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> models,
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> assets,
  }) = _PluginContributions;

  factory PluginContributions.fromJson(Map<String, Object?> json) =>
      _$PluginContributionsFromJson(json);

  static const empty = PluginContributions();
}

extension PluginContributionsX on PluginContributions {
  bool get isEmpty =>
      components.isEmpty &&
      layoutTemplates.isEmpty &&
      skills.isEmpty &&
      connectors.isEmpty &&
      tools.isEmpty &&
      rules.isEmpty &&
      settings.isEmpty &&
      models.isEmpty &&
      assets.isEmpty;

  List<String> get componentIds => [
    for (final component in components) component.id,
  ];
}

@immutable
class PluginDirectoryItem {
  const PluginDirectoryItem({
    required this.id,
    required this.name,
    required this.publisher,
    required this.tier,
    required this.kind,
    required this.version,
    required this.minAppVersion,
    required this.pluginApi,
    required this.path,
    required this.permissions,
    required this.removable,
    required this.safetyCritical,
    required this.defaultEnabled,
    this.description,
    this.network = const PluginNetworkDeclaration(),
    this.contributions = PluginContributions.empty,
  });

  final String id;
  final Map<String, String> name;
  final Map<String, String>? description;
  final String publisher;
  final PluginTier tier;
  final PluginKind kind;
  final String version;
  final String minAppVersion;
  final String pluginApi;
  final String path;
  final List<PluginPermission> permissions;
  final bool removable;
  final bool safetyCritical;
  final bool defaultEnabled;
  final PluginNetworkDeclaration network;
  final PluginContributions contributions;

  /// Component ids declared under `contributes.components` in the manifest.
  List<String> get componentIds => contributions.componentIds;

  PluginDirectoryItem withContributions(PluginContributions value) {
    if (value.isEmpty) return this;
    return PluginDirectoryItem(
      id: id,
      name: name,
      description: description,
      publisher: publisher,
      tier: tier,
      kind: kind,
      version: version,
      minAppVersion: minAppVersion,
      pluginApi: pluginApi,
      path: path,
      permissions: permissions,
      removable: removable,
      safetyCritical: safetyCritical,
      defaultEnabled: defaultEnabled,
      network: network,
      contributions: value,
    );
  }

  String localizedName(String locale) =>
      name[locale] ?? name['zh-CN'] ?? name['en-US'] ?? id;

  String? localizedDescription(String locale) {
    final map = description;
    if (map == null || map.isEmpty) return null;
    return map[locale] ?? map['zh-CN'] ?? map['en-US'];
  }
}

@immutable
class PluginInstallState {
  const PluginInstallState({
    required this.pluginId,
    required this.version,
    required this.enabled,
    required this.revision,
    required this.updatedAt,
  });

  final String pluginId;
  final String version;
  final bool enabled;
  final int revision;
  final DateTime updatedAt;
}

/// Merged directory + install row for the settings list.
@immutable
class PluginListEntry {
  const PluginListEntry({
    required this.directory,
    required this.enabled,
    this.install,
  });

  final PluginDirectoryItem directory;
  final bool enabled;
  final PluginInstallState? install;
}

/// Well-known official plugin ids shipped in `plugins/`.
abstract final class OfficialPluginIds {
  static const safetyTip = 'luminous.safety-tip';
  static const ocr = 'luminous.ocr';
  static const medicationSkill = 'luminous.medication-skill';
  static const doseSkills = 'luminous.dose-skills';
  static const notesConnector = 'luminous.notes-connector';
  static const todayFocusLayout = 'luminous.today-focus-layout';
  static const lifestyleRules = 'luminous.lifestyle-rules';
  static const healthPingTool = 'luminous.health-ping-tool';
  static const medicineGraph = 'luminous.medicine-graph';
  static const medicineFocusLayout = 'luminous.medicine-focus-layout';
  static const reviewEventLite = 'luminous.review-event-lite';
  static const recordQuickLayout = 'luminous.record-quick-layout';
  static const adherence = 'luminous.adherence';
  static const foodDrugCare = 'luminous.food-drug-care';
  static const healthKit = 'luminous.health-kit';
  static const mealKit = 'luminous.meal-kit';
  static const workoutKit = 'luminous.workout-kit';
  static const labsKit = 'luminous.labs-kit';
  static const medsKit = 'luminous.meds-kit';
  static const cycleKit = 'luminous.cycle-kit';
  static const todayCore = 'luminous.today-core';
  static const recordCore = 'luminous.record-core';
  static const medicineCore = 'luminous.medicine-core';
  static const reviewCore = 'luminous.review-core';
  static const mineCore = 'luminous.mine-core';
}
