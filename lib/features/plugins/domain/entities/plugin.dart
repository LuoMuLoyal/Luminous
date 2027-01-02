import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';

part 'plugin.freezed.dart';
part 'plugin.g.dart';

/// Official / community / private publisher tier from the plugin directory.
enum PluginTier { official, community, private, unknown }

/// Builtin (compiled host), declarative package, or Lucent-side tools.
enum PluginKind { builtin, declarative, server, unknown }

@freezed
abstract class PluginPermission with _$PluginPermission {
  const factory PluginPermission({
    required String scope,
    required String reason,
    @Default(<String>[]) List<String> resources,
  }) = _PluginPermission;

  factory PluginPermission.fromJson(Map<String, Object?> json) =>
      _$PluginPermissionFromJson(json);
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
    @Default(false) bool isDefault,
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
abstract class PluginSettingOption with _$PluginSettingOption {
  const factory PluginSettingOption({
    required String value,
    required Map<String, String> label,
  }) = _PluginSettingOption;

  factory PluginSettingOption.fromJson(Map<String, Object?> json) =>
      _$PluginSettingOptionFromJson(json);
}

@freezed
abstract class PluginSettingContribution with _$PluginSettingContribution {
  const factory PluginSettingContribution({
    required String key,
    required String type,
    required Map<String, String> title,
    Map<String, String>? description,
    Object? defaultValue,
    @Default(<PluginSettingOption>[]) List<PluginSettingOption> options,
  }) = _PluginSettingContribution;

  factory PluginSettingContribution.fromJson(Map<String, Object?> json) =>
      _$PluginSettingContributionFromJson(json);
}

@freezed
abstract class PluginAssetContribution with _$PluginAssetContribution {
  const factory PluginAssetContribution({
    required String id,
    required String path,
    String? kind,
    String? sha256,
  }) = _PluginAssetContribution;

  factory PluginAssetContribution.fromJson(Map<String, Object?> json) =>
      _$PluginAssetContributionFromJson(json);
}

@freezed
abstract class PluginTabContribution with _$PluginTabContribution {
  const factory PluginTabContribution({
    required String id,
    required String path,
    required Map<String, String> title,
    Map<String, String>? group,
    String? icon,
    int? order,
    @Default(true) bool defaultVisible,
    @Default(false) bool special,
    @Default(false) bool public,
  }) = _PluginTabContribution;

  factory PluginTabContribution.fromJson(Map<String, Object?> json) =>
      _$PluginTabContributionFromJson(json);
}

@freezed
abstract class PluginServiceContribution with _$PluginServiceContribution {
  const factory PluginServiceContribution({
    required String id,
    required Map<String, String> title,
    Map<String, String>? description,
  }) = _PluginServiceContribution;

  factory PluginServiceContribution.fromJson(Map<String, Object?> json) =>
      _$PluginServiceContributionFromJson(json);
}

@freezed
abstract class PluginRouteContribution with _$PluginRouteContribution {
  const factory PluginRouteContribution({
    required String id,
    required String path,
    required Map<String, String> title,
    Map<String, String>? description,
    required String component,
    @Default(false) bool public,
  }) = _PluginRouteContribution;

  factory PluginRouteContribution.fromJson(Map<String, Object?> json) =>
      _$PluginRouteContributionFromJson(json);
}

@freezed
abstract class PluginActionContribution with _$PluginActionContribution {
  const factory PluginActionContribution({
    required String id,
    required Map<String, String> title,
    Map<String, String>? description,
  }) = _PluginActionContribution;

  factory PluginActionContribution.fromJson(Map<String, Object?> json) =>
      _$PluginActionContributionFromJson(json);
}

@freezed
abstract class PluginDependencyDeclaration with _$PluginDependencyDeclaration {
  const factory PluginDependencyDeclaration({
    @Default(<String>[]) List<String> plugins,
  }) = _PluginDependencyDeclaration;

