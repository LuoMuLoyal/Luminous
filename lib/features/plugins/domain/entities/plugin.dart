import 'package:flutter/foundation.dart';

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
    this.componentIds = const [],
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

  /// Component ids declared under `contributes.components` in the manifest.
  final List<String> componentIds;

  PluginDirectoryItem withComponentIds(List<String> ids) {
    if (ids.isEmpty) return this;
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
      componentIds: ids,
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