  factory PluginDependencyDeclaration.fromJson(Map<String, Object?> json) =>
      _$PluginDependencyDeclarationFromJson(json);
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
    @Default(<PluginSettingContribution>[])
    List<PluginSettingContribution> settings,
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> models,
    @Default(<PluginAssetContribution>[]) List<PluginAssetContribution> assets,
    @Default(<PluginTabContribution>[]) List<PluginTabContribution> tabs,
    @Default(<PluginServiceContribution>[])
    List<PluginServiceContribution> services,
    @Default(<PluginRouteContribution>[]) List<PluginRouteContribution> routes,
    @Default(<PluginActionContribution>[])
    List<PluginActionContribution> actions,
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
      assets.isEmpty &&
      tabs.isEmpty &&
      services.isEmpty &&
      routes.isEmpty &&
      actions.isEmpty;

  List<String> get componentIds => [
    for (final component in components) component.id,
  ];
}

@freezed
abstract class PluginDirectoryItem with _$PluginDirectoryItem {
  const PluginDirectoryItem._();

  const factory PluginDirectoryItem({
    required String id,
    required Map<String, String> name,
    Map<String, String>? description,
    required String publisher,
    required PluginTier tier,
    required PluginKind kind,
    required String version,
    required String minAppVersion,
    required String pluginApi,
    required String path,
    @Default(<PluginPermission>[]) List<PluginPermission> permissions,
    @Default(true) bool removable,
    @Default(false) bool safetyCritical,
    @Default(false) bool defaultEnabled,
    @Default(PluginNetworkDeclaration()) PluginNetworkDeclaration network,
    @Default(PluginContributions()) PluginContributions contributions,
    @Default(PluginDependencyDeclaration())
    PluginDependencyDeclaration dependencies,
  }) = _PluginDirectoryItem;

  factory PluginDirectoryItem.fromJson(Map<String, Object?> json) =>
      _$PluginDirectoryItemFromJson(json);

  /// Component ids declared under `contributes.components` in the manifest.
  List<String> get componentIds => contributions.componentIds;

  PluginDirectoryItem withContributions(PluginContributions value) {
    if (value.isEmpty) return this;
    return copyWith(contributions: value);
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

/// Signed executable module bundled inside an external plugin package.
@JsonSerializable()
class ExternalPluginExecutable {
  const ExternalPluginExecutable({
    required this.runtime,
    required this.entrypoint,
    required this.source,
    required this.signatureAlgorithm,
    required this.signatureKeyId,
    required this.signatureValue,
  });

  factory ExternalPluginExecutable.fromJson(Map<String, Object?> json) =>
      _$ExternalPluginExecutableFromJson(json);

  final ExecutablePluginRuntime runtime;
  final String entrypoint;
  final String source;
  final String signatureAlgorithm;
  final String signatureKeyId;
  final String signatureValue;

  Map<String, Object?> toJson() => _$ExternalPluginExecutableToJson(this);
}

/// Local external plugin installation record persisted in the KV store.
@freezed
abstract class ExternalPluginRecord with _$ExternalPluginRecord {
  const factory ExternalPluginRecord({
    required PluginDirectoryItem directory,
    @Default(true) bool enabled,
    @Default(1) int revision,
    @Default(<String, String>{}) Map<String, String> assets,
    ExternalPluginExecutable? executable,
    required DateTime installedAt,
  }) = _ExternalPluginRecord;

  factory ExternalPluginRecord.fromJson(Map<String, Object?> json) =>
      _$ExternalPluginRecordFromJson(json);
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
  static const assistantCore = 'luminous.assistant-core';
  static const authCore = 'luminous.auth-core';
  static const onboardingCore = 'luminous.onboarding-core';
  static const shellCore = 'luminous.shell-core';
  static const customizerCore = 'luminous.customizer-core';
  static const settingsCore = 'luminous.settings-core';
  static const pluginsCore = 'luminous.plugins-core';
  static const connectorsCore = 'luminous.connectors-core';
  static const skillsCore = 'luminous.skills-core';
  static const runnersCore = 'luminous.runners-core';
  static const channelsCore = 'luminous.channels-core';
  static const modelsCore = 'luminous.models-core';
  static const notificationCore = 'luminous.notification-core';
  static const legalCore = 'luminous.legal-core';
  static const clinicCore = 'luminous.clinic-core';
  static const searchCore = 'luminous.search-core';
  static const healthDataCore = 'luminous.health-data-core';
  static const storageCore = 'luminous.storage-core';
  static const syncCore = 'luminous.sync-core';
  static const safetyCore = 'luminous.safety-core';
  static const networkCore = 'luminous.network-core';
  static const analyticsCore = 'luminous.analytics-core';
}
